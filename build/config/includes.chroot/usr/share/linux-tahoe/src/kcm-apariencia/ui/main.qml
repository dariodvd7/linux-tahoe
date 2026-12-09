// Apariencia Tahoe: intensidad del vidrio y modo día/noche.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: raiz
    property var est: kcm.estado()

    Timer {
        id: aplicarVidrio
        interval: 350
        onTriggered: kcm.ejecutar(["vidrio", String(Math.round(deslizador.value))])
    }

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Vidrio"
        }

        RowLayout {
            Kirigami.FormData.label: "Intensidad del vidrio:"
            spacing: Kirigami.Units.smallSpacing
            QQC2.Label { text: "Opaco" }
            QQC2.Slider {
                id: deslizador
                Layout.preferredWidth: Kirigami.Units.gridUnit * 16
                from: 0; to: 100; stepSize: 5
                value: Number(raiz.est.intensidad || 60)
                onMoved: aplicarVidrio.restart()
            }
            QQC2.Label { text: "Máximo" }
            QQC2.Label {
                text: Math.round(deslizador.value) + " %"
                font.bold: true
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.75
            text: "Desenfoque y transparencia del dock, la barra, los menús, las ventanas y los widgets. "
                + "En equipos con gráficos modestos (Mac mini 2012) conviene 60 o menos. "
                + "Las ventanas ya abiertas toman el cambio al volver a abrirlas."
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Modo"
        }

        QQC2.ButtonGroup { id: grupoModo }
        QQC2.RadioButton {
            Kirigami.FormData.label: "Apariencia:"
            text: "Modo día (claro)"
            icon.name: "weather-clear"
            QQC2.ButtonGroup.group: grupoModo
            checked: raiz.est.modo === "dia"
            onToggled: if (checked) kcm.ejecutar(["modo", "dia"])
        }
        QQC2.RadioButton {
            text: "Modo noche (oscuro)"
            icon.name: "weather-clear-night"
            QQC2.ButtonGroup.group: grupoModo
            checked: raiz.est.modo === "noche"
            onToggled: if (checked) kcm.ejecutar(["modo", "noche"])
        }
        QQC2.RadioButton {
            text: "Automático: día de 7 a 19 h, noche el resto"
            icon.name: "chronometer"
            QQC2.ButtonGroup.group: grupoModo
            checked: raiz.est.modo === "auto"
            onToggled: if (checked) kcm.ejecutar(["modo", "auto"])
        }
    }
}
