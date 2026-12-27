# CIS: ajedrez con Nieve (app gratis)

Una app para estudiar ajedrez en su teléfono, sin cuenta, sin anuncios y sin pagos.

**[Descargar para Android](../../releases/latest)**

Trae el volumen I del libro (14 capítulos) con sus ejercicios, partidas contra Nieve en nueve niveles, análisis con Stockfish 19 y un cuaderno con sus propios errores. La app está en español y en inglés; el libro y sus ejercicios, solo en español.

## Instalar

1. En su teléfono, abra el enlace de arriba y toque el archivo que termina en `.apk`.
2. Ábralo. Android le pedirá permiso para instalar apps desde el navegador: acéptelo solo si la descarga vino de esta página.
3. Toque **Instalar**.

Necesita un teléfono Android con procesador de 64 bits (arm64). La huella SHA-256 del archivo está en cada versión, para comprobar que es el original.

## Antes de usarla

- Nieve y los análisis pueden equivocarse. No prometemos resultados ni subidas de puntuación.
- No la use durante partidas con rivales humanos, en línea o en torneos, salvo que el reglamento lo permita.
- Los libros, los ejercicios y las ilustraciones se crearon con ayuda de inteligencia artificial.
- Se entrega sin garantía, hasta donde la ley lo permite.

[Privacidad](PRIVACIDAD.md) · [Licencias y créditos](AVISO.md) · [Informar de un problema](../../issues)

## Compilar

El código es GPL-3.0. Los libros, Nieve y los dibujos no lo son: lea [AVISO.md](AVISO.md). Hace falta Flutter 3.50.4 y el SDK de Android.

    herramientas/descargar_motor.sh android
    herramientas/version_venta.sh gratis apk --release --target-platform android-arm64

El código de cada versión publicada está en la etiqueta del mismo número.
