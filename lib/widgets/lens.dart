import 'dart:math';

import 'package:flutter/material.dart';

Rect lensRect(Size tela) {
  final largura = min(tela.width * 0.62, tela.height * 1.25);
  return Rect.fromCenter(
    center: tela.center(Offset.zero),
    width: largura,
    height: largura * 0.62,
  );
}

Path lensPath(Rect r) {
  final w = r.width, h = r.height, l = r.left, t = r.top;
  return Path()
    ..moveTo(l + w * 0.08, t + h * 0.12)
    ..cubicTo(l + w * 0.35, t - h * 0.02, l + w * 0.75, t - h * 0.02,
        l + w * 0.95, t + h * 0.10)
    ..cubicTo(l + w * 1.02, t + h * 0.18, l + w * 1.0, t + h * 0.55,
        l + w * 0.88, t + h * 0.80)
    ..cubicTo(l + w * 0.75, t + h * 1.02, l + w * 0.30, t + h * 1.04,
        l + w * 0.12, t + h * 0.85)
    ..cubicTo(l - w * 0.02, t + h * 0.68, l - w * 0.03, t + h * 0.25,
        l + w * 0.08, t + h * 0.12)
    ..close();
}

class LensClipper extends CustomClipper<Path> {
  const LensClipper();

  @override
  Path getClip(Size size) => lensPath(lensRect(size));

  @override
  bool shouldReclip(LensClipper oldClipper) => false;
}

class LensView extends StatelessWidget {
  const LensView({super.key, required this.fora, required this.dentro});

  final Widget fora;
  final Widget dentro;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        fora,
        ClipPath(clipper: const LensClipper(), child: dentro),
        const IgnorePointer(child: CustomPaint(painter: _ContornoPainter())),
      ],
    );
  }
}

class _ContornoPainter extends CustomPainter {
  const _ContornoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = lensPath(lensRect(size));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(_ContornoPainter oldDelegate) => false;
}

class SplitCompare extends StatefulWidget {
  const SplitCompare({
    super.key,
    required this.esquerda,
    required this.direita,
    required this.rotuloEsquerda,
    required this.rotuloDireita,
  });

  final Widget esquerda;
  final Widget direita;
  final String rotuloEsquerda;
  final String rotuloDireita;

  @override
  State<SplitCompare> createState() => _SplitCompareState();
}

class _SplitCompareState extends State<SplitCompare> {
  double _fracao = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final x = c.maxWidth * _fracao;
        const estilo = TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (d) => setState(() {
            _fracao = (_fracao + d.delta.dx / c.maxWidth).clamp(0.05, 0.95);
          }),
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.direita,
              ClipRect(clipper: _ClipEsquerda(x), child: widget.esquerda),
              Positioned(
                left: x - 1,
                top: 0,
                bottom: 0,
                child: Container(width: 2, color: Colors.white70),
              ),
              Positioned(
                left: x - 220,
                width: 440,
                bottom: 24,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(widget.rotuloEsquerda, style: estilo),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.swap_horiz, color: Colors.white),
                          ),
                          Text(widget.rotuloDireita, style: estilo),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ClipEsquerda extends CustomClipper<Rect> {
  const _ClipEsquerda(this.x);

  final double x;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, x, size.height);

  @override
  bool shouldReclip(_ClipEsquerda oldClipper) => oldClipper.x != x;
}
