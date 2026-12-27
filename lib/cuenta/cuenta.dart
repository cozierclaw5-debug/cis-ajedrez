import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as ruta;

import '../idioma/idioma.dart';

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

/// La cuenta de la persona, su plan y los volúmenes que da.
///
/// Sin servidor (la versión personal) no hay cuentas y todo está abierto.
/// Se guarda aparte de la base para que la llave no entre en las copias de seguridad.
class Cuenta extends ChangeNotifier {
  Cuenta({this.servidor = const String.fromEnvironment('CIS_SERVIDOR'), this.gratis = const bool.fromEnvironment('CIS_GRATIS'), required this.carpeta, DateTime Function()? reloj}) : _ahora = reloj ?? DateTime.now;

  final String servidor;

  /// La app gratis que se reparte sin cuentas: solo el volumen I y sin nada de los planes.
  final bool gratis;

  /// Carpeta de datos de la app. Se pide solo si hay servidor.
  final Future<Directory> Function() carpeta;
  final DateTime Function() _ahora;
  late final Directory _dir;
  Map<String, dynamic> _d = {};
  var _faltan = false;

  bool get activa => servidor.isNotEmpty;

  /// Dentro de la app solo va el volumen I.
  bool get soloVolumen1 => activa || gratis;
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
  bool get todoAbierto => !soloVolumen1 || oro;

  /// Cuántos libros en PDF puede imprimir ya.
  int get libros => oro ? (_d['libros'] as List? ?? const []).length : 0;

  /// Volúmenes que se pueden abrir ahora. Nulo: todos.
  Set<int>? get volumenes => !soloVolumen1 ? null : (plata && bajados ? const {1, 2, 3, 4} : const {1});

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
      for (final k in const ['usuario', 'correo', 'plan', 'periodo', 'hasta', 'termina', 'pagoPendiente', 'libros']) k: ?r[k],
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
      if (!RegExp(r'^[a-z0-9-]+\.(?:json|pdf|txt)$').hasMatch(nombre)) throw const ErrorCuenta('El servidor respondió algo que CIS no entiende.');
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

  /// Dirección para el navegador, ya con la sesión abierta. Vale una vez y dos minutos.
  Future<Uri> enlaceCuenta({bool planes = false}) async => Uri.parse('${(await _pedir('POST', 'enlace', const {}))['url']}${planes ? '&a=planes' : ''}');
  Uri pagina(String p) => Uri.parse('$servidor/${ingles ? 'en/' : ''}$p');

  /// Los capítulos bajados se conservan, cerrados, por si vuelve a entrar.
  Future<void> _olvidar() => _guardar({'volumenes': ?_d['volumenes']});

  Future<void> salir() async {
    try {
      await _pedir('POST', 'salir', const {});
    } on ErrorCuenta {
      // Sin conexión también se puede salir: la llave se borra de aquí y vence sola.
    }
    await _olvidar();
  }
}
