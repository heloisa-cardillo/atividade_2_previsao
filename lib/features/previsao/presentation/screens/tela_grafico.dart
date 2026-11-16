import 'package:flutter/material.dart';

import '../../models/previsao.dart';
import '../../utils/formatar_previsao.dart';
import '../widgets/grafico_temperaturas.dart';

class TelaGrafico extends StatelessWidget {
  final String nomeCidade;
  final List<PrevisaoDia> dias;

  const TelaGrafico({super.key, required this.nomeCidade, required this.dias});

  static const Color _cinza = Color(0xFF6B7280);
  static const Color _texto = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Temperaturas')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 18, 18, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      nomeCidade,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: _texto,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 6, top: 2),
                    child: Text(
                      'Mínima e máxima dos próximos dias',
                      style: TextStyle(color: _cinza, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(height: 260, child: GraficoTemperaturas(dias: dias)),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Legenda(
                        cor: GraficoTemperaturas.corMaxima,
                        texto: 'Máxima',
                      ),
                      SizedBox(width: 20),
                      _Legenda(
                        cor: GraficoTemperaturas.corMinima,
                        texto: 'Mínima',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  for (final dia in dias)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${formatarDiaSemana(dia.data)}, ${formatarDiaMes(dia.data)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _texto,
                              ),
                            ),
                          ),
                          Text(
                            '${formatarTemperatura(dia.minima)}  /  ${formatarTemperatura(dia.maxima)}',
                            style: const TextStyle(color: _cinza),
                          ),
                        ],
                      ),
                    ),
                ],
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
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  final Color cor;
  final String texto;

  const _Legenda({required this.cor, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
