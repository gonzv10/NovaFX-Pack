# NovaFX Pack

**Tu OBS a otro nivel, gratis y en un doble clic.**

Blur, bordes redondeados, glow, transiciones animadas, efectos retro, visualizador de audio y más: NovaFX Pack reúne 18 de los mejores plugins gratis de la comunidad de OBS y los deja instalados en pocos minutos. Sin buscar uno por uno, sin copiar archivos a mano y con actualizaciones en un clic.

- **Un doble clic** y elige: perfil Esencial, Completo o plugin por plugin.
- **Siempre original**: cada plugin se descarga directo desde la página de su autor.
- **Se actualiza en un clic**: baja únicamente lo que tenga versión nueva.
- **Se desinstala limpio**: quita solo lo que puso NovaFX y no toca nada más.
- **Pensado para streamers verticales y horizontales**: TikTok, Twitch, Kick y YouTube.
- **Menú NovaFX dentro de OBS**: el plugin propio del pack agrega el Centro NovaFX para ver tus plugins, buscar actualizaciones e instalarlas sin salir de OBS, más la fuente **Zonas seguras de TikTok**.

## Instalación

1. Descarga este repositorio: botón verde **Code → Download ZIP**, y descomprímelo.
2. Cierra OBS.
3. Haz doble clic en **`Instalar-NovaFX.bat`** y acepta el permiso de administrador.
4. Elige un perfil:
   - **Esencial**: lo justo para un directo limpio (blur, bordes redondeados, sombras, transiciones, visualizador de audio).
   - **Completo**: todo el pack menos el quitafondos con IA.
   - **Elegir uno por uno**.
5. Abre OBS. Los efectos nuevos aparecen en **Filtros**, **Fuentes** y **Transiciones**, y arriba tendrás el menú **NovaFX**.

Requisitos: Windows 10 u 11 de 64 bits y OBS Studio 30.0 o más nuevo.

## Plugins incluidos

| Plugin | Qué hace | Esencial | Completo |
|---|---|:---:|:---:|
| [NovaFX](https://github.com/TU-USUARIO/novafx) | El plugin propio del pack: menú NovaFX en OBS, Centro NovaFX para instalar y actualizar, y la fuente Zonas seguras de TikTok. | ✅ | ✅ |
| [Move](https://github.com/exeldro/obs-move-transition) | Anima posición, tamaño y filtros entre escenas. Uno de los plugins más populares de OBS. | ✅ | ✅ |
| [Transition Table](https://github.com/exeldro/obs-transition-table) | Define qué transición usar al pasar de una escena específica a otra. |  | ✅ |
| [Source Clone](https://github.com/exeldro/obs-source-clone) | Copia una fuente (juego, cámara) para usarla con filtros distintos, por ejemplo de fondo desenfocado. | ✅ | ✅ |
| [Composite Blur](https://github.com/FiniteSingularity/obs-composite-blur) | Desenfoques de calidad: gaussiano, de caja, de movimiento, de lente y blur de lo que hay detrás. | ✅ | ✅ |
| [Advanced Masks](https://github.com/FiniteSingularity/obs-advanced-masks) | Bordes redondeados, círculos, degradados y máscaras con forma para cámaras y paneles. | ✅ | ✅ |
| [Stroke Glow Shadow](https://github.com/FiniteSingularity/obs-stroke-glow-shadow) | Contornos, brillo (glow) y sombras para cualquier fuente. | ✅ | ✅ |
| [Shaderfilter](https://github.com/exeldro/obs-shaderfilter) | Decenas de efectos por shader: viñeta, aberración cromática, glitch, pixelado, color y más. | ✅ | ✅ |
| [3D Effect](https://github.com/exeldro/obs-3d-effect) | Gira fuentes en 3D con perspectiva. |  | ✅ |
| [Retro Effects](https://github.com/FiniteSingularity/obs-retro-effects) | Efectos retro: CRT, VHS, scanlines, dithering, NTSC y más. |  | ✅ |
| [Gradient Source](https://github.com/exeldro/obs-gradient-source) | Fondos en degradado de varios colores, ideales para escenas minimalistas. |  | ✅ |
| [Freeze Filter](https://github.com/exeldro/obs-freeze-filter) | Congela la imagen de una fuente, útil para repeticiones y transiciones. |  | ✅ |
| [Downstream Keyer](https://github.com/exeldro/obs-downstream-keyer) | Capas fijas encima de todas las escenas (logo, alertas) sin repetirlas en cada una. |  | ✅ |
| [Advanced Scene Switcher](https://github.com/WarmUpTill/SceneSwitcher) | Automatiza OBS: cambia de escena según el juego abierto, la hora, el audio y mucho más. |  | ✅ |
| [Source Record](https://github.com/exeldro/obs-source-record) | Graba una fuente o escena por separado, por ejemplo solo el juego sin overlays. |  | ✅ |
| [Aitum Vertical](https://github.com/Aitum/obs-vertical-canvas) | Segundo lienzo vertical para transmitir a TikTok y a una plataforma horizontal a la vez. |  | ✅ |
| [Waveform](https://github.com/phandasm/waveform) | Visualizador de audio en barras o curva que reacciona al micrófono o a la música. | ✅ | ✅ |
| [Scale to Sound](https://github.com/dimtpap/obs-scale-to-sound) | Hace que una imagen (tu avatar, el logo) crezca al ritmo de la voz. |  | ✅ |
| [Background Removal](https://github.com/locaal-ai/obs-backgroundremoval) | Quita o desenfoca el fondo de la cámara sin pantalla verde. Es pesado: no viene en ningún perfil. |  |  |

Background Removal no viene en ningún perfil porque pesa bastante y usa harto la CPU o la GPU. Si lo quieres, elígelo en la opción **3**.

## Actualizar

Desde OBS: menú **NovaFX → Buscar actualizaciones**. O vuelve a abrir `Instalar-NovaFX.bat` y elige **4) Actualizar lo que ya instalé**. Solo descarga lo que tenga versión nueva.

## Desinstalar

Abre **`Desinstalar-NovaFX.bat`**. Solo quita lo que instaló NovaFX: los plugins que pusiste tú a mano no se tocan.

## Uso por línea de comandos

```powershell
# Perfil esencial sin preguntas
.\scripts\install.ps1 -Perfil esencial -SinPreguntas

# Plugins sueltos
.\scripts\install.ps1 -Plugins move,composite-blur,waveform

# Ver qué descargaría, sin instalar nada
.\scripts\install.ps1 -Perfil completo -SoloSimular

# Actualizar / reinstalar
.\scripts\install.ps1 -Actualizar
.\scripts\install.ps1 -Plugins move -Forzar

# Desinstalar
.\scripts\uninstall.ps1 -Todo
.\scripts\uninstall.ps1 -Plugins retro-effects
```

| id | Plugin |
|---|---|
| `novafx` | NovaFX |
| `move` | Move |
| `transition-table` | Transition Table |
| `source-clone` | Source Clone |
| `composite-blur` | Composite Blur |
| `advanced-masks` | Advanced Masks |
| `stroke-glow-shadow` | Stroke Glow Shadow |
| `shaderfilter` | Shaderfilter |
| `3d-effect` | 3D Effect |
| `retro-effects` | Retro Effects |
| `gradient-source` | Gradient Source |
| `freeze-filter` | Freeze Filter |
| `downstream-keyer` | Downstream Keyer |
| `scene-switcher` | Advanced Scene Switcher |
| `source-record` | Source Record |
| `vertical-canvas` | Aitum Vertical |
| `waveform` | Waveform |
| `scale-to-sound` | Scale to Sound |
| `background-removal` | Background Removal |

## Preguntas frecuentes

**Windows dice "Windows protegió su PC".** Pasa con cualquier `.bat` descargado de internet. Toca *Más información → Ejecutar de todas formas*. Todo el código está a la vista en la carpeta `scripts`.

**OBS dice que un plugin está duplicado.** Ese plugin ya estaba instalado antes por otro método (por ejemplo, con su instalador `.exe`). Desinstala la copia vieja desde *Agregar o quitar programas* o borra su `.dll` de `C:\Program Files\obs-studio\obs-plugins\64bit`.

**Sale "GitHub limitó las consultas".** GitHub permite 60 consultas por hora sin cuenta. Espera un rato, o crea un token en GitHub y antes de instalar ejecuta `$env:GITHUB_TOKEN = "tu_token"` en PowerShell.

**¿Dónde quedan los plugins?** Los de formato nuevo van en `C:\ProgramData\obs-studio\plugins`, y los de formato clásico en la carpeta de OBS. NovaFX anota cada archivo en `C:\ProgramData\NovaFX\instalado.json`.

## Agregar un plugin al pack

1. Agrégalo a `plugins.json` con su `id`, `nombre`, `repo`, `categoria` y `descripcion`. Si su release no trae un `.zip` de Windows reconocible, agrega `"asset": "regex-del-archivo"`; para fijar una versión, agrega `"tag": "v1.2.3"`.
2. Súmalo a un perfil si corresponde.
3. Corre las pruebas (abajo) y abre un pull request.

## Pruebas

```bash
pwsh ./tests/test-local.ps1     # manifiesto, elección de archivos, formatos de zip
python3 tests/test-e2e.py       # instala, actualiza y desinstala contra un GitHub falso
pwsh ./tests/check-releases.ps1 # revisa las releases reales (usa GITHUB_TOKEN)
```

GitHub Actions corre todo en cada push y además cada lunes revisa que los autores sigan publicando sus descargas de Windows.

## Antes de publicar

El plugin NovaFX vive en su propio repositorio (`novafx`). Cambia `TU-USUARIO` por tu usuario de GitHub en `plugins.json` y en este README.

## Créditos y licencias

Todo el mérito de los efectos es de sus autores. Mira [CREDITS.md](CREDITS.md) para la lista completa con sus licencias. Si un plugin te sirve, dale una estrella a su repositorio o apoya a su autor.

Los scripts de NovaFX Pack usan la licencia [MIT](LICENSE). Cada plugin mantiene su propia licencia.

NovaFX Pack es un proyecto independiente y no está afiliado a OBS Project ni a los autores de los plugins.
