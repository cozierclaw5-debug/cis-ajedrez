import '../idioma/idioma.dart';
import 'dart:convert';

import '../ajedrez/sesion.dart';
import '../datos/preferencias.dart';
import 'camino.dart';
import 'entreno.dart';
import 'libro.dart';

/// Algo que merece un certificado.
class Meta {
  const Meta(this.id, this._titulo, this.dibujo, this.cumplida);
  final String id;
  final String Function() _titulo;
  String get titulo => _titulo();

  /// Dibujo dentro de assets/pixel.
  final String dibujo;
  final bool Function(Entreno) cumplida;
}

String _capitulo(String c) => trf('Capítulo {0} del volumen {1}', [int.parse(c.substring(4)), romanos[int.parse(c[1])]]);

/// De menos a más dentro de cada grupo. Cuando se cumplen varias a la vez se enseña la última.
final metas = [
  for (final n in const [50, 100, 250, 500, 1000]) Meta('ejercicios/$n', () => trf('{0} ejercicios aprobados', [n]), 'iconos/entrenar', (e) => e.resumen.cuantos(Estado.aprobado) >= n),
  for (final r in Rango.values.skip(1)) Meta('pieza/${r.name}', () => trf('{0} días de práctica: ya es {1}', [r.dias, r.texto.toLowerCase()]), 'rango/oro_${r.letra}', (e) => e.dias.length >= r.dias),
  for (final c in {for (final p in camino) p.capitulo}) Meta('capitulo/$c', () => trf('{0} del Camino', [_capitulo(c)]), 'iconos/libros', (e) => camino.where((p) => p.capitulo == c).every((p) => e.superadas.contains(p.id))),
  for (final n in const [1000, 1200, 1400, 1600, 1800, 2000]) Meta('valoracion/$n', () => trf('Valoración de {0}', [n]), 'rango/${Material.de(n).name}_k', (e) => (e.valoracion ?? 0) >= n),
];

class Certificado {
  const Certificado(this.meta, this.fecha, this.nivel);
  final Meta meta;
  final DateTime fecha;

  /// Valoración o pieza que tenía ese día.
  final String nivel;
}

/// Lo que se puede decir del nivel sin inventar nada: la valoración de Chess.com o, sin ella, la pieza.
String nivelDe(Entreno e) => _traducido(_nivelGuardado(e));

/// Se guarda siempre en español y se traduce al leerlo, así cambia con el idioma.
String _nivelGuardado(Entreno e) => e.valoracion == null ? 'Su pieza: ${e.rango.enEspanol.toLowerCase()} de ${e.material.enEspanol}' : 'Valoración en Chess.com: ${e.valoracion}';

String _traducido(String n) {
  if (!ingles) return n;
  if (RegExp(r'^Su pieza: (\S+) de (\S+)$').firstMatch(n) case final m?) return trf('Su pieza: {0} de {1}', [tr(m[1]!), tr(m[2]!)]);
  if (RegExp(r'^Valoración en Chess\.com: (\d+)$').firstMatch(n) case final m?) return trf('Valoración en Chess.com: {0}', [m[1]]);
  return n;
}

const _clave = 'certificados';

Map<String, dynamic> _leer(Preferencias p) {
  try {
    return jsonDecode(p.leer(_clave) ?? '{}') as Map<String, dynamic>;
  } catch (_) {
    return {};
  }
}

/// Los ya entregados, del más reciente al más antiguo.
List<Certificado> certificados(Preferencias p) {
  final j = _leer(p);
  return [
    for (final m in metas.reversed)
      if (j[m.id] case {'fecha': final String f, 'nivel': final String n}) Certificado(m, DateTime.parse(f), _traducido(n)),
  ]..sort((a, b) => b.fecha.compareTo(a.fecha));
}

/// Metas cumplidas que todavía no tienen certificado.
List<Meta> porEntregar(Entreno e, Preferencias p) {
  final j = _leer(p);
  return [
    for (final m in metas)
      if (!j.containsKey(m.id) && m.cumplida(e)) m,
  ];
}

Future<void> entregar(List<Meta> l, Entreno e, Preferencias p) =>
    p.poner(_clave, jsonEncode({..._leer(p), for (final m in l) m.id: {'fecha': e.hoy.toIso8601String(), 'nivel': _nivelGuardado(e)}}));
