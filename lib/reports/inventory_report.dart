import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/inventory_filter.dart';
import '../models/inventory_summary.dart';
import '../models/product.dart';
import 'report_formats.dart';
import 'report_template.dart';

/// Informe de inventario (actividad 1) refactorizado sobre [ReportTemplate]:
/// ya no define fuentes, márgenes, cabecera ni pie; solo título, subtítulo
/// (el filtro aplicado) y contenido.
class InventoryReport extends ReportTemplate {
  const InventoryReport({required this.products, required this.filter});

  final List<Product> products;
  final InventoryFilter filter;

  @override
  String get title => 'Informe de inventario';

  @override
  String get subtitle => 'Filtro aplicado: ${filter.description}';

  @override
  List<pw.Widget> buildContent(pw.Context context) {
    final filtered = filter.apply(products);
    final summary = InventorySummary.from(filtered);
    final money = ReportFormats.money;
    final number = ReportFormats.number;

    return [
      if (filtered.isEmpty)
        ReportParts.emptyMessage('Ningún producto cumple el filtro seleccionado.')
      else ...[
        _table(context, filtered),
        pw.SizedBox(height: 6),
        pw.Text(
          'Las filas resaltadas en rojo claro tienen el stock por debajo del mínimo.',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
        ),
      ],
      pw.SizedBox(height: 16),
      ReportParts.summaryBox('Resumen', [
        ('Número de productos', number.format(summary.productCount)),
        ('Unidades totales', number.format(summary.totalUnits)),
        ('Productos con stock bajo', number.format(summary.lowStockCount)),
        ('Valor total del inventario', money.format(summary.totalValue)),
      ]),
    ];
  }

  pw.Widget _table(pw.Context context, List<Product> items) {
    final money = ReportFormats.money;
    final number = ReportFormats.number;
    const headers = ['Código', 'Producto', 'Categoría', 'Stock', 'Mín.', 'Precio', 'Valor stock'];
    final rows = items
        .map((p) => [
              p.code,
              p.name,
              p.category,
              number.format(p.stock),
              number.format(p.minStock),
              money.format(p.unitPrice),
              money.format(p.stockValue),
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
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      headerAlignments: alignments,
      cellAlignments: alignments,
      columnWidths: {
        0: const pw.FixedColumnWidth(52),
        1: const pw.FlexColumnWidth(3),
        2: const pw.FlexColumnWidth(2),
        3: const pw.FixedColumnWidth(38),
        4: const pw.FixedColumnWidth(34),
        5: const pw.FixedColumnWidth(66),
        6: const pw.FixedColumnWidth(76),
      },
      border: const pw.TableBorder(
        bottom: pw.BorderSide(color: PdfColors.blueGrey800, width: 0.8),
        horizontalInside: pw.BorderSide(color: PdfColors.grey400, width: 0.4),
      ),
      cellDecoration: (index, data, rowNum) {
        final i = rowNum - 1; // con `headers`, la primera fila de datos es rowNum == 1
        if (i >= 0 && i < items.length && items[i].isLowStock) {
          return pw.BoxDecoration(color: PdfColor.fromHex('#FFD9D9'));
        }
        return const pw.BoxDecoration();
      },
    );
  }
}
