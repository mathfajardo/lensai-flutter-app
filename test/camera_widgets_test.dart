import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lensai/camera/camera_widgets.dart';
import 'package:lensai/widgets/cena_pronta.dart';
import 'package:lensai/widgets/scenes.dart';

ui.Image _imagem() {
  final gravador = ui.PictureRecorder();
  Canvas(gravador).drawRect(
      const Rect.fromLTWH(0, 0, 2, 2), Paint()..color = Colors.red);
  return gravador.endRecording().toImageSync(2, 2);
}

void main() {
  test('recorteCover corta o excesso centralizado', () {
    expect(recorteCover(const Size(100, 50), const Size(50, 50)),
        const Rect.fromLTWH(25, 0, 50, 50));
    expect(recorteCover(const Size(100, 100), const Size(200, 100)),
        const Rect.fromLTWH(0, 25, 100, 50));
  });

  test('cada foto tem uma chave própria', () {
    expect(chaveDaFoto(_imagem()), isNot(chaveDaFoto(_imagem())));
  });

  testWidgets('sem câmera, CenaOuFoto usa a cena desenhada', (tester) async {
    String? chave;
    await tester.pumpWidget(MaterialApp(
      home: CenaOuFoto(
        cena: Cena.paisagem,
        builder: (base, c) {
          chave = c;
          return const SizedBox();
        },
      ),
    ));
    expect(chave, 'paisagem');
  });
}
