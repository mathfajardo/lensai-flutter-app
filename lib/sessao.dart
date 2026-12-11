import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8000/api',
);

class ErroLogin implements Exception {
  const ErroLogin(this.mensagem);

  final String mensagem;
}

class Sessao extends ChangeNotifier {
  Sessao({
    required this.cliente,
    required this.armazenamento,
    this.baseUrl = apiUrl,
  });

  final http.Client cliente;
  final FlutterSecureStorage armazenamento;
  final String baseUrl;

  String? _token;
  String? _nome;

  bool get logado => _token != null;
  String get nome => _nome ?? '';

  Map<String, String> _cabecalhos([String? token]) => {
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<void> carregar() async {
    final token = await armazenamento.read(key: 'token');
    if (token == null) return;
    final status = await cliente
        .get(Uri.parse('$baseUrl/verifica-token'), headers: _cabecalhos(token))
        .then<int?>((r) => r.statusCode, onError: (_) => null);
    if (status == 401) {
      await armazenamento.deleteAll();
      return;
    }
    _token = token;
    _nome = await armazenamento.read(key: 'nome');
    notifyListeners();
  }

  Future<void> entrar(String email, String senha) async {
    final http.Response resposta;
    try {
      resposta = await cliente.post(
        Uri.parse('$baseUrl/login'),
        headers: _cabecalhos(),
        body: {'email': email, 'password': senha},
      );
    } catch (_) {
      throw const ErroLogin('Não foi possível conectar ao servidor.');
    }
    if (resposta.statusCode == 403) {
      throw const ErroLogin('E-mail ou senha inválidos.');
    }
    if (resposta.statusCode != 200) {
      throw const ErroLogin('Erro inesperado. Tente novamente.');
    }

    final dados = jsonDecode(resposta.body)['data'];
    final token = dados['token'] as String;
    if (dados['admin'] == true) {
      await _revogar(token);
      throw const ErroLogin('Acesso de administrador: use o painel web.');
    }

    await armazenamento.write(key: 'token', value: token);
    await armazenamento.write(key: 'nome', value: dados['nome'] as String);
    _token = token;
    _nome = dados['nome'] as String;
    notifyListeners();
  }

  Future<void> sair() async {
    final token = _token;
    if (token != null) await _revogar(token);
    await armazenamento.deleteAll();
    _token = null;
    _nome = null;
    notifyListeners();
  }

  Future<void> _revogar(String token) async {
    await cliente
        .post(Uri.parse('$baseUrl/logout'), headers: _cabecalhos(token))
        .then((_) {}, onError: (_) {});
  }
}
