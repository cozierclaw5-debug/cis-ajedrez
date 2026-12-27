import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../cuenta/cuenta.dart';
import '../datos/chesscom.dart' show codigoGratis;
import '../idioma/idioma.dart';
import '../ui/comunes.dart';

/// Lo que se ve bajo el nombre de la app en «Licencias de terceros». La GPL pide avisar de que no hay garantía.
String avisoLegal() => [
  'Las reglas de ajedrez usan dartchess, con licencia GPL-3.0. El motor Stockfish es un programa aparte, también GPL-3.0. Los nombres de las aperturas y las partidas del explorador son datos públicos de Lichess, con licencia CC0.',
  'CIS es software libre con licencia GPL-3.0 y se entrega sin ninguna garantía, hasta donde la ley lo permite. Los libros, los ejercicios, Nieve y sus dibujos no llevan esa licencia: todos los derechos están reservados.',
  'CIS es un proyecto independiente. No está afiliado a Chess.com, Lichess, Stockfish, ChessCam ni la FIDE. Sus nombres y marcas son de sus dueños.',
].map(tr).join('\n\n');

/// Enlaces a las condiciones, dentro de Ajustes. En la app gratis llevan a su página de GitHub. No salen en la versión personal, que no vende ni guarda nada fuera del dispositivo.
class InformacionLegal extends StatelessWidget {
  const InformacionLegal({super.key, this.abrir = _navegador, this.cuenta});

  /// Si es nula, la de la app.
  final Cuenta? cuenta;

  /// Abre una dirección fuera de la app. Las pruebas lo cambian.
  final Future<bool> Function(Uri) abrir;
  static Future<bool> _navegador(Uri u) => launchUrl(u, mode: LaunchMode.externalApplication);

  static const paginas = {
    'terminos': ('Términos y condiciones', Icons.gavel_outlined),
    'privacidad': ('Política de privacidad', Icons.lock_outline),
    'devoluciones': ('Cancelación y devoluciones', Icons.undo),
    'desistir': ('Desistir del contrato aquí', Icons.assignment_return_outlined),
    'reclamaciones': ('Libro de reclamaciones', Icons.menu_book_outlined),
    'ia': ('Aviso de inteligencia artificial', Icons.smart_toy_outlined),
    'licencias': ('Licencias, créditos y código fuente', Icons.code),
  };

  static const paginasGratis = {
    '/blob/main/PRIVACIDAD.md': ('Política de privacidad', Icons.lock_outline),
    '/blob/main/AVISO.md': ('Licencias, créditos y código fuente', Icons.code),
    '/issues': ('Informar de un problema', Icons.bug_report_outlined),
  };

  @override
  Widget build(BuildContext context) {
    final c = cuenta ?? Ambito.cuenta(context);
    if (!c.soloVolumen1) return const SizedBox.shrink();
    Future<void> ver(String p) async {
      final avisos = ScaffoldMessenger.of(context);
      var bien = false;
      try {
        bien = await abrir(c.gratis ? Uri.parse('$codigoGratis$p') : c.pagina(p));
      } catch (_) {}
      if (!bien) avisos.showSnackBar(SnackBar(content: Text(tr('No se pudo abrir el navegador.'))));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Titulo(tr('Información legal')),
        for (final MapEntry(key: p, value: (titulo, icono)) in (c.gratis ? paginasGratis : paginas).entries) Fila(tr(titulo), icono: icono, alPulsar: () => ver(p)),
      ],
    );
  }
}
