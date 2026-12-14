import 'dart:math' as math;

/// Marcas «redondas» (0, 2.000, 4.000…) para el eje Y de un gráfico.
///
/// Elige un paso de la forma 1, 2 ó 5 × 10^n con como máximo [maxIntervals]
/// tramos, y la última marca siempre es ≥ [maxValue].
List<double> niceTicks(double maxValue, {int maxIntervals = 5}) {
  if (maxValue.isNaN || maxValue <= 0) return const [0, 1];

  final rawStep = maxValue / maxIntervals;
  final magnitude = math.pow(10, (math.log(rawStep) / math.ln10).floor()).toDouble();
  final residual = rawStep / magnitude;
  final niceFactor = residual <= 1 ? 1 : residual <= 2 ? 2 : residual <= 5 ? 5 : 10;
  final step = niceFactor * magnitude;

  final intervals = math.max(1, (maxValue / step).ceil());
  return List<double>.generate(intervals + 1, (i) => i * step);
}
