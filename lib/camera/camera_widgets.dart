import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../widgets/cena_pronta.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/scenes.dart';
import 'fonte_camera.dart';

class CameraAoVivo extends StatelessWidget {
  const CameraAoVivo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: fonteCamera,
      builder: (context, _) {
        final controller = fonteCamera.controller;
        if (controller == null || !controller.value.isInitialized) {
          return const ColoredBox(
            color: Colors.black,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.aspectRatio * 1000,
              height: 1000,
              child: CameraPreview(controller),
            ),
          ),
        );
      },
    );
  }
}

class ForaAoVivo extends StatelessWidget {
  const ForaAoVivo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [CameraAoVivo(), ColoredBox(color: Colors.black38)],
    );
  }
}

class CenaOuFoto extends StatelessWidget {
  const CenaOuFoto({super.key, required this.cena, required this.builder});

  final Cena cena;
  final Widget Function(Desenho base, String chave) builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: fonteCamera,
      builder: (context, _) {
        if (!fonteCamera.ativa) return builder(desenhoDe(cena), cena.name);
        final foto = fonteCamera.foto;
        if (foto == null) {
          return Stack(
            fit: StackFit.expand,
            children: [
              const CameraAoVivo(),
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: FilledButton.icon(
                    onPressed: fonteCamera.capturar,
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 18),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Capturar'),
                  ),
                ),
              ),
            ],
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            builder(desenhoDaFoto(foto), chaveDaFoto(foto)),
            Positioned(
              bottom: 24,
              right: 24,
              child: Pilula(
                rotulo: 'Nova foto',
                selecionada: false,
                onTap: fonteCamera.descartarFoto,
              ),
            ),
          ],
        );
      },
    );
  }
}
