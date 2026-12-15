import 'dart:math';

import 'package:flutter/material.dart';

import '../camera/camera_widgets.dart';
import '../camera/fonte_camera.dart';
import '../widgets/cena_pronta.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/lens.dart';
import '../widgets/scenes.dart';

List<double> _matriz(double saturacao, double brilho) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  final sr = (1 - saturacao) * lr;
  final sg = (1 - saturacao) * lg;
  final sb = (1 - saturacao) * lb;
  return [
    (sr + saturacao) * brilho, sg * brilho, sb * brilho, 0, 0,
    sr * brilho, (sg + saturacao) * brilho, sb * brilho, 0, 0,
    sr * brilho, sg * brilho, (sb + saturacao) * brilho, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

Desenho _filtrado(Cena cena, List<double> matriz) => (canvas, size) {
  canvas.saveLayer(
    Offset.zero & size,
    Paint()..colorFilter = ColorFilter.matrix(matriz),
  );
  desenharCena(cena, canvas, size);
  canvas.restore();
};

class PolarizadoPage extends StatefulWidget {
  const PolarizadoPage({super.key});

  @override
  State<PolarizadoPage> createState() => _PolarizadoPageState();
}

class _PolarizadoPageState extends State<PolarizadoPage> {
  static const _cenas = {'Praia': Cena.agua, 'Estrada': Cena.estrada};

  String _nome = 'Praia';

  @override
  Widget build(BuildContext context) {
    final tipo = _cenas[_nome]!;
    return DemoScaffold(
      titulo: 'Polarizado',
      comCamera: true,
      children: [
        ListenableBuilder(
          listenable: fonteCamera,
          builder: (context, _) => fonteCamera.ativa
              ? CenaPronta(
                  camadas: {
                    'ofuscamento-$_nome': (canvas, size) =>
                        _OfuscamentoPainter(tipo).paint(canvas, size),
                  },
                  builder: (imagens) {
                    final [ofuscamento] = imagens;
                    return SplitCompare(
                      rotuloEsquerda: 'Polarizado',
                      rotuloDireita: 'Comum',
                      esquerda: const LensView(
                        fora: ForaAoVivo(),
                        dentro: Stack(
                          fit: StackFit.expand,
                          children: [
                            CameraAoVivo(),
                            ColoredBox(color: Color(0x55203040)),
                          ],
                        ),
                      ),
                      direita: LensView(
                        fora: const ForaAoVivo(),
                        dentro: Stack(
                          fit: StackFit.expand,
                          children: [
                            const CameraAoVivo(),
                            ImagemView(ofuscamento),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : CenaPronta(
                  camadas: {
                    'desfocada-$_nome': desfocado(desenhoDe(tipo)),
                    'polarizado-$_nome': _filtrado(tipo, _matriz(1.25, 0.85)),
                    'comum-$_nome': (canvas, size) {
                      _filtrado(tipo, _matriz(0.7, 1.05))(canvas, size);
                      _OfuscamentoPainter(tipo).paint(canvas, size);
                    },
                  },
                  builder: (imagens) {
                    final [desfocada, polarizado, comum] = imagens;
                    return SplitCompare(
                      rotuloEsquerda: 'Polarizado',
                      rotuloDireita: 'Comum',
                      esquerda: LensView(
                        fora: ImagemView(desfocada),
                        dentro: ImagemView(polarizado),
                      ),
                      direita: LensView(
                        fora: ImagemView(desfocada),
                        dentro: ImagemView(comum),
                      ),
                    );
                  },
                ),
        ),
        Positioned(
          top: 72,
          right: 16,
          child: Row(
            children: [
              for (final n in _cenas.keys) ...[
                const SizedBox(width: 8),
                Pilula(
                  rotulo: n,
                  selecionada: n == _nome,
                  onTap: () => setState(() => _nome = n),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _OfuscamentoPainter extends CustomPainter {
  const _OfuscamentoPainter(this.cena);

  final Cena cena;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    if (cena == Cena.agua) {
      final rnd = Random(4);
      final reflexo = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      for (var i = 0; i < 18; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(rnd.nextDouble() * w, rnd.nextDouble() * h),
            width: 120 + rnd.nextDouble() * 260,
            height: 20 + rnd.nextDouble() * 50,
          ),
          reflexo,
        );
      }
    } else {
      canvas.drawOval(
        Rect.fromCenter(
          center: pontoDaCena(cena, const Offset(0.66, 0.80), size),
          width: w * 0.5,
          height: h * 0.14,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
      canvas.drawCircle(
        pontoDaCena(cena, const Offset(0.77, 0.07), size),
        h * 0.18,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
      );
    }
  }

  @override
  bool shouldRepaint(_OfuscamentoPainter oldDelegate) =>
      oldDelegate.cena != cena;
}
