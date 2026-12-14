import 'package:intl/intl.dart';

/// Formatos compartidos por todos los informes (configuración regional es_ES).
/// Son perezosos: se crean al usarlos, ya con `initializeDateFormatting` hecho.
class ReportFormats {
  ReportFormats._();

  /// 1.234,50 €
  static final NumberFormat money = NumberFormat.currency(locale: 'es_ES', symbol: '€');

  /// 1.235 € (para las etiquetas del gráfico)
  static final NumberFormat moneyRounded =
      NumberFormat.currency(locale: 'es_ES', symbol: '€', decimalDigits: 0);

  /// 1.234
  static final NumberFormat number = NumberFormat.decimalPattern('es_ES');

  static final DateFormat date = DateFormat('dd/MM/yyyy', 'es_ES');
  static final DateFormat dateTime = DateFormat('dd/MM/yyyy HH:mm', 'es_ES');
}
