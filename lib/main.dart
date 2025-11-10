// lib/main.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import './models/gasto.dart';
import './screens/gasto_form_screen.dart';
import './screens/resumen_screen.dart';

// -------------------------------------------------------------------
// CONFIGURACIÓN DE INICIO (Función main)
// -------------------------------------------------------------------

void main() {
  initializeDateFormatting('es_ES', null).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestor de Gastos',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final Uuid _uuid = const Uuid();
  String _categoriaSeleccionada = 'Todos';

  final List<String> _categoriasFiltro = [
    'Todos',
    'Comida',
    'Transporte',
    'Entretenimiento',
    'Salud',
    'Educación',
    'Hogar',
    'Otros',
  ];

  List<Gasto> _gastos = [
    Gasto(
      id: 'g1',
      descripcion: 'Almuerzo',
      monto: 15.50,
      categoria: 'Comida',
      fecha: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Gasto(
      id: 'g2',
      descripcion: 'Pasaje bus',
      monto: 1.75,
      categoria: 'Transporte',
      fecha: DateTime.now(),
    ),
    Gasto(
      id: 'g3',
      descripcion: 'Internet',
      monto: 35.00,
      categoria: 'Hogar',
      fecha: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  // -------------------------------------------------------------------
  // LÓGICA DE GESTIÓN DE ESTADO (CRUD + FILTRO)
  // -------------------------------------------------------------------

  List<Gasto> get _gastosOrdenadosYFiltrados {
    List<Gasto> listaFiltrada = List.from(_gastos);

    if (_categoriaSeleccionada != 'Todos') {
      listaFiltrada = listaFiltrada.where((gasto) {
        return gasto.categoria == _categoriaSeleccionada;
      }).toList();
    }

    listaFiltrada.sort((a, b) => b.fecha.compareTo(a.fecha));
    return listaFiltrada;
  }

  double get _totalMensual {
    final now = DateTime.now();
    final gastosDelMes = _gastos
        .where(
          (gasto) =>
              gasto.fecha.year == now.year && gasto.fecha.month == now.month,
        )
        .toList();

    return gastosDelMes.fold(0.0, (sum, item) => sum + item.monto);
  }

  void _upsertGasto(Gasto nuevoGasto) {
    setState(() {
      final index = _gastos.indexWhere((g) => g.id == nuevoGasto.id);
      if (index >= 0) {
        _gastos[index] = nuevoGasto;
      } else {
        _gastos.add(
          Gasto(
            id: _uuid.v4(),
            descripcion: nuevoGasto.descripcion,
            monto: nuevoGasto.monto,
            categoria: nuevoGasto.categoria,
            fecha: nuevoGasto.fecha,
          ),
        );
      }
    });
  }

  void _eliminarGasto(String id) {
    setState(() {
      _gastos.removeWhere((gasto) => gasto.id == id);
    });
  }

  void _mostrarFormulario({Gasto? gasto}) async {
    final Gasto? resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => GastoFormScreen(gastoParaEditar: gasto),
      ),
    );

    if (resultado != null) {
      _upsertGasto(resultado);
    }
  }

  // -------------------------------------------------------------------
  // PANTALLA PRINCIPAL: UI
  // -------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Gastos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _mostrarFormulario(),
          ),

          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ResumenScreen(gastos: _gastos),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              'Total Gastado este Mes: \$${_totalMensual.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 8.0,
            ),
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Filtrar por Categoría',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
              ),
              value: _categoriaSeleccionada,
              items: _categoriasFiltro.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _categoriaSeleccionada = newValue!;
                });
              },
            ),
          ),

          Expanded(
            child: _gastos.isEmpty
                ? const Center(child: Text('Aún no hay gastos registrados.'))
                : ListView.builder(
                    itemCount: _gastosOrdenadosYFiltrados.length,
                    itemBuilder: (ctx, index) {
                      final gasto = _gastosOrdenadosYFiltrados[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: ListTile(
                          title: Text(gasto.descripcion),
                          subtitle: Text(
                            '${gasto.categoria} | ${DateFormat('dd/MM/yyyy').format(gasto.fecha)}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          trailing: SizedBox(
                            width: 120,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '\$${gasto.monto.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  onPressed: () =>
                                      _mostrarFormulario(gasto: gasto),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _eliminarGasto(gasto.id),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
