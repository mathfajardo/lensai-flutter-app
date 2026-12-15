import 'dart:math';

import 'package:flutter/material.dart';

import '../camera/camera_widgets.dart';
import '../camera/fonte_camera.dart';
import '../widgets/cena_pronta.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/lens.dart';
import '../widgets/scenes.dart';

const _luzesDaFoto = [
  Offset(0.14, 0.14),
  Offset(0.39, 0.17),
  Offset(0.21, 0.43),
  Offset(0.51, 0.46),
  Offset(0.84, 0.38),
  Offset(0.43, 0.62),
  Offset(0.48, 0.61),
  Offset(0.62, 0.65),
  Offset(0.68, 0.64),
];

List<Offset> _luzes(Size size) => [
  for (final p in _luzesDaFoto) pontoDaCena(Cena.cidadeNoite, p, size),
];

enum _Tratamento {
  antirreflexo('Antirreflexo'),
  luzAzul('Luz azul'),
  hidrofobico('Hidrofóbico'),
  antiAbrasivo('Anti-abrasivo'),
  lipoRepelente('Lipo-repelente'),
  antiestatico('Antiestático');

  const _Tratamento(this.nome);

  final String nome;
}

class ArPage extends StatefulWidget {
  const ArPage({super.key});

  @override
  State<ArPage> createState() => _ArPageState();
}

class _ArPageState extends State<ArPage> {
  _Tratamento _tratamento = _Tratamento.antirreflexo;

  @override
  Widget build(BuildContext context) {
    final tratamento = _tratamento;
    return DemoScaffold(
      titulo: 'AR',
      comCamera: true,
      children: [
        ListenableBuilder(
          listenable: fonteCamera,
          builder: (context, _) => fonteCamera.ativa
              ? CenaPronta(
                  camadas: {
                    'defeito-${tratamento.name}': (canvas, size) =>
                        _DefeitoPainter(tratamento).paint(canvas, size),
                  },
                  builder: (imagens) {
                    final [defeito] = imagens;
                    return SplitCompare(
                      rotuloEsquerda: 'Com',
                      rotuloDireita: 'Sem',
                      esquerda: const LensView(
                        fora: ForaAoVivo(),
                        dentro: CameraAoVivo(),
                      ),
                      direita: LensView(
                        fora: const ForaAoVivo(),
                        dentro: Stack(
                          fit: StackFit.expand,
                          children: [const CameraAoVivo(), ImagemView(defeito)],
                        ),
                      ),
                    );
                  },
                )
              : CenaPronta(
                  camadas: {
                    'nitida': desenhoDe(Cena.cidadeNoite),
                    'desfocada': desfocado(desenhoDe(Cena.cidadeNoite)),
                    'defeito-${tratamento.name}': (canvas, size) {
                      desenharCena(Cena.cidadeNoite, canvas, size);
                      _DefeitoPainter(tratamento).paint(canvas, size);
                    },
                  },
                  builder: (imagens) {
                    final [nitida, desfocada, defeito] = imagens;
                    return SplitCompare(
                      rotuloEsquerda: 'Com',
                      rotuloDireita: 'Sem',
                      esquerda: LensView(
                        fora: ImagemView(desfocada),
                        dentro: ImagemView(nitida),
                      ),
                      direita: LensView(
                        fora: ImagemView(desfocada),
                        dentro: ImagemView(defeito),
                      ),
                    );
                  },
                ),
        ),
        Positioned(
          left: 16,
          top: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final t in _Tratamento.values)
                Pilula(
                  rotulo: t.nome,
                  selecionada: t == _tratamento,
                  onTap: () => setState(() => _tratamento = t),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DefeitoPainter extends CustomPainter {
  const _DefeitoPainter(this.tratamento);

  final _Tratamento tratamento;

  @override
  void paint(Canvas canvas, Size size) {
    final r = lensRect(size);
    final rnd = Random(tratamento.index + 1);
    Offset ponto() => Offset(
      r.left + rnd.nextDouble() * r.width,
      r.top + rnd.nextDouble() * r.height,
    );

    switch (tratamento) {
      case _Tratamento.antirreflexo:
        canvas.drawRect(
          r,
          Paint()..color = Colors.white.withValues(alpha: 0.06),
        );
        final raio = Paint()
          ..color = Colors.white.withValues(alpha: 0.4)
          ..strokeWidth = 2;
        for (final l in _luzes(size)) {
          final halo = size.height * 0.08;
          canvas.drawCircle(
            l,
            halo,
            Paint()
              ..shader = const RadialGradient(
                colors: [Color(0x99FFF3D0), Color(0x00FFF3D0)],
              ).createShader(Rect.fromCircle(center: l, radius: halo)),
          );
          for (var a = 0; a < 4; a++) {
            final d = Offset(cos(a * pi / 4), sin(a * pi / 4)) * halo * 1.2;
            canvas.drawLine(l - d, l + d, raio);
          }
          canvas.drawCircle(
            Offset(size.width - l.dx, l.dy - size.height * 0.12),
            size.height * 0.015,
            Paint()
              ..color = const Color(0x66FFE8B0)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
          );
        }
      case _Tratamento.luzAzul:
        canvas.drawRect(
          r,
          Paint()..color = const Color(0xFF2F6BFF).withValues(alpha: 0.22),
        );
        for (final l in _luzes(size)) {
          canvas.drawCircle(
            l,
            size.height * 0.05,
            Paint()
              ..color = const Color(0x664D8BFF)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
          );
        }
      case _Tratamento.hidrofobico:
        for (var i = 0; i < 70; i++) {
          final c = ponto();
          final raio = 4 + rnd.nextDouble() * 16;
          canvas.drawCircle(
            c,
            raio,
            Paint()
              ..shader = RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.05),
                  Colors.white.withValues(alpha: 0.45),
                ],
              ).createShader(Rect.fromCircle(center: c, radius: raio)),
          );
          canvas.drawCircle(
            c - Offset(raio * 0.35, raio * 0.35),
            raio * 0.18,
            Paint()..color = Colors.white.withValues(alpha: 0.7),
          );
        }
      case _Tratamento.antiAbrasivo:
        final risco = Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white.withValues(alpha: 0.35);
        for (var i = 0; i < 45; i++) {
          final a = ponto();
          final ang = rnd.nextDouble() * pi;
          final comp = 20 + rnd.nextDouble() * 120;
          final b = a + Offset(cos(ang), sin(ang)) * comp;
          final ctrl =
              (a + b) / 2 +
              Offset(rnd.nextDouble() * 20 - 10, rnd.nextDouble() * 20 - 10);
          risco.strokeWidth = 0.8 + rnd.nextDouble() * 1.5;
          canvas.drawPath(
            Path()
              ..moveTo(a.dx, a.dy)
              ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy),
            risco,
          );
        }
      case _Tratamento.lipoRepelente:
        for (var i = 0; i < 4; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: ponto(),
              width: 120 + rnd.nextDouble() * 160,
              height: 60 + rnd.nextDouble() * 80,
            ),
            Paint()
              ..color = Colors.white.withValues(alpha: 0.12)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
          );
        }
        final digital = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white.withValues(alpha: 0.16);
        for (var d = 0; d < 2; d++) {
          final c = ponto();
          for (var i = 1; i <= 14; i++) {
            canvas.drawOval(
              Rect.fromCenter(center: c, width: i * 8.0, height: i * 11.0),
              digital,
            );
          }
        }
      case _Tratamento.antiestatico:
        for (var i = 0; i < 400; i++) {
          canvas.drawCircle(
            ponto(),
            0.6 + rnd.nextDouble() * 1.6,
            Paint()
              ..color = Color.lerp(
                Colors.white,
                Colors.grey,
                rnd.nextDouble(),
              )!.withValues(alpha: 0.3 + rnd.nextDouble() * 0.4),
          );
        }
        final fibra = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.5);
        for (var i = 0; i < 8; i++) {
          final a = ponto();
          canvas.drawPath(
            Path()
              ..moveTo(a.dx, a.dy)
              ..relativeQuadraticBezierTo(
                10,
                -15,
                25,
                rnd.nextDouble() * 20 - 10,
              ),
            fibra,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_DefeitoPainter oldDelegate) =>
      oldDelegate.tratamento != tratamento;
}
