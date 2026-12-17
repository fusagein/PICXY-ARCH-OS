// 🖤 PICXY Menu Bar — first generation
// A monochrome, macOS-inspired top bar built with Qt6 Quick + layer-shell.
#include <QAbstractListModel>
#include <QGuiApplication>
#include <QDir>
#include <QProcess>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QRegularExpression>
#include <QSettings>
#include <QSortFilterProxyModel>
#include <QStandardPaths>

#include <LayerShellQt/Window>

#include <algorithm>

constexpr int kBarHeight = 32;

// 🖤 application model lives in the shared module (used by Menu Bar + Dock)
#include "../common/app-model.h"

// ─────────────────────────────────────────────── filtered view
class AppProxy : public QSortFilterProxyModel
{
    Q_OBJECT
public:
    using QSortFilterProxyModel::QSortFilterProxyModel;

protected:
    bool filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const override
    {
        const auto idx = sourceModel()->index(sourceRow, 0, sourceParent);
        const QString name =
            sourceModel()->data(idx, AppListModel::NameRole).toString();
        return name.contains(filterRegularExpression());
    }
};

// ─────────────────────────────────────────────── backend exposed to QML
class Backend : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool overlay READ overlay WRITE setOverlay NOTIFY overlayChanged)
public:
    Backend(QObject *parent = nullptr)
        : QObject(parent)
    {
    }

    void attach(QQuickWindow *window, LayerShellQt::Window *layer, AppProxy *apps)
    {
        m_window = window;
        m_layer = layer;
        m_apps = apps;

        if (m_layer) {
            m_layer->setScope(QStringLiteral("picxy-menubar"));
            applyStrip();
        } else {
            qWarning("picxy-menubar: layer-shell unavailable, running as plain window");
        }
    }

    bool overlay() const
    {
        return m_overlay;
    }

    Q_INVOKABLE void setOverlay(bool on)
    {
        if (m_overlay == on)
            return;
        m_overlay = on;

        if (m_layer) {
            if (on) {
                m_layer->setLayer(LayerShellQt::Window::LayerOverlay);
                LayerShellQt::Window::Anchors all;
                all.setFlag(LayerShellQt::Window::AnchorTop);
                all.setFlag(LayerShellQt::Window::AnchorBottom);
                all.setFlag(LayerShellQt::Window::AnchorLeft);
                all.setFlag(LayerShellQt::Window::AnchorRight);
                m_layer->setAnchors(all);
                m_layer->setExclusiveZone(-1);
                m_layer->setKeyboardInteractivity(
                    LayerShellQt::Window::KeyboardInteractivityExclusive);
            } else {
                applyStrip();
            }
        }

        if (m_window) {
            if (on && m_window->screen())
                m_window->setHeight(m_window->screen()->geometry().height());
            else
                m_window->setHeight(kBarHeight);
        }

        emit overlayChanged();
    }

    Q_INVOKABLE void launch(int proxyRow)
    {
        if (!m_apps)
            return;
        const QModelIndex src = m_apps->mapToSource(m_apps->index(proxyRow, 0));
        if (m_apps->sourceModel())
            static_cast<AppListModel *>(m_apps->sourceModel())->launch(src.row());
        setOverlay(false);
    }

    Q_INVOKABLE void setFilter(const QString &text)
    {
        if (m_apps)
            m_apps->setFilterFixedString(text);
    }

signals:
    void overlayChanged();

private:
    void applyStrip()
    {
        m_layer->setLayer(LayerShellQt::Window::LayerTop);
        LayerShellQt::Window::Anchors strip;
        strip.setFlag(LayerShellQt::Window::AnchorTop);
        strip.setFlag(LayerShellQt::Window::AnchorLeft);
        strip.setFlag(LayerShellQt::Window::AnchorRight);
        m_layer->setAnchors(strip);
        m_layer->setExclusiveZone(kBarHeight);
        m_layer->setKeyboardInteractivity(
            LayerShellQt::Window::KeyboardInteractivityOnDemand);
    }

    QQuickWindow *m_window = nullptr;
    LayerShellQt::Window *m_layer = nullptr;
    AppProxy *m_apps = nullptr;
    bool m_overlay = false;
};

// ─────────────────────────────────────────────── entry point
int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("picxy-menubar"));
    app.setDesktopFileName(QStringLiteral("picxy-menubar"));

    AppListModel apps;
    apps.reload();

    AppProxy proxy;
    proxy.setSourceModel(&apps);
    proxy.setFilterCaseSensitivity(Qt::CaseInsensitive);

    Backend backend;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("backend"), &backend);
    engine.rootContext()->setContextProperty(QStringLiteral("apps"), &proxy);

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty()) {
        qCritical("picxy-menubar: QML failed to load");
        return 1;
    }

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    if (!window) {
        qCritical("picxy-menubar: root object is not a Window");
        return 1;
    }
    window->setColor(Qt::transparent);

    backend.attach(window, LayerShellQt::Window::get(window), &proxy);
    window->show();

    return app.exec();
}

#include "main.moc"
