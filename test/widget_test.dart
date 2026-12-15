import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lensai/main.dart';
import 'package:lensai/sessao.dart';
import 'package:lensai/widgets/scenes.dart';

void main() {
  const demos = [
    'Campos',
    'Adição',
    'Digital',
    'Photo',
    'AR',
    'Polarizado',
    'Espessura',
  ];

  setUpAll(carregarCenas);

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1280, 800);
    view.devicePixelRatio = 1;
    FlutterSecureStorage.setMockInitialValues({'token': 't', 'nome': 'Ana'});
  });

  Future<void> abrirApp(WidgetTester tester) async {
    final sessao = Sessao(
      cliente: MockClient((_) async => http.Response('{}', 200)),
      armazenamento: const FlutterSecureStorage(),
      baseUrl: 'http://api',
    );
    await tester.pumpWidget(LensAIApp(sessao: sessao));
    await tester.pumpAndSettle();
  }

  testWidgets('menu mostra as 7 demonstrações', (tester) async {
    await abrirApp(tester);
    for (final d in demos) {
      expect(find.text(d), findsOneWidget);
    }
    expect(find.text('Ana'), findsOneWidget);
  });

  for (final d in demos) {
    testWidgets('abre a demonstração $d e volta', (tester) async {
      await abrirApp(tester);
      await tester.tap(find.text(d));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Escolha uma demonstração'), findsOneWidget);
    });
  }

  for (final d in demos) {
    testWidgets('botão Câmera em $d', (tester) async {
      await abrirApp(tester);
      await tester.tap(find.text(d));
      await tester.pumpAndSettle();
      expect(
        find.text('Câmera'),
        d == 'Espessura' ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('menu de baixo troca de demonstração e voltar leva ao menu',
      (tester) async {
    await abrirApp(tester);
    await tester.tap(find.text('Campos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AR'));
    await tester.pumpAndSettle();
    expect(find.text('Antirreflexo'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Escolha uma demonstração'), findsOneWidget);
  });

  testWidgets('menu de baixo abre ordens de serviço', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.text('Campos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ordens de serviço'));
    await tester.pumpAndSettle();
    expect(find.text('Em breve'), findsOneWidget);
  });

  testWidgets('espessura mostra as duas lentes', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.text('Espessura'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lente A'), findsOneWidget);
    expect(find.textContaining('Lente B'), findsOneWidget);
  });

  testWidgets('ordens de serviço mostra em breve', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.text('Ordens de serviço'));
    await tester.pumpAndSettle();
    expect(find.text('Em breve'), findsOneWidget);
  });

  testWidgets('sair volta para o login', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Acesse sua conta'), findsOneWidget);
  });
}
