import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation

    function nextSlide() { presentation.goToNextSlide(); }

    Timer {
        id: advanceTimer
        interval: 6000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    Slide {
        Image {
            id: background1
            source: "welcome.png"
            width: 640; height: 360
            fillMode: Image.PreserveAspectFit
            anchors.centerIn: parent
        }
        Text {
            anchors.horizontalCenter: background1.horizontalCenter
            anchors.top: background1.bottom
            anchors.topMargin: 16
            text: "Bienvenido a Linux Tahoe.<br/>Debian 13 con un escritorio simple y elegante."
            wrapMode: Text.WordWrap
            width: 640
            horizontalAlignment: Text.Center
        }
    }

    Slide {
        Text {
            anchors.centerIn: parent
            text: "Arriba: el menú de la app activa, la bandeja y el reloj.<br/>Abajo: el dock con tus apps.<br/>Meta (⌘) + Espacio abre la búsqueda."
            wrapMode: Text.WordWrap
            width: 640
            horizontalAlignment: Text.Center
        }
    }

    function onActivate() { presentation.currentSlide = 0; }
    function onLeave() { }
}
