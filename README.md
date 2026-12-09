# Linux Tahoe

Distribución live e instalable basada en **Debian 13 (trixie)** con **KDE Plasma 6**,
configurada para verse y usarse como el escritorio de una Mac: barra superior con el
menú global de la app activa, dock flotante abajo, botones de ventana a la izquierda,
búsqueda con ⌘+Espacio y vidrio translúcido ("liquid glass") en el dock, la barra, los
menús, las ventanas y los widgets del escritorio.

**Hardware objetivo:** Mac mini 2012 y similares (Intel Ivy Bridge x86_64, Intel HD 4000,
EFI de Apple, WiFi Broadcom BCM4331). Funciona en cualquier PC x86_64 con UEFI.

![Escritorio de Linux Tahoe](docs/screenshots/despues.png)

Más capturas y el detalle del vidrio y del modo noche: [docs/APARIENCIA.md](docs/APARIENCIA.md).

## Qué trae

| Componente       | Valor                                                     |
|------------------|-----------------------------------------------------------|
| Base             | Debian 13 trixie (main, contrib, non-free, non-free-firmware) |
| Escritorio       | KDE Plasma 6 (Wayland y X11)                              |
| Tema             | WhiteSur Liquid (Plasma, Kvantum) + WhiteSur (ventanas, íconos, cursores, GTK) |
| Apariencia       | Intensidad del vidrio 0–100 y modo día / noche / automático (Preferencias › Apariencia Tahoe) |
| Widgets          | "Accesos" (carpetas) y "Centro de control" (fondo, brillo, volumen, vidrio, día/noche) |
| Tipografía       | Inter (interfaz) y JetBrains Mono (terminal)              |
| Display manager  | SDDM                                                      |
| Instalador       | Calamares, con GRUB también en `/EFI/BOOT/BOOTX64.EFI`    |
| Audio / Red      | PipeWire / NetworkManager                                 |
| Apps             | Dolphin, Firefox ESR, Gwenview, Kate, Elisa, Konsole, Discover + Flatpak, VLC |

### Ajustes para el Mac mini 2012

- **Arranque:** hooks `0001`/`0002` copian GRUB a la ruta que busca el firmware de Apple.
  El instalador también instala GRUB en esa ruta (`installEFIFallback`).
- **WiFi BCM4331:** driver libre `b43`; `firmware-b43-installer` baja el firmware al construir la ISO.
- **Ethernet BCM57766:** `tg3` + `firmware-misc-nonfree`.
- **Video HD 4000:** Mesa (driver `crocus`) con aceleración VA-API (`i965-va-driver`).
- **Ventiladores:** `mbpfan` + `applesmc`.
- **Rendimiento:** swap comprimido en RAM (zram), indexador de archivos Baloo apagado,
  animaciones un 30% más rápidas.

## Build

Requiere Docker (Docker Desktop en macOS) y unos 20 GB libres.

```bash
./scripts/setup-build-env.sh   # imagen Docker del builder (Debian trixie + live-build)
./scripts/check-packages.sh    # opcional: verifica que todos los paquetes existan en trixie
./scripts/clean.sh             # obligatorio la primera vez si antes construiste la versión bookworm
./scripts/build.sh             # genera build/linux-tahoe-amd64.hybrid.iso
```

Para grabar en un pendrive desde macOS: `sudo dd if=build/linux-tahoe-amd64.hybrid.iso of=/dev/rdiskN bs=4m`
(o balenaEtcher). En el Mac mini, mantener **Option (⌥)** al encender y elegir "EFI Boot".

Sesión live: usuario `tahoe`, contraseña `live`. El instalador está en el dock.

## Estructura

```
linux-tahoe/
├── assets/             # Arte original: logo y fondo (SVG fuente + PNG)
├── build/
│   ├── auto/           # lb config / build / clean
│   └── config/
│       ├── package-lists/   # base, kde, live, tahoe-theme, hardware-macmini
│       ├── hooks/normal/    # 0001-0002 arranque Apple EFI, 0010 WhiteSur, 0011 Kvantum, 0020 ajustes
│       ├── includes.chroot/ # /etc/xdg (defaults de KDE), tema global, fondo, branding de Calamares
│       └── bootloaders/     # menú GRUB de la ISO
├── docker/             # Imagen del builder
└── scripts/            # setup-build-env, check-packages, build, clean
```

## Cómo está armado el look

- `includes.chroot/usr/share/plasma/look-and-feel/org.linuxtahoe.desktop/` es el tema global.
  Su `layouts/org.kde.plasma.desktop-layout.js` crea la barra superior y el dock la primera
  vez que un usuario inicia sesión.
- `includes.chroot/usr/share/plasma/plasmoids/org.linuxtahoe.*` son los dos widgets del escritorio.
- `includes.chroot/usr/bin/linux-tahoe-apariencia` aplica la intensidad del vidrio y el modo
  día/noche; el módulo de Preferencias (`usr/share/linux-tahoe/src/kcm-apariencia`, compilado
  por el hook `0030`) y el Centro de control lo usan. Ver [docs/APARIENCIA.md](docs/APARIENCIA.md).
- `includes.chroot/etc/xdg/*` fija los defaults del sistema (colores, íconos, fuentes,
  decoración de ventanas, efectos, atajos).
- El hook `0010` baja WhiteSur desde GitHub (`vinceliuice`). Para fijar versiones, exportar
  `WHITESUR_KDE_REF`, `WHITESUR_ICONS_REF`, etc. con un tag o commit.

## Licencias y marcas

El logo y el fondo "LinuxTahoe" son originales de este proyecto (CC BY-SA 4.0). Los fondos
del Golden Gate son fotos con licencia libre de sus autores: ver
[assets/wallpaper/CREDITOS.md](assets/wallpaper/CREDITOS.md). Los temas
WhiteSur son GPL-3.0. No se incluye ningún logo, fondo, fuente ni ícono propietario de Apple.
Este proyecto no está afiliado a Apple Inc.
