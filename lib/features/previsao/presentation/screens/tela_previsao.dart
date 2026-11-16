import 'package:flutter/material.dart';

import '../../data/repositories/repositorio_previsao.dart';
import '../../models/cidade.dart';
import '../../models/previsao.dart';
import '../../services/servico_cptec.dart';
import '../../utils/condicoes_tempo.dart';
import '../../utils/formatar_previsao.dart';
import '../widgets/cartao_dia.dart';
import 'tela_grafico.dart';

class TelaPrevisao extends StatefulWidget {
  final Cidade cidade;

  const TelaPrevisao({super.key, required this.cidade});

  @override
  State<TelaPrevisao> createState() => _TelaPrevisaoState();
}

class _TelaPrevisaoState extends State<TelaPrevisao> {
  static const Color _azul = Color(0xFF2A49EB);
  static const Color _azulClaro = Color(0xFF3366F0);
  static const Color _borda = Color(0xFFE5E7EB);
  static const Color _cinza = Color(0xFF6B7280);
  static const Color _vermelho = Color(0xFFEF4444);
  static const Color _fundoAviso = Color(0xFFFEF3C7);
  static const Color _textoAviso = Color(0xFF92400E);

  final ServicoCptec _servico = ServicoCptec();
  final RepositorioPrevisao _repositorio = RepositorioPrevisao();

  Previsao? _previsao;
  bool _carregando = false;
  String? _erro;
  DateTime? _salvaEm;

  bool get _temDias => _previsao != null && !_previsao!.vazia;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    if (_carregando) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final xml = await _servico.baixarPrevisao(widget.cidade.id);
      final previsao = _servico.lerPrevisao(xml);
      if (!previsao.vazia) {
        try {
          await _repositorio.salvarPrevisao(widget.cidade.id, xml);
        } catch (_) {
          // Se não salvar, a previsão continua aparecendo normalmente.
        }
      }
      if (!mounted) return;
      setState(() {
        _previsao = previsao;
        _salvaEm = null;
      });
    } on ErroCptec catch (erro) {
      await _usarPrevisaoSalva(erro.mensagem);
    } catch (_) {
      await _usarPrevisaoSalva(
        const ErroCptec(TipoErroCptec.respostaInvalida).mensagem,
      );
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _usarPrevisaoSalva(String mensagem) async {
    PrevisaoSalva? salva;
    try {
      salva = await _repositorio.buscarPrevisao(widget.cidade.id);
    } catch (_) {
      salva = null;
    }
    if (!mounted) return;

    if (salva == null) {
      setState(() => _erro = mensagem);
      return;
    }

    try {
      final previsao = _servico.lerPrevisao(salva.xml);
      setState(() {
        _previsao = previsao;
        _salvaEm = salva!.salvaEm;
      });
      _mostrarMensagem(mensagem);
    } catch (_) {
      setState(() => _erro = mensagem);
    }
  }

  void _abrirGrafico() {
    final previsao = _previsao;
    if (previsao == null || previsao.vazia) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TelaGrafico(
          nomeCidade: widget.cidade.nomeCompleto,
          dias: previsao.dias,
        ),
      ),
    );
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
        title: Text(widget.cidade.nomeCompleto),
        actions: [
          IconButton(
            tooltip: 'Gráfico de temperaturas',
            onPressed: _temDias && !_carregando ? _abrirGrafico : null,
            icon: Opacity(
              opacity: _temDias && !_carregando ? 1 : 0.4,
              child: Image.asset(
                'assets/icons/grafico.png',
                width: 22,
                height: 22,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Atualizar previsão',
            onPressed: _carregando ? null : _carregar,
            icon: Opacity(
              opacity: _carregando ? 0.4 : 1,
              child: Image.asset(
                'assets/icons/atualizar.png',
                width: 22,
                height: 22,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(child: _conteudo()),
    );
  }

  Widget _conteudo() {
    if (_carregando && _previsao == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final erro = _erro;
    if (erro != null && _previsao == null) {
      return _estado(
        titulo: 'Não foi possível carregar',
        texto: erro,
        corTitulo: _vermelho,
      );
    }

    final previsao = _previsao;
    if (previsao == null || previsao.vazia) {
      return _estado(
        titulo: 'Nenhuma previsão disponível',
        texto: 'O CPTEC/INPE não tem previsão para esta cidade agora. Tente atualizar mais tarde.',
      );
    }

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_carregando)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(minHeight: 3),
            ),
          _cartaoResumo(previsao),
          if (_salvaEm != null) _cartaoAviso(_salvaEm!),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.only(left: 2, bottom: 10),
            child: Text(
              'Próximos dias',
              style: TextStyle(
                color: _cinza,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          for (final dia in previsao.dias) CartaoDia(dia: dia),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: _carregando ? null : _abrirGrafico,
            icon: Image.asset(
              'assets/icons/grafico.png',
              width: 18,
              height: 18,
            ),
            label: const Text('Ver gráfico de temperaturas'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Fonte dos dados: CPTEC/INPE',
            textAlign: TextAlign.center,
            style: TextStyle(color: _cinza, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _cartaoResumo(Previsao previsao) {
    final hoje = previsao.dias.first;
    final condicao = condicaoDaSigla(hoje.sigla);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_azul, _azulClaro],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${previsao.nomeCidade} - ${previsao.uf}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Atualizado pelo CPTEC em ${formatarData(previsao.atualizacao)}',
            style: const TextStyle(color: Color(0xFFDDE4FF), fontSize: 13),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatarTemperatura(hoje.maxima),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 36,
                  height: 1,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'mín. ${formatarTemperatura(hoje.minima)}',
                  style: const TextStyle(
                    color: Color(0xFFDDE4FF),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${formatarDiaSemana(hoje.data)}, ${formatarDiaMes(hoje.data)} · ${condicao.descricao}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartaoAviso(DateTime salvaEm) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _fundoAviso,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Sem atualização agora. Mostrando a previsão salva em ${formatarDataHora(salvaEm)}.',
        style: const TextStyle(
          color: _textoAviso,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _estado({
    required String titulo,
    required String texto,
    Color? corTitulo,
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
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _carregando ? null : _carregar,
              icon: Image.asset(
                'assets/icons/atualizar.png',
                width: 18,
                height: 18,
              ),
              label: const Text('Tentar de novo'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _borda),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Fonte dos dados: CPTEC/INPE',
              style: TextStyle(color: _cinza, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
