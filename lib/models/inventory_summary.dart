import 'product.dart';

/// Totales del informe (Dart puro, fácil de probar).
class InventorySummary {
  const InventorySummary({
    required this.productCount,
    required this.totalUnits,
    required this.lowStockCount,
    required this.totalValue,
  });

  factory InventorySummary.from(List<Product> products) {
    var units = 0;
    var low = 0;
    var value = 0.0;
    for (final p in products) {
      units += p.stock;
      if (p.isLowStock) low++;
      value += p.stockValue;
    }
    return InventorySummary(
      productCount: products.length,
      totalUnits: units,
      lowStockCount: low,
      totalValue: value,
    );
  }

  final int productCount;
  final int totalUnits;
  final int lowStockCount;
  final double totalValue;
}
