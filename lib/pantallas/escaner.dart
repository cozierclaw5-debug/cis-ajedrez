import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../cuenta/cuenta.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import 'cuenta.dart';
import 'foto.dart';
import 'tablero_real.dart';
import 'video.dart';

/// La versión de venta se compiló con el lector entrenado por nosotros. El otro se entrenó en parte con fotos de uso no comercial y no se vende.
const lectorPropio = bool.fromEnvironment('CIS_LECTOR_PROPIO');

/// En la versión personal, siempre. En la de venta, solo si lleva el lector propio.
bool hayEscaner(Cuenta c) => Platform.isAndroid && !c.gratis && (!c.activa || lectorPropio);

const avisoPrueba =
    'El escáner está en desarrollo. Puede confundir piezas o no encontrar el tablero, sobre todo con poca luz: revise la posición antes de fiarse de ella. Puede cambiar o dejar de estar mientras lo mejoramos. No tiene límite de uso, y todo ocurre en su teléfono.';

/// La foto, el tablero real y el video. En la versión de venta son una función de prueba de la Dama de oro.
class FilasEscaner extends StatelessWidget {
  const FilasEscaner({super.key});

  Future<void> _abrir(BuildContext context, Widget pantalla) async {
    final c = Ambito.cuenta(context), prefs = Ambito.prefs(context);
    if (!c.todoAbierto) return abrirCuenta(context);
    if (c.activa && !prefs.si('escaner.avisado')) {
      final si = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          scrollable: true,
          icon: const Icon(Icons.science_outlined, size: 40),
          title: Text(tr('Función de prueba')),
          content: Text(tr(avisoPrueba)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(tr('Volver'))),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(tr('Entiendo'))),
          ],
        ),
      );
      if (si != true) return;
      await prefs.ponerSi('escaner.avisado', true);
    }
    if (context.mounted) await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    final c = Ambito.cuenta(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        String sub(String s) => '${c.activa ? '${tr('En prueba')}. ' : ''}${tr(s)}${c.todoAbierto ? '' : tr('. Está en la Dama de oro')}';
        return Column(
          children: [
            Fila(tr('Foto del tablero'), sub: sub('Haga una foto y vea qué jugar. Solo para estudiar'), icono: Icons.photo_camera_outlined, alPulsar: () => _abrir(context, const PantallaFoto())),
            Fila(tr('Jugar en su tablero'), sub: sub('La cámara lee sus jugadas y Nieve responde'), icono: Icons.videocam_outlined, alPulsar: () => _abrir(context, const PantallaTableroReal())),
            Fila(tr('Video de su partida'), sub: sub('La app anota las jugadas y Nieve las repasa'), icono: Icons.video_file_outlined, alPulsar: () => _abrir(context, const PantallaVideo())),
          ],
        );
      },
    );
  }
}
