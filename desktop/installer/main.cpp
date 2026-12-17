// 🖤 PICXY Installer — minimal GUI wrapper around archinstall (silent mode)
#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QRegularExpression>
#include <QStandardPaths>

#include <cstdio>
#include <unistd.h>

namespace {

struct InstallInput {
    QString disk;
    QString username = QStringLiteral("user");
    QString password;
    QString hostname = QStringLiteral("picxy");
    bool dryRun = false;
};

// ── disk scanning (live system)
QStringList scanDisks()
{
    // ignore the device holding the live medium
    QString bootDev;
    QFile mounts(QStringLiteral("/proc/self/mountinfo"));
    if (mounts.open(QIODevice::ReadOnly | QIODevice::Text)) {
        const QString data = QString::fromUtf8(mounts.readAll());
        for (const QString &line : data.split(QLatin1Char('\n'))) {
            if (line.contains(QLatin1String(" /run/archiso/bootmnt "))) {
                const QStringList parts = line.split(QLatin1Char(' '));
                if (parts.size() > 4)
                    bootDev = parts.at(4); // block device of bootmnt
                break;
            }
        }
    }

    // disk name behind bootmnt (e.g. /dev/sdb1 → sdb) — never offer the live medium
    QString bootDisk;
    if (!bootDev.isEmpty()) {
        bootDisk = bootDev;
        bootDisk.remove(QStringLiteral("/dev/"));
        while (!bootDisk.isEmpty() && bootDisk.back().isDigit())
            bootDisk.chop(1);
    }

    QStringList out;
    QDir sysBlock(QStringLiteral("/sys/block"));
    const auto entries = sysBlock.entryList(QDir::Dirs | QDir::NoDotAndDotDot, QDir::Name);
    for (const QString &name : entries) {
        if (name.startsWith(QLatin1String("loop"))
            || name.startsWith(QLatin1String("ram"))
            || name.startsWith(QLatin1String("zram"))
            || name.startsWith(QLatin1String("nbd"))
            || name.startsWith(QLatin1String("sr")))
            continue;
        if (!bootDisk.isEmpty() && name == bootDisk)
            continue;

        QFile sizeFile(sysBlock.absoluteFilePath(name + QStringLiteral("/size")));
        if (!sizeFile.open(QIODevice::ReadOnly | QIODevice::Text))
            continue;
        const qulonglong sectors = QString::fromUtf8(sizeFile.readAll()).trimmed().toULongLong();
        const quint64 bytes = sectors * 512ULL;
        if (bytes < 1024ULL * 1024 * 64) // skip tiny devices
            continue;

        QString pretty;
        if (bytes >= 1024ULL * 1024 * 1024)
            pretty = QStringLiteral("%1 GB").arg(bytes / (1024.0 * 1024.0 * 1024.0), 0, 'f', 1);
        else
            pretty = QStringLiteral("%1 MB").arg(bytes / (1024.0 * 1024.0), 0, 'f', 0);

        out.append(QStringLiteral("/dev/%1|%2 — %3").arg(name, name, pretty));
    }
    return out;
}

// ── configuration files (archinstall 4.x schema)
QJsonObject buildConfiguration(const InstallInput &in)
{
    QJsonObject device;
    device[QStringLiteral("device")] = in.disk;
    device[QStringLiteral("wipe")] = true;

    QJsonArray modifications;
    modifications.append(device);

    QJsonObject diskConfig;
    diskConfig[QStringLiteral("config_type")] = QStringLiteral("default_layout");
    diskConfig[QStringLiteral("device_modifications")] = modifications;

    QJsonObject audio;
    audio[QStringLiteral("audio")] = QStringLiteral("pipewire");

    QJsonObject bootloader;
    bootloader[QStringLiteral("bootloader")] = QStringLiteral("Systemd-boot");
    bootloader[QStringLiteral("uki")] = false;
    bootloader[QStringLiteral("removable")] = false;

    QJsonObject locale;
    locale[QStringLiteral("kb_layout")] = QStringLiteral("us");
    locale[QStringLiteral("sys_enc")] = QStringLiteral("UTF-8");
    locale[QStringLiteral("sys_lang")] = QStringLiteral("en_US");

    QJsonObject mirror;
    mirror[QStringLiteral("custom_servers")] = QJsonArray();
    mirror[QStringLiteral("mirror_regions")] = QJsonObject();
    mirror[QStringLiteral("optional_repositories")] = QJsonArray();
    mirror[QStringLiteral("custom_repositories")] = QJsonArray();

    QJsonObject network;
    network[QStringLiteral("type")] = QStringLiteral("manual");
    network[QStringLiteral("nics")] = QJsonArray();

    QJsonObject pacman;
    pacman[QStringLiteral("color")] = false;
    pacman[QStringLiteral("parallel_downloads")] = 5;

    QJsonObject profileInner;
    profileInner[QStringLiteral("main")] = QJsonValue(QJsonValue::Null);
    profileInner[QStringLiteral("details")] = QJsonValue(QJsonValue::Null);
    QJsonObject profile;
    profile[QStringLiteral("gfx_driver")] = QStringLiteral("All open-source");
    profile[QStringLiteral("greeter")] = QStringLiteral("sddm");
    profile[QStringLiteral("profile")] = profileInner;

    QJsonObject swap;
    swap[QStringLiteral("enabled")] = true;
    swap[QStringLiteral("algorithm")] = QStringLiteral("zstd");

    QJsonObject cfg;
    cfg[QStringLiteral("archinstall-language")] = QStringLiteral("English");
    cfg[QStringLiteral("audio_config")] = audio;
    cfg[QStringLiteral("bootloader_config")] = bootloader;
    cfg[QStringLiteral("debug")] = false;
    cfg[QStringLiteral("disk_config")] = diskConfig;
    cfg[QStringLiteral("hostname")] = in.hostname;
    cfg[QStringLiteral("kernels")] = QJsonArray{QStringLiteral("linux")};
    cfg[QStringLiteral("locale_config")] = locale;
    cfg[QStringLiteral("mirror_config")] = mirror;
    cfg[QStringLiteral("network_config")] = network;
    cfg[QStringLiteral("no_pkg_lookups")] = true;
    cfg[QStringLiteral("ntp")] = true;
    cfg[QStringLiteral("offline")] = false;
    cfg[QStringLiteral("packages")] = QJsonArray();
    cfg[QStringLiteral("pacman_config")] = pacman;
    cfg[QStringLiteral("profile_config")] = profile;
    cfg[QStringLiteral("script")] = QStringLiteral("guided");
    cfg[QStringLiteral("silent")] = true;
    cfg[QStringLiteral("swap")] = swap;
    cfg[QStringLiteral("timezone")] = QStringLiteral("Asia/Tehran");
    return cfg;
}

QJsonObject buildCredentials(const InstallInput &in)
{
    QJsonObject user;
    user[QStringLiteral("username")] = in.username;
    user[QStringLiteral("!password")] = in.password;
    user[QStringLiteral("sudo")] = true;

    QJsonObject creds;
    creds[QStringLiteral("!users")] = QJsonArray{user};
    return creds;
}

QString writeConfigs(const InstallInput &in)
{
    const QString dir = QStringLiteral("/tmp/picxy-install");
    QDir().mkpath(dir);
    QFile cfg(dir + QStringLiteral("/user_configuration.json"));
    if (cfg.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        cfg.write(QJsonDocument(buildConfiguration(in)).toJson(QJsonDocument::Indented));
        cfg.close();
    }
    QFile creds(dir + QStringLiteral("/user_credentials.json"));
    if (creds.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        creds.write(QJsonDocument(buildCredentials(in)).toJson(QJsonDocument::Indented));
        creds.close();
    }
    return dir;
}

// ── batch mode: generate configs and run archinstall (used by CI smoke test too)
int runBatch(const InstallInput &in)
{
    if (geteuid() != 0) {
        std::fprintf(stderr, "picxy-installer: must run as root\n");
        return 2;
    }
    const QString dir = writeConfigs(in);
    std::printf("📄 configs written to %s\n", qPrintable(dir));
    std::printf("▶ running archinstall --config %s --creds %s --silent%s\n",
                qPrintable(dir + QStringLiteral("/user_configuration.json")),
                qPrintable(dir + QStringLiteral("/user_credentials.json")),
                in.dryRun ? " --dry-run" : "");

    QProcess proc;
    QStringList args{
        QStringLiteral("--config"), dir + QStringLiteral("/user_configuration.json"),
        QStringLiteral("--creds"), dir + QStringLiteral("/user_credentials.json"),
        QStringLiteral("--silent"),
    };
    if (in.dryRun)
        args << QStringLiteral("--dry-run");
    proc.setProgram(QStringLiteral("/usr/bin/archinstall"));
    proc.setArguments(args);
    proc.setProcessChannelMode(QProcess::MergedChannels);
    QObject::connect(&proc, &QProcess::readyRead, [&proc]() {
        const QByteArray data = proc.readAll();
        std::fwrite(data.constData(), 1, data.size(), stdout);
        std::fflush(stdout);
    });
    proc.start();
    if (!proc.waitForStarted(10000)) {
        std::fprintf(stderr, "❌ failed to start archinstall\n");
        return 3;
    }
    proc.waitForFinished(-1);
    const int code = proc.exitCode();
    if (code == 0)
        std::printf(in.dryRun ? "✅ DRY-RUN OK\n" : "✅ INSTALL OK\n");
    else
        std::fprintf(stderr, "❌ archinstall exited %d\n", code);
    return code;
}

} // namespace

// ── GUI backend
class InstallerBackend : public QObject
{
    Q_OBJECT
public:
    Q_INVOKABLE QStringList diskChoices() { return scanDisks(); }

    Q_INVOKABLE void startInstall(const QString &disk, const QString &user,
                                  const QString &password, const QString &hostname)
    {
        if (m_proc && m_proc->state() != QProcess::NotRunning)
            return;
        InstallInput in;
        in.disk = disk;
        in.username = user.isEmpty() ? QStringLiteral("user") : user;
        in.password = password;
        in.hostname = hostname.isEmpty() ? QStringLiteral("picxy") : hostname;
        if (in.password.isEmpty()) {
            emit logLine(QStringLiteral("❌ Password must not be empty"));
            return;
        }
        const QString dir = writeConfigs(in);
        emit logLine(QStringLiteral("📄 configs → %s").arg(dir));
        emit logLine(QStringLiteral("▶ starting archinstall (silent)…"));

        m_proc = new QProcess(this);
        m_proc->setProgram(QStringLiteral("/usr/bin/archinstall"));
        m_proc->setArguments({
            QStringLiteral("--config"), dir + QStringLiteral("/user_configuration.json"),
            QStringLiteral("--creds"), dir + QStringLiteral("/user_credentials.json"),
            QStringLiteral("--silent"),
        });
        m_proc->setProcessChannelMode(QProcess::MergedChannels);
        connect(m_proc, &QProcess::readyRead, this, [this]() {
            const QString text = QString::fromUtf8(m_proc->readAll());
            for (const QString &line : text.split(QLatin1Char('\n'), Qt::SkipEmptyParts))
                emit logLine(line);
        });
        connect(m_proc, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this,
                [this](int code, QProcess::ExitStatus) {
                    if (code == 0) {
                        emit logLine(QStringLiteral("✅ Installation complete — you can reboot now"));
                        emit finished(true);
                    } else {
                        emit logLine(QStringLiteral("❌ archinstall failed (exit %1)").arg(code));
                        emit finished(false);
                    }
                    m_proc->deleteLater();
                    m_proc = nullptr;
                });
        m_proc->start();
        if (!m_proc->waitForStarted(10000)) {
            emit logLine(QStringLiteral("❌ failed to start archinstall"));
            emit finished(false);
        }
    }

    Q_INVOKABLE void rebootNow()
    {
        QProcess::startDetached(QStringLiteral("systemctl"), {QStringLiteral("reboot")});
    }

signals:
    void logLine(const QString &line);
    void finished(bool ok);

private:
    QProcess *m_proc = nullptr;
};

int main(int argc, char **argv)
{
    // ── batch mode (no GUI, works over SSH / CI)
    {
        QCoreApplication app(argc, argv);
        const QStringList args = app.arguments();
        if (args.contains(QStringLiteral("--batch"))) {
            InstallInput in;
            auto valueOf = [&args](const QString &key, const QString &fallback) {
                const int i = args.indexOf(key);
                return (i >= 0 && i + 1 < args.size()) ? args.at(i + 1) : fallback;
            };
            in.disk = valueOf(QStringLiteral("--disk"), QString());
            in.username = valueOf(QStringLiteral("--user"), QStringLiteral("user"));
            in.password = valueOf(QStringLiteral("--password"), QString());
            in.hostname = valueOf(QStringLiteral("--hostname"), QStringLiteral("picxy"));
            in.dryRun = args.contains(QStringLiteral("--dry-run"));
            if (in.disk.isEmpty()) {
                std::fprintf(stderr, "usage: picxy-installer --batch --disk /dev/xxx "
                                    "[--user u] [--password p] [--hostname h] [--dry-run]\n");
                return 2;
            }
            return runBatch(in);
        }
        if (args.contains(QStringLiteral("--list-disks"))) {
            const auto disks = scanDisks();
            for (const QString &d : disks)
                std::printf("%s\n", qPrintable(d));
            return disks.isEmpty() ? 1 : 0;
        }
    }

    // ── GUI mode
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("picxy-installer"));

    InstallerBackend backend;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("backend"), &backend);
    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty()) {
        qCritical("picxy-installer: QML failed to load");
        return 1;
    }
    return app.exec();
}

#include "main.moc"
