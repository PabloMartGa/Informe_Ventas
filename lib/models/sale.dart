/// Línea de venta. Se construye desde JSON con [Sale.fromJson].
class Sale {
  const Sale({
    required this.id,
    required this.date,
    required this.customer,
    required this.product,
    required this.category,
    required this.units,
    required this.unitPrice,
  });

  /// Lee una venta de forma tolerante: acepta números como texto,
  /// enteros o decimales, y lanza [FormatException] con un mensaje claro
  /// si falta un campo obligatorio o su valor no es válido.
  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: _readInt(json, 'id'),
      date: _readDate(json, 'fecha'),
      customer: _readString(json, 'cliente', fallback: '—'),
      product: _readString(json, 'producto'),
      category: _readString(json, 'categoria'),
      units: _readInt(json, 'unidades'),
      unitPrice: _readDouble(json, 'precioUnitario'),
    );
  }

  final int id;
  final DateTime date;
  final String customer;
  final String product;
  final String category;
  final int units;
  final double unitPrice;

  /// Importe de la línea (sin IVA): unidades × precio unitario.
  double get amount => units * unitPrice;
}

Object _required(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    throw FormatException('Falta el campo «$key» en una venta.');
  }
  return value;
}

String _readString(Map<String, dynamic> json, String key, {String? fallback}) {
  final value = json[key];
  if (value == null && fallback != null) return fallback;
  final text = _required(json, key).toString().trim();
  if (text.isEmpty) {
    if (fallback != null) return fallback;
    throw FormatException('El campo «$key» está vacío.');
  }
  return text;
}

int _readInt(Map<String, dynamic> json, String key) {
  final value = _required(json, key);
  if (value is num) return value.toInt();
  final parsed = int.tryParse(value.toString().trim());
  if (parsed == null) throw FormatException('«$key» no es un entero válido: $value');
  return parsed;
}

double _readDouble(Map<String, dynamic> json, String key) {
  final value = _required(json, key);
  if (value is num) return value.toDouble();
  final parsed = double.tryParse(value.toString().trim().replaceAll(',', '.'));
  if (parsed == null) throw FormatException('«$key» no es un número válido: $value');
  return parsed;
}

DateTime _readDate(Map<String, dynamic> json, String key) {
  final value = _required(json, key);
  final parsed = DateTime.tryParse(value.toString().trim());
  if (parsed == null) throw FormatException('«$key» no es una fecha válida: $value');
  return parsed;
}
