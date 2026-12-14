import '../models/date_range.dart';
import '../models/sale.dart';

/// Ventas de una categoría con sus subtotales.
class CategoryGroup {
  CategoryGroup(this.category, this.sales);

  final String category;
  final List<Sale> sales;

  int get lineCount => sales.length;
  int get units => sales.fold(0, (sum, s) => sum + s.units);
  double get amount => sales.fold(0.0, (sum, s) => sum + s.amount);
}

/// Lógica de cálculo del informe de ventas, en Dart puro (sin Flutter):
/// filtro de periodo, agrupación por categoría y totales con IVA.
class SalesSummary {
  SalesSummary._(this.groups);

  /// Tipo de IVA aplicado.
  static const double vatRate = 0.21;

  /// Filtra por [range] (inclusivo, o todo si es null), agrupa por categoría
  /// y ordena los grupos de mayor a menor importe.
  factory SalesSummary.from(Iterable<Sale> sales, {DateRange? range}) {
    final filtered = range == null
        ? sales.toList()
        : sales.where((s) => range.contains(s.date)).toList();

    final byCategory = <String, List<Sale>>{};
    for (final sale in filtered) {
      byCategory.putIfAbsent(sale.category, () => <Sale>[]).add(sale);
    }

    final groups = byCategory.entries.map((entry) {
      final lines = [...entry.value]..sort((a, b) => a.date.compareTo(b.date));
      return CategoryGroup(entry.key, lines);
    }).toList()
      ..sort((a, b) {
        final byAmount = b.amount.compareTo(a.amount);
        return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
      });

    return SalesSummary._(groups);
  }

  final List<CategoryGroup> groups;

  bool get isEmpty => groups.isEmpty;
  int get categoryCount => groups.length;
  int get lineCount => groups.fold(0, (sum, g) => sum + g.lineCount);
  int get totalUnits => groups.fold(0, (sum, g) => sum + g.units);

  /// Base imponible: suma de los importes (sin IVA).
  double get taxableBase => groups.fold(0.0, (sum, g) => sum + g.amount);
  double get vat => taxableBase * vatRate;
  double get total => taxableBase + vat;
}
