# CIS: ajedrez con Nieve

Una app para estudiar ajedrez en Android y en Windows. Empiece gratis, sin cuenta y sin anuncios. Si quiere más, elija un plan.

**[Descargar la última versión](../../releases/latest)**

- **Android:** toque el archivo que termina en `.apk`. Necesita un teléfono de 64 bits (arm64). Android le pedirá permiso para instalar apps desde el navegador: acéptelo solo si la descarga vino de esta página.
- **Windows:** abra el archivo que termina en `-instalador.exe`. Como no está firmado con un certificado de pago, Windows puede mostrar un aviso azul: compruebe que lo bajó de esta página y pulse «Más información» y «Ejecutar de todas formas».

La huella SHA-256 de cada archivo está en la página de la versión, para comprobar que es el original.

## Planes

| | Precio | Qué trae |
| --- | --- | --- |
| **Peón de madera** | Gratis | El volumen I completo con sus ejercicios, partidas contra Nieve sin límite, 15 minutos al día de charla, 3 análisis al día y 10 partidas al mes traídas de Chess.com o Lichess |
| **Caballo de plata** | 5 USD al mes | Lo anterior sin límites, los volúmenes II, III y IV, las vueltas de Nieve, el examen del mes y Nieve en su equipo |
| **Dama de oro** | 10 USD al mes o 90 USD al año | Todo lo anterior, el audiolibro (solo en Android), «Defienda su plan», su tomo del mes, el audio de su mes, los cuatro volúmenes en PDF para uso personal y hasta tres personas en un dispositivo |

La app está en español y en inglés; los libros y sus ejercicios, solo en español.

Para comprar, abra la app y entre en **Ajustes, Cuenta y plan**. El pago se hace en Gumroad, que entrega una clave. Cópiela en la app y el plan se abre. Los volúmenes II a IV se descargan de Gumroad y se abren desde esa misma pantalla.

## Antes de usarla

- Nieve y los análisis pueden equivocarse. No prometemos resultados ni subidas de puntuación.
- No la use durante partidas con rivales humanos, en línea o en torneos, salvo que el reglamento lo permita.
- Los libros, los ejercicios y las ilustraciones se crearon con ayuda de inteligencia artificial.

[Términos](legal/terminos.md) · [Privacidad](legal/privacidad.md) · [Cancelación y devoluciones](legal/devoluciones.md) · [Libro de reclamaciones](legal/reclamaciones.md) · [Inteligencia artificial](legal/ia.md) · [Licencias y créditos](legal/licencias.md)

## Compilar

El código es GPL-3.0. Los libros, Nieve y los dibujos no lo son: lea [AVISO.md](AVISO.md). Hace falta Flutter 3.50.4.

    herramientas/descargar_motor.sh android windows
    flutter build apk --release --target-platform android-arm64 --dart-define-from-file=tienda.json
    flutter build windows --release --dart-define-from-file=tienda.json

El archivo de Android que se reparte lleva además el modelo del escáner en prueba, que no está en este código. El código exacto de las descargas actuales, con los enlaces de la tienda, está en la rama main.
