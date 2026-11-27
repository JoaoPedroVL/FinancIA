import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/gasto.dart';
import '../models/meta.dart';
import '../providers/financas_provider.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';
import '../utils/date_range.dart';
import '../widgets/charts.dart';
import '../widgets/input_forms.dart';
import '../widgets/app_components.dart';

class ProgressoScreenV2 extends StatefulWidget {
  const ProgressoScreenV2({super.key});

  @override
  State<ProgressoScreenV2> createState() => _ProgressoScreenV2State();
}

class _ProgressoScreenV2State extends State<ProgressoScreenV2> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;
  String? _ultimaMetaId;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinancasProvider>().carregarDados();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<FinancasProvider>(
        builder: (context, provider, child) {
          final meta = provider.metaAtiva;
          final progresso = provider.getProgressoMeta();
          final passouMeta = progresso > 1.0;
          
          // Reinicia a animação apenas quando a meta muda
          if (_ultimaMetaId != meta?.id) {
            _ultimaMetaId = meta?.id;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _animationController.forward(from: 0);
            });
          }

          return CustomScrollView(
            slivers: [
              // Cabeçalho
              SliverToBoxAdapter(
                child: GradientHeader(
                  titulo: 'Progresso',
                  subtitulo: 'Acompanhe suas metas',
                  trailing: meta != null
                      ? HeaderIconButton(
                          icone: Icons.more_vert_rounded,
                          tooltip: 'Opções da meta',
                          onPressed: () =>
                              _mostrarOpcoesMeta(context, provider, meta),
                        )
                      : null,
                  child: meta == null
                      ? Text(
                          'Defina uma meta para acompanhar\nseu progresso financeiro.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        )
                      : Row(
                    children: [
                      Text(
                        '${(progresso * 100).clamp(0, 999).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 32,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space2),
                      Text(
                        'da meta utilizada',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.space3,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusFull),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              passouMeta
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              passouMeta ? 'Acima da meta' : 'Dentro da meta',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Meta Principal
              if (meta != null)
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: const Offset(0, -18),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppTokens.space4, AppTokens.space4, AppTokens.space4, 0),
                      child: _buildMetaPrincipalCard(
                          context, provider, meta, progresso, passouMeta),
                    ),
                  ),
                ),

              // Gráfico de barras do progresso
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.space4, 0, AppTokens.space4, AppTokens.space2),
                  child: _buildProgressoChart(context, provider, meta, progresso, passouMeta),
                ),
              ),

              // Detalhes da meta
              if (meta != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(AppTokens.space4, 0, AppTokens.space4, AppTokens.space4),
                    child: _buildDetalhesMeta(context, meta, provider, progresso, passouMeta),
                  ),
                ),

              // Histórico de metas
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(AppTokens.space4, 0, AppTokens.space4, AppTokens.space4),
                  child: _buildHistoricoMetas(context, provider),
                ),
              ),

              // Sem meta ativa
              if (meta == null)
                SliverToBoxAdapter(
                  child: _buildSemMetaCard(context, provider),
                ),

              // Espaço para FAB
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<FinancasProvider>(
        builder: (context, provider, _) {
          return FloatingActionButton.extended(
            onPressed: () => AddMetaBottomSheet.show(
              context,
              onSalvar: (meta) => provider.adicionarMeta(meta),
            ),
            icon: const Icon(Icons.flag_outlined),
            label: Text(provider.metaAtiva == null ? 'Criar Meta' : 'Nova Meta'),
            tooltip: provider.metaAtiva == null ? 'Criar primeira meta' : 'Criar nova meta',
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildMetaPrincipalCard(BuildContext context, FinancasProvider provider, Meta? meta, double progresso, bool passouMeta) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final corBase = passouMeta
        ? AppTokens.error600
        : (isDark ? AppTokens.primary700 : AppTokens.primary600);
    final gastosPeriodo = meta != null 
        ? provider.getGastosPorPeriodo(meta.dataInicio, meta.dataFim)
        : <Gasto>[];
    final totalDespesas = gastosPeriodo
        .where((g) => g.tipo == TipoGasto.despesa)
        .fold(0.0, (s, g) => s + g.valor);
    final totalReceitas = gastosPeriodo
        .where((g) => g.tipo == TipoGasto.receita)
        .fold(0.0, (s, g) => s + g.valor);
    final saldo = totalReceitas - totalDespesas;

    return Semantics(
      label: passouMeta 
          ? 'Meta excedida. ${meta?.nome ?? "Nenhuma meta ativa"}'
          : 'Meta em andamento. ${meta?.nome ?? "Nenhuma meta ativa"}, ${(progresso * 100).clamp(0, 999).toStringAsFixed(0)} por cento concluído',
      child: Container(
        padding: EdgeInsets.all(AppTokens.space6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: passouMeta
                ? [AppTokens.error600, AppTokens.error500]
                : (isDark
                    ? [AppTokens.primary800, AppTokens.primary600]
                    : [AppTokens.primary700, AppTokens.primary500]),
          ),
          borderRadius: BorderRadius.circular(AppTokens.radius2xl),
          boxShadow: [
            BoxShadow(
              color: corBase.withValues(alpha: isDark ? 0.45 : 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(AppTokens.space3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                  ),
                  child: Icon(
                    passouMeta ? Icons.warning_amber_rounded : Icons.flag_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                SizedBox(width: AppTokens.space4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meta?.nome ?? 'Nenhuma meta ativa',
                        style: AppTokens.headlineMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (meta != null)
                        Text(
                          '${AppFormatters.getPeriodLabel(meta.dataInicio, meta.dataFim)} • ${meta.diasRestantes} dias restantes',
                          style: AppTokens.bodyMedium.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                // Progresso circular
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, child) {
                    final animatedProgress = progresso * _progressAnimation.value;
                    return SizedBox(
                      width: 60,
                      height: 60,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 60,
                            height: 60,
                            child: CircularProgressIndicator(
                              value: animatedProgress.clamp(0.0, 1.0),
                              strokeWidth: 6,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          Text(
                            '${(animatedProgress * 100).clamp(0, 999).toStringAsFixed(0)}%',
                            style: AppTokens.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: AppTokens.space6),
            
            // Valores
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Gasto',
                    AppFormatters.formatCurrency(totalDespesas),
                    Icons.arrow_upward_rounded,
                    Colors.white,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.3)),
                Expanded(
                  child: _buildMetricItem(
                    'Meta',
                    AppFormatters.formatCurrency(meta?.valor ?? 0),
                    Icons.flag_rounded,
                    Colors.white,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.3)),
                Expanded(
                  child: _buildMetricItem(
                    'Saldo',
                    '${saldo >= 0 ? '+' : ''}${AppFormatters.formatCurrency(saldo)}',
                    saldo >= 0 ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                    Colors.white,
                  ),
                ),
              ],
            ),
            
            if (passouMeta) ...[
              SizedBox(height: AppTokens.space4),
              Container(
                padding: EdgeInsets.all(AppTokens.space3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                    SizedBox(width: AppTokens.space3),
                    Expanded(
                      child: Text(
                        'Meta excedida em ${AppFormatters.formatCurrency(totalDespesas - (meta?.valor ?? 0))}!',
                        style: AppTokens.bodyMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        SizedBox(height: AppTokens.space2),
        Text(
          value,
          style: AppTokens.titleMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppTokens.space1),
        Text(
          label,
          style: AppTokens.labelSmall.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressoChart(BuildContext context, FinancasProvider provider, Meta? meta, double progresso, bool passouMeta) {
    if (meta == null) return const SizedBox.shrink();

    final serie = _getGastosPorPeriodoMeta(provider, meta);
    if (serie.valores.isEmpty) {
      return _ChartCard(
        titulo: 'Gastos no período',
        icone: Icons.bar_chart_rounded,
        subtitulo: 'Nenhuma despesa registrada ainda',
        child: _buildChartEmpty(context),
      );
    }

    final valores = serie.valores;
    final labels = serie.labels;
    final metaMedia = meta.valor / valores.length;

    return _ChartCard(
      titulo: 'Gastos no período',
      icone: Icons.bar_chart_rounded,
      subtitulo: passouMeta ? 'Acima da meta' : 'Dentro da meta',
      child: Column(
        children: [
          BarChartWidget(
            valorGasto: valores.fold(0.0, (a, b) => a + b),
            valorMeta: meta.valor,
            valoresPeriodo: valores,
            labelsPeriodo: labels,
            barColor: Theme.of(context).colorScheme.primary,
            metaLineColor: AppTokens.warning600,
          ),
          SizedBox(height: AppTokens.space4),
          _buildLegendaProgresso(context, passouMeta, metaMedia),
        ],
      ),
    );
  }

  Widget _buildChartEmpty(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 180,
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
            Icon(
              Icons.bar_chart_rounded,
              size: 34,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: AppTokens.space2),
            Text(
              'Sem gastos para comparar com a meta',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _SerieProgresso _getGastosPorPeriodoMeta(
    FinancasProvider provider,
    Meta meta,
  ) {
    final despesas = provider
        .getGastosPorPeriodo(meta.dataInicio, meta.dataFim)
        .where((g) => g.tipo == TipoGasto.despesa)
        .toList();

    final labels = <String>[];
    final valores = <double>[];

    if (despesas.isEmpty) return _SerieProgresso(labels, valores);

    double totalNoIntervalo(DateTime inicio, DateTime fim) {
      return despesas
          .where((g) => !g.data.isBefore(inicio) && !g.data.isAfter(fim))
          .fold(0.0, (soma, g) => soma + g.valor);
    }

    void adicionar(String label, double valor) {
      labels.add(label);
      valores.add(valor);
    }

    final dias = diasNoPeriodo(meta.dataInicio, meta.dataFim);

    if (dias <= 35) {
      // Agrupa por semana
      var inicio = meta.dataInicio.startOfDay;
      var semana = 1;
      while (inicio.isBefore(meta.dataFim) && semana <= 10) {
        var fim = inicio.add(const Duration(days: 6)).endOfDay;
        if (fim.isAfter(meta.dataFim)) fim = meta.dataFim;
        adicionar('S$semana', totalNoIntervalo(inicio, fim));

        // Avança sempre para o dia seguinte ao fim do bloco
        final proximo = fim.add(const Duration(days: 1)).startOfDay;
        if (!proximo.isAfter(inicio)) break;
        inicio = proximo;
        semana++;
      }
    } else if (dias <= 370) {
      // Agrupa por mês
      var atual = DateTime(meta.dataInicio.year, meta.dataInicio.month, 1);
      while (atual.isBefore(meta.dataFim)) {
        final proximo = DateTime(atual.year, atual.month + 1, 1);
        final fimMes = proximo.subtract(const Duration(days: 1)).endOfDay;
        final inicioMes = atual.isBefore(meta.dataInicio) ? meta.dataInicio : atual;
        final fim = fimMes.isAfter(meta.dataFim) ? meta.dataFim : fimMes;
        adicionar(
          AppFormatters.formatMonthShort(atual),
          totalNoIntervalo(inicioMes, fim),
        );
        atual = proximo;
      }
    } else {
      // Agrupa por ano
      var atual = DateTime(meta.dataInicio.year, 1, 1);
      while (atual.isBefore(meta.dataFim)) {
        final proximo = DateTime(atual.year + 1, 1, 1);
        final fimAno = proximo.subtract(const Duration(days: 1)).endOfDay;
        final inicioAno = atual.isBefore(meta.dataInicio) ? meta.dataInicio : atual;
        final fim = fimAno.isAfter(meta.dataFim) ? meta.dataFim : fimAno;
        adicionar('${atual.year}', totalNoIntervalo(inicioAno, fim));
        atual = proximo;
      }
    }

    return _SerieProgresso(labels, valores);
  }

  Widget _buildLegendaProgresso(BuildContext context, bool passouMeta, double metaMedia) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Row(
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12, 
                height: 12, 
                decoration: BoxDecoration(
                  color: colorScheme.primary, 
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                ),
              ),
              SizedBox(width: AppTokens.space2),
              Text(
                'Gastos', 
                style: AppTokens.labelSmall.copyWith(
                  color: colorScheme.onSurfaceVariant, 
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  border: Border.all(color: AppTokens.warning600, width: 2),
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                ),
              ),
              SizedBox(width: AppTokens.space2),
              Text(
                'Meta média: ${AppFormatters.formatCurrencyCompact(metaMedia)}',
                style: AppTokens.labelSmall.copyWith(
                  fontSize: 12, 
                  color: AppTokens.warning600, 
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (passouMeta)
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 12, 
                  height: 12, 
                  decoration: BoxDecoration(
                    color: colorScheme.error, 
                    borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                  ),
                ),
                SizedBox(width: AppTokens.space2),
                Text(
                  'Excedente', 
                  style: AppTokens.labelSmall.copyWith(
                    fontSize: 12, 
                    color: colorScheme.error, 
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDetalhesMeta(BuildContext context, Meta meta, FinancasProvider provider, double progresso, bool passouMeta) {
    final colorScheme = Theme.of(context).colorScheme;
    final gastosPeriodo = provider.getGastosPorPeriodo(meta.dataInicio, meta.dataFim);
    final totalDespesas = gastosPeriodo
        .where((g) => g.tipo == TipoGasto.despesa)
        .fold(0.0, (s, g) => s + g.valor);
    final totalReceitas = gastosPeriodo
        .where((g) => g.tipo == TipoGasto.receita)
        .fold(0.0, (s, g) => s + g.valor);
    final saldo = totalReceitas - totalDespesas;
    final diasPeriodo = diasNoPeriodo(meta.dataInicio, meta.dataFim);
    final diasCorridos = diasDecorridos(meta.dataInicio, meta.dataFim);
    final gastoDiarioMedio = totalDespesas / diasCorridos;
    final projetado = gastoDiarioMedio * diasPeriodo;
    final percentualSobreMeta = meta.valor > 0
        ? ((totalDespesas / meta.valor - 1) * 100)
        : 0.0;

    return Container(
      padding: EdgeInsets.all(AppTokens.space5),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppTokens.borderWidthThin,
        ),
        boxShadow: AppTokens.shadowLevel1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detalhes da Meta',
            style: AppTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: AppTokens.space5),
          
          // Grid de métricas - responsivo
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              final crossAxisCount = isWide ? 3 : 2;
              final childAspectRatio = isWide ? 1.8 : 1.6;
              
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                childAspectRatio: childAspectRatio,
                crossAxisSpacing: AppTokens.space3,
                mainAxisSpacing: AppTokens.space3,
                children: [
                  MetricCard(
                    label: 'Gasto Total',
                    value: AppFormatters.formatCurrency(totalDespesas),
                    icone: Icons.receipt_long_rounded,
                    cor: colorScheme.error,
                    trend: passouMeta ? '+${percentualSobreMeta.toStringAsFixed(0)}%' : null,
                    isPositiveTrend: false,
                  ),
                  MetricCard(
                    label: 'Receitas',
                    value: AppFormatters.formatCurrency(totalReceitas),
                    icone: Icons.attach_money_rounded,
                    cor: colorScheme.secondary,
                  ),
                  MetricCard(
                    label: 'Saldo',
                    value: '${saldo >= 0 ? '+' : ''}${AppFormatters.formatCurrency(saldo)}',
                    icone: Icons.account_balance_wallet_rounded,
                    cor: saldo >= 0 ? colorScheme.secondary : colorScheme.error,
                  ),
                  MetricCard(
                    label: 'Restante da Meta',
                    value: AppFormatters.formatCurrency((meta.valor - totalDespesas).clamp(0, meta.valor)),
                    icone: Icons.savings_rounded,
                    cor: colorScheme.primary,
                  ),
                  MetricCard(
                    label: 'Média por Dia',
                    value: AppFormatters.formatCurrency(gastoDiarioMedio),
                    icone: Icons.calendar_today_rounded,
                    cor: colorScheme.primary,
                  ),
                  MetricCard(
                    label: 'Projetado no Final',
                    value: AppFormatters.formatCurrency(projetado),
                    icone: Icons.trending_up_rounded,
                    cor: passouMeta ? colorScheme.error : colorScheme.primary,
                    trend: passouMeta ? 'Excederá' : null,
                    isPositiveTrend: !passouMeta,
                  ),
                ],
              );
            },
          ),
          
          SizedBox(height: AppTokens.space5),
          
          // Barra de progresso linear
          ProgressBarLinear(
            progresso: progresso,
            labelProgresso: 'Progresso da Meta',
            labelMeta: AppFormatters.formatCurrency(meta.valor),
            corProgresso: passouMeta ? colorScheme.error : colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoricoMetas(BuildContext context, FinancasProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;
    final metas = provider.metas.where((m) => !m.ativa).toList();
    
    if (metas.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(AppTokens.space5),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppTokens.borderWidthThin,
        ),
        boxShadow: AppTokens.shadowLevel1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Metas Anteriores',
                style: AppTokens.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppTokens.space3,
                  vertical: AppTokens.space1,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                child: Text(
                  '${metas.length}',
                  style: AppTokens.labelSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppTokens.space4),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: metas.length > 3 ? 3 : metas.length,
            separatorBuilder: (_, _) => SizedBox(height: AppTokens.space3),
            itemBuilder: (context, index) {
              final m = metas[index];
              final gastos = provider.getGastosPorPeriodo(m.dataInicio, m.dataFim);
              final total = gastos.where((g) => g.tipo == TipoGasto.despesa).fold(0.0, (s, g) => s + g.valor);
              final cumpriu = total <= m.valor;
              
              return _HistoricoMetaCard(
                meta: m,
                total: total,
                cumpriu: cumpriu,
                onTap: () => _mostrarDetalhesMetaAntiga(context, m, total, cumpriu),
              );
            },
          ),
          if (metas.length > 3)
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: AppTokens.space3),
                child: TextButton(
                  onPressed: () => _mostrarTodasMetas(context, provider),
                  child: Text('Ver todas as ${metas.length} metas'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _mostrarTodasMetas(BuildContext context, FinancasProvider provider) {
    final screenContext = context;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Consumer<FinancasProvider>(
          builder: (context, provider, _) {
            final colorScheme = Theme.of(context).colorScheme;
            final metas = provider.metas;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppTokens.radius2xl),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppTokens.space5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Todas as metas',
                            style: AppTokens.headlineSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            AddMetaBottomSheet.show(
                              screenContext,
                              onSalvar: (meta) => provider.adicionarMeta(meta),
                            );
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Nova'),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: metas.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              0,
                              20,
                              32,
                            ),
                            child: EmptyState(
                              icone: Icons.flag_outlined,
                              titulo: 'Nenhuma meta',
                              mensagem:
                                  'Crie uma meta para acompanhar seus limites de gasto.',
                              acaoTexto: 'Criar meta',
                              acaoIcone: Icons.add_rounded,
                              onAcao: () {
                                Navigator.pop(sheetContext);
                                AddMetaBottomSheet.show(
                                  screenContext,
                                  onSalvar: (meta) =>
                                      provider.adicionarMeta(meta),
                                );
                              },
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              0,
                              20,
                              24,
                            ),
                            itemCount: metas.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppTokens.space2),
                            itemBuilder: (context, index) {
                              final meta = metas[index];
                              final gastos = provider.getGastosPorPeriodo(
                                meta.dataInicio,
                                meta.dataFim,
                              );
                              final total = gastos
                                  .where((g) => g.tipo == TipoGasto.despesa)
                                  .fold(0.0, (s, g) => s + g.valor);
                              final cumpriu = total <= meta.valor;

                              return _MetaGerenciarTile(
                                meta: meta,
                                total: total,
                                cumpriu: cumpriu,
                                onTap: () {
                                  Navigator.pop(sheetContext);
                                  _mostrarDetalhesMetaAntiga(
                                    screenContext,
                                    meta,
                                    total,
                                    cumpriu,
                                  );
                                },
                                onAtivar: meta.ativa
                                    ? null
                                    : () async {
                                        await provider.definirMetaAtiva(meta.id);
                                      },
                                onEditar: () {
                                  Navigator.pop(sheetContext);
                                  AddMetaBottomSheet.show(
                                    screenContext,
                                    meta: meta,
                                    onSalvar: (m) =>
                                        provider.atualizarMeta(m),
                                  );
                                },
                                onExcluir: () async {
                                  final confirmou =
                                      await ConfirmationDialog.show(
                                    context,
                                    titulo: 'Excluir esta meta?',
                                    mensagem:
                                        '"${meta.nome}" será removida permanentemente.',
                                    textoConfirmar: 'Excluir',
                                    textoCancelar: 'Cancelar',
                                    isDestructive: true,
                                  );
                                  if (confirmou == true) {
                                    await provider.removerMeta(meta.id);
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSemMetaCard(BuildContext context, FinancasProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      margin: EdgeInsets.all(AppTokens.space4),
      padding: EdgeInsets.all(AppTokens.space8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppTokens.borderWidthThin,
        ),
        boxShadow: AppTokens.shadowLevel1,
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(AppTokens.space6),
            decoration: BoxDecoration(
              color: AppTokens.warning100,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.flag_rounded, size: 48, color: AppTokens.warning600),
          ),
          SizedBox(height: AppTokens.space6),
          Text(
            'Nenhuma meta ativa',
            style: AppTokens.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: AppTokens.space3),
          Text(
            'Crie uma meta de gastos para acompanhar seu progresso e controlar melhor suas finanças.',
            textAlign: TextAlign.center,
            style: AppTokens.bodyMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          SizedBox(height: AppTokens.space6),
          FilledButton.icon(
            onPressed: () => AddMetaBottomSheet.show(
              context,
              onSalvar: (meta) => provider.adicionarMeta(meta),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Criar primeira meta'),
            style: FilledButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: AppTokens.space8,
                vertical: AppTokens.space4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarOpcoesMeta(BuildContext context, FinancasProvider provider, Meta meta) {
    final colorScheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radius2xl),
          ),
        ),
        padding: EdgeInsets.all(AppTokens.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTokens.neutral300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: AppTokens.space4),
            Text(meta.nome, style: AppTokens.headlineSmall),
            SizedBox(height: AppTokens.space5),
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Editar Meta'),
              onTap: () {
                Navigator.pop(context);
                AddMetaBottomSheet.show(
                  context,
                  meta: meta,
                  onSalvar: (m) => provider.atualizarMeta(m),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              ),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: colorScheme.error),
              title: Text('Excluir Meta', style: TextStyle(color: colorScheme.error)),
              onTap: () async {
                Navigator.pop(context);
                final confirm = await ConfirmationDialog.show(
                  context,
                  titulo: 'Excluir Meta?',
                  mensagem: '"${meta.nome}" será removida permanentemente.',
                  textoConfirmar: 'Excluir',
                  textoCancelar: 'Cancelar',
                  isDestructive: true,
                  icone: Icons.delete_forever_rounded,
                );
                if (confirm == true) {
                  provider.removerMeta(meta.id);
                  if (context.mounted) {
                    AppSnackBar.show(
                      context,
                      mensagem: 'Meta "${meta.nome}" excluída',
                      tipo: SnackBarType.sucesso,
                      acaoTexto: 'Desfazer',
                      onAcao: () => provider.adicionarMeta(meta),
                    );
                  }
                }
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDetalhesMetaAntiga(BuildContext context, Meta meta, double total, bool cumpriu) {
    final colorScheme = Theme.of(context).colorScheme;
    final provider = context.read<FinancasProvider>();
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radius2xl),
          ),
        ),
        padding: EdgeInsets.all(AppTokens.space6),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTokens.neutral300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: AppTokens.space4),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(AppTokens.space3),
                  decoration: BoxDecoration(
                    color: (cumpriu ? colorScheme.secondary : colorScheme.error).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                  ),
                  child: Icon(
                    cumpriu ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                    color: cumpriu ? colorScheme.secondary : colorScheme.error,
                    size: 28,
                  ),
                ),
                SizedBox(width: AppTokens.space4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(meta.nome, style: AppTokens.headlineSmall),
                      Text(
                        '${AppFormatters.formatPeriod(meta.dataInicio, meta.dataFim)} • ${meta.tipo.label}',
                        style: AppTokens.bodyMedium.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTokens.space5),
            Row(
              children: [
                Expanded(child: _statBox('Meta', AppFormatters.formatCurrency(meta.valor), colorScheme.primary)),
                SizedBox(width: AppTokens.space3),
                Expanded(child: _statBox('Gasto', AppFormatters.formatCurrency(total), cumpriu ? colorScheme.secondary : colorScheme.error)),
                SizedBox(width: AppTokens.space3),
                Expanded(child: _statBox('Diferença', '${cumpriu ? '+' : '-'}${AppFormatters.formatCurrency((meta.valor - total).abs())}', cumpriu ? colorScheme.secondary : colorScheme.error)),
              ],
            ),
            SizedBox(height: AppTokens.space5),
            Text(
              cumpriu ? 'Parabéns! Você cumpriu a meta.' : 'A meta foi excedida. Tente ajustar os gastos no próximo período.',
              style: AppTokens.bodyMedium.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppTokens.space5),
            Row(
              children: [
                if (!meta.ativa) ...[
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () async {
                        await provider.definirMetaAtiva(meta.id);
                        if (context.mounted) {
                          Navigator.pop(context);
                          AppSnackBar.show(
                            context,
                            mensagem: '"${meta.nome}" agora é a meta ativa',
                            tipo: SnackBarType.sucesso,
                          );
                        }
                      },
                      icon: const Icon(Icons.flag_rounded, size: 18),
                      label: const Text('Tornar ativa'),
                    ),
                  ),
                  SizedBox(width: AppTokens.space3),
                ],
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      AddMetaBottomSheet.show(
                        context,
                        meta: meta,
                        onSalvar: (m) => provider.atualizarMeta(m),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                  ),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: () async {
                final confirmou = await ConfirmationDialog.show(
                  context,
                  titulo: 'Excluir esta meta?',
                  mensagem: '"${meta.nome}" será removida permanentemente.',
                  textoConfirmar: 'Excluir',
                  textoCancelar: 'Cancelar',
                  isDestructive: true,
                );
                if (confirmou == true) {
                  await provider.removerMeta(meta.id);
                  if (context.mounted) {
                    Navigator.pop(context);
                    AppSnackBar.show(
                      context,
                      mensagem: 'Meta excluída',
                      tipo: SnackBarType.sucesso,
                      acaoTexto: 'Desfazer',
                      onAcao: () => provider.adicionarMeta(meta),
                    );
                  }
                }
              },
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: colorScheme.error,
              ),
              label: Text(
                'Excluir meta',
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(label, style: AppTokens.labelSmall.copyWith(
            color: color, 
            fontWeight: FontWeight.w600,
          )),
          SizedBox(height: AppTokens.space1),
          Text(value, style: AppTokens.titleMedium.copyWith(
            fontWeight: FontWeight.w700, 
            color: color,
          )),
        ],
      ),
    );
  }
}

/// ========== WIDGETS AUXILIARES ==========

class _ChartCard extends StatelessWidget {
  final String titulo;
  final IconData icone;
  final String? subtitulo;
  final Widget child;

  const _ChartCard({
    required this.titulo,
    required this.icone,
    this.subtitulo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final acimaMeta = (subtitulo ?? '').toUpperCase().contains('ACIMA');
    final corStatus = acimaMeta
        ? (isDark ? AppTokens.error400 : AppTokens.error600)
        : (isDark ? AppTokens.success400 : AppTokens.success700);

    return Container(
      padding: EdgeInsets.all(AppTokens.space5),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppTokens.borderWidthThin,
        ),
        boxShadow: AppTokens.shadowLevel1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppTokens.space2),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.1),
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                ),
                child: Icon(icone, color: colorScheme.primary, size: 20),
              ),
              SizedBox(width: AppTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: AppTokens.titleLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (subtitulo != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppTokens.space2,
                          vertical: AppTokens.space1,
                        ),
                        decoration: BoxDecoration(
                          color: corStatus.withValues(alpha: isDark ? 0.2 : 0.12),
                          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                        ),
                        child: Text(
                          subtitulo!,
                          style: AppTokens.labelSmall.copyWith(
                            color: corStatus,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppTokens.space5),
          child,
        ],
      ),
    );
  }
}

class _HistoricoMetaCard extends StatelessWidget {
  final Meta meta;
  final double total;
  final bool cumpriu;
  final VoidCallback onTap;

  const _HistoricoMetaCard({
    required this.meta,
    required this.total,
    required this.cumpriu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
      child: Container(
        padding: EdgeInsets.all(AppTokens.space4),
        decoration: BoxDecoration(
          color: cumpriu ? colorScheme.secondaryContainer : colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          border: Border.all(
            color: cumpriu 
                ? colorScheme.secondary.withValues(alpha: 0.3)
                : colorScheme.error.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(AppTokens.space2),
              decoration: BoxDecoration(
                color: (cumpriu ? colorScheme.secondary : colorScheme.error).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppTokens.radiusXl),
              ),
              child: Icon(
                cumpriu ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                color: cumpriu ? colorScheme.secondary : colorScheme.error,
                size: 22,
              ),
            ),
            SizedBox(width: AppTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meta.nome,
                    style: AppTokens.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: AppTokens.space1),
                  Text(
                    '${AppFormatters.formatPeriod(meta.dataInicio, meta.dataFim)} • Meta: ${AppFormatters.formatCurrency(meta.valor)}',
                    style: AppTokens.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppFormatters.formatCurrency(total),
                  style: AppTokens.headlineSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cumpriu ? colorScheme.secondary : colorScheme.error,
                  ),
                ),
                SizedBox(height: AppTokens.space1),
                Text(
                  cumpriu ? 'Meta atingida ✓' : 'Meta excedida',
                  style: AppTokens.labelSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cumpriu ? colorScheme.secondary : colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaGerenciarTile extends StatelessWidget {
  final Meta meta;
  final double total;
  final bool cumpriu;
  final VoidCallback onTap;
  final VoidCallback? onAtivar;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const _MetaGerenciarTile({
    required this.meta,
    required this.total,
    required this.cumpriu,
    required this.onTap,
    required this.onAtivar,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final corStatus = cumpriu ? colorScheme.secondary : colorScheme.error;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(
          color: meta.ativa
              ? colorScheme.primary.withValues(alpha: 0.6)
              : colorScheme.outlineVariant,
          width: meta.ativa ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTokens.space2),
                decoration: BoxDecoration(
                  color: corStatus.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                ),
                child: Icon(
                  cumpriu
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined,
                  color: corStatus,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            meta.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTokens.titleSmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (meta.ativa) ...[
                          const SizedBox(width: AppTokens.space2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.space2,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(AppTokens.radiusFull),
                            ),
                            child: Text(
                              'Ativa',
                              style: AppTokens.labelSmall.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${AppFormatters.formatPeriod(meta.dataInicio, meta.dataFim)} • ${AppFormatters.formatCurrency(total)} de ${AppFormatters.formatCurrency(meta.valor)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Opções da meta',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
                onSelected: (valor) {
                  if (valor == 'ativar') onAtivar?.call();
                  if (valor == 'editar') onEditar();
                  if (valor == 'excluir') onExcluir();
                },
                itemBuilder: (context) => [
                  if (onAtivar != null)
                    const PopupMenuItem(
                      value: 'ativar',
                      child: Text('Tornar ativa'),
                    ),
                  const PopupMenuItem(
                    value: 'editar',
                    child: Text('Editar'),
                  ),
                  PopupMenuItem(
                    value: 'excluir',
                    child: Text(
                      'Excluir',
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SerieProgresso {
  final List<String> labels;
  final List<double> valores;

  const _SerieProgresso(this.labels, this.valores);
}
