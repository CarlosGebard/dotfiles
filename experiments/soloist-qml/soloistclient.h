#pragma once

#include <QObject>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QTcpServer>
#include <QTimer>
#include <QUrl>
#include <QUrlQuery>
#include <QVariantList>
#include <QWebSocket>

class SoloistClient final : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool connected READ connected NOTIFY connectedChanged)
    Q_PROPERTY(QString connectionMessage READ connectionMessage NOTIFY connectionMessageChanged)
    Q_PROPERTY(QString title READ title NOTIFY playbackChanged)
    Q_PROPERTY(QString artist READ artist NOTIFY playbackChanged)
    Q_PROPERTY(QUrl coverUrl READ coverUrl NOTIFY playbackChanged)
    Q_PROPERTY(qint64 positionMs READ positionMs NOTIFY playbackChanged)
    Q_PROPERTY(qint64 durationMs READ durationMs NOTIFY playbackChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY playbackChanged)
    Q_PROPERTY(int volume READ volume NOTIFY playbackChanged)
    Q_PROPERTY(bool shuffle READ shuffle NOTIFY playbackChanged)
    Q_PROPERTY(QString repeatMode READ repeatMode NOTIFY playbackChanged)
    Q_PROPERTY(QVariantList queue READ queue NOTIFY queueChanged)
    Q_PROPERTY(QVariantList playlists READ playlists NOTIFY playlistsChanged)
    Q_PROPERTY(bool playlistsLoading READ playlistsLoading NOTIFY playlistsLoadingChanged)
    Q_PROPERTY(QString playlistMessage READ playlistMessage NOTIFY playlistMessageChanged)

public:
    explicit SoloistClient(QObject *parent = nullptr);

    bool connected() const { return m_connected; }
    QString connectionMessage() const { return m_connectionMessage; }
    QString title() const { return m_title; }
    QString artist() const { return m_artist; }
    QUrl coverUrl() const { return m_coverUrl; }
    qint64 positionMs() const { return m_positionMs; }
    qint64 durationMs() const { return m_durationMs; }
    bool playing() const { return m_playing; }
    int volume() const { return m_volume; }
    bool shuffle() const { return m_shuffle; }
    QString repeatMode() const { return m_repeatMode; }
    QVariantList queue() const { return m_queue; }
    QVariantList playlists() const { return m_playlists; }
    bool playlistsLoading() const { return m_playlistsLoading; }
    QString playlistMessage() const { return m_playlistMessage; }

    Q_INVOKABLE void connectToSoloist();
    Q_INVOKABLE void togglePlayback();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void seek(qint64 positionMs);
    Q_INVOKABLE void setVolume(int volume);
    Q_INVOKABLE void setShuffle(bool enabled);
    Q_INVOKABLE void cycleRepeat();
    Q_INVOKABLE void refreshQueue();
    Q_INVOKABLE void refreshPlaylists();
    Q_INVOKABLE void authorizeSpotify();
    Q_INVOKABLE void playUri(const QString &uri);
    Q_INVOKABLE void activate();
    Q_INVOKABLE void deactivate();

signals:
    void connectedChanged();
    void connectionMessageChanged();
    void playbackChanged();
    void queueChanged();
    void playlistsChanged();
    void playlistsLoadingChanged();
    void playlistMessageChanged();

private:
    QUrl endpoint() const;
    void sendCommand(const QString &command, const QJsonObject &extra = {});
    void setConnectionMessage(const QString &message);
    void processMessage(const QString &message);
    void applyPlaybackState(const QJsonObject &state);
    static QVariantMap entityToMap(const QJsonObject &entity);
    void setPlaylistMessage(const QString &message);
    void exchangeAuthorizationCode(const QString &code);
    void requestToken(const QUrlQuery &form);
    void renewAccessToken();

    QWebSocket m_socket;
    QNetworkAccessManager m_network;
    QTcpServer m_oauthServer;
    QTimer m_tokenRefreshTimer;
    bool m_connected = false;
    bool m_playing = false;
    int m_volume = 0;
    bool m_shuffle = false;
    QString m_repeatMode = "off";
    qint64 m_positionMs = 0;
    qint64 m_durationMs = 0;
    QString m_connectionMessage = "Sin conexión";
    QString m_title = "Nada reproduciéndose";
    QString m_artist;
    QUrl m_coverUrl;
    QVariantList m_queue;
    QVariantList m_playlists;
    bool m_playlistsLoading = false;
    QString m_playlistMessage = "Carga tus playlists para buscarlas.";
    QString m_accessToken;
    QString m_refreshToken;
    QString m_pkceVerifier;
    QString m_oauthState;
};
