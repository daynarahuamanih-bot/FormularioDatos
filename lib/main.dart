import 'package:flutter/material.dart';
import 'screen/screen_datos_personales.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AplicacionMovilesApp());
}

class AplicacionMovilesApp extends StatefulWidget {
  const AplicacionMovilesApp({super.key});

  @override
  State<AplicacionMovilesApp> createState() => _AplicacionMovilesAppState();
}

class _AplicacionMovilesAppState extends State<AplicacionMovilesApp> {
  bool _modoOscuro = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Formulario Datos Personales',
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: _modoOscuro ? ThemeMode.dark : ThemeMode.light,
      home: ScreenDatosPersonales(
        onModoOscuroChanged: (activado) {
          setState(() {
            _modoOscuro = activado;
          });
        },
      ),
    );
  }
}