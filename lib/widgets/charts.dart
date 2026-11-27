import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';

// ========== GRÁFICO DE LINHA (GASTOS POR DIA) ==========

class LineChartWidget extends StatelessWidget {
  final Map<DateTime, double> data;
  final Color? lineColor;
  final Color? gradientStart;
  final Color? gradientEnd;
  final double? minY;
  final double? maxY;
  final String? title;
  final bool showDots;
  final bool animated;

  const LineChartWidget({
    super.key,
    required this.data,
    this.lineColor,
    this.gradientStart,
    this.gradientEnd,
    this.minY,
    this.maxY,
    this.title,
    this.showDots = true,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return _buildEmptyState(context);
    }

    final colorScheme = Theme.of(context).colorScheme;
    final spots = _generateSpots();
    final minYVal = minY ?? 0;
    var maxYVal = maxY ?? (spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.2);
    // Evita intervalo zero (trava o fl_chart em loop infinito)
    if (!maxYVal.isFinite || maxYVal <= minYVal) {
      maxYVal = minYVal + 1;
    }
    final yInterval = (maxYVal - minYVal) / 4;
    final interval = _calculateInterval(spots.length);
    final sortedDates = data.keys.toList()..sort();

    return AspectRatio(
      aspectRatio: 1.6,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (spots.length - 1).toDouble(),
          minY: minYVal,
          maxY: maxYVal,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: yInterval,
            getDrawingHorizontalLine: (value) => FlLine(
              color: colorScheme.outlineVariant,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: interval.toDouble(),
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= spots.length) return const SizedBox.shrink();
                  if (index % interval != 0 && index != spots.length - 1) return const SizedBox.shrink();
                  
                  final date = sortedDates[index];
                  return SideTitleWidget(
                    axisSide: AxisSide.bottom,
                    space: 8,
                    child: Text(
                      AppFormatters.formatShortDate(date),
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                interval: yInterval,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  axisSide: AxisSide.left,
                  space: 8,
                  child: Text(
                    AppFormatters.formatCurrencyAxis(value),
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (spot) => const Color(0xFF0F172A),
              tooltipRoundedRadius: 10,
              tooltipPadding: const EdgeInsets.all(12),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final date = sortedDates[spot.spotIndex.clamp(0, sortedDates.length - 1)];
                  return LineTooltipItem(
                    '',
                    const TextStyle(color: Colors.white, fontSize: 12),
                    children: [
                      TextSpan(
                        text: AppFormatters.formatShortDate(date),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                      const TextSpan(text: '\n'),
                      TextSpan(
                        text: AppFormatters.formatCurrency(spot.y),
                        style: TextStyle(
                          color: lineColor ?? AppTokens.primary600,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
            handleBuiltInTouches: true,
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              color: lineColor ?? AppTokens.primary600,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: showDots,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: lineColor ?? AppTokens.primary600,
                  strokeWidth: 3,
                  strokeColor: colorScheme.surface,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    (gradientStart ?? (lineColor ?? AppTokens.primary600)).withValues(alpha: 0.25),
                    (gradientEnd ?? (lineColor ?? AppTokens.primary600)).withValues(alpha: 0.02),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
        duration: animated ? const Duration(milliseconds: 800) : Duration.zero,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  List<FlSpot> _generateSpots() {
    final sortedKeys = data.keys.toList()..sort();
    return sortedKeys.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), data[entry.value]!);
    }).toList();
  }

  int _calculateInterval(int length) {
    if (length <= 7) return 1;
    // Mantém no máximo ~6 rótulos no eixo X
    final step = (length / 5).ceil();
    return step < 1 ? 1 : step;
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 196,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppTokens.space3),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.show_chart_rounded,
                size: 28,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppTokens.space3),
            Text(
              'Sem dados no período',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Adicione lançamentos para ver a evolução.',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== GRÁFICO DE BARRAS (PROGRESSO META) ==========

class BarChartWidget extends StatelessWidget {
  final double valorGasto;
  final double valorMeta;
  final List<double>? valoresPeriodo;
  final List<String>? labelsPeriodo;
  final Color? barColor;
  final Color? metaLineColor;
  final bool animated;

  const BarChartWidget({
    super.key,
    required this.valorGasto,
    required this.valorMeta,
    this.valoresPeriodo,
    this.labelsPeriodo,
    this.barColor,
    this.metaLineColor,
    this.animated = true,
  });

  double get progresso => valorMeta > 0 ? (valorGasto / valorMeta).clamp(0.0, 2.0) : 0.0;
  bool get passouMeta => valorGasto > valorMeta;

  @override
  Widget build(BuildContext context) {
    if (valoresPeriodo != null && valoresPeriodo!.isNotEmpty) {
      return _buildPeriodBars(context);
    }
    return _buildSingleBar(context);
  }

  Widget _buildSingleBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cor = passouMeta ? AppTokens.error600 : (barColor ?? colorScheme.primary);
    final fracao = valorMeta > 0 ? (valorGasto / valorMeta).clamp(0.0, 1.0) : 0.0;

    return SizedBox(
      height: 220,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final altura = 200.0;
          final fracaoMeta = valorGasto > valorMeta && valorGasto > 0
              ? (valorMeta / valorGasto).clamp(0.0, 1.0)
              : 1.0;

          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                width: 68,
                height: altura,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                  color: colorScheme.surfaceContainerHighest,
                ),
              ),
              AnimatedContainer(
                duration: animated
                    ? const Duration(milliseconds: 900)
                    : Duration.zero,
                curve: Curves.easeOutCubic,
                width: 68,
                height: altura * fracao,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: passouMeta
                        ? [AppTokens.error700, AppTokens.error400]
                        : [cor, cor.withValues(alpha: 0.7)],
                  ),
                ),
              ),
              Positioned(
                bottom: (altura * fracaoMeta) - 1,
                child: Container(
                  width: 150,
                  height: 2,
                  color: metaLineColor ?? AppTokens.warning600,
                ),
              ),
              Positioned(
                bottom: (altura * fracao) + 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space3,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: cor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  ),
                  child: Text(
                    '${(progresso * 100).clamp(0, 999).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: cor,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPeriodBars(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final spots = valoresPeriodo!;
    final labels = labelsPeriodo ?? List.generate(spots.length, (i) => 'P${i + 1}');
    final maxValue = spots.reduce((a, b) => a > b ? a : b);
    var chartMaxY = (maxValue > valorMeta ? maxValue : valorMeta) * 1.2;
    // Evita intervalo zero (trava o fl_chart em loop infinito)
    if (!chartMaxY.isFinite || chartMaxY <= 0) {
      chartMaxY = 1;
    }
    final yInterval = chartMaxY / 4;

    return AspectRatio(
      aspectRatio: 1.6,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: chartMaxY,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (spot) => const Color(0xFF0F172A),
              tooltipRoundedRadius: 10,
              tooltipPadding: const EdgeInsets.all(12),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '',
                  const TextStyle(color: Colors.white, fontSize: 12),
                  children: [
                    TextSpan(
                      text: labels[groupIndex],
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                    const TextSpan(text: '\n'),
                    TextSpan(
                      text: AppFormatters.formatCurrency(rod.toY),
                      style: TextStyle(color: barColor ?? AppTokens.primary600, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    if (rod.toY > valorMeta / (labels.length))
                      TextSpan(
                        text: '\n⚠ Acima da meta média',
                        style: TextStyle(color: AppTokens.error600, fontSize: 11),
                      ),
                  ],
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= labels.length) return const SizedBox.shrink();
                  return SideTitleWidget(
                    axisSide: AxisSide.bottom,
                    space: 8,
                    child: Text(
                      labels[index],
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 56,
                interval: yInterval,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  axisSide: AxisSide.left,
                  space: 8,
                  child: Text(
                    AppFormatters.formatCurrencyAxis(value),
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: yInterval,
            getDrawingHorizontalLine: (value) => FlLine(
              color: colorScheme.outlineVariant,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          barGroups: spots.asMap().entries.map((entry) {
            final index = entry.key;
            final value = entry.value;
            final isOverMeta = value > (valorMeta / labels.length);
            
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  // Barras zeradas ganham um traço mínimo para não "sumir"
                  toY: value > 0 ? value : chartMaxY * 0.012,
                  width: 22,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  color: isOverMeta ? AppTokens.error600 : (barColor ?? AppTokens.primary600),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: value > 0
                        ? (isOverMeta
                            ? [AppTokens.error600, AppTokens.error400]
                            : [barColor ?? AppTokens.primary600, (barColor ?? AppTokens.primary400).withValues(alpha: 0.7)])
                        : [
                            colorScheme.outlineVariant,
                            colorScheme.outlineVariant,
                          ],
                  ),
                ),
              ],
            );
          }).toList(),
          // Linha da meta média
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: valorMeta / labels.length,
                color: metaLineColor ?? AppTokens.warning600,
                strokeWidth: 2,
                dashArray: [6, 4],
              ),
            ],
          ),
        ),
        swapAnimationDuration: animated ? const Duration(milliseconds: 800) : Duration.zero,
        swapAnimationCurve: Curves.easeOutCubic,
      ),
    );
  }
}

// ========== GRÁFICO DE PIZZA (CATEGORIAS) ==========

class PieChartWidget extends StatelessWidget {
  final Map<String, double> data;
  final List<Color>? colors;
  final double? centerSpaceRadius;
  final bool animated;
  final Function(String, double)? onSectionTap;

  const PieChartWidget({
    super.key,
    required this.data,
    this.colors,
    this.centerSpaceRadius,
    this.animated = true,
    this.onSectionTap,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return _buildEmptyState(context);
    }

    final total = data.values.fold(0.0, (a, b) => a + b);
    final defaultColors = [
      AppTokens.primary600,
      AppTokens.success600,
      AppTokens.warning600,
      AppTokens.info600,
      AppTokens.error600,
      AppTokens.primary400,
      AppTokens.success400,
      AppTokens.warning400,
    ];

    final sections = data.entries.toList().asMap().entries.map((entry) {
      final index = entry.key;
      final category = entry.value.key;
      final value = entry.value.value;
      final percentage = total > 0 ? (value / total * 100) : 0.0;
      final color = colors?[index % (colors?.length ?? defaultColors.length)] ?? defaultColors[index % defaultColors.length];

      return PieChartSectionData(
        color: color,
        value: value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black26, blurRadius: 2)],
        ),
        badgeWidget: percentage > 15 ? _buildBadge(category, color) : null,
        badgePositionPercentageOffset: 1.15,
        showTitle: percentage > 8,
      );
    }).toList();

    return AspectRatio(
      aspectRatio: 1.3,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: centerSpaceRadius ?? 50,
          sectionsSpace: 2,
          borderData: FlBorderData(show: false),
          pieTouchData: PieTouchData(
            enabled: false,
            // touchCallback: (event, response) {
            //   if (response != null && response.touchedSection != null && onSectionTap != null) {
            //     final sectionIndex = response.touchedSectionIndex;
            //     if (sectionIndex >= 0 && sectionIndex < data.keys.length) {
            //       final category = data.keys.elementAt(sectionIndex);
            //       final value = data.values.elementAt(sectionIndex);
            //       onSectionTap!(category, value);
            //     }
            //   }
            // },
          ),
        ),
        swapAnimationDuration: animated ? const Duration(milliseconds: 800) : Duration.zero,
        swapAnimationCurve: Curves.easeOutCubic,
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label.length > 12 ? '${label.substring(0, 12)}...' : label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 196,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppTokens.space3),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.pie_chart_rounded,
                size: 28,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppTokens.space3),
            Text(
              'Nenhuma categoria',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Adicione gastos com categorias.',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== CARD DE RESUMO ==========
// Movido para app_components.dart com melhorias de acessibilidade e tokens