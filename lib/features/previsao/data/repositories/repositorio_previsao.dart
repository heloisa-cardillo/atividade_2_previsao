import 'package:sqflite/sqflite.dart';

import '../../models/cidade.dart';
import '../database/banco_previsao.dart';

class PrevisaoSalva {
  final String xml;
  final DateTime salvaEm;

  const PrevisaoSalva({required this.xml, required this.salvaEm});
}

class RepositorioPrevisao {
  static const int limiteRecentes = 10;

  Future<void> salvarCidade(Cidade cidade) async {
    final banco = await BancoPrevisao.abrir();
    await banco.insert(BancoPrevisao.tabelaCidades, {
      ...cidade.paraMapa(),
      'consultada_em': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Cidade>> listarRecentes() async {
    final banco = await BancoPrevisao.abrir();
    final linhas = await banco.query(
      BancoPrevisao.tabelaCidades,
      orderBy: 'consultada_em DESC',
      limit: limiteRecentes,
    );
    return linhas.map(Cidade.deMapa).toList();
  }

  Future<void> removerCidade(int id) async {
    final banco = await BancoPrevisao.abrir();
    await banco.delete(
      BancoPrevisao.tabelaCidades,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> salvarPrevisao(int cidadeId, String xml) async {
    final banco = await BancoPrevisao.abrir();
    await banco.insert(BancoPrevisao.tabelaPrevisoes, {
      'cidade_id': cidadeId,
      'xml': xml,
      'salva_em': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<PrevisaoSalva?> buscarPrevisao(int cidadeId) async {
    final banco = await BancoPrevisao.abrir();
    final linhas = await banco.query(
      BancoPrevisao.tabelaPrevisoes,
      where: 'cidade_id = ?',
      whereArgs: [cidadeId],
      limit: 1,
    );
    if (linhas.isEmpty) return null;

    final linha = linhas.first;
    return PrevisaoSalva(
      xml: linha['xml'] as String,
      salvaEm: DateTime.parse(linha['salva_em'] as String),
    );
  }
}
