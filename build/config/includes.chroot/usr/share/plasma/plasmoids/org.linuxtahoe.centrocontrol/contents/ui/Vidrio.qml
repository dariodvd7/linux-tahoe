// Panel de "vidrio" de Linux Tahoe para widgets del escritorio.
// KWin no puede desenfocar lo que está detrás de un widget del escritorio (el widget
// y el fondo son la misma ventana), así que el vidrio se arma acá: se toma el pedazo
// del fondo de pantalla que queda debajo del widget, se desenfoca y se le pone encima
// una capa clara (u oscura en modo noche), un brillo arriba y un borde fino.
// La intensidad y el modo vienen de "linux-tahoe-apariencia estado".
// Este archivo es igual en org.linuxtahoe.accesos y org.linuxtahoe.centrocontrol.
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

Item {
    id: vidrio

    property real radio: Kirigami.Units.gridUnit * 1.4
    property int intensidad: 60          // 0..100
    property bool noche: false
    property string imagen: ""
    property string fondo: ""
    property var alActualizar: null      // función opcional del widget
    default property alias contenido: capaContenido.data
    readonly property real i: intensidad / 100

    function actualizar() { fuente.connectSource("linux-tahoe-apariencia estado") }
    function ejecutar(args) { fuente.connectSource("linux-tahoe-apariencia " + args) }

    P5Support.DataSource {
        id: fuente
        engine: "executable"
        onNewData: (origen, datos) => {
            disconnectSource(origen)
            if (origen.indexOf(" estado") < 0) { vidrio.actualizar(); return }
            const lineas = String(datos.stdout).split("\n")
            for (const l of lineas) {
                const k = l.indexOf("=")
                if (k < 0) continue
                const clave = l.slice(0, k), valor = l.slice(k + 1)
                if (clave === "intensidad") vidrio.intensidad = parseInt(valor)
                else if (clave === "modo_efectivo") vidrio.noche = (valor === "noche")
                else if (clave === "fondo_imagen") vidrio.imagen = valor
                else if (clave === "fondo") vidrio.fondo = valor
            }
            posicion.restart()
            if (vidrio.alActualizar) vidrio.alActualizar()
        }
    }
    // Poco frecuente a propósito: alcanza para seguir cambios hechos desde otro lado.
    Timer { interval: 5000; running: true; repeat: true; triggeredOnStart: true; onTriggered: vidrio.actualizar() }

    // Dónde está el widget en la pantalla, para recortar el mismo pedazo del fondo.
    property point global: Qt.point(0, 0)
    Timer { id: posicion; interval: 300; onTriggered: vidrio.global = vidrio.mapToGlobal(0, 0) }
    onXChanged: posicion.restart()
    onYChanged: posicion.restart()
    onWidthChanged: posicion.restart()
    onHeightChanged: posicion.restart()

    // Sombra suave debajo del panel
    Kirigami.ShadowedRectangle {
        anchors.fill: parent
        radius: vidrio.radio
        color: "transparent"
        shadow.size: Kirigami.Units.gridUnit * 1.2
        shadow.yOffset: Kirigami.Units.smallSpacing * 1.5
        shadow.color: Qt.rgba(0, 0, 0, 0.22)
    }

    // Fondo de pantalla del tamaño de la pantalla, corrido para que coincida.
    Item {
        id: recorte
        anchors.fill: parent
        clip: true
        visible: false
        layer.enabled: true
        Image {
            x: -vidrio.global.x
            y: -vidrio.global.y
            width: Screen.width
            height: Screen.height
            source: vidrio.imagen ? "file://" + vidrio.imagen : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 1920
            asynchronous: true
            cache: true
        }
    }
    Item {
        id: mascara
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle { anchors.fill: parent; radius: vidrio.radio }
    }
    MultiEffect {
        anchors.fill: parent
        source: recorte
        autoPaddingEnabled: false
        blurEnabled: vidrio.intensidad > 0
        blur: 1.0
        blurMax: Math.round(16 + 48 * vidrio.i)
        saturation: 0.25
        maskEnabled: true
        maskSource: mascara
        visible: vidrio.intensidad > 0
    }

    // Capa de color: más opaca cuanto menos vidrio.
    Rectangle {
        anchors.fill: parent
        radius: vidrio.radio
        color: vidrio.noche ? Qt.rgba(0.11, 0.11, 0.14, 0.35 + 0.6 * (1 - vidrio.i))
                            : Qt.rgba(1, 1, 1, 0.22 + 0.7 * (1 - vidrio.i))
        border.width: 1
        border.color: vidrio.noche ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.6)
    }
    // Brillo arriba, como el borde de un vidrio curvo.
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: vidrio.radio - 1
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, vidrio.noche ? 0.10 : 0.35) }
            GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 0) }
        }
    }

    Item {
        id: capaContenido
        anchors.fill: parent
        anchors.margins: Kirigami.Units.gridUnit * 0.9
    }
}
