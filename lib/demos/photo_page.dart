import 'package:flutter/material.dart';

import '../camera/camera_widgets.dart';
import '../camera/fonte_camera.dart';
import '../widgets/cena_pronta.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/lens.dart';
import '../widgets/scenes.dart';

class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key});

  @override
  State<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<PhotoPage> {
  static const _cores = {
    'Marrom': Color(0xFF5D3A1A),
    'Âmbar': Color(0xFF9A5B13),
    'Cinza': Color(0xFF3C3C3C),
    'Verde-grafite': Color(0xFF2F3B2F),
    'Safira': Color(0xFF1C2E6B),
    'Ametista': Color(0xFF4B2668),
    'Esmeralda': Color(0xFF0E5A3A),
    'Rubi': Color(0xFF6E1423),
  };

  bool _fotossensivel = true;
  double _luz = 0;
  String _cor = 'Cinza';

  @override
  Widget build(BuildContext context) {
    final f = 0.6 + 0.6 * _luz;
    final brilho = ColorFilter.matrix(
        [f, 0, 0, 0, 0, 0, f, 0, 0, 0, 0, 0, f, 0, 0, 0, 0, 0, 1, 0]);
    final opacidade = _fotossensivel ? _luz * 0.8 : 0.0;
    return DemoScaffold(
      titulo: 'Photo',
      comCamera: true,
      children: [
        ListenableBuilder(
          listenable: fonteCamera,
          builder: (context, _) => fonteCamera.ativa
              ? LensView(
                  fora: const ForaAoVivo(),
                  dentro: Stack(
                    fit: StackFit.expand,
                    children: [
                      const CameraAoVivo(),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        color: _cores[_cor]!.withValues(alpha: opacidade),
                      ),
                    ],
                  ),
                )
              : CenaPronta(
                  camadas: {
                    'nitida': desenhoDe(Cena.estrada),
                    'desfocada': desfocado(desenhoDe(Cena.estrada)),
                  },
                  builder: (imagens) {
                    final [nitida, desfocada] = imagens;
                    return LensView(
                      fora: ImagemView(desfocada, filtro: brilho),
                      dentro: Stack(
                        fit: StackFit.expand,
                        children: [
                          ImagemView(nitida, filtro: brilho),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            color: _cores[_cor]!.withValues(alpha: opacidade),
                          ),
                        ],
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
              Pilula(
                rotulo: 'Incolor',
                selecionada: !_fotossensivel,
                onTap: () => setState(() => _fotossensivel = false),
              ),
              const SizedBox(width: 8),
              Pilula(
                rotulo: 'Fotossensível',
                selecionada: _fotossensivel,
                onTap: () => setState(() => _fotossensivel = true),
              ),
            ],
          ),
        ),
        Positioned(
          left: 16,
          top: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in _cores.entries)
                Pilula(
                  rotulo: e.key,
                  ponto: e.value,
                  selecionada: e.key == _cor,
                  onTap: () => setState(() => _cor = e.key),
                ),
            ],
          ),
        ),
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 520,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.home_outlined, color: Colors.white),
                  Expanded(
                    child: Slider(
                      value: _luz,
                      onChanged: (v) => setState(() => _luz = v),
                    ),
                  ),
                  const Icon(Icons.wb_sunny, color: Colors.amber),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
