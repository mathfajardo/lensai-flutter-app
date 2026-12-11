import 'package:flutter/material.dart';

import '../camera/camera_widgets.dart';
import '../widgets/cena_pronta.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/lens.dart';
import '../widgets/scenes.dart';

class DigitalPage extends StatelessWidget {
  const DigitalPage({super.key});

  static Desenho _convencional(Desenho base) => (canvas, size) {
    final tela = Offset.zero & size;
    base(canvas, size);
    canvas.saveLayer(tela, Paint());
    desfocado(base, sigma: 5)(canvas, size);
    canvas.drawRect(
      tela,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const RadialGradient(
          radius: 0.6,
          colors: [Colors.transparent, Colors.black],
          stops: [0.4, 0.85],
        ).createShader(tela),
    );
    canvas.restore();
  };

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      titulo: 'Digital',
      comCamera: true,
      children: [
        CenaOuFoto(
          cena: Cena.paisagem,
          builder: (base, chave) => CenaPronta(
            camadas: {
              'nitida-$chave': base,
              'desfocada-$chave': desfocado(base),
              'convencional-$chave': _convencional(base),
            },
            builder: (imagens) {
              final [nitida, desfocada, convencional] = imagens;
              return SplitCompare(
                rotuloEsquerda: 'Convencional',
                rotuloDireita: 'Digital',
                esquerda: LensView(
                  fora: ImagemView(desfocada),
                  dentro: ImagemView(convencional),
                ),
                direita: LensView(
                  fora: ImagemView(desfocada),
                  dentro: ImagemView(nitida),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
