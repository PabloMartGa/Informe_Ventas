import 'dart:convert';

import '../models/sale.dart';

/// Convierte el texto JSON en ventas. Acepta una lista en la raíz o un
/// objeto con la clave `ventas`, que es lo que devolvería la API.
List<Sale> parseSales(String source) {
  final decoded = jsonDecode(source);
  final Object? list = decoded is List
      ? decoded
      : (decoded is Map ? decoded['ventas'] : null);
  if (list is! List) {
    throw const FormatException('El JSON no contiene una lista de ventas.');
  }
  return list.map((item) {
    if (item is! Map) {
      throw const FormatException('Cada venta debe ser un objeto JSON.');
    }
    return Sale.fromJson(Map<String, dynamic>.from(item));
  }).toList();
}
