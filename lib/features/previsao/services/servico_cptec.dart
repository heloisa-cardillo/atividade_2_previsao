import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../models/cidade.dart';
import '../models/previsao.dart';

enum TipoErroCptec { semConexao, indisponivel, respostaInvalida }

class ErroCptec implements Exception {
  final TipoErroCptec tipo;

  const ErroCptec(this.tipo);

  String get mensagem {
    switch (tipo) {
      case TipoErroCptec.semConexao:
        return 'Sem conexão com a internet. Verifique a rede e tente de novo.';
      case TipoErroCptec.indisponivel:
        return 'O serviço do CPTEC/INPE está indisponível no momento.';
      case TipoErroCptec.respostaInvalida:
        return 'O CPTEC/INPE enviou uma resposta inválida.';
    }
  }
}

class ServicoCptec {
  static const String _base = 'http://servicos.cptec.inpe.br/XML';
  static const Duration _limiteTempo = Duration(seconds: 15);

  Future<List<Cidade>> buscarCidades(String nome) async {
    final termo = _semAcentos(nome.trim().toLowerCase());
    final uri = Uri.parse('$_base/listaCidades')
        .replace(queryParameters: {'city': termo});
    final documento = _lerXml(await _baixar(uri));

    final cidades = <Cidade>[];
    for (final item in documento.findAllElements('cidade')) {
      final id = int.tryParse(_texto(item, 'id') ?? '');
      final nomeCidade = _texto(item, 'nome');
      final uf = _texto(item, 'uf');
      if (id == null || nomeCidade == null || uf == null) continue;
      cidades.add(Cidade(id: id, nome: nomeCidade, uf: uf));
    }
    return cidades;
  }

  Future<String> baixarPrevisao(int cidadeId) async {
    final uri = Uri.parse('$_base/cidade/$cidadeId/previsao.xml');
    final xml = await _baixar(uri);
    lerPrevisao(xml);
    return xml;
  }

  Previsao lerPrevisao(String xml) {
    final documento = _lerXml(xml);
    final raiz = documento.findAllElements('cidade').firstOrNull;
    if (raiz == null) throw const ErroCptec(TipoErroCptec.respostaInvalida);

    final dias = raiz.findElements('previsao').map((item) {
      return PrevisaoDia(
        data: DateTime.tryParse(_texto(item, 'dia') ?? ''),
        sigla: _texto(item, 'tempo') ?? 'nd',
        minima: int.tryParse(_texto(item, 'minima') ?? ''),
        maxima: int.tryParse(_texto(item, 'maxima') ?? ''),
        iuv: double.tryParse(_texto(item, 'iuv') ?? ''),
      );
    }).toList();

    return Previsao(
      nomeCidade: _texto(raiz, 'nome') ?? 'Cidade',
      uf: _texto(raiz, 'uf') ?? '',
      atualizacao: DateTime.tryParse(_texto(raiz, 'atualizacao') ?? ''),
      dias: dias,
    );
  }

  Future<String> _baixar(Uri uri) async {
    http.Response resposta;
    try {
      resposta = await http.get(uri).timeout(_limiteTempo);
    } on SocketException {
      throw const ErroCptec(TipoErroCptec.semConexao);
    } on TimeoutException {
      throw const ErroCptec(TipoErroCptec.indisponivel);
    } on http.ClientException {
      throw const ErroCptec(TipoErroCptec.semConexao);
    }

    if (resposta.statusCode != 200) {
      throw const ErroCptec(TipoErroCptec.indisponivel);
    }

    try {
      return utf8.decode(resposta.bodyBytes);
    } on FormatException {
      return latin1.decode(resposta.bodyBytes);
    }
  }

  XmlDocument _lerXml(String texto) {
    try {
      return XmlDocument.parse(texto);
    } on XmlException {
      throw const ErroCptec(TipoErroCptec.respostaInvalida);
    }
  }

  String? _texto(XmlElement elemento, String tag) {
    final valor = elemento.getElement(tag)?.innerText.trim();
    if (valor == null || valor.isEmpty || valor == 'null') return null;
    return valor;
  }

  String _semAcentos(String texto) {
    const com = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const sem = 'aaaaaeeeeiiiiooooouuuuc';
    final buffer = StringBuffer();
    for (final letra in texto.split('')) {
      final posicao = com.indexOf(letra);
      buffer.write(posicao == -1 ? letra : sem[posicao]);
    }
    return buffer.toString();
  }
}
