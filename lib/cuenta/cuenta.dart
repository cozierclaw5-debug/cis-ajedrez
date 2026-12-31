import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as ruta;

import '../idioma/idioma.dart';
import 'tienda.dart';

/// Error que la persona puede leer.
class ErrorCuenta implements Exception {
  const ErrorCuenta(this._motivo, [this.estado = 0]);
  final String _motivo;

  /// Los avisos del servidor ya llegan en el idioma de la app.
  String get motivo => tr(_motivo);

  /// Respuesta del servidor. Cero si no hubo conexión.
  final int estado;
  @override
  String toString() => motivo;
}

/// Días que el plan sigue abierto sin conexión después de su fecha.
const graciaSinConexion = Duration(days: 7);

/// Días que una clave de la tienda vale sin volver a preguntar, antes de la gracia.
const sinPreguntar = Duration(days: 23);

/// Nombres de archivo que se aceptan de fuera.
final _nombre = RegExp(r'^[a-z0-9-]+\.(?:json|pdf|txt)$');

/// La cuenta de la persona, su plan y los volúmenes que da.
///
/// Sin servidor ni tienda (la versión personal) no hay cuentas y todo está abierto.
/// Con [tienda], la versión de clientes, la llave es la clave de Gumroad y los volúmenes llegan en un archivo.
/// Se guarda aparte de la base para que la llave no entre en las copias de seguridad.
class Cuenta extends ChangeNotifier {
  Cuenta({this.servidor = const String.fromEnvironment('CIS_SERVIDOR'), this.tienda = Tienda.deLaApp, required this.carpeta, DateTime Function()? reloj}) : _ahora = reloj ?? DateTime.now;

  final String servidor;
  final Tienda? tienda;

  /// Carpeta de datos de la app. Se pide solo si hay servidor.
  final Future<Directory> Function() carpeta;
  final DateTime Function() _ahora;
  late final Directory _dir;
  Map<String, dynamic> _d = {};
  var _faltan = false;

  bool get activa => servidor.isNotEmpty || tienda != null;
  bool get dentro => _d['llave'] != null;
  String get usuario => _d['usuario'] as String? ?? '';
  String get correo => _d['correo'] as String? ?? '';
  String get periodo => _d['periodo'] as String? ?? 'mes';
  bool get pagoPendiente => _d['pagoPendiente'] == true;
  DateTime? _fecha(String k) => _d[k] is int ? DateTime.fromMillisecondsSinceEpoch(_d[k] as int) : null;
  DateTime? get hasta => _fecha('hasta');

  /// Cancelación ya pedida: cuándo acaba el plan.
  DateTime? get termina => _fecha('termina');

  bool get _vigente => dentro && (hasta?.add(graciaSinConexion).isAfter(_ahora()) ?? false);

  /// Tiene los volúmenes II a IV: con el Caballo de plata o con la Dama de oro.
  bool get plata => _vigente && const {'plata', 'oro'}.contains(_d['plan']);

  /// Tiene la Dama de oro. En la versión personal, sin cuentas, use [todoAbierto].
  bool get oro => _vigente && _d['plan'] == 'oro';

  /// Para las funciones del plan más alto: abiertas en la versión personal y con la Dama de oro.
  bool get todoAbierto => !activa || oro;

  /// Cuántos libros en PDF puede imprimir ya.
  int get libros => oro ? (_d['libros'] as List? ?? const []).length : 0;

  /// La novedad más reciente que la persona aún no ha cerrado. El servidor las da antes a la Dama de oro.
  ({String id, String titulo, String texto})? get novedad {
    if (!dentro) return null;
    for (final x in (_d['novedades'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      if (!(_d['vistas'] as List? ?? const []).contains(x['id'])) return (id: x['id'] as String, titulo: x['titulo'] as String, texto: x['texto'] as String);
    }
    return null;
  }

  Future<void> cerrarNovedad(String id) => _guardar({..._d, 'vistas': [...?_d['vistas'] as List?, id]});

  /// Volúmenes que se pueden abrir ahora. Nulo: todos.
  Set<int>? get volumenes => !activa ? null : (plata && bajados ? const {1, 2, 3, 4} : const {1});

  /// Los volúmenes de pago están enteros en el dispositivo.
  bool get bajados => activa && _d['volumenes'] != null && !_faltan;
  File archivo(String nombre) => File(ruta.join(_dir.path, 'volumenes', nombre));
  String? rutaBajada(String fileUri) {
    final n = ruta.posix.basename(fileUri);
    return (_d['volumenes'] as Map? ?? const {}).containsKey(n) ? archivo(n).path : null;
  }

  List<String> get capitulosBajados => [for (final n in (_d['volumenes'] as Map? ?? const {}).keys.cast<String>()) if (n.endsWith('.json')) n]..sort();

  Future<void> cargar() async {
    if (!activa) return;
    _dir = await carpeta();
    try {
      _d = jsonDecode(await File(ruta.join(_dir.path, 'cuenta.json')).readAsString()) as Map<String, dynamic>;
    } on FileSystemException {
      _d = {};
    } on FormatException {
      _d = {};
    }
    _faltan = (_d['volumenes'] as Map? ?? const {}).keys.any((n) => !archivo(n as String).existsSync());
  }

  Future<void> _guardar(Map<String, dynamic> d) async {
    final f = File(ruta.join(_dir.path, 'cuenta.json')), nuevo = File('${f.path}.nuevo');
    await nuevo.writeAsString(jsonEncode(d), flush: true);
    await nuevo.rename(f.path);
    _d = d;
    notifyListeners();
  }

  Future<HttpClientResponse> _abrir(HttpClient c, String metodo, String camino, Object? datos) async {
    final p = await c.openUrl(metodo, Uri.parse('$servidor/api/$camino'));
    p.followRedirects = false;
    if (ingles) p.headers.set('x-cis-idioma', 'en');
    if (_d['llave'] case final String l) p.headers.set(HttpHeaders.authorizationHeader, 'Bearer $l');
    if (datos != null) {
      p.headers.contentType = ContentType.json;
      p.add(utf8.encode(jsonEncode(datos)));
    }
    return p.close();
  }

  Future<T> _conectar<T>(Future<T> Function(HttpClient) f, {Duration espera = const Duration(seconds: 30)}) async {
    final c = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      ..userAgent = 'CIS-Ajedrez';
    try {
      return await f(c).timeout(espera);
    } on TimeoutException {
      throw const ErrorCuenta('La conexión va muy lenta. Vuelva a probar.');
    } on SocketException {
      throw const ErrorCuenta('No hay conexión. Lo que ya tiene en el dispositivo sigue funcionando.');
    } on IOException {
      throw const ErrorCuenta('Se cortó la conexión. Vuelva a probar.');
    } finally {
      c.close(force: true);
    }
  }

  Future<Map<String, dynamic>> _pedir(String metodo, String camino, [Object? datos]) => _conectar((c) async {
    final r = await _abrir(c, metodo, camino, datos);
    Map<String, dynamic> j;
    try {
      j = jsonDecode(await utf8.decodeStream(r)) as Map<String, dynamic>;
    } on FormatException {
      j = const {};
    }
    if (r.statusCode != 200) throw ErrorCuenta(j['error'] as String? ?? 'Algo falló. Pruebe dentro de unos minutos.', r.statusCode);
    return j;
  });

  /// Con [usuario] crea la cuenta; sin él, entra en una que ya existe.
  Future<void> pedirCodigo(String correo, {String? usuario, bool edad = false, bool acepta = false}) =>
      _pedir('POST', 'codigo', {'correo': correo, if (usuario != null) ...{'usuario': usuario, 'edad': edad, 'acepta': acepta}});

  Future<void> entrar(String correo, String codigo) async {
    final r = await _pedir('POST', 'entrar', {'correo': correo, 'codigo': codigo, 'app': true});
    await _guardar({..._d, 'llave': r['llave']});
    await actualizar();
  }

  /// Pregunta al servidor qué plan hay. Sin conexión no cambia nada.
  Future<void> actualizar() async {
    if (!dentro) return;
    if (tienda != null) return _comprobar();
    final Map<String, dynamic> r;
    try {
      r = await _pedir('GET', 'yo');
    } on ErrorCuenta catch (e) {
      if (e.estado == 401) await _olvidar();
      rethrow;
    }
    await _guardar({
      'llave': _d['llave'],
      'volumenes': ?_d['volumenes'],
      for (final k in const ['usuario', 'correo', 'plan', 'periodo', 'hasta', 'termina', 'pagoPendiente', 'libros', 'novedades']) k: ?r[k],
      'vistas': ?_d['vistas'],
    });
  }

  /// Baja los volúmenes que falten. [avance] va de 0 a 1. Si se corta, sigue después donde estaba.
  Future<void> bajar(void Function(double) avance) async {
    final r = await _pedir('GET', 'volumenes');
    final l = (r['archivos'] as List).cast<Map<String, dynamic>>();
    await Directory(ruta.join(_dir.path, 'volumenes')).create(recursive: true);
    final total = l.fold(0, (s, x) => s + (x['bytes'] as int));
    var van = 0;
    for (final x in l) {
      final nombre = x['nombre'] as String, suma = x['sha256'] as String, f = archivo(nombre);
      if (!_nombre.hasMatch(nombre)) throw const ErrorCuenta('El servidor respondió algo que CIS no entiende.');
      if (!f.existsSync() || sha256.convert(await f.readAsBytes()).toString() != suma) {
        final b = await _conectar(espera: const Duration(minutes: 5), (c) async {
          final r = await _abrir(c, 'GET', 'volumenes/$nombre', null);
          if (r.statusCode != 200) throw ErrorCuenta('No se pudo bajar un capítulo. Vuelva a probar.', r.statusCode);
          final s = BytesBuilder(copy: false);
          await r.forEach(s.add);
          return s.takeBytes();
        });
        if (sha256.convert(b).toString() != suma) throw const ErrorCuenta('Un capítulo llegó dañado. Vuelva a probar.');
        final nuevo = File('${f.path}.nuevo');
        await nuevo.writeAsBytes(b, flush: true);
        await nuevo.rename(f.path);
      }
      van += x['bytes'] as int;
      avance(van / total);
    }
    _faltan = false;
    await _guardar({..._d, 'volumenes': {for (final x in l) x['nombre'] as String: x['sha256']}});
  }

  // Tienda: una clave por compra

  /// Dispositivos e instalaciones que admite una clave. En Gumroad se puede volver a cero.
  static const usosPorClave = 10;

  /// Lo que Gumroad sabe de la clave en un producto. Nulo si no es de ese producto.
  Future<Map<String, dynamic>?> _preguntar(Producto p, String clave, {bool contar = false}) => _conectar((c) async {
    final q = await c.postUrl(Uri.parse('${tienda!.api}/licenses/verify'));
    q.headers.contentType = ContentType('application', 'x-www-form-urlencoded', charset: 'utf-8');
    q.write(Uri(queryParameters: {'product_id': p.id, 'license_key': clave, 'increment_uses_count': '$contar'}).query);
    final r = await q.close();
    Object? j;
    try {
      j = jsonDecode(await utf8.decodeStream(r));
    } on FormatException {
      j = null;
    }
    // Solo un «no» claro de Gumroad quita el plan. Un fallo suyo no.
    if (r.statusCode == 404 && j is Map && j['success'] == false) return null;
    if (r.statusCode != 200 || j is! Map<String, dynamic> || j['success'] != true || j['purchase'] is! Map) throw const ErrorCuenta('Gumroad no responde bien. Pruebe dentro de unos minutos.', 502);
    return j;
  });

  /// Cuándo acaba lo comprado: nulo si sigue. Lanza un error si ya acabó.
  DateTime? _fin(Map<dynamic, dynamic> compra) {
    if (compra['refunded'] == true || compra['chargebacked'] == true || compra['disputed'] == true && compra['dispute_won'] != true) throw const ErrorCuenta('Esa compra se devolvió, así que su clave ya no abre el plan.', 410);
    DateTime? fin;
    for (final k in const ['subscription_ended_at', 'subscription_cancelled_at', 'subscription_failed_at']) {
      final f = DateTime.tryParse('${compra[k] ?? ''}');
      if (f != null && (fin == null || f.isBefore(fin))) fin = f;
    }
    if (fin != null && !fin.isAfter(_ahora())) throw const ErrorCuenta('La suscripción de esa clave terminó. Renuévela en Gumroad y vuelva a probar.', 410);
    return fin;
  }

  Future<void> _anotar(String clave, String plan, Map<dynamic, dynamic> compra) async {
    final fin = _fin(compra), limite = _ahora().add(sinPreguntar);
    await _guardar({
      'llave': clave,
      'plan': plan,
      'periodo': '${compra['recurrence']}'.startsWith('year') ? 'anio' : 'mes',
      // [_vigente] suma la gracia: una clave cancelada no debe durar más que lo pagado.
      'hasta': (fin == null || limite.isBefore(fin) ? limite : fin.subtract(graciaSinConexion)).millisecondsSinceEpoch,
      'termina': ?fin?.millisecondsSinceEpoch,
      'volumenes': ?_d['volumenes'],
      'vistas': ?_d['vistas'],
    });
  }

  /// Abre el plan de una clave recién comprada.
  Future<void> activar(String texto) async {
    final clave = texto.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{4,}(-[A-Z0-9]{4,})+$').hasMatch(clave)) throw const ErrorCuenta('Eso no parece una clave. Cópiela entera desde Gumroad, con sus guiones.', 400);
    for (final MapEntry(key: plan, value: p) in tienda!.productos.entries) {
      final r = await _preguntar(p, clave);
      if (r == null) continue;
      _fin(r['purchase'] as Map);
      if (_d['llave'] != clave) {
        if ((r['uses'] as num? ?? 0) >= usosPorClave) throw const ErrorCuenta('Esa clave ya se usó en demasiados dispositivos. Escríbanos y lo arreglamos.', 403);
        await _preguntar(p, clave, contar: true);
      }
      return _anotar(clave, plan, r['purchase'] as Map);
    }
    throw const ErrorCuenta('Gumroad no reconoce esa clave. Revise que esté completa.', 404);
  }

  Future<void> _comprobar() async {
    final clave = _d['llave'] as String, plan = _d['plan'] as String? ?? '';
    final p = tienda!.productos[plan];
    if (p == null) return;
    final r = await _preguntar(p, clave);
    if (r == null) {
      await _olvidar();
      throw const ErrorCuenta('Gumroad ya no reconoce su clave.', 404);
    }
    try {
      await _anotar(clave, plan, r['purchase'] as Map);
    } on ErrorCuenta {
      await _olvidar();
      rethrow;
    }
  }

  /// Guarda los volúmenes II a IV del archivo que entrega Gumroad. Comprueba cada capítulo antes de aceptar nada.
  Future<void> abrirArchivo(File f) async {
    if (!plata) throw const ErrorCuenta('Active antes su clave.', 403);
    const malo = ErrorCuenta('Ese no es el archivo de los volúmenes, o se descargó a medias. Descárguelo otra vez desde Gumroad.', 422);
    final Map<String, String> sumas;
    final Archive zip;
    final entrada = InputFileStream(f.path);
    try {
      try {
        zip = ZipDecoder().decodeStream(entrada);
        final j = jsonDecode(utf8.decode(zip.findFile('indice.json')!.readBytes()!)) as Map<String, dynamic>;
        sumas = {for (final x in (j['archivos'] as List).cast<Map<String, dynamic>>()) x['nombre'] as String: x['sha256'] as String};
      } catch (_) {
        throw malo;
      }
      if (sumas.isEmpty || sumas.keys.any((n) => !_nombre.hasMatch(n))) throw malo;
      final dir = await Directory(ruta.join(_dir.path, 'volumenes')).create(recursive: true);
      for (final MapEntry(key: n, value: suma) in sumas.entries) {
        final Uint8List? b;
        try {
          b = zip.findFile(n)?.readBytes();
        } catch (_) {
          throw malo;
        }
        if (b == null || sha256.convert(b).toString() != suma) throw malo;
        final nuevo = File(ruta.join(dir.path, '$n.nuevo'));
        await nuevo.writeAsBytes(b, flush: true);
        await nuevo.rename(archivo(n).path);
      }
    } finally {
      await entrada.close();
    }
    _faltan = false;
    await _guardar({..._d, 'volumenes': sumas});
  }

  /// Dirección para el navegador, ya con la sesión abierta. Vale una vez y dos minutos.
  Future<Uri> enlaceCuenta({bool planes = false}) async => Uri.parse('${(await _pedir('POST', 'enlace', const {}))['url']}${planes ? '&a=planes' : ''}');
  Uri pagina(String p) => Uri.parse(tienda != null ? '$codigoClientes/blob/main/legal/$p.md' : '$servidor/${ingles ? 'en/' : ''}$p');

  /// Los capítulos bajados se conservan, cerrados, por si vuelve a entrar.
  Future<void> _olvidar() => _guardar({'volumenes': ?_d['volumenes']});

  Future<void> salir() async {
    if (tienda != null) return _olvidar();
    try {
      await _pedir('POST', 'salir', const {});
    } on ErrorCuenta {
      // Sin conexión también se puede salir: la llave se borra de aquí y vence sola.
    }
    await _olvidar();
  }
}
