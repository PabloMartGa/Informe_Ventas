/// Rango de fechas inclusivo en ambos extremos (Dart puro).
///
/// Solo cuentan los días: `end` incluye el día completo, de modo que una
/// venta del último día a las 18:30 entra en el rango.
class DateRange {
  const DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime value) {
    final from = DateTime(start.year, start.month, start.day);
    // Primer instante del día siguiente al último día (excluido).
    final until = DateTime(end.year, end.month, end.day + 1);
    return !value.isBefore(from) && value.isBefore(until);
  }
}
