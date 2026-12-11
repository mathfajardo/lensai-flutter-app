import 'dart:math';

import 'package:flutter/material.dart';

enum Cena { paisagem, cidadeNoite, estrada, agua, escritorio }

void desenharCena(Cena cena, Canvas canvas, Size size) {
  final CustomPainter painter = switch (cena) {
    Cena.paisagem => const _PaisagemPainter(),
    Cena.cidadeNoite => const CidadeNoitePainter(),
    Cena.estrada => const _EstradaPainter(),
    Cena.agua => const _AguaPainter(),
    Cena.escritorio => const _EscritorioPainter(),
  };
  painter.paint(canvas, size);
}

void _gradienteVertical(Canvas canvas, Rect r, List<Color> cores,
    [List<double>? stops]) {
  canvas.drawRect(
    r,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: cores,
        stops: stops,
      ).createShader(r),
  );
}

class _PaisagemPainter extends CustomPainter {
  const _PaisagemPainter();

  static const _baloes = [
    (0.20, 0.38, 0.065, [Color(0xFF3E7CB1), Color(0xFFF2F2F2)]),
    (0.36, 0.52, 0.085, [Color(0xFFFF8C1A), Color(0xFFFFC233)]),
    (0.55, 0.30, 0.050, [Color(0xFFD7263D), Color(0xFFF2F2F2)]),
    (0.64, 0.56, 0.095, [Color(0xFFD7263D), Color(0xFFFFE3E3)]),
    (0.78, 0.40, 0.070, [Color(0xFF2E8B57), Color(0xFFFFC233)]),
    (0.88, 0.22, 0.035, [Color(0xFF7B2CBF), Color(0xFFFF8C1A)]),
    (0.10, 0.18, 0.030, [Color(0xFFFFC233), Color(0xFFD7263D)]),
  ];

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    _gradienteVertical(canvas, Offset.zero & s,
        const [Color(0xFF6B5CA5), Color(0xFFE88FB0), Color(0xFFFFC48A)],
        const [0, 0.5, 0.75]);
    canvas.drawCircle(Offset(w * 0.72, h * 0.50), h * 0.06,
        Paint()..color = const Color(0xFFFFE6B0));

    final montanhas = Path()..moveTo(0, h);
    for (var i = 0; i <= 12; i++) {
      montanhas.lineTo(w * i / 12, h * (0.56 + 0.05 * sin(i * 1.7)));
    }
    montanhas
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(montanhas, Paint()..color = const Color(0xFF7A5C8E));

    final colina = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.25, h * 0.62, w * 0.5, h * 0.70)
      ..quadraticBezierTo(w * 0.75, h * 0.78, w, h * 0.66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(colina, Paint()..color = const Color(0xFF5E8C4A));

    final frente = Path()
      ..moveTo(0, h * 0.86)
      ..quadraticBezierTo(w * 0.4, h * 0.76, w, h * 0.88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frente, Paint()..color = const Color(0xFF3F6B35));

    for (final b in _baloes) {
      _balao(canvas, Offset(w * b.$1, h * b.$2), h * b.$3, b.$4);
    }
  }

  void _balao(Canvas canvas, Offset c, double r, List<Color> cores) {
    final envelope = Path.combine(
      PathOperation.union,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()
        ..moveTo(c.dx - r * 0.85, c.dy + r * 0.5)
        ..quadraticBezierTo(c.dx, c.dy + r * 1.6, c.dx + r * 0.85, c.dy + r * 0.5)
        ..close(),
    );
    canvas.save();
    canvas.clipPath(envelope);
    for (var i = -3; i <= 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(c.dx + i * r * 0.4 - r * 0.2, c.dy - r, r * 0.4, r * 2.4),
        Paint()..color = cores[i.abs() % cores.length],
      );
    }
    final limites = envelope.getBounds();
    canvas.drawRect(
      limites,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          colors: [
            Colors.white.withValues(alpha: 0.35),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.3),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(limites),
    );
    canvas.restore();

    final cesto = Rect.fromLTWH(c.dx - r * 0.18, c.dy + r * 1.75, r * 0.36, r * 0.28);
    final corda = Paint()
      ..color = const Color(0xFF4A3426)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(c.dx - r * 0.3, c.dy + r * 1.3), cesto.topLeft, corda);
    canvas.drawLine(Offset(c.dx + r * 0.3, c.dy + r * 1.3), cesto.topRight, corda);
    canvas.drawRect(cesto, Paint()..color = const Color(0xFF6B4A2F));
  }

  @override
  bool shouldRepaint(_PaisagemPainter oldDelegate) => false;
}

class CidadeNoitePainter extends CustomPainter {
  const CidadeNoitePainter();

  static List<Offset> luzes(Size s) {
    final w = s.width, h = s.height;
    return [
      Offset(w * 0.27, h * 0.40),
      Offset(w * 0.50, h * 0.36),
      Offset(w * 0.73, h * 0.40),
      Offset(w * 0.32, h * 0.72),
      Offset(w * 0.39, h * 0.72),
      Offset(w * 0.58, h * 0.74),
      Offset(w * 0.66, h * 0.74),
    ];
  }

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final rnd = Random(3);
    _gradienteVertical(canvas, Offset.zero & s,
        const [Color(0xFF0B1026), Color(0xFF2A1F4A), Color(0xFF3A2A50)],
        const [0, 0.6, 0.78]);

    final chao = h * 0.66;
    var x = 0.0;
    while (x < w) {
      final bw = w * (0.06 + rnd.nextDouble() * 0.06);
      final bh = h * (0.30 + rnd.nextDouble() * 0.45);
      final predio = Rect.fromLTWH(x, chao - bh, bw, bh);
      canvas.drawRect(
        predio,
        Paint()
          ..color = Color.lerp(const Color(0xFF151A2E), const Color(0xFF2B2F45),
              rnd.nextDouble())!,
      );
      final janela = Paint()..color = const Color(0xD9FFD36B);
      for (var jy = predio.top + 10; jy < chao - 14; jy += 16) {
        for (var jx = predio.left + 6; jx < predio.right - 10; jx += 12) {
          if (rnd.nextDouble() < 0.4) {
            canvas.drawRect(Rect.fromLTWH(jx, jy, 6, 8), janela);
          }
        }
      }
      x += bw + 2;
    }

    canvas.drawRect(Rect.fromLTWH(0, chao, w, h - chao),
        Paint()..color = const Color(0xFF1E1E24));
    final faixa = Paint()..color = const Color(0xFFBDBDBD);
    for (var fx = 0.0; fx < w; fx += 90) {
      canvas.drawRect(Rect.fromLTWH(fx, h * 0.86, 50, 4), faixa);
    }

    final l = luzes(s);
    final poste = Paint()
      ..color = const Color(0xFF3A3A44)
      ..strokeWidth = 4;
    for (final p in l.take(3)) {
      canvas.drawLine(p, Offset(p.dx, chao), poste);
    }
    final taxi = Paint()..color = const Color(0xFFD9A400);
    for (var i = 3; i < l.length; i += 2) {
      final a = l[i], b = l[i + 1];
      canvas.drawRRect(
        RRect.fromLTRBR(a.dx - w * 0.03, a.dy - h * 0.06, b.dx + w * 0.03,
            a.dy + h * 0.03, const Radius.circular(10)),
        taxi,
      );
    }

    for (final p in l) {
      final raio = h * 0.035;
      canvas.drawCircle(
        p,
        raio,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFFFFFF), Color(0xCCFFE9A8), Color(0x00FFE9A8)],
            stops: [0, 0.3, 1],
          ).createShader(Rect.fromCircle(center: p, radius: raio)),
      );
    }
  }

  @override
  bool shouldRepaint(CidadeNoitePainter oldDelegate) => false;
}

class _EstradaPainter extends CustomPainter {
  const _EstradaPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final horizonte = h * 0.45;
    _gradienteVertical(canvas, Rect.fromLTWH(0, 0, w, horizonte),
        const [Color(0xFF5FA8E0), Color(0xFFCFE6F5)]);
    canvas.drawCircle(Offset(w * 0.82, h * 0.12), h * 0.05,
        Paint()..color = const Color(0xFFFFF6D5));

    final serra = Path()
      ..moveTo(0, horizonte)
      ..lineTo(w * 0.15, horizonte - h * 0.08)
      ..lineTo(w * 0.32, horizonte - h * 0.03)
      ..lineTo(w * 0.55, horizonte - h * 0.10)
      ..lineTo(w * 0.78, horizonte - h * 0.04)
      ..lineTo(w, horizonte - h * 0.07)
      ..lineTo(w, horizonte)
      ..close();
    canvas.drawPath(serra, Paint()..color = const Color(0xFF8FA3B8));

    _gradienteVertical(canvas, Rect.fromLTWH(0, horizonte, w, h - horizonte),
        const [Color(0xFFD9B66B), Color(0xFFC49A4A)]);

    double bordaEsq(double y) =>
        w * 0.47 - (w * 0.32) * (y - horizonte) / (h - horizonte);
    double bordaDir(double y) => w - bordaEsq(y);

    final rnd = Random(5);
    final arbusto = Paint()..color = const Color(0xFF6E7F3A);
    for (var i = 0; i < 60; i++) {
      final y = horizonte + 6 + rnd.nextDouble() * (h - horizonte);
      final x = rnd.nextDouble() * w;
      if (x > bordaEsq(y) - 20 && x < bordaDir(y) + 20) continue;
      final t = 4 + (y - horizonte) / (h - horizonte) * 28;
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: t * 2, height: t), arbusto);
    }

    final estrada = Path()
      ..moveTo(bordaEsq(horizonte), horizonte)
      ..lineTo(bordaDir(horizonte), horizonte)
      ..lineTo(bordaDir(h), h)
      ..lineTo(bordaEsq(h), h)
      ..close();
    canvas.drawPath(estrada, Paint()..color = const Color(0xFF5B5B5E));

    final faixa = Paint()..color = const Color(0xFFF2E6B3);
    for (var y = horizonte + 10; y < h; y += 14 + (y - horizonte) * 0.25) {
      final comp = 4 + (y - horizonte) * 0.12;
      final larg = 1 + (y - horizonte) / (h - horizonte) * 6;
      canvas.drawRect(
          Rect.fromLTWH(w / 2 - larg / 2, y, larg, comp), faixa);
    }
  }

  @override
  bool shouldRepaint(_EstradaPainter oldDelegate) => false;
}

class _AguaPainter extends CustomPainter {
  const _AguaPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    _gradienteVertical(canvas, Offset.zero & s,
        const [Color(0xFF5E9C7C), Color(0xFF2F6B55)]);

    _peixe(canvas, Offset(w * 0.38, h * 0.36), h * 0.26, -0.15,
        const Color(0xFFFF8A1F));
    _peixe(canvas, Offset(w * 0.55, h * 0.64), h * 0.22, 0.25,
        const Color(0xFFFF4A1A));

    final rnd = Random(11);
    final luz = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    for (var i = 0; i < 45; i++) {
      final a = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
      final b = a + Offset(rnd.nextDouble() * 200 - 100, rnd.nextDouble() * 200 - 100);
      final ctrl = Offset((a.dx + b.dx) / 2 + rnd.nextDouble() * 80 - 40,
          (a.dy + b.dy) / 2 + rnd.nextDouble() * 80 - 40);
      luz.strokeWidth = 1.5 + rnd.nextDouble() * 3;
      canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy),
          luz);
    }
  }

  void _peixe(Canvas canvas, Offset c, double l, double angulo, Color cor) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angulo);
    final p = Paint()..color = cor;
    canvas.drawPath(
      Path()
        ..moveTo(-l * 0.42, 0)
        ..lineTo(-l * 0.75, -l * 0.18)
        ..quadraticBezierTo(-l * 0.66, 0, -l * 0.75, l * 0.18)
        ..close(),
      p,
    );
    canvas.drawOval(
        Rect.fromCenter(center: Offset(l * 0.02, -l * 0.16), width: l * 0.22, height: l * 0.12),
        p);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(l * 0.02, l * 0.16), width: l * 0.22, height: l * 0.12),
        p);
    canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: l, height: l * 0.32), p);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(-l * 0.05, -l * 0.02), width: l * 0.3, height: l * 0.12),
        Paint()..color = Colors.white.withValues(alpha: 0.6));
    canvas.drawCircle(Offset(l * 0.38, -l * 0.05), l * 0.025,
        Paint()..color = Colors.black87);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AguaPainter oldDelegate) => false;
}

class _EscritorioPainter extends CustomPainter {
  const _EscritorioPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFE9E1D3));

    final janela = Rect.fromLTRB(w * 0.30, h * 0.10, w * 0.70, h * 0.36);
    _gradienteVertical(canvas, janela,
        const [Color(0xFF6FB3E8), Color(0xFFD8EEFA)]);
    final predios = Paint()..color = const Color(0xFF9AAABB);
    final rnd = Random(2);
    for (var x = janela.left; x < janela.right; x += janela.width / 9) {
      final ph = janela.height * (0.2 + rnd.nextDouble() * 0.45);
      canvas.drawRect(
          Rect.fromLTRB(x, janela.bottom - ph, x + janela.width / 10, janela.bottom),
          predios);
    }
    final moldura = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = Colors.white;
    canvas.drawRect(janela, moldura);
    canvas.drawLine(janela.topCenter, janela.bottomCenter, moldura);

    final mesa = h * 0.62;
    _gradienteVertical(canvas, Rect.fromLTWH(0, mesa, w, h - mesa),
        const [Color(0xFFB07A45), Color(0xFF8A5A2E)]);

    final monitor = Rect.fromLTRB(w * 0.40, h * 0.40, w * 0.60, h * 0.57);
    canvas.drawRect(Rect.fromLTRB(w * 0.49, h * 0.57, w * 0.51, mesa),
        Paint()..color = const Color(0xFF333333));
    canvas.drawRRect(RRect.fromRectAndRadius(monitor, const Radius.circular(6)),
        Paint()..color = const Color(0xFF222222));
    final tela = monitor.deflate(6);
    canvas.drawRect(tela, Paint()..color = const Color(0xFFDDEBF7));
    final linhaTela = Paint()..color = const Color(0xFF6C8BA8);
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
          Rect.fromLTWH(tela.left + 10, tela.top + 12 + i * 16,
              tela.width * (0.5 + (i % 3) * 0.15), 6),
          linhaTela);
    }

    canvas.save();
    canvas.translate(w * 0.5, h * 0.71);
    canvas.rotate(-0.04);
    final papel = Rect.fromCenter(center: Offset.zero, width: w * 0.18, height: h * 0.14);
    canvas.drawRect(papel, Paint()..color = Colors.white);
    final texto = Paint()..color = const Color(0xFF555555);
    for (var i = 0; i < 9; i++) {
      canvas.drawRect(
          Rect.fromLTWH(papel.left + 10, papel.top + 12 + i * (papel.height - 24) / 9,
              (papel.width - 20) * (i % 4 == 3 ? 0.6 : 1), 3),
          texto);
    }
    canvas.restore();

    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.64, h * 0.64, w * 0.04, h * 0.08),
            const Radius.circular(6)),
        Paint()..color = const Color(0xFFE36414));
  }

  @override
  bool shouldRepaint(_EscritorioPainter oldDelegate) => false;
}
