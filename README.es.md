# Free Booklet Maker

**Impresión de folletos gratuita y de código abierto para macOS, directamente desde el cuadro de impresión.**

[English](README.md) · [Italiano](README.it.md) · [Français](README.fr.md)

<p align="center"><img src="docs/screenshot.png" width="460" alt="El cuadro de Free Booklet Maker"></p>

Free Booklet Maker convierte cualquier documento en un folleto grapado por el lomo: dos páginas por hoja, en el orden correcto para doblar, encajar las hojas y grapar. Está en el menú **PDF** del cuadro de impresión de macOS, así que funciona desde Vista Previa, Pages, Word, el navegador: desde cualquier app que imprima.

![Cómo se colocan las páginas en las hojas](docs/imposition.png)

## Funciones

- **Funciona desde cualquier app**: Archivo → Imprimir… → PDF → Free Booklet Maker.
- **Sigue tu papel**: elige A4 y obtienes un folleto A5, US Letter da un folleto half-letter, A3 da un folleto A4. También funciona con papel sin bordes.
- **Páginas en blanco gestionadas automáticamente** cuando el número de páginas no es múltiplo de 4. Tú eliges dónde van: repartidas entre inicio y final, antes de la contracubierta, justo después de la cubierta o al final.
- **Compensación del desplazamiento (creep)**: las páginas centrales se desplazan ligeramente hacia el pliegue según el gramaje, con un ajuste aparte para una cubierta más gruesa.
- **Abre el resultado en Vista Previa**, listo para imprimir, y recuerda los últimos ajustes.
- **16 idiomas**, según el idioma de tu Mac.
- **Nada que creer a ciegas**: unos cientos de líneas de Swift, compiladas en tu propio Mac. Sin app, sin cuenta, sin rastreo.

## Instalación

Abre Terminal y pega:

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash
```

La primera vez, macOS puede ofrecerte instalar las herramientas de línea de comandos de Apple, gratuitas, necesarias para compilar. Acepta, espera a que termine la instalación y vuelve a ejecutar el comando.

¿Prefieres leer el código antes? Clona el repositorio, mira la carpeta `src/` y luego ejecuta `./install.sh`.

## Uso

1. Abre el documento y elige **Archivo → Imprimir…**
2. Elige el **papel** en el que vas a imprimir (por ejemplo A4, o A4 sin bordes si la impresora lo permite). Es lo que decide el tamaño del folleto y los márgenes.
3. Abre el menú **PDF** abajo a la izquierda y elige **Free Booklet Maker**.
4. Revisa las opciones y haz clic en **Crear**. El folleto se abre en Vista Previa.
5. Imprímelo **a doble cara, con encuadernación por el borde corto**. Dobla las hojas, encájalas y grapa por el pliegue.

## Opciones

| Opción | Qué hace |
|---|---|
| Papel interior | Gramaje de las páginas interiores, sirve para estimar el desplazamiento. |
| Papel de cubierta | Gramaje de la hoja de la cubierta, si es distinto. |
| Compensar el desplazamiento | Mueve las páginas interiores hacia el pliegue (una fracción de milímetro por hoja) para que los márgenes queden iguales tras el refilado. |
| Páginas en blanco | Dónde van las páginas en blanco cuando el número de páginas no es múltiplo de 4. |

## Consejos de impresión

- Imprime primero una copia en papel normal: los ajustes de doble cara cambian de una impresora a otra.
- **Cubierta en papel más grueso**: las dos primeras páginas del PDF del folleto son la hoja de la cubierta. Imprímelas en el papel de cubierta y luego el resto en el papel interior.
- **¿La impresora no imprime a doble cara sola?** En el cuadro de impresión abre *Manejo del papel*, imprime solo las páginas impares, vuelve a poner la pila en la bandeja y luego imprime solo las pares.
- Deja el texto al menos a 5–10 mm de los bordes. Con papel grueso, refila el borde exterior con un cúter después de grapar.

## Idiomas

English, Italiano, Français, Español, Deutsch, Português, Nederlands, Svenska, Polski, Русский, Українська, Türkçe, 日本語, 简体中文, 繁體中文, 한국어.

Las traducciones están en [`src/Translations.swift`](src/Translations.swift). La mayoría se prepararon con ayuda de IA, así que las correcciones y los nuevos idiomas de hablantes nativos son muy bienvenidos. La autoprueba falla si falta una cadena.

## Desinstalación

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash -s -- --uninstall
```

o borra `~/Library/PDF Services/Free Booklet Maker`.

## Cómo funciona

macOS ejecuta cualquier programa colocado en `~/Library/PDF Services` cuando lo eliges en el menú PDF del cuadro de impresión, y le pasa el documento como PDF. Free Booklet Maker lee ese PDF con Core Graphics, coloca las páginas de dos en dos en hojas apaisadas en el orden del grapado por el lomo y escribe un nuevo PDF, que se abre en Vista Previa.

El instalador compila el código con `swiftc` y, antes de instalar nada, ejecuta la autoprueba integrada (`--self-test`), que comprueba el orden de las páginas de 1 a 64 páginas, la detección del papel y las traducciones.

También se puede usar desde Terminal:

```bash
~/Library/PDF\ Services/Free\ Booklet\ Maker documento.pdf
```

## Licencia

[MIT](LICENSE) © 2026 Gabriele Montaruli
