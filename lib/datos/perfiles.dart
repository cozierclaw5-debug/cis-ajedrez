import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as ruta;

/// Una persona de la casa. La 0 es quien instaló la app y conserva sus datos de siempre.
typedef Perfil = ({int id, String nombre});

/// Quién usa CIS en este dispositivo. Cada persona tiene su propia base: partidas, notas, progreso y ajustes.
class Perfiles {
  Perfiles(this._dir);
  final Directory _dir;
  static const maximo = 3;
  var lista = <Perfil>[(id: 0, nombre: '')];
  var actual = 0;

  File get _f => File(ruta.join(_dir.path, 'perfiles.json'));

  /// Nombre de la base de datos de un perfil.
  static String base(int id) => id == 0 ? 'cis' : 'cis-perfil-$id';

  Future<void> cargar() async {
    try {
      final d = jsonDecode(await _f.readAsString()) as Map<String, dynamic>;
      final l = [for (final x in (d['lista'] as List).cast<Map<String, dynamic>>()) (id: x['id'] as int, nombre: x['nombre'] as String)];
      if (l.any((p) => p.id == 0)) lista = l;
      if (lista.any((p) => p.id == d['actual'])) actual = d['actual'] as int;
    } on FileSystemException {
      // Todavía no hay más que una persona.
    } on FormatException {
      // Un archivo dañado no borra a nadie: las bases siguen en su sitio.
    } on TypeError {
      // Igual.
    }
  }

  Future<void> _guardar() async {
    final nuevo = File('${_f.path}.nuevo');
    await nuevo.writeAsString(jsonEncode({'actual': actual, 'lista': [for (final p in lista) {'id': p.id, 'nombre': p.nombre}]}), flush: true);
    await nuevo.rename(_f.path);
  }

  Future<void> crear(String nombre) async {
    if (lista.length >= maximo) return;
    var id = 1;
    // Un número cuya base ya exista no se reutiliza: sería abrir los datos de otra persona.
    while (lista.any((p) => p.id == id) || File(ruta.join(_dir.path, '${base(id)}.sqlite')).existsSync()) {
      id++;
    }
    lista = [...lista, (id: id, nombre: nombre)];
    await _guardar();
  }

  Future<void> nombrar(int id, String nombre) async {
    lista = [for (final p in lista) p.id == id ? (id: id, nombre: nombre) : p];
    await _guardar();
  }

  Future<void> elegir(int id) async {
    actual = id;
    await _guardar();
  }

  /// Borra a una persona y todos sus datos. Ni la principal ni la que está en uso.
  Future<void> borrar(int id) async {
    if (id == 0 || id == actual) return;
    lista = [for (final p in lista) if (p.id != id) p];
    await _guardar();
    for (final x in const ['', '-wal', '-shm', '-journal']) {
      final f = File(ruta.join(_dir.path, '${base(id)}.sqlite$x'));
      if (f.existsSync()) await f.delete();
    }
  }
}
