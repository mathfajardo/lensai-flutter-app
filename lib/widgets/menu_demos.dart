import 'package:flutter/material.dart';

import '../demos/adicao_page.dart';
import '../demos/ar_page.dart';
import '../demos/campos_page.dart';
import '../demos/digital_page.dart';
import '../demos/espessura_page.dart';
import '../demos/photo_page.dart';
import '../demos/polarizado_page.dart';
import '../ordens_servico_page.dart';

class Demo {
  const Demo(this.nome, this.descricao, this.icone, this.pagina);

  final String nome;
  final String descricao;
  final IconData icone;
  final Widget pagina;
}

const demos = [
  Demo(
    'Campos',
    'Largura das zonas de visão',
    Icons.panorama_wide_angle,
    CamposPage(),
  ),
  Demo(
    'Adição',
    'Longe, intermediário e perto',
    Icons.menu_book,
    AdicaoPage(),
  ),
  Demo('Digital', 'Convencional x digital', Icons.blur_off, DigitalPage()),
  Demo('Photo', 'Lentes fotossensíveis', Icons.wb_sunny_outlined, PhotoPage()),
  Demo('AR', 'Tratamentos da lente', Icons.flare, ArPage()),
  Demo('Polarizado', 'Fim do ofuscamento', Icons.waves, PolarizadoPage()),
  Demo(
    'Espessura',
    'Compare índices e graus',
    Icons.straighten,
    EspessuraPage(),
  ),
  Demo(
    'Ordens de serviço',
    'Em breve',
    Icons.receipt_long_outlined,
    OrdensServicoPage(),
  ),
];

class MenuDemos extends StatelessWidget {
  const MenuDemos({super.key, required this.atual});

  final String atual;

  @override
  Widget build(BuildContext context) {
    final selecionado = demos.indexWhere((d) => d.nome == atual);
    return NavigationBar(
      height: 64,
      selectedIndex: selecionado,
      onDestinationSelected: (i) {
        if (i == selecionado) return;
        Navigator.of(context).pushReplacement(PageRouteBuilder(
          pageBuilder: (_, _, _) => demos[i].pagina,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ));
      },
      destinations: [
        for (final d in demos)
          NavigationDestination(icon: Icon(d.icone), label: d.nome),
      ],
    );
  }
}
