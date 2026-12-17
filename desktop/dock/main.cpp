// 🖤 PICXY Dock — floating bottom dock with magnification (first generation)
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>

#include <LayerShellQt/Window>

#include "../common/app-model.h"

constexpr int kDockHeight = 60;

class DockBackend : public QObject
{
    Q_OBJECT
public:
    explicit DockBackend(FavoritesModel *model, QObject *parent = nullptr)
        : QObject(parent)
        , m_model(model)
    {
    }

    void attach(QQuickWindow *window, LayerShellQt::Window *layer)
    {
        m_window = window;
        m_layer = layer;
        if (m_layer) {
            m_layer->setScope(QStringLiteral("picxy-dock"));
            m_layer->setLayer(LayerShellQt::Window::LayerTop);
            LayerShellQt::Window::Anchors anchors;
            anchors.setFlag(LayerShellQt::Window::AnchorBottom);
            m_layer->setAnchors(anchors);
            m_layer->setExclusiveZone(kDockHeight);
            m_layer->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityNone);
        } else {
            qWarning("picxy-dock: layer-shell unavailable, running as plain window");
        }
    }

    Q_INVOKABLE void launch(int row)
    {
        if (m_model)
            m_model->launch(row);
    }

private:
    FavoritesModel *m_model = nullptr;
    QQuickWindow *m_window = nullptr;
    LayerShellQt::Window *m_layer = nullptr;
};

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("picxy-dock"));

    AppListModel allApps;
    allApps.reload();

    FavoritesModel favorites(allApps);

    DockBackend backend(&favorites);
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("apps"), &favorites);
    engine.rootContext()->setContextProperty(QStringLiteral("backend"), &backend);

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty()) {
        qCritical("picxy-dock: QML failed to load");
        return 1;
    }

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    if (!window) {
        qCritical("picxy-dock: root object is not a Window");
        return 1;
    }
    window->setColor(Qt::transparent);

    backend.attach(window, LayerShellQt::Window::get(window));
    window->show();

    return app.exec();
}

#include "main.moc"
