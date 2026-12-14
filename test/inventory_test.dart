import 'package:flutter_test/flutter_test.dart';
import 'package:informe_ventas/data/inventory_data.dart';
import 'package:informe_ventas/models/inventory_filter.dart';
import 'package:informe_ventas/models/inventory_summary.dart';

void main() {
  test('los filtros de inventario se combinan', () {
    final lowLaptops = const InventoryFilter(category: 'Portátiles', onlyLowStock: true)
        .apply(sampleProducts);
    expect(lowLaptops.map((p) => p.code), ['LAP-002', 'LAP-004']);
  });

  test('el resumen de inventario calcula los totales', () {
    final s = InventorySummary.from(sampleProducts);
    expect(s.productCount, 12);
    expect(s.totalUnits, 185);
    expect(s.lowStockCount, 5);
    expect(s.totalValue, closeTo(23708.40, 0.001));
  });
}
