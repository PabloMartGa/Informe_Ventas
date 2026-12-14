import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../data/inventory_data.dart';
import '../models/inventory_filter.dart';
import '../reports/inventory_report.dart';
import '../widgets/report_preview.dart';

/// Informe de inventario: filtros arriba y vista previa debajo.
class InventoryReportScreen extends StatefulWidget {
  const InventoryReportScreen({super.key});

  @override
  State<InventoryReportScreen> createState() => _InventoryReportScreenState();
}

class _InventoryReportScreenState extends State<InventoryReportScreen> {
  final _categories = categoriesOf(sampleProducts);
  InventoryFilter _filter = const InventoryFilter();
  late LayoutCallback _layout = _makeLayout(_filter);

  LayoutCallback _makeLayout(InventoryFilter filter) {
    final report = InventoryReport(products: sampleProducts, filter: filter);
    return (PdfPageFormat format) => report.build(format);
  }

  void _setFilter(InventoryFilter filter) {
    setState(() {
      _filter = filter;
      _layout = _makeLayout(filter);
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = _filter.apply(sampleProducts).length;
    final announcement = count == 1
        ? 'Se muestra 1 producto en el informe.'
        : 'Se muestran $count productos en el informe.';

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownMenu<String>(
                  label: const Text('Categoría'),
                  initialSelection: _filter.category ?? InventoryFilter.allCategories,
                  expandedInsets: EdgeInsets.zero,
                  dropdownMenuEntries: [
                    for (final c in [InventoryFilter.allCategories, ..._categories])
                      DropdownMenuEntry<String>(value: c, label: c),
                  ],
                  onSelected: (value) {
                    if (value == null) return;
                    _setFilter(InventoryFilter(
                      category: value == InventoryFilter.allCategories ? null : value,
                      onlyLowStock: _filter.onlyLowStock,
                    ));
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Solo stock bajo'),
                  subtitle: const Text('Productos por debajo de su stock mínimo'),
                  value: _filter.onlyLowStock,
                  onChanged: (value) => _setFilter(
                    InventoryFilter(category: _filter.category, onlyLowStock: value),
                  ),
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(announcement, style: Theme.of(context).textTheme.titleSmall),
                ),
              ],
            ),
          ),
          Expanded(
            child: ReportPreview(
              build: _layout,
              fileName: 'informe_inventario.pdf',
              semanticLabel: 'Vista previa del informe de inventario en PDF',
            ),
          ),
        ],
      ),
    );
  }
}
