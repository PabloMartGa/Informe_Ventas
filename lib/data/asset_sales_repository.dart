import 'package:flutter/services.dart';

import '../models/sale.dart';
import 'sales_json.dart';
import 'sales_repository.dart';

/// Lee `assets/data/ventas.json`, que simula la respuesta de la API.
class AssetSalesRepository implements SalesRepository {
  AssetSalesRepository({
    AssetBundle? bundle,
    this.assetPath = 'assets/data/ventas.json',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetPath;

  @override
  Future<List<Sale>> fetchSales() async {
    final raw = await _bundle.loadString(assetPath);
    return parseSales(raw);
  }
}
