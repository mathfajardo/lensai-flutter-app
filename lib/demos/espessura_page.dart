import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../espessura_calc.dart';
import '../tema.dart';
import '../widgets/demo_scaffold.dart';

const _indices = [1.50, 1.53, 1.56, 1.59, 1.61, 1.67, 1.74];
final _graus = List.generate(65, (i) => -10 + i * 0.25);

String _mm(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

String _grau(double g) =>
    '${g > 0 ? '+' : ''}${g.toStringAsFixed(2).replaceAll('.', ',')}';

class EspessuraPage extends StatelessWidget {
  const EspessuraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DemoScaffold(
      titulo: 'Espessura',
      fundo: slate50,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(24, 80, 24, 16),
          child: Row(
            children: [
              Expanded(child: _LenteComparada(nome: 'Lente A', indice: 0)),
              VerticalDivider(width: 32),
              Expanded(child: _LenteComparada(nome: 'Lente B', indice: 5)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LenteComparada extends StatefulWidget {
  const _LenteComparada({required this.nome, required this.indice});

  final String nome;
  final int indice;

  @override
  State<_LenteComparada> createState() => _LenteComparadaState();
}

class _LenteComparadaState extends State<_LenteComparada> {
  late int _i = widget.indice;
  int _g = 24;
  late final _controleIndice = FixedExtentScrollController(initialItem: _i);
  late final _controleGrau = FixedExtentScrollController(initialItem: _g);

  @override
  void dispose() {
    _controleIndice.dispose();
    _controleGrau.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final indice = _indices[_i];
    final grau = _graus[_g];
    final e = calcularEspessura(grau, indice);
    return Column(
      children: [
        Text(
          '${widget.nome} · ${indice.toStringAsFixed(2)} · ${_grau(grau)}',
          style: TextStyle(
              color: cores.primary, fontSize: 20, fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: CustomPaint(
            size: Size.infinite,
            painter: _CortePainter(e, cores.primary, cores.secondary),
          ),
        ),
        SizedBox(
          height: 190,
          child: Row(
            children: [
              Expanded(
                child: _seletor(
                  'Índice',
                  _controleIndice,
                  (i) => setState(() => _i = i),
                  [for (final n in _indices) n.toStringAsFixed(2)],
                ),
              ),
              Expanded(
                child: _seletor(
                  'Grau',
                  _controleGrau,
                  (i) => setState(() => _g = i),
                  [for (final g in _graus) _grau(g)],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _seletor(String titulo, FixedExtentScrollController controle,
      ValueChanged<int> aoMudar, List<String> itens) {
    return Column(
      children: [
        Text(titulo,
            style: const TextStyle(fontSize: 15, color: Colors.black54)),
        Expanded(
          child: CupertinoPicker(
            itemExtent: 40,
            scrollController: controle,
            onSelectedItemChanged: aoMudar,
            children: [
              for (final t in itens)
                Center(child: Text(t, style: const TextStyle(fontSize: 22))),
            ],
          ),
        ),
      ],
    );
  }
}

class _CortePainter extends CustomPainter {
  const _CortePainter(this.e, this.cor, this.destaque);

  final Espessura e;
  final Color cor;
  final Color destaque;

  @override
  void paint(Canvas canvas, Size size) {
    const h = diametroLenteMm / 2;
    final largura = size.width * 0.8;
    final sx = largura / diametroLenteMm;
    final sy = sx * 1.5;
    final cx = size.width / 2;
    final topo = size.height * 0.3;
    const curva = 14.0;

    double frente(double x) => topo - curva * (1 - (x / h) * (x / h));
    double esp(double x) => e.centro + (e.borda - e.centro) * (x / h) * (x / h);

    final perfil = Path();
    for (var i = 0; i <= 40; i++) {
      final x = -h + 2 * h * i / 40;
      final p = Offset(cx + x * sx, frente(x));
      i == 0 ? perfil.moveTo(p.dx, p.dy) : perfil.lineTo(p.dx, p.dy);
    }
    for (var i = 40; i >= 0; i--) {
      final x = -h + 2 * h * i / 40;
      perfil.lineTo(cx + x * sx, frente(x) + esp(x) * sy);
    }
    perfil.close();

    canvas.drawPath(
      perfil,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFD6E8EE), Color(0xFF9CC3CF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(perfil.getBounds()),
    );
    canvas.drawPath(
      perfil,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = cor,
    );

    final cota = Paint()
      ..color = destaque
      ..strokeWidth = 2;
    final topoCentro = frente(0);
    canvas.drawLine(Offset(cx, topoCentro),
        Offset(cx, topoCentro + e.centro * sy), cota);
    _texto(canvas, '${_mm(e.centro)} mm no centro',
        Offset(cx, topoCentro - 6), acima: true);

    final xb = cx - h * sx;
    final topoBorda = frente(-h);
    canvas.drawLine(Offset(xb, topoBorda),
        Offset(xb, topoBorda + e.borda * sy), cota);
    _texto(canvas, '${_mm(e.borda)} mm na borda',
        Offset(xb, topoBorda + e.borda * sy + 8),
        alinhar: TextAlign.left);

    final yDiametro = topo + 16 * sy + 44;
    final linha = Paint()
      ..color = Colors.black45
      ..strokeWidth = 1;
    canvas.drawLine(Offset(xb, yDiametro), Offset(cx + h * sx, yDiametro), linha);
    canvas.drawLine(Offset(xb, yDiametro - 6), Offset(xb, yDiametro + 6), linha);
    canvas.drawLine(Offset(cx + h * sx, yDiametro - 6),
        Offset(cx + h * sx, yDiametro + 6), linha);
    _texto(canvas, 'Ø ${diametroLenteMm.toStringAsFixed(0)} mm',
        Offset(cx, yDiametro + 6));
  }

  void _texto(Canvas canvas, String s, Offset ancora,
      {bool acima = false, TextAlign alinhar = TextAlign.center}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(color: cor, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alinhar == TextAlign.center ? ancora.dx - tp.width / 2 : ancora.dx;
    tp.paint(canvas, Offset(dx, acima ? ancora.dy - tp.height : ancora.dy));
  }

  @override
  bool shouldRepaint(_CortePainter oldDelegate) =>
      oldDelegate.e.centro != e.centro || oldDelegate.e.borda != e.borda;
}
