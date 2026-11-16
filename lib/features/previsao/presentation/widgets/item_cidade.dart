import 'package:flutter/material.dart';

import '../../models/cidade.dart';

class ItemCidade extends StatelessWidget {
  final Cidade cidade;
  final VoidCallback onTap;
  final VoidCallback? onRemover;
  final bool recente;

  const ItemCidade({
    super.key,
    required this.cidade,
    required this.onTap,
    this.onRemover,
    this.recente = false,
  });

  static const Color _fundoIcone = Color(0xFFEEF2FF);
  static const Color _cinza = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: _fundoIcone,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    recente
                        ? 'assets/icons/historico.png'
                        : 'assets/icons/localizacao.png',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cidade.nome,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cidade.uf,
                        style: const TextStyle(color: _cinza, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (onRemover != null)
                  IconButton(
                    tooltip: 'Remover das recentes',
                    onPressed: onRemover,
                    icon: const Icon(Icons.close_rounded, color: _cinza),
                  )
                else
                  const Icon(Icons.chevron_right_rounded, color: _cinza),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
