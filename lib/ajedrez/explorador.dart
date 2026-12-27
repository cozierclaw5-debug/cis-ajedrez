import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/services.dart';

import '../idioma/idioma.dart';
import '../nieve/intencion.dart' show simplificar;
import 'notacion.dart';
import 'partida.dart';

/// Una jugada y lo que pasó en las partidas en que se hizo.
class JugadaJugada {
  const JugadaJugada(this.jugada, this.blancas, this.tablas, this.negras);
  final NormalMove jugada;
  final int blancas, tablas, negras;
  int get total => blancas + tablas + negras;
}

typedef NombreApertura = ({String nombre, List<String> uci});

/// Nombres de aperturas y jugadas más frecuentes, guardados en la app. Los archivos se crean con `herramientas/aperturas/generar.py`.
class Explorador {
  Explorador(String nombres, String partidas) {
    for (final l in nombres.split('\n')) {
      final [k, n, u] = l.split('\t');
      _nombres[k] = (nombre: n, uci: u.split(' '));
    }
    for (final l in partidas.split('\n')) {
      final i = l.indexOf('\t');
      _partidas[l.substring(0, i)] = l.substring(i + 1);
    }
  }
  final _nombres = <String, NombreApertura>{};
  final _partidas = <String, String>{};

  static const muestra = 175864;
  static String get fuente => tr('175.864 partidas públicas de Lichess de enero de 2025');
  static Future<Explorador>? _uno;
  /// El que ya se cargó, para no esperar otra vez.
  static Explorador? listo;
  static Future<Explorador> cargar() => _uno ??= () async {
    final l = await Future.wait([
      for (final x in const ['nombres', 'partidas']) rootBundle.loadString('assets/aperturas/$x.txt', cache: false),
    ]);
    return listo = Explorador(l[0], l[1]);
  }();

  Iterable<NombreApertura> get nombres => _nombres.values;

  /// Tablero, turno y enroques: así se reconoce la misma posición aunque se llegue por otro orden.
  static String clave(Position p) => p.fen.split(' ').take(3).join(' ');

  NombreApertura? nombreDe(Position p) => _nombres[clave(p)];

  /// Última posición con nombre de [p] hasta la jugada que se ve.
  NombreApertura? aperturaDe(Partida p) {
    for (var i = p.indice; i > 0; i--) {
      if (nombreDe(p.posiciones[i]) case final n?) return n;
    }
    return null;
  }

  /// De la más jugada a la menos.
  List<JugadaJugada> jugadas(Position p) => [
    for (final s in _partidas[clave(p)]?.split(';') ?? const <String>[])
      if (s.split(' ') case [final u, final b, final t, final n])
        if (leerUci(p, u) case final m?) JugadaJugada(m, int.parse(b), int.parse(t), int.parse(n)),
  ];

  static final _raras = RegExp('[^a-z0-9ñ]+');
  static const _vacias = {'de', 'del', 'la', 'las', 'el', 'los', 'con', 'y', 'a', 'en'};
  static const _tipos = {'defensa', 'apertura', 'variante', 'variantes', 'ataque', 'gambito', 'contragambito', 'sistema', 'linea', 'contraataque', 'formacion', 'celada'};
  static List<String> _palabras(String s) => [
    for (final x in simplificar(s).split(_raras))
      if (x.isNotEmpty && !_vacias.contains(x)) x,
  ];
  late final _indice = [for (final n in nombres) (n, _palabras(n.nombre).toSet())];
  late final _propias = {for (final (_, p) in _indice) ...p}.difference(_tipos);

  /// Apertura nombrada en [texto] y cuántas palabras propias coinciden. Entre varias, la que dice lo mismo («gambito», «ataque») y es más corta.
  (NombreApertura, int)? buscar(String texto) {
    final t = _palabras(texto).toSet(), propias = t.intersection(_propias), tipos = t.intersection(_tipos);
    if (propias.isEmpty) return null;
    (NombreApertura, Set<String>)? mejor;
    var puntos = -1 << 30;
    for (final (n, p) in _indice) {
      if (!p.containsAll(propias)) continue;
      final v = 1000 * p.intersection(tipos).length - 40 * p.difference(_tipos).length - n.uci.length;
      if (v > puntos) (mejor, puntos) = ((n, p), v);
    }
    return mejor == null ? null : (mejor.$1, propias.length);
  }
}
