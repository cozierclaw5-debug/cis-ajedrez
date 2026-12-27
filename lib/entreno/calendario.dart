import '../idioma/idioma.dart';
import 'plan.dart';

/// La semana de entrenamiento como archivo de calendario (.ics): un aviso semanal por cada día que se entrena.
/// Lo recuerda el calendario del aparato, así que CIS no necesita permisos ni quedarse abierta.
String calendarioIcs(PlanSemana plan, {required DateTime desde, required int hora, required int minuto}) {
  String dos(int n) => '$n'.padLeft(2, '0');
  String marca(DateTime d) => '${d.year}${dos(d.month)}${dos(d.day)}T${dos(d.hour)}${dos(d.minute)}00';
  const dias = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
  final l = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//CIS//ajedrez con Nieve//ES',
    for (final (i, d) in plan.dias.indexed)
      if (!d.descanso) ...[
        'BEGIN:VEVENT',
        'UID:cis-${dias[i]}@cis',
        'DTSTAMP:${marca(desde)}Z',
        // La primera vez que cae ese día de la semana, a contar desde hoy.
        'DTSTART:${marca(DateTime(desde.year, desde.month, desde.day + (i + 1 - desde.weekday) % 7, hora, minuto))}',
        'DURATION:PT${d.minutos}M',
        'RRULE:FREQ=WEEKLY;BYDAY=${dias[i]}',
        'SUMMARY:${trf('Ajedrez con Nieve: {0}', [d.area.texto.toLowerCase()])}',
        'BEGIN:VALARM',
        'ACTION:DISPLAY',
        'DESCRIPTION:${tr('Hoy toca ajedrez')}',
        'TRIGGER:PT0M',
        'END:VALARM',
        'END:VEVENT',
      ],
    'END:VCALENDAR',
  ];
  return '${l.join('\r\n')}\r\n';
}
