import 'package:flutter/material.dart';
import '../controllers/datos_personales_controller.dart';

class ScreenDatosPersonales extends StatefulWidget {
  final ValueChanged<bool>? onModoOscuroChanged;

  const ScreenDatosPersonales({
    super.key,
    this.onModoOscuroChanged,
  });

  @override
  State<ScreenDatosPersonales> createState() => _ScreenDatosPersonalesState();
}

class _ScreenDatosPersonalesState extends State<ScreenDatosPersonales> {
  final DatosPersonalesController _controller = DatosPersonalesController();
  final TextEditingController _nombreInput = TextEditingController();
  final TextEditingController _edadInput = TextEditingController();

  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarInicial();
  }

  Future<void> _cargarInicial() async {
    await _controller.cargarTodo();

    setState(() {
      _nombreInput.text = _controller.nombre;
      _edadInput.text = _controller.edad;
      _cargando = false;
    });

    widget.onModoOscuroChanged?.call(_controller.modoOscuro);
  }

  Future<void> _guardar() async {
    final String nombreTexto = _nombreInput.text.trim();
    final int? edadNumero = int.tryParse(_edadInput.text.trim());

    if (nombreTexto.isEmpty) {
      _mensaje('Ingresa el nombre del estudiante.');
      return;
    }
    if (edadNumero == null || edadNumero <= 0) {
      _mensaje('Ingresa una edad válida.');
      return;
    }
    if (_controller.carrera == null) {
      _mensaje('Selecciona una carrera profesional.');
      return;
    }

    await _controller.guardarDatos(
      nuevoNombre: nombreTexto,
      nuevaEdad: edadNumero,
      nuevaCarrera: _controller.carrera,
    );

    setState(() {
      _nombreInput.text = _controller.nombre;
      _edadInput.text = _controller.edad;
    });

    _mensaje('Datos guardados correctamente.');
  }

  Future<void> _eliminar() async {
    await _controller.eliminarDatos();

    setState(() {
      _nombreInput.clear();
      _edadInput.clear();
    });

    _mensaje('Datos registrados eliminados.');
  }

  Future<void> _toggleModoOscuro(bool valor) async {
    await _controller.cambiarModoOscuro(valor);
    setState(() {});
    widget.onModoOscuroChanged?.call(valor);
  }

  void _mensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  void dispose() {
    _nombreInput.dispose();
    _edadInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hayDatos = _controller.nombre.isNotEmpty ||
        _controller.edad.isNotEmpty ||
        _controller.carrera != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Datos Personales')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    title: const Text('Modo oscuro'),
                    subtitle: Text(
                      _controller.modoOscuro ? 'Activado' : 'Desactivado',
                    ),
                    value: _controller.modoOscuro,
                    onChanged: _toggleModoOscuro,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nombreInput,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del estudiante',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _edadInput,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Edad',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.cake),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _controller.carrera,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Carrera profesional',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.school),
                    ),
                    hint: const Text('Selecciona una carrera'),
                    items: DatosPersonalesController.carrerasDisponibles
                        .map(
                          (carrera) => DropdownMenuItem<String>(
                            value: carrera,
                            child: Text(carrera),
                          ),
                        )
                        .toList(),
                    onChanged: (seleccionada) {
                      setState(() {
                        _controller.carrera = seleccionada;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _guardar,
                          icon: const Icon(Icons.save),
                          label: const Text('Guardar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _eliminar,
                          icon: const Icon(Icons.delete),
                          label: const Text('Eliminar'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: hayDatos
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Datos guardados',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Nombre: ${_controller.nombre}'),
                                Text('Edad: ${_controller.edad} años'),
                                Text(
                                  'Carrera: ${_controller.carrera ?? 'No especificada'}',
                                ),
                              ],
                            )
                          : const Text(
                              'No hay datos personales registrados actualmente.',
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}