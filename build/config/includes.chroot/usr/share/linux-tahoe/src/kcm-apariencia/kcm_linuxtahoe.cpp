// Apariencia Tahoe: la interfaz (ui/main.qml) y el programa linux-tahoe-apariencia,
// que aplica los cambios. Este archivo solo los une.
#include <KPluginFactory>
#include <KQuickConfigModule>
#include <QProcess>
#include <QVariantMap>

class KcmLinuxTahoe : public KQuickConfigModule
{
    Q_OBJECT
public:
    KcmLinuxTahoe(QObject *parent, const KPluginMetaData &data)
        : KQuickConfigModule(parent, data)
    {
        // Los cambios se aplican en vivo: no hacen falta Aplicar ni Predeterminados.
        setButtons(KAbstractConfigModule::NoAdditionalButton);
    }

    Q_INVOKABLE QVariantMap estado() const
    {
        QProcess p;
        p.start(QStringLiteral("linux-tahoe-apariencia"), {QStringLiteral("estado")});
        p.waitForFinished(5000);
        QVariantMap m;
        const QStringList lineas = QString::fromUtf8(p.readAllStandardOutput()).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
        for (const QString &l : lineas) {
            const int i = l.indexOf(QLatin1Char('='));
            if (i > 0) {
                m.insert(l.left(i), l.mid(i + 1));
            }
        }
        return m;
    }

    Q_INVOKABLE void ejecutar(const QStringList &args)
    {
        QProcess::startDetached(QStringLiteral("linux-tahoe-apariencia"), args);
    }
};

K_PLUGIN_CLASS_WITH_JSON(KcmLinuxTahoe, "kcm_linuxtahoe.json")

#include "kcm_linuxtahoe.moc"
