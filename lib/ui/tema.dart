import 'package:material_ui/material_ui.dart';

import '../datos/preferencias.dart';

const serif = 'SourceSerif4';

/// Colores de cada estilo que no caben en el esquema de Material.
class Paleta extends ThemeExtension<Paleta> {
  const Paleta({required this.tinta, required this.papel, required this.crema, required this.principal, required this.azul, required this.acento, required this.oro, required this.hecho, required this.hechoClaro, required this.fondo});

  /// Contornos y texto.
  final Color tinta;

  /// Fondo de lectura y de las tarjetas.
  final Color papel, crema;
  final Color principal, azul, acento, oro;

  /// Los dos azules de un día entrenado en el calendario.
  final Color hecho, hechoClaro;

  /// Imagen pixelada que se ve detrás de los botones.
  final String fondo;

  static Paleta de(BuildContext c) => Theme.of(c).extension<Paleta>()!;

  @override
  Paleta copyWith() => this;
  @override
  Paleta lerp(Paleta? otra, double t) => t < .5 || otra == null ? this : otra;
}

const _tinta = Color(0xff3b2a22), _crema = Color(0xfff3eadb);

ThemeData tema(Brightness b, [Estilo estilo = Estilo.siames]) {
  final dia = b == Brightness.light;
  Color c(int l, int d) => Color(dia ? l : d);
  final azul = switch (estilo) {
    Estilo.siames => c(0xff9db3c8, 0xff56708a),
    Estilo.atardecer => c(0xfff0b98a, 0xff8f5233),
    Estilo.bosque => c(0xffb7c48c, 0xff5f6d3b),
  };
  final p = Paleta(
    tinta: c(0xff3b2a22, 0xfff3eadb),
    papel: c(0xfffbf6ec, 0xff33261f),
    crema: c(0xfff3eadb, 0xff45342a),
    principal: c(0xff7b3f32, 0xffe0a088),
    azul: azul,
    acento: c(0xffc8714b, 0xffe08a62),
    oro: const Color(0xfff0be3c),
    hecho: const Color(0xff3f78b5),
    hechoClaro: const Color(0xff4a83bf),
    fondo: 'assets/pixel/fondos/${estilo.name}.png',
  );
  final suave = Color.lerp(p.tinta, p.papel, .22)!, linea = Color.lerp(p.tinta, p.papel, .78)!;
  final esquema = ColorScheme(
    brightness: b,
    primary: p.principal,
    onPrimary: c(0xfffbf6ec, 0xff2b1b14),
    secondary: p.azul,
    onSecondary: p.tinta,
    tertiary: c(0xff7a5410, 0xfff0cb6a),
    onTertiary: c(0xffffffff, 0xff2b1b14),
    error: c(0xffa3322a, 0xffffb4a5),
    onError: c(0xffffffff, 0xff4a0f06),
    surface: p.papel,
    onSurface: p.tinta,
    onSurfaceVariant: suave,
    surfaceContainer: p.crema,
    surfaceContainerHigh: p.crema,
    outline: suave,
    outlineVariant: linea,
    surfaceTint: Colors.transparent,
  );
  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const letra = TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700);
  const tamano = Size(48, 48);
  TextStyle titulo(double t) => TextStyle(fontFamily: serif, fontSize: t, height: 1.2, fontWeight: FontWeight.w600, color: p.tinta);

  /// Botón redondeado con contorno y sombra dura; al pulsarlo, baja.
  ButtonStyle relieve(Color fondo, Color texto) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(tamano),
    padding: const WidgetStatePropertyAll(EdgeInsets.fromLTRB(18, 10, 18, 14)),
    shape: WidgetStatePropertyAll(forma),
    textStyle: const WidgetStatePropertyAll(letra),
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: WidgetStateProperty.resolveWith((e) => e.contains(WidgetState.disabled) ? texto.withValues(alpha: .5) : texto),
    overlayColor: WidgetStatePropertyAll(p.tinta.withValues(alpha: .08)),
    side: const WidgetStatePropertyAll(BorderSide.none),
    backgroundBuilder: (context, e, hijo) {
      final abajo = e.contains(WidgetState.pressed), no = e.contains(WidgetState.disabled);
      final borde = dia ? _tinta : _crema.withValues(alpha: .75);
      return Padding(
        padding: EdgeInsets.only(top: abajo ? 3 : 0, bottom: abajo ? 1 : 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: no ? Color.lerp(fondo, p.papel, .55) : fondo,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: no ? borde.withValues(alpha: .45) : borde, width: e.contains(WidgetState.focused) ? 3 : 2),
            boxShadow: abajo || no ? null : [BoxShadow(color: _tinta.withValues(alpha: dia ? .55 : .9), offset: const Offset(0, 4))],
          ),
          child: hijo,
        ),
      );
    },
  );
  return ThemeData(
    colorScheme: esquema,
    extensions: [p],
    scaffoldBackgroundColor: p.papel,
    fontFamily: 'Inter',
    visualDensity: VisualDensity.standard,
    textTheme: TextTheme(
      displaySmall: titulo(44),
      headlineMedium: titulo(26),
      titleLarge: titulo(21),
      titleMedium: titulo(19),
      bodyLarge: const TextStyle(fontSize: 16, height: 1.45),
      bodyMedium: const TextStyle(fontSize: 15, height: 1.45),
      bodySmall: TextStyle(fontSize: 13, height: 1.4, color: suave),
    ).apply(bodyColor: null),
    appBarTheme: AppBarTheme(backgroundColor: p.papel, foregroundColor: p.tinta, elevation: 0, scrolledUnderElevation: 0, centerTitle: false, titleTextStyle: titulo(22)),
    filledButtonTheme: FilledButtonThemeData(style: relieve(p.principal, esquema.onPrimary)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: relieve(p.crema, p.tinta)),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: tamano, shape: forma, textStyle: letra, foregroundColor: p.principal)),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: p.crema, indicatorColor: p.azul, labelTextStyle: WidgetStatePropertyAll(TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: p.tinta))),
    dividerTheme: DividerThemeData(color: linea, space: 1, thickness: 1),
    chipTheme: ChipThemeData(backgroundColor: p.crema, selectedColor: p.azul, checkmarkColor: p.tinta, labelStyle: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: p.tinta), side: BorderSide(color: p.tinta, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: p.crema, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.tinta, width: 1.5))),
    dialogTheme: DialogThemeData(backgroundColor: p.papel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: p.tinta, width: 2)), titleTextStyle: titulo(21)),
  );
}
