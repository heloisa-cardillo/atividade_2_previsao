import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/previsao.dart';
import '../../utils/formatar_previsao.dart';

class GraficoTemperaturas extends StatelessWidget {
  final List<PrevisaoDia> dias;

  const GraficoTemperaturas({super.key, required this.dias});

  static const Color corMaxima = Color(0xFF2A49EB);
  static const Color corMinima = Color(0xFF93A5F5);
  static const Color _cinza = Color(0xFF6B7280);
  static const Color _borda = Color(0xFFE5E7EB);
  static const Color _texto = Color(0xFF1F2937);

  List<FlSpot> _pontos(int? Function(PrevisaoDia dia) valor) {
    return [
      for (var i = 0; i < dias.length; i++)
        valor(dias[i]) == null
            ? FlSpot.nullSpot
            : FlSpot(i.toDouble(), valor(dias[i])!.toDouble()),
    ];
  }

  LineChartBarData _linha(List<FlSpot> pontos, Color cor) {
    return LineChartBarData(
      spots: pontos,
      isCurved: true,
      preventCurveOverShooting: true,
      color: cor,
      barWidth: 3,
      dotData: FlDotData(
        show: true,
        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
          radius: 4,
          color: Colors.white,
          strokeWidth: 3,
          strokeColor: cor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final valores = [
      for (final dia in dias) ...[
        if (dia.minima != null) dia.minima!,
        if (dia.maxima != null) dia.maxima!,
      ],
    ];

    if (valores.isEmpty) {
      return const Center(
        child: Text(
          'Não há temperaturas para montar o gráfico.',
          style: TextStyle(color: _cinza),
        ),
      );
    }

    final menor = valores.reduce((a, b) => a < b ? a : b);
    final maior = valores.reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (dias.length - 1).toDouble(),
        minY: (menor - 3).toDouble(),
        maxY: (maior + 3).toDouble(),
        lineBarsData: [
          _linha(_pontos((dia) => dia.maxima), corMaxima),
          _linha(_pontos((dia) => dia.minima), corMinima),
        ],
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 2,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: _borda, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 2,
              getTitlesWidget: (valor, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  '${valor.toInt()}°',
                  style: const TextStyle(color: _cinza, fontSize: 12),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (valor, meta) {
                final indice = valor.toInt();
                if (indice < 0 || indice >= dias.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    formatarDiaMes(dias[indice].data),
                    style: const TextStyle(color: _cinza, fontSize: 12),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => _texto,
            getTooltipItems: (pontos) => pontos
                .map(
                  (ponto) => LineTooltipItem(
                    '${ponto.y.toInt()} °C',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
