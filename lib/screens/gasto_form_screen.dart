import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/gasto.dart';

class GastoFormScreen extends StatefulWidget {
  final Gasto? gastoParaEditar;

  const GastoFormScreen({super.key, this.gastoParaEditar});

  @override
  State<GastoFormScreen> createState() => _GastoFormScreenState();
}

class _GastoFormScreenState extends State<GastoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _montoController = TextEditingController();
  String _categoriaSeleccionada = 'Comida';
  DateTime _fechaSeleccionada = DateTime.now();

  final List<String> _categorias = const [
    'Comida',
    'Transporte',
    'Entretenimiento',
    'Salud',
    'Educación',
    'Hogar',
    'Otros',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.gastoParaEditar != null) {
      _descripcionController.text = widget.gastoParaEditar!.descripcion;
      _montoController.text = widget.gastoParaEditar!.monto.toStringAsFixed(2);
      _categoriaSeleccionada = widget.gastoParaEditar!.categoria;
      _fechaSeleccionada = widget.gastoParaEditar!.fecha;
    }
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  void _presentarDatePicker() async {
    final DateTime? fechaSeleccionada = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (fechaSeleccionada != null) {
      setState(() {
        _fechaSeleccionada = fechaSeleccionada;
      });
    }
  }

  void _guardarGasto() {
    if (_formKey.currentState!.validate()) {
      final monto = double.tryParse(_montoController.text);

      final resultado = Gasto(
        id: widget.gastoParaEditar?.id ?? '',
        descripcion: _descripcionController.text,
        monto: monto!,
        categoria: _categoriaSeleccionada,
        fecha: _fechaSeleccionada,
      );

      Navigator.pop(context, resultado);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.gastoParaEditar == null ? 'Agregar Gasto' : 'Editar Gasto',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese una descripción.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(labelText: 'Monto'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null ||
                      double.tryParse(value) == null ||
                      double.tryParse(value)! <= 0) {
                    return 'Ingrese un monto válido (> 0).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: _categoriaSeleccionada,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: _categorias.map((String value) {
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
              const SizedBox(height: 20),

              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Fecha: ${DateFormat('dd/MM/yyyy').format(_fechaSeleccionada)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  TextButton(
                    onPressed: _presentarDatePicker,
                    child: const Text('Seleccionar Fecha'),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _guardarGasto,
                    child: Text(
                      widget.gastoParaEditar == null ? 'GUARDAR' : 'ACTUALIZAR',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
