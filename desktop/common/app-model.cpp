// 🖤 PICXY shared application model implementation
#include "app-model.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QRegularExpression>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>

#include <algorithm>

namespace {

void appendAppsFrom(const QString &dirPath, QList<PicxyApp> &out, QSet<QString> &seen)
{
    QDir dir(dirPath);
    if (!dir.exists())
        return;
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
        out.append({name, exec, QFileInfo(file).baseName()});
    }
}

void launchExec(const QString &exec)
{
    QString cmd = exec;
    static const QRegularExpression fieldCodes(QStringLiteral(" %[fFuUdDnNickvm]"));
    cmd.remove(fieldCodes);
    const QString program = cmd.section(QLatin1Char(' '), 0, 0);
    const QStringList args = QProcess::splitCommand(cmd.section(QLatin1Char(' '), 1));
    if (!QProcess::startDetached(program, args))
        qWarning("picxy: failed to launch %s", qPrintable(program));
}

} // namespace

// ─────────────────────────────────────────────── AppListModel

AppListModel::AppListModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int AppListModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_apps.size();
}

QVariant AppListModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_apps.size())
        return {};
    if (role == NameRole)
        return m_apps.at(index.row()).name;
    return {};
}

QHash<int, QByteArray> AppListModel::roleNames() const
{
    return {{NameRole, "name"}};
}

void AppListModel::reload()
{
    beginResetModel();
    m_apps.clear();
    QSet<QString> seen;

    appendAppsFrom(QStringLiteral("/usr/share/applications"), m_apps, seen);
    appendAppsFrom(QStandardPaths::writableLocation(QStandardPaths::ApplicationsLocation),
                   m_apps, seen);

    std::sort(m_apps.begin(), m_apps.end(), [](const PicxyApp &a, const PicxyApp &b) {
        return a.name.localeAwareCompare(b.name) < 0;
    });
    endResetModel();
}

void AppListModel::launch(int row)
{
    if (row < 0 || row >= m_apps.size())
        return;
    launchExec(m_apps.at(row).exec);
}

// ─────────────────────────────────────────────── FavoritesModel

namespace {

QStringList favoriteTokens()
{
    QStringList out;
    const QStringList paths = {
        QDir::homePath() + QStringLiteral("/.config/picxy/dock.favorites"),
        QStringLiteral("/usr/share/picxy/dock.favorites"),
    };
    for (const QString &path : paths) {
        QFile f(path);
        if (!f.open(QIODevice::ReadOnly | QIODevice::Text))
            continue;
        while (!f.atEnd()) {
            const QString line = QString::fromUtf8(f.readLine()).trimmed();
            if (line.isEmpty() || line.startsWith(QLatin1Char('#')))
                continue;
            out << line;
        }
        if (!out.isEmpty())
            break; // first file that yields entries wins
    }
    return out;
}

} // namespace

FavoritesModel::FavoritesModel(const AppListModel &source, QObject *parent)
    : QAbstractListModel(parent)
{
    const QStringList tokens = favoriteTokens();
    const auto &all = source.apps();
    QSet<QString> used;

    for (const QString &token : tokens) {
        for (const auto &app : all) {
            if (used.contains(app.exec))
                continue;
            if (app.name.compare(token, Qt::CaseInsensitive) == 0
                || app.id.compare(token, Qt::CaseInsensitive) == 0
                || app.exec.compare(token, Qt::CaseInsensitive) == 0) {
                m_apps.append(app);
                used.insert(app.exec);
                break;
            }
        }
    }

    if (m_apps.isEmpty()) {
        const int n = qMin(6, all.size());
        for (int i = 0; i < n; ++i)
            m_apps.append(all.at(i));
    }
}

int FavoritesModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_apps.size();
}

QVariant FavoritesModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_apps.size())
        return {};
    if (role == NameRole)
        return m_apps.at(index.row()).name;
    return {};
}

QHash<int, QByteArray> FavoritesModel::roleNames() const
{
    return {{NameRole, "name"}};
}

void FavoritesModel::launch(int row)
{
    if (row < 0 || row >= m_apps.size())
        return;
    launchExec(m_apps.at(row).exec);
}
