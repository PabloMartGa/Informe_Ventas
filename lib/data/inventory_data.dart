import '../models/product.dart';

/// Fuente de datos en memoria: 12 productos de 3 categorías.
const List<Product> sampleProducts = [
  // Portátiles
  Product(code: 'LAP-001', name: 'Portátil Acer Aspire 15', category: 'Portátiles', stock: 12, unitPrice: 549.00, minStock: 5),
  Product(code: 'LAP-002', name: 'Portátil Lenovo ThinkPad E14', category: 'Portátiles', stock: 3, unitPrice: 799.90, minStock: 5),
  Product(code: 'LAP-003', name: 'Portátil HP ProBook 450', category: 'Portátiles', stock: 7, unitPrice: 689.50, minStock: 4),
  Product(code: 'LAP-004', name: 'Portátil ASUS VivoBook 16', category: 'Portátiles', stock: 2, unitPrice: 519.00, minStock: 3),
  // Periféricos
  Product(code: 'PER-001', name: 'Teclado mecánico inalámbrico', category: 'Periféricos', stock: 25, unitPrice: 119.99, minStock: 10),
  Product(code: 'PER-002', name: 'Ratón inalámbrico ergonómico', category: 'Periféricos', stock: 8, unitPrice: 24.95, minStock: 15),
  Product(code: 'PER-003', name: 'Monitor 24" Full HD', category: 'Periféricos', stock: 14, unitPrice: 139.00, minStock: 6),
  Product(code: 'PER-004', name: 'Webcam HD con micrófono', category: 'Periféricos', stock: 4, unitPrice: 39.90, minStock: 6),
  // Almacenamiento
  Product(code: 'ALM-001', name: 'SSD NVMe 1 TB', category: 'Almacenamiento', stock: 30, unitPrice: 74.90, minStock: 12),
  Product(code: 'ALM-002', name: 'Disco duro externo 2 TB', category: 'Almacenamiento', stock: 9, unitPrice: 69.00, minStock: 8),
  Product(code: 'ALM-003', name: 'Memoria USB 64 GB', category: 'Almacenamiento', stock: 60, unitPrice: 8.50, minStock: 40),
  Product(code: 'ALM-004', name: 'Tarjeta microSD 128 GB', category: 'Almacenamiento', stock: 11, unitPrice: 15.75, minStock: 20),
];

/// Categorías distintas, en orden de aparición.
List<String> categoriesOf(List<Product> products) =>
    products.map((p) => p.category).toSet().toList();
