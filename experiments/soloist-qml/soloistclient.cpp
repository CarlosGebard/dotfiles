#include "soloistclient.h"

#include <QDir>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QCryptographicHash>
#include <QDesktopServices>
#include <QRandomGenerator>
#include <QStandardPaths>
#include <QTcpSocket>
#include <QUrlQuery>

namespace {
QString readTrimmedFile(const QString &path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return {};
    return QString::fromUtf8(file.readAll()).trimmed();
}

QString entityName(const QJsonObject &entity)
{
    return entity.value("decorations").toObject()
        .value("identity").toObject().value("name").toString();
}

QString randomUrlSafe(int bytes)
{
    QByteArray value(bytes, Qt::Uninitialized);
    for (auto &character : value)
        character = static_cast<char>(QRandomGenerator::system()->generate() & 0xff);
    return value.toBase64(QByteArray::Base64UrlEncoding | QByteArray::OmitTrailingEquals);
}
}

SoloistClient::SoloistClient(QObject *parent)
    : QObject(parent)
{
    m_tokenRefreshTimer.setSingleShot(true);
    connect(&m_tokenRefreshTimer, &QTimer::timeout, this, &SoloistClient::renewAccessToken);
    connect(&m_socket, &QWebSocket::connected, this, [this] {
        m_connected = true;
        setConnectionMessage("Conectado a Spotify Soloist");
        emit connectedChanged();
        sendCommand("get_state");
    });
    connect(&m_socket, &QWebSocket::disconnected, this, [this] {
        m_connected = false;
        emit connectedChanged();
    });
    connect(&m_socket, &QWebSocket::textMessageReceived,
            this, &SoloistClient::processMessage);
    connect(&m_socket, &QWebSocket::errorOccurred, this,
            [this](QAbstractSocket::SocketError) {
                setConnectionMessage("Error: " + m_socket.errorString());
            });
}

QUrl SoloistClient::endpoint() const
{
    const QString explicitUrl = qEnvironmentVariable("SOLOIST_WS_URL");
    if (!explicitUrl.isEmpty())
        return QUrl(explicitUrl);

    QString dataDirectory = qEnvironmentVariable("SOLOIST_DATA_DIR");
    if (dataDirectory.isEmpty()) {
        dataDirectory = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
                        + "/soloist-data";
    }

    const QString host = readTrimmedFile(dataDirectory + "/ws.addr");
    const QString port = readTrimmedFile(dataDirectory + "/ws.port");
    if (host.isEmpty() || port.isEmpty())
        return {};

    return QUrl(QStringLiteral("ws://%1:%2").arg(host, port));
}

void SoloistClient::connectToSoloist()
{
    const QUrl url = endpoint();
    if (!url.isValid() || url.isEmpty()) {
        setConnectionMessage("No encontré ws.addr/ws.port. Inicia Soloist o define SOLOIST_WS_URL.");
        return;
    }

    setConnectionMessage("Conectando a " + url.toString());
    m_socket.open(url);
}

void SoloistClient::togglePlayback()
{
    sendCommand(m_playing ? "pause" : "play");
}

void SoloistClient::next()
{
    sendCommand("skip_next");
}

void SoloistClient::previous()
{
    sendCommand("skip_prev");
}

void SoloistClient::seek(qint64 positionMs)
{
    sendCommand("seek", {{"position_ms", positionMs}});
}

void SoloistClient::setVolume(int volume)
{
    sendCommand("set_volume", {{"volume", qBound(0, volume, 100)}});
}

void SoloistClient::setShuffle(bool enabled)
{
    sendCommand("set_shuffle", {{"enabled", enabled}});
}

void SoloistClient::cycleRepeat()
{
    if (m_repeatMode == "off") {
        sendCommand("set_repeat_context", {{"enabled", true}});
    } else if (m_repeatMode == "context") {
        sendCommand("set_repeat_context", {{"enabled", false}});
        sendCommand("set_repeat_track", {{"enabled", true}});
    } else {
        sendCommand("set_repeat_track", {{"enabled", false}});
    }
}

void SoloistClient::refreshQueue()
{
    sendCommand("get_queue", {{"limit", 30}});
}

void SoloistClient::refreshPlaylists()
{
    const QString token = m_accessToken.isEmpty() ? qEnvironmentVariable("SPOTIFY_ACCESS_TOKEN") : m_accessToken;
    if (token.isEmpty()) {
        authorizeSpotify();
        return;
    }

    m_playlistsLoading = true;
    emit playlistsLoadingChanged();
    setPlaylistMessage("Cargando playlists…");

    QNetworkRequest request(QUrl("https://api.spotify.com/v1/me/playlists?limit=50"));
    request.setRawHeader("Authorization", "Bearer " + token.toUtf8());
    QNetworkReply *reply = m_network.get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        m_playlistsLoading = false;
        emit playlistsLoadingChanged();
        const QByteArray body = reply->readAll();
        const auto error = reply->error();
        reply->deleteLater();
        if (error != QNetworkReply::NoError) {
            setPlaylistMessage("No se pudieron cargar las playlists. Renueva SPOTIFY_ACCESS_TOKEN.");
            return;
        }

        const QJsonObject payload = QJsonDocument::fromJson(body).object();
        QVariantList playlists;
        for (const QJsonValue &value : payload.value("items").toArray()) {
            const QJsonObject playlist = value.toObject();
            QVariantMap item;
            item.insert("name", playlist.value("name").toString());
            item.insert("uri", playlist.value("uri").toString());
            item.insert("owner", playlist.value("owner").toObject().value("display_name").toString());
            item.insert("tracks", playlist.value("tracks").toObject().value("total").toInt());
            const QJsonArray images = playlist.value("images").toArray();
            if (!images.isEmpty())
                item.insert("image", images.first().toObject().value("url").toString());
            playlists.append(item);
        }
        m_playlists = playlists;
        emit playlistsChanged();
        setPlaylistMessage(playlists.isEmpty() ? "No hay playlists disponibles." : QString());
    });
}

void SoloistClient::authorizeSpotify()
{
    const QString clientId = qEnvironmentVariable("SPOTIFY_CLIENT_ID");
    if (clientId.isEmpty()) {
        setPlaylistMessage("Falta SPOTIFY_CLIENT_ID en el entorno.");
        return;
    }
    if (!m_oauthServer.listen(QHostAddress::LocalHost, 8888)) {
        setPlaylistMessage("No se puede abrir 127.0.0.1:8888 para OAuth. Cierra otra app que use ese puerto.");
        return;
    }
    m_pkceVerifier = randomUrlSafe(64);
    m_oauthState = randomUrlSafe(24);
    const QString challenge = QCryptographicHash::hash(m_pkceVerifier.toUtf8(), QCryptographicHash::Sha256)
                                  .toBase64(QByteArray::Base64UrlEncoding | QByteArray::OmitTrailingEquals);
    connect(&m_oauthServer, &QTcpServer::newConnection, this, [this] {
        QTcpSocket *socket = m_oauthServer.nextPendingConnection();
        connect(socket, &QTcpSocket::readyRead, this, [this, socket] {
            const QString request = QString::fromUtf8(socket->readAll());
            const QString target = request.section(' ', 1, 1);
            const QUrlQuery query(QUrl("http://127.0.0.1" + target));
            const bool valid = query.queryItemValue("state") == m_oauthState && !query.queryItemValue("code").isEmpty();
            const QByteArray response = valid
                ? "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\n\r\n<h2>Spotify conectado</h2><p>Ya puedes volver a Soloist Island.</p>"
                : "HTTP/1.1 400 Bad Request\r\nContent-Type: text/html\r\n\r\n<h2>Autorizacion invalida</h2>";
            socket->write(response); socket->disconnectFromHost(); m_oauthServer.close();
            if (valid) exchangeAuthorizationCode(query.queryItemValue("code"));
            else setPlaylistMessage("La autorización de Spotify no se pudo validar.");
        });
    }, Qt::SingleShotConnection);
    QUrl authorize("https://accounts.spotify.com/authorize");
    QUrlQuery query;
    query.addQueryItem("client_id", clientId);
    query.addQueryItem("response_type", "code");
    query.addQueryItem("redirect_uri", "http://127.0.0.1:8888/callback");
    query.addQueryItem("code_challenge_method", "S256");
    query.addQueryItem("code_challenge", challenge);
    query.addQueryItem("state", m_oauthState);
    query.addQueryItem("scope", "playlist-read-private playlist-read-collaborative");
    authorize.setQuery(query);
    setPlaylistMessage("Completa la autorización de Spotify en el navegador.");
    QDesktopServices::openUrl(authorize);
}

void SoloistClient::exchangeAuthorizationCode(const QString &code)
{
    QUrlQuery form;
    form.addQueryItem("grant_type", "authorization_code");
    form.addQueryItem("code", code);
    form.addQueryItem("redirect_uri", "http://127.0.0.1:8888/callback");
    form.addQueryItem("client_id", qEnvironmentVariable("SPOTIFY_CLIENT_ID"));
    form.addQueryItem("code_verifier", m_pkceVerifier);
    requestToken(form);
}

void SoloistClient::requestToken(const QUrlQuery &form)
{
    QNetworkRequest request(QUrl("https://accounts.spotify.com/api/token"));
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");
    QNetworkReply *reply = m_network.post(request, form.query(QUrl::FullyEncoded).toUtf8());
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        const QJsonObject payload = QJsonDocument::fromJson(reply->readAll()).object();
        const bool ok = reply->error() == QNetworkReply::NoError;
        reply->deleteLater();
        if (!ok || payload.value("access_token").toString().isEmpty()) {
            setPlaylistMessage("Spotify rechazó la autorización. Inténtalo de nuevo."); return;
        }
        m_accessToken = payload.value("access_token").toString();
        if (!payload.value("refresh_token").toString().isEmpty()) m_refreshToken = payload.value("refresh_token").toString();
        const int expiresIn = payload.value("expires_in").toInt();
        if (expiresIn > 60 && !m_refreshToken.isEmpty())
            m_tokenRefreshTimer.start((expiresIn - 60) * 1000);
        setPlaylistMessage("Spotify conectado."); refreshPlaylists();
    });
}

void SoloistClient::renewAccessToken()
{
    if (m_refreshToken.isEmpty())
        return;
    QUrlQuery form;
    form.addQueryItem("grant_type", "refresh_token");
    form.addQueryItem("refresh_token", m_refreshToken);
    form.addQueryItem("client_id", qEnvironmentVariable("SPOTIFY_CLIENT_ID"));
    requestToken(form);
}

void SoloistClient::playUri(const QString &uri)
{
    sendCommand("play", {{"uri", uri}});
}

void SoloistClient::activate()
{
    sendCommand("activate");
}

void SoloistClient::deactivate()
{
    sendCommand("deactivate");
}

void SoloistClient::sendCommand(const QString &command, const QJsonObject &extra)
{
    if (!m_connected) {
        setConnectionMessage("No hay conexión con Soloist.");
        return;
    }

    QJsonObject payload = extra;
    payload.insert("type", "command");
    payload.insert("command", command);
    m_socket.sendTextMessage(QString::fromUtf8(QJsonDocument(payload).toJson(QJsonDocument::Compact)));
}

void SoloistClient::setConnectionMessage(const QString &message)
{
    if (m_connectionMessage == message)
        return;
    m_connectionMessage = message;
    emit connectionMessageChanged();
}

void SoloistClient::processMessage(const QString &message)
{
    const QJsonDocument document = QJsonDocument::fromJson(message.toUtf8());
    if (!document.isObject())
        return;

    const QJsonObject event = document.object();
    const QString type = event.value("type").toString();
    if (type == "error") {
        setConnectionMessage("Soloist: " + event.value("message").toString());
    } else if (type == "playback_state") {
        applyPlaybackState(event);
    } else if (type == "track_changed") {
        const QJsonObject item = event.value("item").toObject();
        m_title = entityName(item);
        QStringList creators;
        for (const QJsonValue &creator : item.value("creators").toArray())
            creators.append(entityName(creator.toObject()));
        m_artist = creators.join(", ");
        const QJsonArray covers = item.value("decorations").toObject()
                                      .value("visual_identity").toObject()
                                      .value("cover").toArray();
        if (!covers.isEmpty())
            m_coverUrl = QUrl(covers.last().toObject().value("url").toString());
        emit playbackChanged();
    } else if (type == "playback_changed") {
        m_playing = event.value("status").toString() == "playing";
        emit playbackChanged();
    } else if (type == "volume_changed") {
        m_volume = event.value("volume").toInt();
        emit playbackChanged();
    } else if (type == "position_sync") {
        m_positionMs = event.value("position").toObject().value("position_ms").toInteger();
        emit playbackChanged();
    } else if (type == "options_changed") {
        const QJsonObject options = event.value("options").toObject();
        m_shuffle = options.value("shuffle").toBool();
        m_repeatMode = options.value("repeat").toString("off");
        emit playbackChanged();
    } else if (type == "queue_changed") {
        const QJsonArray items = event.value("queue").toArray();
        m_queue.clear();
        for (const QJsonValue &item : items)
            m_queue.append(entityToMap(item.toObject()));
        emit queueChanged();
    }
}

void SoloistClient::applyPlaybackState(const QJsonObject &state)
{
    m_playing = state.value("status").toString() == "playing";
    m_volume = state.value("volume").toInt();
    const QJsonObject options = state.value("options").toObject();
    m_shuffle = options.value("shuffle").toBool();
    m_repeatMode = options.value("repeat").toString("off");
    const QJsonObject position = state.value("position").toObject();
    m_positionMs = position.value("position_ms").toInteger();
    const QJsonObject item = state.value("item").toObject();
    if (!item.isEmpty()) {
        const qint64 durationMs = item.value("playback").toObject()
                                      .value("duration_ms").toInteger(
                                          item.value("duration_ms").toInteger());
        if (durationMs > 0)
            m_durationMs = durationMs;
        m_title = entityName(item);
        QStringList creators;
        for (const QJsonValue &creator : item.value("creators").toArray())
            creators.append(entityName(creator.toObject()));
        m_artist = creators.join(", ");
        const QJsonArray covers = item.value("decorations").toObject()
                                      .value("visual_identity").toObject()
                                      .value("cover").toArray();
        if (!covers.isEmpty())
            m_coverUrl = QUrl(covers.last().toObject().value("url").toString());
    }
    emit playbackChanged();
}

QVariantMap SoloistClient::entityToMap(const QJsonObject &entity)
{
    QVariantMap item;
    item.insert("title", entityName(entity));
    item.insert("uri", entity.value("uri").toString());
    QStringList creators;
    for (const QJsonValue &creator : entity.value("creators").toArray())
        creators.append(entityName(creator.toObject()));
    item.insert("artist", creators.join(", "));
    return item;
}

void SoloistClient::setPlaylistMessage(const QString &message)
{
    if (m_playlistMessage == message)
        return;
    m_playlistMessage = message;
    emit playlistMessageChanged();
}
