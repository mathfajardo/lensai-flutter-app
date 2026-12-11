import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lensai/sessao.dart';

http.Response loginOk({bool admin = false}) => http.Response(
  jsonEncode({
    'data': {'token': '1|abc', 'admin': admin, 'nome': 'Ana'},
  }),
  200,
);

void main() {
  const armazenamento = FlutterSecureStorage();
  late List<http.Request> chamadas;

  Sessao criar(http.Response Function(http.Request) responder) {
    chamadas = [];
    return Sessao(
      cliente: MockClient((r) async {
        chamadas.add(r);
        return responder(r);
      }),
      armazenamento: armazenamento,
      baseUrl: 'http://api',
    );
  }

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('login de ótica grava token e nome', () async {
    final sessao = criar((_) => loginOk());

    await sessao.entrar('ana@otica.com', 'senha');

    expect(sessao.logado, isTrue);
    expect(sessao.nome, 'Ana');
    expect(await armazenamento.read(key: 'token'), '1|abc');
    expect(chamadas.single.url.toString(), 'http://api/login');
  });

  test('credenciais inválidas', () async {
    final sessao = criar((_) => http.Response('{}', 403));

    await expectLater(
      sessao.entrar('a@b.com', 'x'),
      throwsA(
        isA<ErroLogin>().having(
          (e) => e.mensagem,
          'mensagem',
          'E-mail ou senha inválidos.',
        ),
      ),
    );
    expect(sessao.logado, isFalse);
  });

  test('admin é bloqueado e o token é revogado', () async {
    final sessao = criar(
      (r) => r.url.path == '/login'
          ? loginOk(admin: true)
          : http.Response('{}', 200),
    );

    await expectLater(
      sessao.entrar('adm@lens.ai', 'x'),
      throwsA(isA<ErroLogin>()),
    );

    expect(sessao.logado, isFalse);
    expect(await armazenamento.read(key: 'token'), isNull);
    expect(chamadas.last.url.path, '/logout');
    expect(chamadas.last.headers['Authorization'], 'Bearer 1|abc');
  });

  test('carregar com token inválido desloga', () async {
    FlutterSecureStorage.setMockInitialValues({'token': 't', 'nome': 'Ana'});
    final sessao = criar((_) => http.Response('{}', 401));

    await sessao.carregar();

    expect(sessao.logado, isFalse);
    expect(await armazenamento.read(key: 'token'), isNull);
  });

  test('carregar sem conexão mantém a sessão', () async {
    FlutterSecureStorage.setMockInitialValues({'token': 't', 'nome': 'Ana'});
    final sessao = criar((_) => throw http.ClientException('offline'));

    await sessao.carregar();

    expect(sessao.logado, isTrue);
    expect(sessao.nome, 'Ana');
  });

  test('sair revoga o token e limpa a sessão', () async {
    final sessao = criar((_) => loginOk());
    await sessao.entrar('ana@otica.com', 'senha');

    await sessao.sair();

    expect(sessao.logado, isFalse);
    expect(await armazenamento.read(key: 'token'), isNull);
    expect(chamadas.last.url.path, '/logout');
  });
}
