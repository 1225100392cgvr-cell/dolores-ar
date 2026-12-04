import 'package:flutter/material.dart';

import '../datos/fuentes_reales.dart';
import '../datos/fuentes_simuladas.dart';
import '../dominio/catalogo.dart';
import '../dominio/geo.dart';
import '../dominio/pasaporte.dart';
import 'ar_viewmodel.dart';
import 'pantalla_ar.dart';
import 'pantalla_modelo3d.dart';

/// Punto de la Plaza Principal al que "teletransporta" el modo demo.
const puntoDemo = Coordenada(21.15600, -100.93175);

class PantallaInicio extends StatefulWidget {
  final Pasaporte pasaporte;
  final bool usarCamara;
  const PantallaInicio({super.key, required this.pasaporte, this.usarCamara = true});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  Future<void> _irReal() async {
    await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PantallaAr(
            usarCamara: widget.usarCamara,
            crearVm: () => ArViewModel(
              posicion: PosicionGps(),
              brujula: BrujulaReal(),
              lugares: catalogoDolores,
              pasaporte: widget.pasaporte,
            ),
          ),
        ));
    if (mounted) setState(() {}); // refresca las palomitas del pasaporte
  }

  Future<void> _irDemo() async {
    // Te "teletransporta" a la Plaza Principal para practicar en el salón.
    final brujula = BrujulaSimulada();
    await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PantallaAr(
            usarCamara: widget.usarCamara,
            crearVm: () => ArViewModel(
              posicion: PosicionSimulada(puntoDemo),
              brujula: brujula,
              lugares: catalogoDolores,
              pasaporte: widget.pasaporte,
            ),
            controlesDemo: DeslizadorRumbo(brujula: brujula),
          ),
        ));
    brujula.cerrar();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pasaporte;
    return Scaffold(
      appBar: AppBar(title: const Text('Dolores AR'), backgroundColor: Colors.deepOrange.shade100),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Descubre Dolores Hidalgo con realidad aumentada', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text('Apunta tu teléfono y mira qué lugares históricos te rodean.'),
        const SizedBox(height: 8),
        Card(
          color: Colors.amber.shade50,
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Text('⚠️ Mira a tu alrededor, cuida tu paso y no cruces la calle viendo el teléfono. '
                'Tu ubicación se usa solo dentro del teléfono y no se envía a ningún servidor.'),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _irReal, icon: const Icon(Icons.explore), label: const Text('Explorar con GPS real')),
        const SizedBox(height: 10),
        OutlinedButton.icon(
            onPressed: _irDemo, icon: const Icon(Icons.school), label: const Text('Modo demo (salón de clases)')),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaModelo3D())),
          icon: const Icon(Icons.view_in_ar),
          label: const Text('Modelo 3D en tu espacio'),
        ),
        const SizedBox(height: 24),
        Text('Pasaporte turístico: ${p.total}/${catalogoDolores.length} sellos',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: p.progreso(catalogoDolores.length), minHeight: 8),
        const SizedBox(height: 8),
        for (final l in catalogoDolores)
          ListTile(
            leading: Text(l.emoji, style: const TextStyle(fontSize: 26)),
            title: Text(l.nombre),
            trailing: Icon(p.visitado(l.id) ? Icons.verified : Icons.circle_outlined,
                color: p.visitado(l.id) ? Colors.green : null),
          ),
      ]),
    );
  }
}

class DeslizadorRumbo extends StatefulWidget {
  final BrujulaSimulada brujula;
  const DeslizadorRumbo({super.key, required this.brujula});
  @override
  State<DeslizadorRumbo> createState() => _DeslizadorRumboState();
}

class _DeslizadorRumboState extends State<DeslizadorRumbo> {
  late double _grados = widget.brujula.ultimo;
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        const Text('Gira:', style: TextStyle(color: Colors.white)),
        Expanded(
          child: Slider(
            min: 0,
            max: 359,
            value: _grados,
            onChanged: (g) {
              setState(() => _grados = g);
              widget.brujula.girar(g);
            },
          ),
        ),
        Text('${_grados.round()}°', style: const TextStyle(color: Colors.white)),
      ]),
    );
  }
}
