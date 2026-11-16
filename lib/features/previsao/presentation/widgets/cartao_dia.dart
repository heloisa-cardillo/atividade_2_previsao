import 'package:flutter/material.dart';

import '../../models/previsao.dart';
import '../../utils/condicoes_tempo.dart';
import '../../utils/formatar_previsao.dart';

class CartaoDia extends StatelessWidget {
  final PrevisaoDia dia;

  const CartaoDia({super.key, required this.dia});

  static const Color _azul = Color(0xFF2A49EB);
  static const Color _texto = Color(0xFF1F2937);
  static const Color _cinza = Color(0xFF6B7280);
  static const Color _fundoIcone = Color(0xFFEEF2FF);

  (Color fundo, Color texto) _coresIuv(double iuv) {
    if (iuv < 3) return (const Color(0xFFDCFCE7), const Color(0xFF166534));
    if (iuv < 6) return (const Color(0xFFFEF3C7), const Color(0xFF92400E));
    if (iuv < 8) return (const Color(0xFFFFEDD5), const Color(0xFF9A3412));
    if (iuv < 11) return (const Color(0xFFFEE2E2), const Color(0xFF991B1B));
    return (const Color(0xFFF3E8FF), const Color(0xFF6B21A8));
  }

  @override
  Widget build(BuildContext context) {
    final condicao = condicaoDaSigla(dia.sigla);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _fundoIcone,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Image.asset(condicao.icone),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${formatarDiaSemana(dia.data)}, ${formatarDiaMes(dia.data)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: _texto,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  condicao.descricao,
                  style: const TextStyle(color: _cinza, fontSize: 13),
                ),
                if (dia.iuv != null) ...[
                  const SizedBox(height: 8),
                  _seloIuv(dia.iuv!),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatarTemperatura(dia.maxima),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                  color: _azul,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatarTemperatura(dia.minima),
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: _cinza,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _seloIuv(double iuv) {
    final (fundo, texto) = _coresIuv(iuv);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        formatarIuv(iuv),
        style: TextStyle(
          color: texto,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
