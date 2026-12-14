import '../models/sale.dart';

/// Contrato de la fuente de ventas. Los informes y pantallas solo conocen
/// esta clase: cambiar a una API real es crear otra implementación.
abstract class SalesRepository {
  Future<List<Sale>> fetchSales();
}
