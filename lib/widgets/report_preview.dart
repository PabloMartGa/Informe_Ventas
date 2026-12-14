import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

/// Vista previa incrustada + botones accesibles (imprimir y guardar/compartir).
///
/// [build] debe cambiar de identidad cuando cambian los datos o filtros del
/// informe: así `PdfPreview` regenera el PDF.
class ReportPreview extends StatelessWidget {
  const ReportPreview({
    super.key,
    required this.built,
    required this.fileName,
    required this.semanticLabel,
  });

  final LayoutCallback built;
  final String fileName;
  final String semanticLabel;

  Future<void> _print(BuildContext context) async {
    try {
      await Printing.layoutPdf(onLayout: built, name: fileName);
    } catch (e) {
      if (context.mounted) _showError(context, 'No se pudo imprimir: $e');
    }
  }

  Future<void> _saveOrShare(BuildContext context) async {
    try {
      final bytes = await built(PdfPageFormat.a4);
      await Printing.sharePdf(bytes: bytes, filename: fileName);
    } catch (e) {
      if (context.mounted) _showError(context, 'No se pudo guardar o compartir: $e');
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const buttonSize = Size(140, 48);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: buttonSize),
                  onPressed: () => _print(context),
                  icon: const Icon(Icons.print),
                  label: const Text('Imprimir'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: buttonSize),
                  onPressed: () => _saveOrShare(context),
                  icon: const Icon(Icons.save_alt),
                  label: const Text('Guardar / compartir'),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Semantics(
            label: semanticLabel,
            child: PdfPreview(
              build: built,
              useActions: false,
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              initialPageFormat: PdfPageFormat.a4,
              pdfFileName: fileName,
              loadingWidget: Semantics(
                label: 'Generando informe',
                child: const CircularProgressIndicator(),
              ),
              onError: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('No se pudo generar el informe: $error'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
