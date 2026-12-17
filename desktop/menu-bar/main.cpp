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

// ─────────────────────────────────────────────── application model
class AppListModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
    };

    explicit AppListModel(QObject *parent = nullptr)
        : QAbstractListModel(parent)
    {
    }

    int rowCount(const QModelIndex &parent = QModelIndex()) const override
    {
        return parent.isValid() ? 0 : m_apps.size();
    }

    QVariant data(const QModelIndex &index, int role) const override
    {
        if (!index.isValid() || index.row() >= m_apps.size())
            return {};
        if (role == NameRole)
            return m_apps.at(index.row()).name;
        return {};
    }

    QHash<int, QByteArray> roleNames() const override
    {
        return {{NameRole, "name"}};
    }

    void reload()
    {
        beginResetModel();
        m_apps.clear();
        QSet<QString> seen;

        const QStringList dirs = {
            QStringLiteral("/usr/share/applications"),
            QStandardPaths::writableLocation(QStandardPaths::ApplicationsLocation),
        };

        for (const QString &dirPath : dirs) {
            QDir dir(dirPath);
            if (!dir.exists())
                continue;
            const auto files = dir.entryList({QStringLiteral("*.desktop")}, QDir::Files);
            for (const QString &file : files) {
                QSettings s(dir.absoluteFilePath(file), QSettings::IniFormat);
                s.beginGroup(QStringLiteral("Desktop Entry"));
                const QString type = s.value(QStringLiteral("Type")).toString();
                const bool noDisplay =
                    s.value(QStringLiteral("NoDisplay")).toBool()
                    || s.value(QStringLiteral("Hidden")).toBool();
                const QString name = s.value(QStringLiteral("Name")).toString();
                const QString exec = s.value(QStringLiteral("Exec")).toString();
                const bool terminal = s.value(QStringLiteral("Terminal")).toBool();
                s.endGroup();

                if (noDisplay || terminal || name.isEmpty() || exec.isEmpty())
                    continue;
                if (!type.isEmpty() && type != QLatin1String("Application"))
                    continue;
                if (seen.contains(name))
                    continue;
                seen.insert(name);
                m_apps.append({name, exec});
            }
        }

        std::sort(m_apps.begin(), m_apps.end(), [](const App &a, const App &b) {
            return a.name.localeAwareCompare(b.name) < 0;
        });
        endResetModel();
    }

    Q_INVOKABLE void launch(int row)
    {
        if (row < 0 || row >= m_apps.size())
            return;
        QString exec = m_apps.at(row).exec;
        static const QRegularExpression fieldCodes(QStringLiteral(" %[fFuUdDnNickvm]"));
        exec.remove(fieldCodes);
        const QString program = exec.section(QLatin1Char(' '), 0, 0);
        const QStringList args = QProcess::splitCommand(exec.section(QLatin1Char(' '), 1));
        if (!QProcess::startDetached(program, args))
            qWarning("picxy-menubar: failed to launch %s", qPrintable(program));
    }

private:
    struct App {
        QString name;
        QString exec;
    };
    QList<App> m_apps;
};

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
