import 'package:flutter/material.dart';
import '../models/gasto.dart';
import 'package:intl/intl.dart';

class ResumenScreen extends StatelessWidget {
  final List<Gasto> gastos;

  const ResumenScreen({super.key, required this.gastos});

  double get totalMensual {
    final now = DateTime.now();
    final gastosDelMes = gastos
        .where(
          (gasto) =>
              gasto.fecha.year == now.year && gasto.fecha.month == now.month,
        )
        .toList();

    return gastosDelMes.fold(0.0, (sum, item) => sum + item.monto);
  }

  Map<String, double> get desglosePorCategoria {
    final Map<String, double> desglose = {};

    final now = DateTime.now();
    final gastosDelMes = gastos
        .where(
          (gasto) =>
              gasto.fecha.year == now.year && gasto.fecha.month == now.month,
        )
        .toList();

    for (var gasto in gastosDelMes) {
      if (!desglose.containsKey(gasto.categoria)) {
        desglose[gasto.categoria] = 0.0;
      }
      desglose[gasto.categoria] = desglose[gasto.categoria]! + gasto.monto;
    }
    return desglose;
  }

  @override
  Widget build(BuildContext context) {
    // Es necesario importar intl/date_symbol_data_local.dart y ejecutar initializeDateFormatting('es_ES') en main.dart
    final mesActual = DateFormat('MMMM yyyy', 'es_ES').format(DateTime.now());
    final total = totalMensual;
    final desglose = desglosePorCategoria;

    return Scaffold(
      appBar: AppBar(
        title: Text('Resumen de Gastos: ${mesActual.toUpperCase()}'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text(
                        'TOTAL GASTADO ESTE MES:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      Text(
                        '\$${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Desglose por Categoría:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Divider(),

              if (desglose.isEmpty)
                const Center(child: Text('No hay gastos registrados este mes.'))
              else
                ...desglose.entries.map((entry) {
                  // Previene división por cero si el total es 0, aunque ya se maneja con el if(desglose.isEmpty)
                  final porcentaje = total == 0
                      ? 0.0
                      : (entry.value / total) * 100;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${entry.key}:',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '\$${entry.value.toStringAsFixed(2)} (${porcentaje.toStringAsFixed(1)}%)',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}
