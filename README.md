# Informes PDF de inventario y ventas

App con un menú de informes PDF (vista previa, impresión y exportación)

## Qué hace
- **Menú de informes** con dos opciones: inventario y ventas.
- **Inventario**: filtros por categoría y «Solo stock bajo», filas con stock bajo resaltadas y resumen de totales.
- **Ventas**: agrupadas por categoría (de mayor a menor importe) con subtotales, gráfico de barras, filtro de periodo inclusivo y totales con base, IVA (21 %) y total.
- Los datos de ventas salen de `assets/data/ventas.json` a través de `SalesRepository`; para usar una API real basta con crear otra implementación y pasarla en `main.dart`.
- Los dos informes usan la plantilla común `ReportTemplate` (fuentes, márgenes, cabecera y pie «Página X de Y»).

## Cómo ejecutarla
```bash
flutter create . --platforms=android,ios,web,windows,macos,linux   # solo la primera vez (no sobrescribe lib/)
flutter pub get
flutter run
flutter test
```

## Estructura
`lib/models` (modelos) · `lib/data` (repositorio y JSON) · `lib/logic` (cálculos en Dart puro: `SalesSummary`) · `lib/reports` (plantilla e informes PDF) · `lib/screens` y `lib/widgets` (interfaz).
Pruebas en `test/`. La fuente Roboto (licencia OFL) está en `assets/fonts/`.
