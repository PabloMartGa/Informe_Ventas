/// Producto del inventario (tienda de material informático).
class Product {
  const Product({
    required this.code,
    required this.name,
    required this.category,
    required this.stock,
    required this.unitPrice,
    required this.minStock,
  });

  final String code;
  final String name;
  final String category;
  final int stock;
  final double unitPrice;
  final int minStock;

  /// Valor calculado: stock × precio unitario.
  double get stockValue => stock * unitPrice;

  /// Stock por debajo del mínimo.
  bool get isLowStock => stock < minStock;
}
