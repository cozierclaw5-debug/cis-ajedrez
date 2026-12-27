import 'package:flutter/services.dart';

/// Evita que el celular apague la pantalla mientras la cámara o el video trabajan. Solo Android.
void mantenerDespierta(bool si) => const MethodChannel('cis/pantalla').invokeMethod<void>('despierta', si).catchError((_) {});
