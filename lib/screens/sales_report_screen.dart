import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../data/sales_repository.dart';
import '../logic/sales_summary.dart';
import '../models/date_range.dart';
import '../models/sale.dart';
import '../reports/report_formats.dart';
import '../reports/sales_report.dart';
import '../widgets/report_preview.dart';

/// Informe de ventas. Solo conoce [SalesRepository]: no sabe si los datos
/// vienen de un JSON local o de una API.
class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key, required this.repository});

  final SalesRepository repository;

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  late Future<List<Sale>> _future = widget.repository.fetchSales();

  void _retry() => setState(() => _future = widget.repository.fetchSales());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe de ventas')),
      body: FutureBuilder<List<Sale>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(
              child: Semantics(
                liveRegion: true,
                label: 'Cargando ventas',
                child: const CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'No se pudieron cargar las ventas: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }
          return _SalesReportBody(sales: snapshot.data ?? const []);
        },
      ),
    );
  }
}

class _SalesReportBody extends StatefulWidget {
  const _SalesReportBody({required this.sales});

  final List<Sale> sales;

  @override
  State<_SalesReportBody> createState() => _SalesReportBodyState();
}

class _SalesReportBodyState extends State<_SalesReportBody> {
  DateRange? _range;
  late SalesSummary _summary = SalesSummary.from(widget.sales);
  late LayoutCallback _layout = _makeLayout();

  LayoutCallback _makeLayout() {
    final report = SalesReport(summary: _summary, range: _range);
    return (PdfPageFormat format) => report.build(format);
  }

  void _apply(DateRange? range) {
    setState(() {
      _range = range;
      _summary = SalesSummary.from(widget.sales, range: range);
      _layout = _makeLayout();
    });
  }

  DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickRange() async {
    final dates = widget.sales.map((s) => _dayOf(s.date)).toList()..sort();
    final first = dates.first;
    final last = dates.last;
    final current = _range;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange: DateTimeRange(
        start: current?.start ?? first,
        end: current?.end ?? last,
      ),
      helpText: 'Selecciona el periodo',
      saveText: 'Aplicar',
    );
    if (picked == null || !mounted) return;
    _apply(DateRange(picked.start, picked.end));
  }

  @override
  Widget build(BuildContext context) {
    final formats = ReportFormats.date;
    final range = _range;
    final periodText = range == null
        ? 'Periodo: todas las ventas'
        : 'Periodo: ${formats.format(range.start)} – ${formats.format(range.end)}';
    final summaryText = _summary.isEmpty
        ? '$periodText. No hay ventas en este periodo.'
        : '$periodText. ${_summary.lineCount} ventas en ${_summary.categoryCount} categorías. '
            'Total con IVA: ${ReportFormats.money.format(_summary.total)}.';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
                    onPressed: widget.sales.isEmpty ? null : _pickRange,
                    icon: const Icon(Icons.date_range),
                    label: const Text('Elegir periodo'),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(minimumSize: const Size(140, 48)),
                    onPressed: range == null ? null : () => _apply(null),
                    icon: const Icon(Icons.filter_alt_off),
                    label: const Text('Quitar filtro'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(summaryText, style: Theme.of(context).textTheme.titleSmall),
              ),
            ],
          ),
        ),
        Expanded(
          child: ReportPreview(
            built: _layout,
            fileName: 'informe_ventas.pdf',
            semanticLabel: 'Vista previa del informe de ventas en PDF',
          ),
        ),
      ],
    );
  }
}
