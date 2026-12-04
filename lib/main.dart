import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dominio/pasaporte.dart';
import 'presentacion/pantalla_inicio.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // La brújula y la cámara se comportan mejor con el teléfono en vertical.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(DoloresArApp(pasaporte: Pasaporte()));
}

class DoloresArApp extends StatelessWidget {
  final Pasaporte pasaporte;
  final bool usarCamara;
  const DoloresArApp({super.key, required this.pasaporte, this.usarCamara = true});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dolores AR',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
        home: PantallaInicio(pasaporte: pasaporte, usarCamara: usarCamara),
      );
}
