import 'package:flutter/material.dart';

import '../widgets/demo_scaffold.dart';
import '../widgets/lens.dart';
import '../widgets/progressive_lens.dart';
import '../widgets/scenes.dart';

class AdicaoPage extends StatefulWidget {
  const AdicaoPage({super.key});

  @override
  State<AdicaoPage> createState() => _AdicaoPageState();
}

class _AdicaoPageState extends State<AdicaoPage> {
  double _adicao = 2.0;

  @override
  Widget build(BuildContext context) {
    final largura = 1 - (_adicao - 0.75) / 2.75;
    final rotulo = '+${_adicao.toStringAsFixed(2).replaceAll('.', ',')}';
    return DemoScaffold(
      titulo: 'Adição',
      comCamera: true,
      children: [
        ProgressiveLensView(
          cena: Cena.escritorio,
          largura: largura,
        ),
        LayoutBuilder(
          builder: (context, c) {
            final r = lensRect(c.biggest);
            return Stack(
              children: [
                _zona('Longe', r.right + 16, r.top + r.height * 0.2),
                _zona('Intermediário', r.right + 16, r.top + r.height * 0.6),
                _zona('Perto', r.right + 16, r.top + r.height * 0.9),
              ],
            );
          },
        ),
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 460,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Adição $rotulo',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                  Slider(
                    value: _adicao,
                    min: 0.75,
                    max: 3.5,
                    divisions: 11,
                    label: rotulo,
                    onChanged: (v) => setState(() => _adicao = v),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _zona(String texto, double x, double y) {
    return Positioned(
      left: x,
      top: y - 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(texto,
            style: const TextStyle(color: Colors.white, fontSize: 15)),
      ),
    );
  }
}
