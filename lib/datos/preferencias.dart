import 'package:flutter/foundation.dart';

import 'base.dart';
import '../idioma/idioma.dart';

/// Aspecto de la app: colores y fondo.
enum Estilo {
  siames('Siamés'),
  atardecer('Atardecer'),
  bosque('Bosque cálido');

  const Estilo(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

enum EstiloTablero {
  siames('Siamés pixelado'),
  atardecer('Atardecer pixelado'),
  bosque('Bosque pixelado'),
  libro('El de los libros');

  const EstiloTablero(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

enum Luz {
  dia('Día'),
  noche('Noche cálida'),
  sistema('Como el dispositivo');

  const Luz(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

/// Animaciones que se pueden apagar por separado. La clave también nombra su sonido.
enum Efecto {
  lluvia('Armar el tablero'),
  movimiento('Mover una pieza'),
  captura('Captura'),
  jaque('Jaque'),
  mate('Jaque mate'),
  enroque('Enroque'),
  coronacion('Coronación'),
  tablas('Tablas'),
  acierto('Acierto'),
  error('Error'),
  dia('Pintar el día');

  const Efecto(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

/// Gesto con el que se dibuja en el tablero. Con el botón derecho del ratón se dibuja siempre.
enum ModoDibujo {
  boton('Con el lápiz', 'Toque el lápiz y arrastre un dedo. Mientras está encendido, las piezas no se mueven.'),
  mantener('Mantener pulsado', 'Deje el dedo quieto un momento y arrástrelo sin levantarlo.'),
  dosDedos('Con dos dedos', 'Apoye un dedo en el tablero y dibuje con otro.'),
  unColor('Dos dedos, un color', 'Apoye un dedo y dibuje con otro, siempre con su color.');

  const ModoDibujo(this._texto, this._ayuda);
  final String _texto, _ayuda;
  String get texto => tr(_texto);
  String get ayuda => tr(_ayuda);
  bool get dosDedosALaVez => this == dosDedos || this == unColor;
}

/// Colores para dibujar, con lo que suele marcar cada uno.
enum ColoresDibujo {
  clasicos('Clásicos', [('Verde, mi plan', 0xff3f9142), ('Rojo, peligro', 0xffc0392b), ('Azul, otra idea', 0xff2f6fc4), ('Amarillo, casilla clave', 0xffe6a400)]),
  calidos('Cálidos', [('Granate, mi plan', 0xff7b3f32), ('Naranja, peligro', 0xffd98a3d), ('Azul, otra idea', 0xff4f86be), ('Oliva, casilla clave', 0xff7e9a4f)]),
  distinguir('Fáciles de distinguir', [('Azul, mi plan', 0xff0072b2), ('Naranja, peligro', 0xffd55e00), ('Negro, otra idea', 0xff000000), ('Amarillo, casilla clave', 0xfff0e442)]);

  const ColoresDibujo(this._texto, this.colores);
  final String _texto;
  String get texto => tr(_texto);
  final List<(String, int)> colores;
}

/// Lo que queda al marcar una sola casilla.
enum MarcaDibujo {
  circulo('Un círculo'),
  casilla('La casilla entera');

  const MarcaDibujo(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

/// Ajustes de la persona. Se guardan en la base y entran en la copia de seguridad.
class Preferencias extends ChangeNotifier {
  Preferencias(this.db);
  final Base db;
  final _v = <String, String>{};

  Future<void> cargar() async {
    final l = await db.select(db.preferences).get();
    _v
      ..clear()
      ..addAll({for (final x in l) x.key: x.value});
    notifyListeners();
  }

  String? leer(String clave) => _v[clave];
  bool si(String clave, {bool defecto = false}) => switch (_v[clave]) {
    null => defecto,
    final s => s == '1',
  };

  /// Cambia el valor enseguida y lo guarda. Nulo lo borra.
  Future<void> poner(String clave, String? valor) async {
    if (_v[clave] == valor) return;
    valor == null ? _v.remove(clave) : _v[clave] = valor;
    notifyListeners();
    if (valor == null) {
      await (db.delete(db.preferences)..where((t) => t.key.equals(clave))).go();
    } else {
      await db.into(db.preferences).insertOnConflictUpdate(PreferencesCompanion.insert(key: clave, value: valor));
    }
  }

  Future<void> ponerSi(String clave, bool v) => poner(clave, v ? '1' : '0');

  T _de<T extends Enum>(List<T> l, String clave) => l.where((x) => x.name == _v[clave]).firstOrNull ?? l.first;
  Estilo get estilo => _de(Estilo.values, 'estilo');
  EstiloTablero get tablero => _de(EstiloTablero.values, 'tablero');
  Luz get luz => _de(Luz.values, 'luz');
  ModoDibujo get modoDibujo => _de(ModoDibujo.values, 'dibujo.modo');
  ColoresDibujo get coloresDibujo => _de(ColoresDibujo.values, 'dibujo.colores');
  MarcaDibujo get marcaDibujo => _de(MarcaDibujo.values, 'dibujo.marca');

  /// Color propio de [ModoDibujo.unColor].
  int get colorDibujo => int.tryParse(_v['dibujo.color'] ?? '') ?? 0xff3f78b5;
  bool anima(Efecto e) => si('animacion.${e.name}', defecto: true);
  bool get sonidos => si('sonidos', defecto: true);

  /// Nombre con el que Nieve saluda. Vacío si no lo ha dicho.
  String get nombre => _v['nombre'] ?? '';
  String get chesscom => _v['chesscom'] ?? '';
}
