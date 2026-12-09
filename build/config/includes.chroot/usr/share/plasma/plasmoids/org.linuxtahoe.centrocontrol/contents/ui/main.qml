// Centro de control: vista previa del fondo actual, tres fondos para cambiarlo con un
// clic, brillo, volumen, intensidad del vidrio y botón de modo día/noche.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.volume

PlasmoidItem {
    id: raiz
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    readonly property var fondos: [
        "/usr/share/wallpapers/MarDeNubes",
        "/usr/share/wallpapers/GoldenGateNiebla",
        "/usr/share/wallpapers/AmanecerNiebla",
        "/usr/share/wallpapers/LinuxTahoe"
    ]
    property int brillo: -1     // -1: la pantalla no permite cambiarlo

    P5Support.DataSource {
        id: cmd
        engine: "executable"
        onNewData: (origen, datos) => {
            disconnectSource(origen)
            if (origen === "linux-tahoe-apariencia brillo") {
                const v = parseInt(String(datos.stdout).trim())
                raiz.brillo = isNaN(v) ? -1 : v
            }
        }
    }
    Component.onCompleted: cmd.connectSource("linux-tahoe-apariencia brillo")

    fullRepresentation: Vidrio {
        id: vidrio
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: Kirigami.Units.gridUnit * 20
        Layout.preferredWidth: Kirigami.Units.gridUnit * 17
        Layout.preferredHeight: Kirigami.Units.gridUnit * 21

        readonly property color texto: noche ? "white" : "#1d1d1f"
        readonly property var otros: raiz.fondos.filter(f => f !== vidrio.fondo).slice(0, 3)

        ColumnLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.largeSpacing

            // Fondo actual
            Kirigami.ShadowedImage {
                Layout.fillWidth: true
                Layout.preferredHeight: width * 9 / 16
                radius: Kirigami.Units.gridUnit * 0.8
                source: vidrio.imagen ? "file://" + vidrio.imagen : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 640
                asynchronous: true
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.5)
            }

            // Otros fondos
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Repeater {
                    model: vidrio.otros
                    delegate: MouseArea {
                        id: miniatura
                        required property string modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: width * 9 / 16
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: vidrio.ejecutar("fondo " + modelData)
                        Kirigami.ShadowedImage {
                            anchors.fill: parent
                            anchors.margins: miniatura.containsMouse ? 0 : 2
                            radius: Kirigami.Units.gridUnit * 0.5
                            source: "file://" + miniatura.modelData + "/contents/screenshot.jpg"
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.45)
                        }
                    }
                }
            }

            // Brillo
            RowLayout {
                Layout.fillWidth: true
                enabled: raiz.brillo >= 0
                opacity: enabled ? 1 : 0.45
                Kirigami.Icon { source: "brightness-high-symbolic"; color: vidrio.texto; isMask: true
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium; implicitHeight: implicitWidth }
                PC3.Slider {
                    Layout.fillWidth: true
                    from: 1; to: 100; stepSize: 5
                    value: Math.max(1, raiz.brillo)
                    onMoved: cmd.connectSource("linux-tahoe-apariencia brillo " + Math.round(value))
                }
            }
            PC3.Label {
                visible: raiz.brillo < 0
                Layout.topMargin: -Kirigami.Units.largeSpacing
                text: "Esta pantalla no permite cambiar el brillo"
                font: Kirigami.Theme.smallFont
                color: vidrio.texto
                opacity: 0.6
            }

            // Volumen
            RowLayout {
                Layout.fillWidth: true
                enabled: PreferredDevice.sink !== null
                opacity: enabled ? 1 : 0.45
                Kirigami.Icon { source: "audio-volume-high-symbolic"; color: vidrio.texto; isMask: true
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium; implicitHeight: implicitWidth }
                PC3.Slider {
                    Layout.fillWidth: true
                    from: PulseAudio.MinimalVolume; to: PulseAudio.NormalVolume
                    stepSize: PulseAudio.NormalVolume / 20
                    value: PreferredDevice.sink ? PreferredDevice.sink.volume : 0
                    onMoved: if (PreferredDevice.sink) {
                        PreferredDevice.sink.volume = value
                        PreferredDevice.sink.muted = false
                    }
                }
            }

            // Vidrio y modo
            RowLayout {
                Layout.fillWidth: true
                Kirigami.Icon { source: "blur-symbolic"; fallback: "contrast-symbolic"; color: vidrio.texto; isMask: true
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium; implicitHeight: implicitWidth }
                PC3.Slider {
                    id: deslizVidrio
                    Layout.fillWidth: true
                    from: 0; to: 100; stepSize: 5
                    value: vidrio.intensidad
                    onMoved: aplicarVidrio.restart()
                    Timer { id: aplicarVidrio; interval: 400
                        onTriggered: vidrio.ejecutar("vidrio " + Math.round(deslizVidrio.value)) }
                }
                PC3.ToolButton {
                    icon.name: vidrio.noche ? "weather-clear-night-symbolic" : "weather-clear-symbolic"
                    display: QQC2.AbstractButton.IconOnly
                    text: vidrio.noche ? "Pasar a modo día" : "Pasar a modo noche"
                    PC3.ToolTip.text: text
                    PC3.ToolTip.visible: hovered
                    onClicked: vidrio.ejecutar("modo " + (vidrio.noche ? "dia" : "noche"))
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
