// 🖤 PICXY shared application model — used by the Menu Bar and the Dock
#pragma once

#include <QAbstractListModel>
#include <QList>
#include <QString>

struct PicxyApp {
    QString name;
    QString exec;
    QString id; // desktop file base name, e.g. "org.kde.kcalc"
};

// Full application list scanned from .desktop entries
class AppListModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
    };

    explicit AppListModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void reload();
    Q_INVOKABLE void launch(int row);

    const QList<PicxyApp> &apps() const { return m_apps; }

private:
    QList<PicxyApp> m_apps;
};

// Pinned dock applications (favorites file → ordered subset)
class FavoritesModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
    };

    explicit FavoritesModel(const AppListModel &source, QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void launch(int row);

private:
    QList<PicxyApp> m_apps;
};
