import 'package:dolores_ar/datos/fuentes_simuladas.dart';
import 'package:dolores_ar/dominio/catalogo.dart';
import 'package:dolores_ar/dominio/pasaporte.dart';
import 'package:dolores_ar/main.dart';
import 'package:dolores_ar/presentacion/ar_viewmodel.dart';
import 'package:dolores_ar/presentacion/pantalla_ar.dart';
import 'package:dolores_ar/presentacion/pantalla_inicio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Recorre Dolores AR en el emulador (modo demo, sin GPS ni brújula reales)
/// y toma una captura de cada momento.
/// Se corre con: flutter drive --driver=test_driver/integration_test.dart --target=integration_test/capturas_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('modo demo de Dolores AR con capturas', (tester) async {
    Future<void> foto(String nombre) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(nombre);
    }

    final pasaporte = Pasaporte();
    final brujula = BrujulaSimulada(20);

    Future<void> girarA(double grados) async {
      // La brújula se suaviza: se mandan varias lecturas hasta llegar.
      for (var i = 0; i < 40; i++) {
        brujula.girar(grados);
      }
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(DoloresArApp(pasaporte: pasaporte, usarCamara: false));
    await binding.convertFlutterSurfaceToImage();
    await foto('01_inicio_y_pasaporte');

    // Modo demo: "teletransportado" a la Plaza Principal.
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute<void>(
      builder: (_) => PantallaAr(
        usarCamara: false,
        crearVm: () => ArViewModel(
          posicion: PosicionSimulada(puntoDemo),
          brujula: brujula,
          lugares: catalogoDolores,
          pasaporte: pasaporte,
        ),
        controlesDemo: DeslizadorRumbo(brujula: brujula),
      ),
    ));
    await tester.pumpAndSettle();
    await foto('02_mirando_al_norte_sello_conseguido');
    await tester.pump(const Duration(seconds: 5));

    await girarA(330);
    await foto('03_mirando_al_noroeste');

    await girarA(140);
    await foto('04_mirando_al_sureste');

    await girarA(20);
    await tester.tap(find.byKey(const Key('etiqueta_parroquia')));
    await foto('05_detalle_de_la_parroquia');
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();

    nav.pop();
    await tester.pumpAndSettle();
    await foto('06_pasaporte_con_sellos');
  });
}
