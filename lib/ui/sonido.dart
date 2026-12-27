import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as ruta;

import '../datos/preferencias.dart';

/// Las tres opciones de cada efecto; en la preferencia, 0 es «Sin sonido».
const nombresSonido = ['Sin sonido', 'Madera cálida', 'Retro de 8 bits', 'Campanitas'];

String claveSonido(Efecto e) => 'sonido.${e.name}';

/// Opción elegida, de 0 a 3. Por defecto, campanitas.
int sonidoDe(Preferencias p, Efecto e) => switch (int.tryParse(p.leer(claveSonido(e)) ?? '')) {
  final int n when n >= 0 && n < nombresSonido.length => n,
  _ => 3,
};

/// Sonidos cortos sin paquetes: SoundPool en Android y un programa del sistema en el escritorio.
/// Si algo falta, hay silencio, nunca un error.
abstract final class Sonido {
  static const _canal = MethodChannel('cis/sonido');

  /// Las pruebas lo sustituyen para saber qué habría sonado.
  static void Function(String recurso) salida = _reproducir;

  static String recurso(Efecto e, int opcion) => 'assets/sonidos/${e.name}_$opcion.ogg';

  /// Si [e] debe sonar: interruptor general, el del efecto y la opción elegida.
  static bool suena(Preferencias p, Efecto e) => p.sonidos && p.anima(e) && sonidoDe(p, e) > 0;

  /// Toca el primero de [efectos] que esté activo: uno solo por jugada.
  static void tocar(Preferencias p, Iterable<Efecto> efectos) {
    final e = efectos.where((e) => suena(p, e)).firstOrNull;
    if (e != null) salida(recurso(e, sonidoDe(p, e)));
  }

  static bool _preparado = false;

  /// Carga los sonidos elegidos para que el primero no llegue tarde.
  static void preparar(Preferencias p) {
    if (_preparado || !Platform.isAndroid) return;
    _preparado = true;
    unawaited(_android('preparar', [for (final e in Efecto.values) if (suena(p, e)) recurso(e, sonidoDe(p, e))]));
  }

  static void _reproducir(String recurso) {
    if (Platform.isAndroid) {
      unawaited(_android('tocar', recurso));
    } else if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      unawaited(_escritorio(recurso));
    }
  }

  static Future<void> _android(String metodo, Object datos) async {
    try {
      await _canal.invokeMethod<void>(metodo, datos);
    } on PlatformException {
      // Sin sonido.
    } on MissingPluginException {
      // Sin sonido.
    }
  }

  /// Programas de Linux que saben leer OGG, por orden de preferencia.
  static final _programas = [
    ('pw-play', (String f) => [f]),
    ('paplay', (String f) => [f]),
    ('ffplay', (String f) => ['-nodisp', '-autoexit', '-loglevel', 'quiet', f]),
  ];

  /// PlaySound de Windows, sin abrir ningún otro programa. Toca el archivo y sigue.
  static final _playSound = DynamicLibrary.open('winmm.dll').lookupFunction<Int32 Function(Pointer<Utf16>, IntPtr, Uint32), int Function(Pointer<Utf16>, int, int)>('PlaySoundW');

  static void _windows(String recurso) {
    final nombre = recurso.split('/').last.replaceFirst('.ogg', '.wav');
    final f = ruta.join(ruta.dirname(Platform.resolvedExecutable), 'data', 'sonidos', nombre);
    if (!File(f).existsSync()) return;
    final texto = f.toNativeUtf16();
    // En segundo plano, desde un archivo y sin el pitido del sistema si falla. Windows lee el nombre antes de volver.
    _playSound(texto, 0, 0x0001 | 0x00020000 | 0x0002);
    calloc.free(texto);
  }

  static Future<void> _escritorio(String recurso) async {
    if (Platform.isWindows) return _windows(recurso);
    final f = ruta.joinAll([ruta.dirname(Platform.resolvedExecutable), 'data', 'flutter_assets', ...recurso.split('/')]);
    if (!File(f).existsSync()) return;
    while (_programas.isNotEmpty) {
      final (programa, argumentos) = _programas.first;
      try {
        final p = await Process.start(programa, argumentos(f));
        unawaited(p.stdout.drain<void>());
        unawaited(p.stderr.drain<void>());
        return;
      } on ProcessException {
        _programas.remove((programa, argumentos)); // No está instalado: se prueba el siguiente.
      }
    }
  }
}
