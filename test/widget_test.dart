// Nombre `widget_test.dart` a propósito: así `flutter create .` no genera su
// prueba de ejemplo (que no corresponde a esta app).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informe_ventas/data/sales_repository.dart';
import 'package:informe_ventas/main.dart';
import 'package:informe_ventas/models/sale.dart';

class _EmptyRepository implements SalesRepository {
  @override
  Future<List<Sale>> fetchSales() async => const [];
}

void main() {
  testWidgets('el menú ofrece los dos informes', (tester) async {
    await tester.pumpWidget(InformesApp(salesRepository: _EmptyRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Informes'), findsOneWidget);
    expect(find.text('Informe de inventario'), findsOneWidget);
    expect(find.text('Informe de ventas'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));
  });
}
