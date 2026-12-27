import 'dart:async';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ajedrez/partida.dart';
import '../camara/lector.dart';
import '../camara/pantalla_despierta.dart';
import '../camara/rastreo.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import 'analizar.dart';
import 'camara.dart';

const _canal = MethodChannel('cis/video');

/// Un video del tablero → las jugadas → el analizador, donde Nieve las explica sin cambiarlas.
class PantallaVideo extends StatefulWidget {
  const PantallaVideo({super.key});
  @override
  State<PantallaVideo> createState() => _PantallaVideoState();
}

class _PantallaVideoState extends State<PantallaVideo> {
  var _leyendo = false, _parar = false, _terminado = false;
  var _momento = Duration.zero, _duracion = Duration.zero;
  var _vistos = 0;
  Partida? _partida;
  Desajuste? _desajuste;
  String? _aviso;

  @override
  void dispose() {
    _parar = true;
    super.dispose();
  }

  static String _reloj(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  Future<ui.Image?> _cuadro(Duration d) async {
    final m = await _canal.invokeMapMethod<String, Object>('cuadro', {'ms': d.inMilliseconds});
    if (m == null) return null;
    final lista = Completer<ui.Image>();
    ui.decodeImageFromPixels(m['rgba']! as Uint8List, m['ancho']! as int, m['alto']! as int, ui.PixelFormat.rgba8888, lista.complete);
    return lista.future;
  }

  Future<void> _elegir() async {
    ModeloTflite? modelo;
    Rastreador? r;
    try {
      final ruta = (await FilePicker.pickFile(type: FileType.video))?.path;
      if (ruta == null || !mounted) return;
      setState(() {
        _leyendo = true;
        _parar = _terminado = false;
        _momento = Duration.zero;
        _partida = null;
        _desajuste = null;
        _aviso = null;
        _vistos = 0;
      });
      _duracion = Duration(milliseconds: await _canal.invokeMethod<int>('abrir', {'ruta': ruta}) ?? 0);
      mantenerDespierta(true);
      modelo = await ModeloTflite.abrir();
      r = Rastreador(modelo);
      for (var t = Duration.zero; t < _duracion && !_parar; t += const Duration(milliseconds: 500)) {
        final cuadro = await _cuadro(t);
        if (cuadro == null) continue;
        await r.paso(cuadro, t);
        cuadro.dispose();
        if (!mounted) break;
        setState(() {
          _momento = t;
          _vistos = r!.vistos;
          if (r.jugadas.isNotEmpty) _partida = leerPartida(r.jugadas).partida;
          _desajuste = r.desajuste;
        });
      }
      if (mounted) setState(() => _terminado = true);
    } catch (e) {
      if (mounted) setState(() => _aviso = trf('No se pudo leer el video. ({0})', [e]));
    } finally {
      mantenerDespierta(false);
      r?.cerrar();
      modelo?.cerrar();
      _canal.invokeMethod<void>('cerrar').ignore();
      if (mounted) setState(() => _leyendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), p = _partida, d = _desajuste;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Video de su partida'))),
      body: Pagina(
        hijos: [
          Text(avisoTrampas, style: t.textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(tr('Grabe con el celular quieto, el tablero entero a la vista y desde la posición inicial. En un torneo, pida antes permiso al árbitro. Mientras se lee, deje esta pantalla abierta.')),
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: _leyendo ? null : _elegir, icon: const Icon(Icons.video_file_outlined), label: Text(tr('Elegir el video'))),
          if (_leyendo) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(value: _duracion == Duration.zero ? null : _momento.inMilliseconds / _duracion.inMilliseconds),
            Text(trf('Leyendo {0} de {1}.', [_reloj(_momento), _reloj(_duracion)])),
            TextButton(onPressed: () => _parar = true, child: Text(tr('Terminar aquí'))),
          ],
          if (_aviso != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(_aviso!, style: TextStyle(color: t.colorScheme.error))),
          if (_terminado && _vistos == 0) Text(tr('No vi el tablero en el video. Grabe con el tablero entero, desde arriba y algo de lado, con buena luz.')),
          if (_terminado && _vistos > 0 && p == null) Text(tr('Vi el tablero, pero no pude anotar ninguna jugada. ¿Empieza el video en la posición inicial?')),
          if (d != null) ...[
            const SizedBox(height: 8),
            Text(
              trf('En el minuto {0}, después de {1} medias jugadas, el tablero dejó de coincidir con una jugada legal (casillas {2}). Puede ser una jugada ilegal o una lectura mía equivocada: revise ese momento en su video.', [_reloj(d.momento), d.jugadas, d.casillas.join(', ')]),
              style: TextStyle(color: t.colorScheme.error),
            ),
          ],
          if (p != null) ...[
            const SizedBox(height: 8),
            Text(trf('Jugadas anotadas: {0}.', [p.jugadas.length]), style: t.textTheme.titleMedium),
            Text(p.textos.join(' ')),
            if (!_leyendo) ...[
              const SizedBox(height: 8),
              Text(tr('Compare las jugadas con su video. El repaso empieza solo: Nieve explica sus errores y qué convenía, sin cambiar lo que usted jugó.')),
              FilledButton(onPressed: () => abrirAnalisis(context, p.copia(indice: 0), repasar: true), child: Text(tr('Analizar con Nieve'))),
            ],
          ],
        ],
      ),
    );
  }
}
