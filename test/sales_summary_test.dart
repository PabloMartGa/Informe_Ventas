import 'package:flutter_test/flutter_test.dart';
import 'package:informe_ventas/data/sales_json.dart';
import 'package:informe_ventas/logic/chart_scale.dart';
import 'package:informe_ventas/logic/sales_summary.dart';
import 'package:informe_ventas/models/date_range.dart';
import 'package:informe_ventas/models/sale.dart';

Sale sale(int id, DateTime date, String category, int units, double price) => Sale(
      id: id,
      date: date,
      customer: 'Cliente $id',
      product: 'Producto $id',
      category: category,
      units: units,
      unitPrice: price,
    );

void main() {
  group('SalesSummary', () {
    test('agrupa por categoría y ordena de mayor a menor importe', () {
      final summary = SalesSummary.from([
        sale(1, DateTime(2027, 1, 5), 'Redes', 1, 100), // 100
        sale(2, DateTime(2027, 1, 6), 'Portátiles', 2, 500), // 1000
        sale(3, DateTime(2027, 1, 7), 'Redes', 2, 50), // 100 -> Redes = 200
        sale(4, DateTime(2027, 1, 8), 'Periféricos', 3, 100), // 300
      ]);

      expect(summary.groups.map((g) => g.category), ['Portátiles', 'Periféricos', 'Redes']);
      final redes = summary.groups.last;
      expect(redes.lineCount, 2);
      expect(redes.units, 3);
      expect(redes.amount, closeTo(200, 0.001));
    });

    test('calcula base imponible, IVA (21 %) y total', () {
      final summary = SalesSummary.from([
        sale(1, DateTime(2027, 1, 5), 'Redes', 2, 100), // 200
        sale(2, DateTime(2027, 1, 6), 'Portátiles', 1, 800), // 800
      ]);

      expect(summary.categoryCount, 2);
      expect(summary.lineCount, 2);
      expect(summary.totalUnits, 3);
      expect(summary.taxableBase, closeTo(1000, 0.001));
      expect(summary.vat, closeTo(210, 0.001));
      expect(summary.total, closeTo(1210, 0.001));
    });

    test('el filtro de fechas es inclusivo en los dos límites', () {
      final sales = [
        sale(1, DateTime(2026, 12, 31, 23, 59), 'Redes', 1, 10), // antes
        sale(2, DateTime(2027, 1, 1, 0, 0), 'Redes', 1, 10), // primer instante
        sale(3, DateTime(2027, 1, 31, 18, 30), 'Redes', 1, 10), // último día, 18:30
        sale(4, DateTime(2027, 2, 1, 0, 0), 'Redes', 1, 10), // después
      ];
      final january = DateRange(DateTime(2027, 1, 1), DateTime(2027, 1, 31));

      final summary = SalesSummary.from(sales, range: january);

      final ids = summary.groups.expand((g) => g.sales).map((s) => s.id).toList()..sort();
      expect(ids, [2, 3]);
      expect(SalesSummary.from(sales).lineCount, 4); // sin filtro entran todas
    });
  });

  group('Sale.fromJson y parseSales', () {
    test('lee números como texto y rechaza campos que faltan', () {
      final ok = Sale.fromJson({
        'id': '7',
        'fecha': '2027-01-31T18:30:00',
        'cliente': 'Ana',
        'producto': 'Router',
        'categoria': 'Redes',
        'unidades': 2,
        'precioUnitario': '89,50',
      });
      expect(ok.id, 7);
      expect(ok.amount, closeTo(179, 0.001));

      expect(
        () => Sale.fromJson({'id': 1, 'fecha': '2027-01-01T10:00:00'}),
        throwsFormatException,
      );
    });

    test('acepta la respuesta tipo API {"ventas": [...]}', () {
      final sales = parseSales('''
        {"ventas": [{"id": 1, "fecha": "2027-01-02T09:00:00", "cliente": "Ana",
          "producto": "SSD", "categoria": "Almacenamiento", "unidades": 1, "precioUnitario": 74.9}]}
      ''');
      expect(sales.single.category, 'Almacenamiento');
      expect(() => parseSales('{"otra": 1}'), throwsFormatException);
    });
  });

  group('niceTicks', () {
    test('devuelve marcas redondas que cubren el máximo', () {
      expect(niceTicks(7345), [0, 2000, 4000, 6000, 8000]);
      expect(niceTicks(950), [0, 200, 400, 600, 800, 1000]);
      expect(niceTicks(0), [0, 1]);
    });
  });
}
