import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'report_formats.dart';

/// Plantilla común de informes.
///
/// Fija fuentes (Roboto), márgenes, cabecera (título, subtítulo y fecha de
/// generación) y pie con «Página X de Y». Cada informe concreto solo aporta
/// [title], [subtitle] y [buildContent].
abstract class ReportTemplate {
  const ReportTemplate();

  /// Título del informe (cabecera, en todas las páginas).
  String get title;

  /// Subtítulo: normalmente el filtro o el periodo aplicado.
  String get subtitle;

  /// Cuerpo del informe: lista de widgets que la plantilla reparte en páginas.
  List<pw.Widget> buildContent(pw.Context context);

  static const double _margin = 36;
  static pw.ThemeData? _theme;

  static Future<pw.ThemeData> _loadTheme() async {
    if (_theme != null) return _theme!;
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
    return _theme = pw.ThemeData.withFont(base: regular, bold: bold);
  }

  /// Genera el PDF. [generatedAt] permite fijar la fecha en pruebas.
  Future<Uint8List> build(PdfPageFormat format, {DateTime? generatedAt}) async {
    final theme = await _loadTheme();
    final generated = ReportFormats.dateTime.format(generatedAt ?? DateTime.now());

    final doc = pw.Document(title: title, author: 'Tienda de material informático', creator: 'informe_ventas');
    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: format,
          theme: theme,
          margin: const pw.EdgeInsets.all(_margin),
        ),
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        maxPages: 200,
        header: (context) => _header(generated),
        footer: _footer,
        build: buildContent,
      ),
    );
    return doc.save();
  }

  pw.Widget _header(String generated) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.blueGrey800, width: 1.5)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800),
                ),
                pw.SizedBox(height: 2),
                pw.Text(subtitle, style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Text('Generado el $generated', style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  pw.Widget _footer(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Tienda de material informático', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.Text('Página ${context.pageNumber} de ${context.pagesCount}', style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }
}

/// Piezas de PDF reutilizables por varios informes.
class ReportParts {
  ReportParts._();

  static pw.Widget emptyMessage(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey500),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Text(text, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
    );
  }

  /// Cuadro de resumen alineado a la derecha: filas (etiqueta, valor); la
  /// última se destaca como total.
  static pw.Widget summaryBox(String heading, List<(String, String)> rows) {
    final children = <pw.Widget>[
      pw.Text(heading, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
    ];
    for (var i = 0; i < rows.length; i++) {
      final isLast = i == rows.length - 1;
      final style = pw.TextStyle(
        fontSize: isLast ? 11 : 10,
        fontWeight: isLast ? pw.FontWeight.bold : pw.FontWeight.normal,
      );
      if (isLast) {
        children.add(pw.Divider(thickness: 0.6, color: PdfColors.blueGrey800));
      }
      children.add(
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [pw.Text(rows[i].$1, style: style), pw.Text(rows[i].$2, style: style)],
          ),
        ),
      );
    }

    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 270,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey100,
          border: pw.Border.all(color: PdfColors.blueGrey800, width: 1),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: children),
      ),
    );
  }
}
