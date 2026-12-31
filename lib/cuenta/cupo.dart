import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../ajedrez/partida.dart';
import '../datos/preferencias.dart';
import 'cuenta.dart';

/// Lo que da cada día o cada mes el plan gratis. Con un plan de pago, o en la versión personal, no hay topes.
/// La página de planes dice las mismas cifras: servidor/planes.json.
class Cupo extends ChangeNotifier {
  Cupo(this._cuenta, this._prefs, [DateTime Function()? reloj]) : _ahora = reloj ?? DateTime.now {
    _cuenta.addListener(notifyListeners);
  }
  final Cuenta _cuenta;
  final Preferencias _prefs;
  final DateTime Function() _ahora;

  static const minutosCharla = 15, partidasAlDia = 3, traidasAlMes = 10;
  static const _clave = 'cupo';

  bool get sinTope => !_cuenta.activa || _cuenta.plata;

  static String _dos(int n) => '$n'.padLeft(2, '0');
  String get _mes => '${_ahora().year}-${_dos(_ahora().month)}';
  String get _dia => '$_mes-${_dos(_ahora().day)}';

  /// Lo gastado hoy y este mes. Lo de otro día u otro mes ya no cuenta.
  ({int charla, List<String> partidas, int traidas}) get _uso {
    Map<String, dynamic> d;
    try {
      d = jsonDecode(_prefs.leer(_clave) ?? '{}') as Map<String, dynamic>;
    } on FormatException {
      d = const {};
    }
    final hoy = d['dia'] == _dia;
    return (charla: hoy ? d['charla'] as int? ?? 0 : 0, partidas: hoy ? (d['partidas'] as List? ?? const []).cast<String>() : const [], traidas: d['mes'] == _mes ? d['traidas'] as int? ?? 0 : 0);
  }

  Future<void> _guardar({int? charla, List<String>? partidas, int? traidas}) async {
    final u = _uso;
    final hecho = _prefs.poner(_clave, jsonEncode({'dia': _dia, 'mes': _mes, 'charla': charla ?? u.charla, 'partidas': partidas ?? u.partidas, 'traidas': traidas ?? u.traidas}));
    notifyListeners();
    await hecho;
  }

  // Conversación

  /// Minutos de charla que quedan hoy, redondeados hacia arriba.
  int get minutos => max(0, (minutosCharla * 60 - _uso.charla) / 60).ceil();
  bool get puedeCharlar => sinTope || _uso.charla < minutosCharla * 60;

  /// Entre un mensaje y el siguiente cuenta el tiempo que pasó, con un minuto como mucho: dejar el chat abierto no gasta.
  DateTime? _ultima;
  Future<void> anotarCharla() async {
    if (sinTope) return;
    final ya = _ahora(), antes = _ultima;
    _ultima = ya;
    final s = antes == null ? 15 : ya.difference(antes).inSeconds;
    await _guardar(charla: _uso.charla + (s < 0 || s > 60 ? 15 : max(5, s)));
  }

  // Analizador

  int get partidas => max(0, partidasAlDia - _uso.partidas.length);
  static String _huella(Partida p) => sha1.convert(utf8.encode('${p.inicial.fen} ${p.uci.join(' ')}')).toString().substring(0, 12);

  /// La que ya se está analizando no vuelve a contar, aunque se prueben otras jugadas en ella.
  Partida? _abierta;

  /// Pide analizar [p]. Verdadero si se puede; la primera vez del día gasta una.
  bool pedirAnalisis(Partida p) {
    if (sinTope || identical(p, _abierta)) return true;
    final u = _uso, h = _huella(p);
    if (!u.partidas.contains(h)) {
      if (u.partidas.length >= partidasAlDia) return false;
      _guardar(partidas: [...u.partidas, h]).ignore();
    }
    _abierta = p;
    return true;
  }

  // Partidas de otras webs

  int get traidas => max(0, traidasAlMes - _uso.traidas);

  /// Cuántas se pueden traer. Nulo: todas.
  int? get topeTraidas => sinTope ? null : traidas;
  Future<void> anotarTraidas(int n) async {
    if (!sinTope && n > 0) await _guardar(traidas: _uso.traidas + n);
  }

  @override
  void dispose() {
    _cuenta.removeListener(notifyListeners);
    super.dispose();
  }
}
