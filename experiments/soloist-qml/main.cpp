#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "soloistclient.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName("soloist-qml-demo");
    app.setOrganizationName("dotfiles-experiments");

    SoloistClient player;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("player", &player);
    engine.loadFromModule("SoloistDemo", "Main");

    if (engine.rootObjects().isEmpty())
        return 1;

    return app.exec();
}
