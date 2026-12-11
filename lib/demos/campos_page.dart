import 'package:flutter/material.dart';

import '../widgets/demo_scaffold.dart';
import '../widgets/progressive_lens.dart';
import '../widgets/scenes.dart';

class CamposPage extends StatefulWidget {
  const CamposPage({super.key});

  @override
  State<CamposPage> createState() => _CamposPageState();
}

class _CamposPageState extends State<CamposPage> {
  static const _desenhos = {'Essencial': 0.0, 'Avançada': 0.5, 'Premium': 1.0};

  String _desenho = 'Avançada';

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      titulo: 'Campos',
      comCamera: true,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: _desenhos[_desenho]!),
          duration: const Duration(milliseconds: 500),
          builder: (context, largura, _) => ProgressiveLensView(
            cena: Cena.paisagem,
            largura: largura,
          ),
        ),
        Positioned(
          top: 72,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final d in _desenhos.keys)
                Pilula(
                  rotulo: d,
                  selecionada: d == _desenho,
                  onTap: () => setState(() => _desenho = d),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
