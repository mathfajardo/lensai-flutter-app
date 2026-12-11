import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'scenes.dart';

typedef Desenho = void Function(Canvas canvas, Size size);

Desenho desenhoDe(Cena c) => (canvas, size) => desenharCena(c, canvas, size);

Rect recorteCover(Size imagem, Size destino) {
  final escala =
      max(destino.width / imagem.width, destino.height / imagem.height);
  final w = destino.width / escala, h = destino.height / escala;
  return Rect.fromLTWH((imagem.width - w) / 2, (imagem.height - h) / 2, w, h);
}

Desenho desenhoDaFoto(ui.Image foto) => (canvas, size) => canvas.drawImageRect(
      foto,
      recorteCover(Size(foto.width.toDouble(), foto.height.toDouble()), size),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );

String chaveDaFoto(ui.Image foto) => 'foto-${identityHashCode(foto)}';

Desenho desfocado(Desenho desenho, {double sigma = 6}) => (canvas, size) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      );
      desenho(canvas, size);
      canvas.restore();
    };

class CenaPronta extends StatefulWidget {
  const CenaPronta({super.key, required this.camadas, required this.builder});

  final Map<String, Desenho> camadas;
  final Widget Function(List<ui.Image> imagens) builder;

  @override
  State<CenaPronta> createState() => _CenaProntaState();
}

class _CenaProntaState extends State<CenaPronta> {
  final _cache = <String, ui.Image>{};
  Size? _tamanho;
  double? _dpr;

  @override
  void dispose() {
    _descartar((_) => true);
    super.dispose();
  }

  void _descartar(bool Function(String chave) sai) {
    _cache.removeWhere((chave, imagem) {
      if (!sai(chave)) return false;
      imagem.dispose();
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, c) {
        final tamanho = c.biggest;
        if (tamanho != _tamanho || dpr != _dpr) {
          _descartar((_) => true);
          _tamanho = tamanho;
          _dpr = dpr;
        }
        _descartar((chave) => !widget.camadas.containsKey(chave));
        return widget.builder([
          for (final e in widget.camadas.entries)
            _cache.putIfAbsent(e.key, () => _renderizar(e.value, tamanho, dpr)),
        ]);
      },
    );
  }

  ui.Image _renderizar(Desenho desenho, Size tamanho, double dpr) {
    final gravador = ui.PictureRecorder();
    final canvas = Canvas(gravador)..scale(dpr);
    desenho(canvas, tamanho);
    final figura = gravador.endRecording();
    final imagem = figura.toImageSync(
        (tamanho.width * dpr).round(), (tamanho.height * dpr).round());
    figura.dispose();
    return imagem;
  }
}

class ImagemView extends StatelessWidget {
  const ImagemView(this.imagem, {super.key, this.filtro});

  final ui.Image imagem;
  final ColorFilter? filtro;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _ImagemPainter(imagem, filtro)),
    );
  }
}

class _ImagemPainter extends CustomPainter {
  const _ImagemPainter(this.imagem, this.filtro);

  final ui.Image imagem;
  final ColorFilter? filtro;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      imagem,
      Rect.fromLTWH(0, 0, imagem.width.toDouble(), imagem.height.toDouble()),
      Offset.zero & size,
      Paint()
        ..colorFilter = filtro
        ..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_ImagemPainter oldDelegate) =>
      oldDelegate.imagem != imagem || oldDelegate.filtro != filtro;
}
