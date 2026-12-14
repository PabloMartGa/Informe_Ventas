import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'data/asset_sales_repository.dart';
import 'data/sales_repository.dart';
import 'screens/reports_menu_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datos de fecha en español: necesario antes de usar DateFormat con es_ES.
  await initializeDateFormatting('es_ES');
  Intl.defaultLocale = 'es_ES';
  // Para usar una API real basta con pasar otra implementación de SalesRepository.
  runApp(InformesApp(salesRepository: AssetSalesRepository()));
}

class InformesApp extends StatelessWidget {
  const InformesApp({super.key, required this.salesRepository});

  final SalesRepository salesRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Informes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ReportsMenuScreen(salesRepository: salesRepository),
    );
  }
}
