import 'product.dart';

/// Filtros del informe: categoría (null = «Todas») y «Solo stock bajo».
class InventoryFilter {
  const InventoryFilter({this.category, this.onlyLowStock = false});

  static const String allCategories = 'Todas';

  final String? category;
  final bool onlyLowStock;

  /// Aplica los dos filtros combinados.
  List<Product> apply(List<Product> products) {
    return products.where((p) {
      final categoryOk = category == null || p.category == category;
      final lowOk = !onlyLowStock || p.isLowStock;
      return categoryOk && lowOk;
    }).toList();
  }

  /// Texto para la línea «Filtro aplicado» del PDF.
  String get description =>
      'Categoría: ${category ?? allCategories} · '
      'Solo stock bajo: ${onlyLowStock ? 'sí' : 'no'}';
}
