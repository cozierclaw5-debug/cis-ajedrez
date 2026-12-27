import 'package:material_ui/material_ui.dart';

import 'pantallas/armazon.dart';

/// Maneja la app desde cualquier sitio, también por voz: cambia de sección y abre pantallas.
class Mando extends ChangeNotifier {
  final navegador = GlobalKey<NavigatorState>();
  var _seccion = Seccion.inicio;
  Seccion get seccion => _seccion;

  /// Vuelve a la pantalla principal y muestra [s].
  void ir(Seccion s) {
    navegador.currentState?.popUntil((r) => r.isFirst);
    _seccion = s;
    notifyListeners();
  }

  /// Contexto con acceso a [Ambito] y al navegador, para abrir pantallas y diálogos.
  BuildContext? get contexto => navegador.currentContext;

  Future<T?> abrir<T>(Widget pantalla) async => navegador.currentState?.push<T>(MaterialPageRoute<T>(builder: (_) => pantalla));
}

