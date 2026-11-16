import 'package:flutter/material.dart';

import '../../data/repositories/repositorio_previsao.dart';
import '../../models/cidade.dart';
import '../../services/servico_cptec.dart';
import '../widgets/item_cidade.dart';
import 'tela_previsao.dart';

class TelaBusca extends StatefulWidget {
  const TelaBusca({super.key});

  @override
  State<TelaBusca> createState() => _TelaBuscaState();
}

class _TelaBuscaState extends State<TelaBusca> {
  static const Color _azul = Color(0xFF2A49EB);
  static const Color _azulClaro = Color(0xFF3366F0);
  static const Color _borda = Color(0xFFE5E7EB);
  static const Color _cinza = Color(0xFF6B7280);
  static const Color _vermelho = Color(0xFFEF4444);

  final ServicoCptec _servico = ServicoCptec();
  final RepositorioPrevisao _repositorio = RepositorioPrevisao();
  final TextEditingController _controladorBusca = TextEditingController();

  List<Cidade> _recentes = [];
  List<Cidade>? _resultados;
  bool _buscando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarRecentes();
  }

  @override
  void dispose() {
    _controladorBusca.dispose();
    super.dispose();
  }

  Future<void> _carregarRecentes() async {
    try {
      final recentes = await _repositorio.listarRecentes();
      if (!mounted) return;
      setState(() => _recentes = recentes);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível ler as cidades recentes.');
    }
  }

  Future<void> _buscar() async {
    if (_buscando) return;

    final termo = _controladorBusca.text.trim();
    if (termo.length < 3) {
      _mostrarMensagem('Digite pelo menos 3 letras do nome da cidade.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _buscando = true;
      _erro = null;
    });

    try {
      final cidades = await _servico.buscarCidades(termo);
      if (!mounted) return;
      setState(() => _resultados = cidades);
    } on ErroCptec catch (erro) {
      if (!mounted) return;
      setState(() {
        _resultados = null;
        _erro = erro.mensagem;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _resultados = null;
        _erro = const ErroCptec(TipoErroCptec.respostaInvalida).mensagem;
      });
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  void _limparBusca() {
    _controladorBusca.clear();
    setState(() {
      _resultados = null;
      _erro = null;
    });
  }

  Future<void> _abrirPrevisao(Cidade cidade) async {
    try {
      await _repositorio.salvarCidade(cidade);
    } catch (_) {
      // A previsão abre mesmo se a cidade não for salva nas recentes.
    }
    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TelaPrevisao(cidade: cidade)),
    );
    _carregarRecentes();
  }

  Future<void> _removerRecente(Cidade cidade) async {
    try {
      await _repositorio.removerCidade(cidade.id);
      _carregarRecentes();
    } catch (_) {
      _mostrarMensagem('Não foi possível remover a cidade.');
    }
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icons/previsao.png',
                width: 30,
                height: 30,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Previsão do Tempo'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(child: _campoBusca()),
                  const SizedBox(width: 10),
                  _botaoBuscar(),
                ],
              ),
            ),
            Expanded(child: _conteudo()),
            const Padding(
              padding: EdgeInsets.only(bottom: 12, top: 4),
              child: Text(
                'Fonte dos dados: CPTEC/INPE',
                textAlign: TextAlign.center,
                style: TextStyle(color: _cinza, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campoBusca() {
    return TextField(
      controller: _controladorBusca,
      enabled: !_buscando,
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.words,
      autocorrect: false,
      onSubmitted: (_) => _buscar(),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Nome da cidade',
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(13),
          child: Image.asset('assets/icons/buscar.png', width: 20, height: 20),
        ),
        suffixIcon: _controladorBusca.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpar',
                onPressed: _limparBusca,
                icon: const Icon(Icons.close_rounded, color: _cinza),
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _borda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _borda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _azul, width: 1.5),
        ),
      ),
    );
  }

  Widget _botaoBuscar() {
    return Material(
      color: Colors.transparent,
      child: Ink(
        height: 48,
        decoration: BoxDecoration(
          gradient: _buscando
              ? null
              : const LinearGradient(colors: [_azul, _azulClaro]),
          color: _buscando ? _borda : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: _buscando ? null : _buscar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Center(
              child: Text(
                _buscando ? 'Buscando…' : 'Buscar',
                style: TextStyle(
                  color: _buscando ? const Color(0xFF9CA3AF) : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _conteudo() {
    if (_buscando) {
      return const Center(child: CircularProgressIndicator());
    }

    final erro = _erro;
    if (erro != null) {
      return _estado(
        titulo: 'Não foi possível buscar',
        texto: erro,
        corTitulo: _vermelho,
        botao: OutlinedButton.icon(
          onPressed: _buscar,
          icon: Image.asset(
            'assets/icons/atualizar.png',
            width: 18,
            height: 18,
          ),
          label: const Text('Tentar de novo'),
        ),
      );
    }

    final resultados = _resultados;
    if (resultados != null) {
      if (resultados.isEmpty) {
        return _estado(
          titulo: 'Nenhuma cidade encontrada',
          texto: 'Confira o nome digitado e tente de novo.',
        );
      }
      return _lista(
        titulo:
            '${resultados.length} '
            '${resultados.length == 1 ? 'cidade encontrada' : 'cidades encontradas'}',
        cidades: resultados,
      );
    }

    if (_recentes.isEmpty) {
      return _estado(
        titulo: 'Pesquise uma cidade',
        texto: 'Digite o nome de uma cidade brasileira para ver a previsão dos próximos dias.',
      );
    }

    return _lista(
      titulo: 'Consultadas recentemente',
      cidades: _recentes,
      recentes: true,
    );
  }

  Widget _lista({
    required String titulo,
    required List<Cidade> cidades,
    bool recentes = false,
  }) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      itemCount: cidades.length + 1,
      itemBuilder: (context, indice) {
        if (indice == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10, left: 2),
            child: Text(
              titulo,
              style: const TextStyle(
                color: _cinza,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          );
        }
        final cidade = cidades[indice - 1];
        return ItemCidade(
          cidade: cidade,
          recente: recentes,
          onTap: () => _abrirPrevisao(cidade),
          onRemover: recentes ? () => _removerRecente(cidade) : null,
        );
      },
    );
  }

  Widget _estado({
    required String titulo,
    required String texto,
    Color? corTitulo,
    Widget? botao,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/icons/coelho.png', width: 72, height: 72),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: corTitulo,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _cinza),
            ),
            if (botao != null) ...[const SizedBox(height: 16), botao],
          ],
        ),
      ),
    );
  }
}
