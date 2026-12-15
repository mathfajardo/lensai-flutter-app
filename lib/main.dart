import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'home_page.dart';
import 'login_page.dart';
import 'sessao.dart';
import 'tema.dart';
import 'widgets/scenes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await carregarCenas();
  final sessao = Sessao(
    cliente: http.Client(),
    armazenamento: const FlutterSecureStorage(),
  );
  runApp(LensAIApp(sessao: sessao));
}

class LensAIApp extends StatefulWidget {
  const LensAIApp({super.key, required this.sessao});

  final Sessao sessao;

  @override
  State<LensAIApp> createState() => _LensAIAppState();
}

class _LensAIAppState extends State<LensAIApp> {
  late final Future<void> _carregando = widget.sessao.carregar();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LensAI',
      debugShowCheckedModeBanner: false,
      theme: tema(),
      home: FutureBuilder(
        future: _carregando,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return ListenableBuilder(
            listenable: widget.sessao,
            builder: (context, _) => widget.sessao.logado
                ? HomePage(sessao: widget.sessao)
                : LoginPage(sessao: widget.sessao),
          );
        },
      ),
    );
  }
}
