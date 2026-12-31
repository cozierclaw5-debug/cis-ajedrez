import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/informe.dart';
import '../entreno/tomo.dart';
import '../entreno/tomo_mes.dart';
import '../idioma/idioma.dart';
import '../nieve/estudio.dart';
import '../ui/comunes.dart';
import 'cuenta.dart';
import 'inicio.dart';

/// Cuántos errores lleva la muestra que se puede hacer sin la Dama de oro.
const erroresDeMuestra = 4;

/// «Mi tomo del mes»: se elige el mes, se ve lo que lleva y se guarda el PDF. Se crea en el dispositivo.
class PantallaTomo extends StatefulWidget {
  const PantallaTomo({super.key, this.guardar = _elegirLugar});

  /// Guarda el archivo y dice si se hizo. Las pruebas lo cambian.
  final Future<bool> Function(String nombre, Uint8List pdf) guardar;
  static Future<bool> _elegirLugar(String nombre, Uint8List pdf) async => await FilePicker.saveFile(fileName: nombre, bytes: pdf, mimeType: 'application/pdf') != null;
  @override
  State<PantallaTomo> createState() => _PantallaTomoState();
}

class _PantallaTomoState extends State<PantallaTomo> {
  late final _partidas = Ambito.de(context).partidas();
  late final _cuenta = Ambito.cuenta(context);
  DateTime? _mes;
  var _ocupado = false;

  Future<void> _crear(String nombre, Future<Uint8List> Function(String persona, Estudio libro) hacer) async {
    final persona = Ambito.prefs(context).nombre;
    setState(() => _ocupado = true);
    try {
      final pdf = await hacer(persona, await Estudio.paraLeer());
      if (await widget.guardar(nombre, pdf) && mounted) avisar(context, tr('Tomo guardado. Ábralo para leerlo o imprimirlo.'));
    } catch (x) {
      if (mounted) avisar(context, trf('No se pudo crear el tomo. ({0})', [x]));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Mi tomo del mes'))),
    body: ListenableBuilder(
      listenable: _cuenta,
      builder: (context, _) => ConEntreno(
        construir: (context, e) => StreamBuilder(
          stream: _partidas,
          builder: (context, s) {
            if (!s.hasData) return const SizedBox();
            final mes = _mes ??= DateTime(e.hoy.year, e.hoy.month);
            final i = InformeMes(e, s.data!, mes), c = ContenidoTomo(i), abierto = _cuenta.todoAbierto, t = Theme.of(context).textTheme;
            return Pagina(
              hijos: [
                Row(
                  children: [
                    IconButton(tooltip: tr('Mes anterior'), onPressed: () => setState(() => _mes = DateTime(mes.year, mes.month - 1)), icon: const Icon(Icons.chevron_left)),
                    Expanded(child: Text('${i.nombre[0].toUpperCase()}${i.nombre.substring(1)}', textAlign: TextAlign.center, style: t.titleLarge)),
                    IconButton(tooltip: tr('Mes siguiente'), onPressed: i.terminado ? () => setState(() => _mes = DateTime(mes.year, mes.month + 1)) : null, icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(tr('Un PDF para imprimir con sus partidas y sus fallos convertidos en ejercicios, las páginas del libro que los explican y las soluciones.')),
                const SizedBox(height: 12),
                if (c.vacio)
                  Text(tr('Este mes no tiene errores guardados. Juegue y abra «Cuaderno de errores», o haga ejercicios, y vuelva.'))
                else ...[
                  Text(trf('Errores de sus partidas: {0}', [c.errores.length])),
                  Text(trf('Ejercicios que falló: {0}', [c.fallados.length])),
                  Text(trf('Ejercicios nuevos de esos temas: {0}', [c.nuevos.length])),
                  if (!i.terminado) Padding(padding: const EdgeInsets.only(top: 6), child: Text(tr('El mes no ha terminado: puede crearlo otra vez al final, con todo.'), style: t.bodySmall)),
                ],
                const SizedBox(height: 16),
                if (abierto)
                  FilledButton(
                    onPressed: _ocupado || c.vacio ? null : () => _crear('tomo-${mes.year}-${'${mes.month}'.padLeft(2, '0')}.pdf', (n, l) => hacerTomoMes(c, n, l, servidor: Ambito.cuenta(context).servidor)),
                    child: Text(_ocupado ? tr('Creando el tomo…') : tr('Crear mi tomo')),
                  )
                else ...[
                  Text(tr('El tomo completo está en la Dama de oro, con uno distinto cada mes.')),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: () => abrirCuenta(context), child: Text(tr('Ver los planes'))),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _ocupado || e.derrotas.fallos.isEmpty ? null : () => _crear('tomo-muestra.pdf', (n, l) => hacerTomo(e.derrotas.fallos, n, l, cuantos: erroresDeMuestra)),
                    child: Text(_ocupado ? tr('Creando el tomo…') : trf('Crear una muestra gratis, con {0} errores', [erroresDeMuestra])),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    ),
  );
}
