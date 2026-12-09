# Apariencia de Linux Tahoe: vidrio, modo noche y widgets

| Antes | Después |
|---|---|
| ![Antes](screenshots/antes.png) | ![Después](screenshots/despues.png) |

## Qué hay

- **Fondo:** "Mar de nubes", el Golden Gate saliendo de la niebla (Frank Schulenburg,
  CC BY-SA 3.0). Hay dos fondos más del Golden Gate con niebla y el fondo original
  "LinuxTahoe". Créditos en [assets/wallpaper/CREDITOS.md](../assets/wallpaper/CREDITOS.md).
  Ese mismo fondo se usa en el inicio de sesión (SDDM), la pantalla de bloqueo y el menú de GRUB.
- **Barra superior y dock:** tema de Plasma *WhiteSur Liquid*, translúcido y desenfocado
  por KWin. El dock flota, tiene íconos de unos 60 px y se esconde cuando una ventana lo tapa.
- **Ventanas y menús:** estilo Kvantum *WhiteSur Liquid*, con transparencia y desenfoque.
- **Widgets del escritorio:**
  - *Accesos* (arriba a la izquierda): Inicio, Descargas, Documentos, Imágenes y Música.
    Un clic abre la carpeta en Dolphin.
  - *Centro de control* (arriba a la derecha): vista previa del fondo y tres fondos más para
    cambiarlo con un clic, brillo, volumen, intensidad del vidrio y un botón sol/luna para
    pasar a modo día o noche.

| Accesos | Centro de control | Dock |
|---|---|---|
| ![Accesos](screenshots/widget-accesos.png) | ![Centro de control](screenshots/widget-centro-control.png) | ![Dock](screenshots/dock.png) |

Escritorio recién instalado, sin ventanas: [screenshots/despues-escritorio.png](screenshots/despues-escritorio.png).

## Intensidad del vidrio y modo noche

**Preferencias del sistema › Aspecto y estilo › Apariencia Tahoe** (o buscar "vidrio" o
"modo noche" con ⌘+Espacio).

| Día | Noche |
|---|---|
| ![Módulo en modo día](screenshots/apariencia-dia.png) | ![Módulo en modo noche](screenshots/apariencia-noche.png) |

- **Intensidad del vidrio, 0–100 (por defecto 60).** Se aplica en vivo a:
  - desenfoque de KWin (`BlurStrength` 1–15) y su ruido;
  - opacidad de la barra y el dock (0 = opacos);
  - transparencia de ventanas y menús de Kvantum, en una copia del tema por usuario
    (`~/.config/Kvantum/WhiteSurLiquid#`); las ventanas ya abiertas lo toman al reabrirlas;
  - vidrio de los dos widgets.
- **Modo día / noche / automático.** Cambia juntos el esquema de colores (WhiteSurLiquid /
  WhiteSurLiquidDark), el tema de Plasma, Kvantum, la decoración de ventanas, GTK y los
  íconos. *Automático* usa día de 7 a 19 h; un timer de usuario
  (`linux-tahoe-modo-auto.timer`) lo revisa cada 10 minutos.
- También está el tema global **Linux Tahoe oscuro** en Preferencias › Tema global.

Desde una terminal hace lo mismo:

```bash
linux-tahoe-apariencia vidrio 40
linux-tahoe-apariencia modo noche   # dia | noche | auto
linux-tahoe-apariencia estado
```

Los valores de cada usuario quedan en `~/.config/linuxtahoerc`; los por defecto, en
`/etc/xdg/linuxtahoerc`.

## Si el escritorio va lento (Intel HD 4000)

El desenfoque es lo que más le cuesta a la GPU. En orden:

1. Bajar la **intensidad del vidrio** a 30–40. Con 0 el desenfoque de KWin se apaga del todo
   y todo queda opaco.
2. Si sigue lento, en Preferencias › Gestión de ventanas › Efectos del escritorio, apagar
   "Desenfoque" (el vidrio queda translúcido pero sin desenfoque).

## Por qué los widgets dibujan su propio vidrio

KWin solo puede desenfocar lo que está *detrás de una ventana*. Los widgets del escritorio
están dentro de la misma ventana que el fondo de pantalla, así que KWin no tiene nada que
desenfocar. Cada widget toma el pedazo del fondo que queda debajo, lo desenfoca con
`MultiEffect` de Qt y le pone encima una capa clara (u oscura), un brillo arriba y un borde
fino. El resultado se ve igual, pero si una ventana queda entre el widget y el fondo no se
desenfoca a través del widget (en el escritorio no pasa: los widgets están debajo de las
ventanas).

## Lo que se evaluó y no se incluyó

- **Better Blur (kwin-effects-forceblur):** desenfoca también ventanas que no lo piden. Hay que
  compilarlo contra la versión exacta de KWin (6.3.6) y se rompe con cada actualización de
  KWin de Debian; el desenfoque de KWin con Kvantum ya cubre ventanas, menús y paneles.
- **KDE Rounded Corners:** mismo problema de compilación por versión, y en la Intel HD 4000
  suma un pase de shader por ventana. Las ventanas WhiteSur ya tienen esquinas redondeadas
  arriba.
- **Probado en:** Proxmox, VM con gráficos por software (llvmpipe). El desenfoque de KWin
  funciona ahí sin virtio-gl; las animaciones de ventana (lámpara mágica) se apagan solas en
  esa VM por falta de aceleración, y en el Mac mini vuelven a estar.
