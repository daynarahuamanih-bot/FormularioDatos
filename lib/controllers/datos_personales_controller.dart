import 'package:shared_preferences/shared_preferences.dart';

class DatosPersonalesController {
  static const String _keyNombre = 'estudiante_nombre';
  static const String _keyEdad = 'estudiante_edad';
  static const String _keyCarrera = 'estudiante_carrera';
  static const String _keyModoOscuro = 'preferencia_modo_oscuro';

  static const List<String> carrerasDisponibles = [
    'Desarrollo de Sistemas de Información',
    'Enfermería Técnica',
    'Producción Agropecuaria',
    'Construcción Civil',
    'Contabilidad',
  ];

  String nombre = '';
  String edad = '';
  String? carrera;
  bool modoOscuro = false;

  Future<void> cargarTodo() async {
    final prefs = await SharedPreferences.getInstance();
    nombre = prefs.getString(_keyNombre) ?? '';
    final int? edadGuardada = prefs.getInt(_keyEdad);
    edad = edadGuardada != null ? edadGuardada.toString() : '';

    final String? carreraGuardada = prefs.getString(_keyCarrera);
    carrera = carrerasDisponibles.contains(carreraGuardada)
        ? carreraGuardada
        : null;

    modoOscuro = prefs.getBool(_keyModoOscuro) ?? false;
  }

  Future<void> guardarDatos({
    required String nuevoNombre,
    required int? nuevaEdad,
    required String? nuevaCarrera,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    nombre = nuevoNombre.trim();
    await prefs.setString(_keyNombre, nombre);

    if (nuevaEdad != null) {
      edad = nuevaEdad.toString();
      await prefs.setInt(_keyEdad, nuevaEdad);
    } else {
      edad = '';
      await prefs.remove(_keyEdad);
    }

    carrera = nuevaCarrera;
    if (nuevaCarrera != null && nuevaCarrera.isNotEmpty) {
      await prefs.setString(_keyCarrera, nuevaCarrera);
    } else {
      await prefs.remove(_keyCarrera);
    }
  }

  Future<void> eliminarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    nombre = '';
    edad = '';
    carrera = null;

    await prefs.remove(_keyNombre);
    await prefs.remove(_keyEdad);
    await prefs.remove(_keyCarrera);
  }

  Future<void> cambiarModoOscuro(bool activado) async {
    final prefs = await SharedPreferences.getInstance();
    modoOscuro = activado;
    await prefs.setBool(_keyModoOscuro, activado);
  }
}