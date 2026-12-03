import 'dart:convert';
import 'dart:io';

import 'package:studybuddy/atualizacao/atualizador.dart';
import 'package:studybuddy/atualizacao/versao.dart';
import 'package:test/test.dart';

void main() {
  late HttpServer servidor;
  late int status;
  late String corpo;
  late HttpHeaders cabecalhos;

  setUp(() async {
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((pedido) {
      cabecalhos = pedido.headers;
      pedido.response
        ..statusCode = status
        ..write(corpo)
        ..close();
    });
  });
  tearDown(() => servidor.close(force: true));

  Atualizador atualizador() => Atualizador(
    endereco: 'http://127.0.0.1:${servidor.port}/releases/latest',
  );

  test('busca o último release, identificando o app', () async {
    status = 200;
    corpo = jsonEncode({
      'tag_name': 'v0.4.0',
      'html_url': 'https://github.com/imgodes/StudyBuddy/releases/tag/v0.4.0',
      'assets': <Object>[],
    });
    final l = await atualizador().buscarUltimo();
    expect(l!.versao, const Versao(0, 4, 0));
    expect(cabecalhos.value(HttpHeaders.userAgentHeader), 'StudyBuddy');
  });

  test('sem nenhum release ainda, devolve nulo', () async {
    status = 404;
    corpo = '{"message": "Not Found"}';
    expect(await atualizador().buscarUltimo(), isNull);
  });

  test('erro do servidor vira exceção', () async {
    status = 500;
    corpo = '';
    await expectLater(atualizador().buscarUltimo(), throwsA(anything));
  });

  test('o endereço padrão é o do repositório público', () {
    expect(
      Atualizador().endereco,
      'https://api.github.com/repos/imgodes/StudyBuddy/releases/latest',
    );
  });
}
