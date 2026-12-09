// Accesos: lista de carpetas frecuentes, cada una con un ícono redondeado de color.
// Un clic la abre en el gestor de archivos (Dolphin).
import QtQuick
import QtQuick.Layouts
import QtCore
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: raiz
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    readonly property var accesos: [
        { nombre: "Inicio",     icono: "user-home-symbolic",         color: "#0a84ff", lugar: StandardPaths.HomeLocation },
        { nombre: "Descargas",  icono: "folder-download-symbolic",   color: "#ff9f0a", lugar: StandardPaths.DownloadLocation },
        { nombre: "Documentos", icono: "folder-documents-symbolic",  color: "#30d158", lugar: StandardPaths.DocumentsLocation },
        { nombre: "Imágenes",   icono: "folder-pictures-symbolic",   color: "#ff453a", lugar: StandardPaths.PicturesLocation },
        { nombre: "Música",     icono: "folder-music-symbolic",      color: "#bf5af2", lugar: StandardPaths.MusicLocation }
    ]

    fullRepresentation: Vidrio {
        id: vidrio
        Layout.minimumWidth: Kirigami.Units.gridUnit * 13
        Layout.minimumHeight: Kirigami.Units.gridUnit * 15
        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
        Layout.preferredHeight: Kirigami.Units.gridUnit * 16

        ColumnLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: raiz.accesos
                delegate: MouseArea {
                    id: fila
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Qt.openUrlExternally(StandardPaths.writableLocation(modelData.lugar))

                    Rectangle {
                        anchors.fill: parent
                        radius: Kirigami.Units.gridUnit * 0.7
                        color: fila.containsMouse ? Qt.rgba(1, 1, 1, vidrio.noche ? 0.10 : 0.35) : "transparent"
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.smallSpacing
                        spacing: Kirigami.Units.largeSpacing
                        Rectangle {
                            Layout.preferredWidth: Kirigami.Units.gridUnit * 2
                            Layout.preferredHeight: Kirigami.Units.gridUnit * 2
                            radius: Kirigami.Units.gridUnit * 0.55
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.lighter(fila.modelData.color, 1.25) }
                                GradientStop { position: 1; color: fila.modelData.color }
                            }
                            Kirigami.Icon {
                                anchors.centerIn: parent
                                width: Kirigami.Units.iconSizes.smallMedium
                                height: width
                                source: fila.modelData.icono
                                color: "white"
                                isMask: true
                            }
                        }
                        PC3.Label {
                            Layout.fillWidth: true
                            text: fila.modelData.nombre
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1
                            font.weight: Font.Medium
                            color: vidrio.noche ? "white" : "#1d1d1f"
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
