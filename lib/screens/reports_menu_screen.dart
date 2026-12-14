import 'package:flutter/material.dart';

import '../data/sales_repository.dart';
import 'inventory_report_screen.dart';
import 'sales_report_screen.dart';

/// Menú de informes de la aplicación.
class ReportsMenuScreen extends StatelessWidget {
  const ReportsMenuScreen({super.key, required this.salesRepository});

  final SalesRepository salesRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportCard(
            icon: Icons.inventory_2_outlined,
            title: 'Informe de inventario',
            subtitle: 'Productos por categoría, stock bajo y valor total.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const InventoryReportScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _ReportCard(
            icon: Icons.bar_chart,
            title: 'Informe de ventas',
            subtitle: 'Ventas por categoría y periodo, con gráfico, IVA y total.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SalesReportScreen(repository: salesRepository),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        minVerticalPadding: 16,
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
