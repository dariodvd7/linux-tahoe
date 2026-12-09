// Linux Tahoe: layout inicial de Plasma 6 estilo macOS.
// Arriba: barra fina translúcida con menú del sistema, menú global, bandeja y reloj.
// Abajo: dock flotante de vidrio, centrado, con íconos grandes.
// En el escritorio: "Accesos" a la izquierda y "Centro de control" a la derecha.

// ---- Fondo de pantalla
desktopsArray = desktopsForActivity(currentActivity());
for (var j = 0; j < desktopsArray.length; j++) {
    var d = desktopsArray[j];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/MarDeNubes/");
}

// ---- Barra superior
var top = new Panel;
top.location = "top";
top.height = Math.round(gridUnit * 1.6);
top.floating = false;
top.opacity = "translucent";

var menu = top.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "linux-tahoe-symbolic");
menu.writeConfig("alphaSort", true);

top.addWidget("org.kde.plasma.appmenu");
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget("org.kde.plasma.systemtray");

var clock = top.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", 1);       // fecha al lado de la hora
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd d MMM");
clock.writeConfig("use24hFormat", 2);

// ---- Dock
var dock = new Panel;
dock.location = "bottom";
dock.height = Math.round(gridUnit * 4.2);        // íconos de unos 60 px
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.hiding = "dodgewindows";
dock.opacity = "translucent";

var launchpad = dock.addWidget("org.kde.plasma.kickerdash");
launchpad.currentConfigGroup = ["General"];
launchpad.writeConfig("icon", "view-app-grid-symbolic");

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:firefox-esr.desktop",
    "applications:org.kde.gwenview.desktop",
    "applications:org.kde.kate.desktop",
    "applications:org.kde.elisa.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:org.kde.discover.desktop",
    "applications:systemsettings.desktop"
]);
tasks.writeConfig("showOnlyCurrentDesktop", false);
tasks.writeConfig("indicateAudioStreams", true);
tasks.writeConfig("iconSpacing", 2);
tasks.writeConfig("maxStripes", 1);

dock.addWidget("org.kde.plasma.marginsseparator");
dock.addWidget("org.kde.plasma.trash");

// ---- Widgets del escritorio. Van al final: con los paneles ya creados el escritorio
// conoce su área libre y respeta las posiciones pedidas.
var escritorio = desktopsForActivity(currentActivity())[0];
if (escritorio) {
    var g = screenGeometry(escritorio.screen);
    var ancho = g.width > 0 ? g.width : 1280;
    var u = gridUnit;
    var margen = Math.round(u * 1.8);
    var arriba = Math.round(u * 2.6);
    escritorio.addWidget("org.linuxtahoe.accesos", margen, arriba, Math.round(u * 14), Math.round(u * 16));
    var anchoCC = Math.round(u * 17);
    escritorio.addWidget("org.linuxtahoe.centrocontrol", ancho - anchoCC - margen, arriba, anchoCC, Math.round(u * 21));
}
