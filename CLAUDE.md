# CLAUDE.md — Linux Tahoe

Distribución live e instalable basada en Debian 13 (trixie) + KDE Plasma 6 con look de macOS.
Target: **Mac Mini 2012 (x86_64, EFI de Apple)**. Se construye con `live-build`
dentro de Docker.

## Reglas importantes

- El build corre en un contenedor **privileged** con `--platform linux/amd64`. En Linux los
  scripts usan `sudo`, en macOS no. Mantener esa compatibilidad.
- Un build completo tarda y baja muchos paquetes: no lanzarlo sin pedirlo. Para validar un
  cambio, alcanza con `sh -n` en scripts/hooks y revisar las listas de paquetes.
- Los artefactos (`*.iso`, `build.log`, chroot) no se commitean.
- Cuidado con los hooks de arranque Apple EFI y la fuente de GRUB
  (`0001-grub-font.hook.binary`, `0002-apple-efi.hook.binary`): son el fix que hace bootear
  el Mac Mini 2012.

## Estructura

- `build/auto/config`: opciones de `lb config` (trixie, main/contrib/non-free(-firmware),
  iso-hybrid, grub-efi, sin debian-installer; instala con Calamares).
- `build/config/package-lists/*.list.chroot`: paquetes (`base`, `kde`, `live`,
  `hardware-macmini`, `tahoe-theme`).
- `build/config/hooks/normal/`: solo hooks propios (`00xx`). Los default de live-build los
  regenera `lb config`; no commitearlos. `0003` renombra el menú GRUB de la ISO, `0010` baja
  WhiteSur de GitHub, `0021` pone el nombre en os-release (con dpkg-divert) y el teclado latam, `0020` ajusta
  Calamares (branding `tahoe`, `installEFIFallback`) e íconos.
- `build/config/includes.chroot/`: defaults de KDE en `/etc/xdg`, tema global
  `org.linuxtahoe.desktop` (layout de barra superior + dock), fondo, branding de Calamares.
- `assets/`: SVG fuente del logo y el fondo (arte propio; nada de material de Apple).
- `build/config/bootloaders/grub-pc/config.cfg`: menú de GRUB.
- `docker/`: imagen del builder (`linux-tahoe-builder`) y compose con el volumen `tahoe-build`.

## Comandos

```bash
./scripts/setup-build-env.sh   # construye la imagen Docker del builder
./scripts/build.sh             # copia build/ al volumen, corre lb build, saca la ISO a build/
./scripts/check-packages.sh    # verifica que los paquetes existan en trixie (rápido)
./scripts/clean.sh             # recrea el volumen tahoe-build
```

La ISO queda en `build/linux-tahoe-amd64.hybrid.iso` y el log en `build/build.log`.

## Agregar paquetes o temas

- Paquetes: agregar a la `.list.chroot` que corresponda (uno por línea). Verificar con
  `./scripts/check-packages.sh`.
- Configuración del sistema: `build/config/includes.chroot/` (crear si hace falta) o un hook
  `.hook.chroot` nuevo con número propio (`00xx`).

## Límites

- Imitar el aspecto de macOS solo con temas libres. No agregar logos, fondos, fuentes (San
  Francisco) ni íconos de Apple.
