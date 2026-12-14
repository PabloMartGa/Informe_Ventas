import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/chart_scale.dart';
import '../logic/sales_summary.dart';
import '../models/date_range.dart';
import 'report_formats.dart';
import 'report_template.dart';

/// Informe de ventas agrupado por categoría, con gráfico de barras.
class SalesReport extends ReportTemplate {
  const SalesReport({required this.summary, this.range});

  final SalesSummary summary;

  /// Periodo aplicado (null = todas las ventas).
  final DateRange? range;

  @override
  String get title => 'Informe de ventas por categoría';

  @override
  String get subtitle {
    final r = range;
    if (r == null) return 'Periodo: todas las ventas';
    final f = ReportFormats.date;
    return 'Periodo: ${f.format(r.start)} – ${f.format(r.end)}';
  }

  @override
  List<pw.Widget> buildContent(pw.Context context) {
    if (summary.isEmpty) {
      return [
        ReportParts.emptyMessage('No hay ventas en el periodo seleccionado.'),
      ];
    }

    final money = ReportFormats.money;
    final number = ReportFormats.number;

    return [
      pw.Text('Importe por categoría (sin IVA)',
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      _chart(),
      pw.SizedBox(height: 16),
      for (final group in summary.groups) ...[
        _groupHeader(group),
        _groupTable(context, group),
        _subtotal(group),
        pw.SizedBox(height: 16),
      ],
      ReportParts.summaryBox('Totales', [
        ('Número de categorías', number.format(summary.categoryCount)),
        ('Líneas de venta', number.format(summary.lineCount)),
        ('Unidades', number.format(summary.totalUnits)),
        ('Base imponible', money.format(summary.taxableBase)),
        ('IVA (${(SalesSummary.vatRate * 100).round()} %)', money.format(summary.vat)),
        ('Total', money.format(summary.total)),
      ]),
    ];
  }

  /// Gráfico de barras: una barra por categoría, eje Y con marcas redondas
  /// y nombres de categoría en el eje X.
  pw.Widget _chart() {
    final labels = summary.groups.map((g) => g.category).toList();
    // El eje X necesita al menos dos posiciones: con una sola categoría
    // añadimos una etiqueta vacía.
    if (labels.length == 1) labels.add('');

    final maxAmount = summary.groups.map((g) => g.amount).reduce((a, b) => a > b ? a : b);
    final ticks = niceTicks(maxAmount);

    final data = <pw.PointChartValue>[
      for (var i = 0; i < summary.groups.length; i++)
        pw.PointChartValue(i.toDouble(), summary.groups[i].amount),
    ];

    return pw.SizedBox(
      height: 210,
      child: pw.Chart(
        grid: pw.CartesianGrid(
          xAxis: pw.FixedAxis.fromStrings(
            labels,
            marginStart: 40,
            marginEnd: 40,
            ticks: true,
            textStyle: const pw.TextStyle(fontSize: 9),
          ),
          yAxis: pw.FixedAxis(
            ticks,
            format: (value) => ReportFormats.moneyRounded.format(value),
            divisions: true,
            textStyle: const pw.TextStyle(fontSize: 8),
          ),
        ),
        datasets: [
          pw.BarDataSet(
            color: PdfColors.blueGrey600,
            width: 36,
            data: data,
            buildValue: (context, value) => pw.Text(
              ReportFormats.moneyRounded.format(value.y),
              style: const pw.TextStyle(fontSize: 8),
            ),
            valuePosition: pw.ValuePosition.top,
          ),
        ],
      ),
    );
  }

  pw.Widget _groupHeader(CategoryGroup group) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      color: PdfColors.blueGrey800,
      child: pw.Text(
        group.category,
        style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      ),
    );
  }

  pw.Widget _groupTable(pw.Context context, CategoryGroup group) {
    final money = ReportFormats.money;
    final number = ReportFormats.number;
    const headers = ['Fecha', 'Cliente', 'Producto', 'Uds.', 'Precio', 'Importe'];
    final rows = group.sales
        .map((s) => [
              ReportFormats.dateTime.format(s.date),
              s.customer,
              s.product,
              number.format(s.units),
              money.format(s.unitPrice),
              money.format(s.amount),
            ])
        .toList();
    final alignments = <int, pw.Alignment>{
      for (var i = 0; i < headers.length; i++)
        i: i >= 3 ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
    };

    return pw.TableHelper.fromTextArray(
      context: context,
      headers: headers,
      data: rows,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      headerAlignments: alignments,
      cellAlignments: alignments,
      columnWidths: {
        0: const pw.FixedColumnWidth(80),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(3),
        3: const pw.FixedColumnWidth(32),
        4: const pw.FixedColumnWidth(62),
        5: const pw.FixedColumnWidth(70),
      },
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfColors.grey400, width: 0.4),
      ),
    );
  }

  pw.Widget _subtotal(CategoryGroup group) {
    final number = ReportFormats.number;
    final lines = group.lineCount == 1 ? '1 línea' : '${number.format(group.lineCount)} líneas';
    final style = pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold);
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey100,
        border: pw.Border(top: pw.BorderSide(color: PdfColors.blueGrey800, width: 0.8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Subtotal ${group.category}: $lines · ${number.format(group.units)} uds.', style: style),
          pw.Text(ReportFormats.money.format(group.amount), style: style),
        ],
      ),
    );
  }
}
