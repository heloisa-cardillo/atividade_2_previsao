import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BancoPrevisao {
  static const String nomeArquivo = 'previsao.db';
  static const int versao = 1;
  static const String tabelaCidades = 'cidades_recentes';
  static const String tabelaPrevisoes = 'previsoes';

  static Future<Database>? _abertura;

  static Future<Database> abrir() async {
    _abertura ??= _criarConexao();

    try {
      return await _abertura!;
    } catch (erro) {
      _abertura = null;
      rethrow;
    }
  }

  static Future<Database> _criarConexao() async {
    final pasta = await getDatabasesPath();
    final caminho = join(pasta, nomeArquivo);

    return openDatabase(
      caminho,
      version: versao,
      onCreate: (banco, versao) async {
        await banco.execute('''
          CREATE TABLE $tabelaCidades (
            id INTEGER PRIMARY KEY,
            nome TEXT NOT NULL,
            uf TEXT NOT NULL,
            consultada_em TEXT NOT NULL
          )
        ''');
        await banco.execute('''
          CREATE TABLE $tabelaPrevisoes (
            cidade_id INTEGER PRIMARY KEY,
            xml TEXT NOT NULL,
            salva_em TEXT NOT NULL
          )
        ''');
      },
    );
  }
}
