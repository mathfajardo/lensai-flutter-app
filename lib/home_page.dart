import 'package:flutter/material.dart';

import 'demos/adicao_page.dart';
import 'demos/ar_page.dart';
import 'demos/campos_page.dart';
import 'demos/digital_page.dart';
import 'demos/espessura_page.dart';
import 'demos/photo_page.dart';
import 'demos/polarizado_page.dart';
import 'ordens_servico_page.dart';
import 'sessao.dart';
import 'tema.dart';
import 'widgets/painel_marca.dart';

class _Demo {
  const _Demo(this.nome, this.descricao, this.icone, this.pagina);

  final String nome;
  final String descricao;
  final IconData icone;
  final Widget pagina;
}

const _demos = [
  _Demo(
    'Campos',
    'Largura das zonas de visão',
    Icons.panorama_wide_angle,
    CamposPage(),
  ),
  _Demo(
    'Adição',
    'Longe, intermediário e perto',
    Icons.menu_book,
    AdicaoPage(),
  ),
  _Demo('Digital', 'Convencional x digital', Icons.blur_off, DigitalPage()),
  _Demo('Photo', 'Lentes fotossensíveis', Icons.wb_sunny_outlined, PhotoPage()),
  _Demo('AR', 'Tratamentos da lente', Icons.flare, ArPage()),
  _Demo('Polarizado', 'Fim do ofuscamento', Icons.waves, PolarizadoPage()),
  _Demo(
    'Espessura',
    'Compare índices e graus',
    Icons.straighten,
    EspessuraPage(),
  ),
  _Demo(
    'Ordens de serviço',
    'Em breve',
    Icons.receipt_long_outlined,
    OrdensServicoPage(),
  ),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.sessao});

  final Sessao sessao;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Scaffold(
      body: Row(
        children: [
          PainelMarca(
            rodape: Row(
              children: [
                const Icon(Icons.person_outline, color: Colors.white70),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sessao.nome,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                TextButton.icon(
                  onPressed: sessao.sair,
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sair'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: slate50,
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Escolha uma demonstração',
                    style: TextStyle(
                      color: cores.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 4,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      childAspectRatio: 0.85,
                      children: [for (final d in _demos) _Cartao(d)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao(this.demo);

  final _Demo demo;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => demo.pagina)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: cores.secondary.withValues(alpha: 0.12),
                child: Icon(demo.icone, color: cores.secondary, size: 30),
              ),
              const Spacer(),
              Text(
                demo.nome,
                style: TextStyle(
                  color: cores.primary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                demo.descricao,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
