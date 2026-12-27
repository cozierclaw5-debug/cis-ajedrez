import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'datos/base.dart';
import 'datos/repositorio.dart';
import 'idioma/idioma.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final f in ['Inter', 'SourceSerif4']) {
      yield LicenseEntryWithLineBreaks([f], await rootBundle.loadString('assets/fuentes/OFL-$f.txt'));
    }
    yield LicenseEntryWithLineBreaks(['Piezas 3D del escáner'], await rootBundle.loadString('assets/licencias/piezas-3d.txt'));
    yield LicenseEntryWithLineBreaks(['ChessCamRecorder'], await rootBundle.loadString('assets/licencias/chesscam.txt'));
    yield LicenseEntryWithLineBreaks(
      ['Stockfish'],
      '${tr('Stockfish, copyright de los autores de la lista, con licencia GPL-3.0.')}\n\n'
      '${tr('Es el ejecutable oficial de Stockfish 19, sin cambios. Código fuente: https://github.com/official-stockfish/Stockfish/tree/sf_19')}\n\n'
      '${await rootBundle.loadString('assets/licencias/Stockfish-AUTHORS.txt')}\n\n${await rootBundle.loadString('assets/licencias/GPL-3.0.txt')}',
    );
    yield LicenseEntryWithLineBreaks(['DejaVu Sans'], tr('Las piezas del tablero de los libros son dibujos de la fuente DejaVu Sans, basada en Bitstream Vera. Copyright 2003 Bitstream, Inc. Los cambios de DejaVu son de dominio público. https://dejavu-fonts.github.io/License.html'));
  });
  final base = Base(driftDatabase(name: 'cis', native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory)));
  runApp(Cis(repositorio: Repositorio(base), bienvenida: true));
}
