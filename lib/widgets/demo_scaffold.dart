import 'package:flutter/material.dart';

import '../camera/fonte_camera.dart';
import 'menu_demos.dart';

class DemoScaffold extends StatelessWidget {
  const DemoScaffold({
    super.key,
    required this.titulo,
    required this.children,
    this.fundo = Colors.black,
    this.comCamera = false,
  });

  final String titulo;
  final List<Widget> children;
  final Color fundo;
  final bool comCamera;

  Future<void> _alternarCamera(BuildContext context) async {
    if (fonteCamera.ativa) {
      await fonteCamera.desligar();
      return;
    }
    await fonteCamera.ligar();
    final erro = fonteCamera.erro;
    if (erro != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      bottomNavigationBar: MenuDemos(atual: titulo),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ...children,
          Positioned(
            top: 16,
            left: 16,
            child: Material(
              color: Colors.black54,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        titulo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (comCamera)
            Positioned(
              top: 16,
              right: 16,
              child: ListenableBuilder(
                listenable: fonteCamera,
                builder: (context, _) => Pilula(
                  rotulo: 'Câmera',
                  selecionada: fonteCamera.ativa,
                  onTap: () => _alternarCamera(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class Pilula extends StatelessWidget {
  const Pilula({
    super.key,
    required this.rotulo,
    required this.selecionada,
    required this.onTap,
    this.ponto,
  });

  final String rotulo;
  final bool selecionada;
  final VoidCallback onTap;
  final Color? ponto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: selecionada
            ? Theme.of(context).colorScheme.secondary
            : Colors.black54,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ponto != null) ...[
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: ponto,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  rotulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
