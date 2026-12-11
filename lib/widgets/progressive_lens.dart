import 'dart:ui';

import 'package:flutter/material.dart';

import '../camera/camera_widgets.dart';
import 'cena_pronta.dart';
import 'lens.dart';
import 'scenes.dart';

class ProgressiveLensView extends StatelessWidget {
  const ProgressiveLensView({
    super.key,
    required this.cena,
    required this.largura,
  });

  final Cena cena;
  final double largura;

  @override
  Widget build(BuildContext context) {
    return CenaOuFoto(
      cena: cena,
      builder: (base, chave) => CenaPronta(
        camadas: {'nitida-$chave': base, 'desfocada-$chave': desfocado(base)},
        builder: (imagens) {
          final [nitida, desfocada] = imagens;
          return LensView(
            fora: ImagemView(desfocada),
            dentro: Stack(
              fit: StackFit.expand,
              children: [
                ImagemView(nitida),
                ClipPath(
                  clipper: _ZonasLaterais(largura),
                  child: ImagemView(desfocada),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ZonasLaterais extends CustomClipper<Path> {
  const _ZonasLaterais(this.largura);

  final double largura;

  @override
  Path getClip(Size size) {
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      _corredor(lensRect(size)),
    );
  }

  Path _corredor(Rect r) {
    final cx = r.center.dx, w = r.width, h = r.height, t = r.top;
    final meio = w * lerpDouble(0.04, 0.14, largura)!;
    final perto = w * lerpDouble(0.10, 0.24, largura)!;
    final longe = t + h * lerpDouble(0.32, 0.44, largura)!;
    return Path()
      ..moveTo(r.left - 20, r.top - 20)
      ..lineTo(r.right + 20, r.top - 20)
      ..lineTo(r.right + 20, longe)
      ..cubicTo(
        cx + w * 0.25,
        longe,
        cx + meio,
        t + h * 0.48,
        cx + meio,
        t + h * 0.62,
      )
      ..cubicTo(
        cx + meio,
        t + h * 0.74,
        cx + perto,
        t + h * 0.78,
        cx + perto,
        t + h * 0.90,
      )
      ..lineTo(cx + perto, r.bottom + 20)
      ..lineTo(cx - perto, r.bottom + 20)
      ..lineTo(cx - perto, t + h * 0.90)
      ..cubicTo(
        cx - perto,
        t + h * 0.78,
        cx - meio,
        t + h * 0.74,
        cx - meio,
        t + h * 0.62,
      )
      ..cubicTo(
        cx - meio,
        t + h * 0.48,
        cx - w * 0.25,
        longe,
        r.left - 20,
        longe,
      )
      ..close();
  }

  @override
  bool shouldReclip(_ZonasLaterais oldClipper) => oldClipper.largura != largura;
}
