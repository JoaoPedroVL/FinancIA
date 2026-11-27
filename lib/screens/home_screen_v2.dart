import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/gasto.dart';
import '../providers/financas_provider.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';
import '../widgets/charts.dart';
import '../widgets/gasto_tile.dart';
import '../widgets/input_forms.dart';
import '../widgets/app_components.dart';

enum _PeriodoPreset { mesAtual, ultimos30, anoAtual, personalizado }

class HomeScreenV2 extends StatefulWidget {
  const HomeScreenV2({super.key});

  @override
  State<HomeScreenV2> createState() => _HomeScreenV2State();
}

class _HomeScreenV2State extends State<HomeScreenV2> {
  DateTime _periodoInicio = DateTime.now().startOfMonth;
  DateTime _periodoFim = DateTime.now().endOfMonth;
  _PeriodoPreset _preset = _PeriodoPreset.mesAtual;
  bool _mostrarGrafico = true;
  int _filtro = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinancasProvider>().carregarDados();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<FinancasProvider>(
        builder: (context, provider, child) {
          final gastosFiltrados =
              provider.getGastosPorPeriodo(_periodoInicio, _periodoFim);
          final despesasPeriodo =
              gastosFiltrados.where((g) => g.tipo == TipoGasto.despesa).toList();
          final receitasPeriodo =
              gastosFiltrados.where((g) => g.tipo == TipoGasto.receita).toList();
          final investimentosPeriodo = gastosFiltrados
              .where((g) => g.tipo == TipoGasto.investimento)
              .toList();

          final totalDespesas = despesasPeriodo.fold(0.0, (s, g) => s + g.valor);
          final totalReceitas = receitasPeriodo.fold(0.0, (s, g) => s + g.valor);
          final totalInvestimentos =
              investimentosPeriodo.fold(0.0, (s, g) => s + g.valor);
          final saldo = totalReceitas - totalDespesas;
          final dias = _periodoFim.difference(_periodoInicio).inDays + 1;
          final mediaDiaria = dias > 0 ? totalDespesas / dias : 0.0;

          return CustomScrollView(
            slivers: [
              // Cabeçalho com saldo do período
              SliverToBoxAdapter(
                child: GradientHeader(
                  titulo: _saudacao(),
                  subtitulo: 'Minhas finanças',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HeaderIconButton(
                        icone: _mostrarGrafico
                            ? Icons.view_list_rounded
                            : Icons.bar_chart_rounded,
                        tooltip: _mostrarGrafico ? 'Ver lista' : 'Ver gráfico',
                        onPressed: () => setState(
                          () => _mostrarGrafico = !_mostrarGrafico,
                        ),
                      ),
                      HeaderIconButton(
                        icone: Icons.calendar_month_rounded,
                        tooltip: 'Escolher período',
                        onPressed: _selecionarPeriodo,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saldo do período',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppFormatters.formatCurrency(saldo),
                          style: const TextStyle(
                            fontSize: 34,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.space3,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(AppTokens.radiusFull),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_rounded,
                                  size: 13,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  AppFormatters.formatPeriod(
                                    _periodoInicio,
                                    _periodoFim,
                                  ),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppTokens.space2),
                          Text(
                            '${gastosFiltrados.length} lançamentos',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Row(
                        children: [
                          Expanded(
                            child: HeaderStat(
                              label: 'Despesas',
                              valor: AppFormatters.formatCurrencyCompact(
                                totalDespesas,
                              ),
                              icone: Icons.arrow_upward_rounded,
                            ),
                          ),
                          const SizedBox(width: AppTokens.space3),
                          Expanded(
                            child: HeaderStat(
                              label: 'Receitas',
                              valor: AppFormatters.formatCurrencyCompact(
                                totalReceitas,
                              ),
                              icone: Icons.arrow_downward_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Atalhos de período
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: _PeriodoChips(
                    preset: _preset,
                    onSelecionar: _aplicarPreset,
                  ),
                ),
              ),

              // Métricas compactas
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: MiniStatCard(
                          icone: Icons.trending_up_rounded,
                          valor: AppFormatters.formatCurrencyCompact(
                            totalInvestimentos,
                          ),
                          label: 'Investido',
                          cor: AppTokens.info600,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space3),
                      Expanded(
                        child: MiniStatCard(
                          icone: Icons.receipt_long_rounded,
                          valor: '${gastosFiltrados.length}',
                          label: 'Lançamentos',
                          cor: AppTokens.primary600,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space3),
                      Expanded(
                        child: MiniStatCard(
                          icone: Icons.today_rounded,
                          valor: AppFormatters.formatCurrencyCompact(mediaDiaria),
                          label: 'Média por dia',
                          cor: AppTokens.warning600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Conteúdo principal
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: AnimatedSwitcher(
                    duration: AppTokens.durationNormal,
                    switchInCurve: AppTokens.curveEmphasized,
                    switchOutCurve: AppTokens.curveStandard,
                    child: _mostrarGrafico
                        ? _buildGraficoSection(context, provider)
                        : _buildListaSection(context, provider),
                  ),
                ),
              ),

              // Investimentos
              if (totalInvestimentos > 0 || provider.totalInvestimentos > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: _buildInvestimentosSection(context, provider),
                  ),
                ),

              // Últimos lançamentos
              if (_mostrarGrafico && gastosFiltrados.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: _buildUltimosLancamentos(context, provider),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 112)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddGastoBottomSheet.show(
          context,
          onSalvar: (gasto) => context.read<FinancasProvider>().adicionarGasto(gasto),
        ),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Novo lançamento'),
        tooltip: 'Adicionar gasto, receita ou investimento',
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  String _saudacao() {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'Bom dia';
    if (hora < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  Widget _buildGraficoSection(BuildContext context, FinancasProvider provider) {
    final data = _serieDiaria(provider);

    return AppCard(
      key: const ValueKey('chart'),
      titulo: 'Evolução das despesas',
      icone: Icons.show_chart_rounded,
      subtitulo: data.isEmpty
          ? 'Nenhum gasto no período'
          : '${data.length} ${data.length == 1 ? 'dia no período' : 'dias no período'}',
      child: LineChartWidget(
        data: data,
        lineColor: AppTokens.primary600,
        gradientStart: AppTokens.primary500,
        gradientEnd: AppTokens.primary400,
        // Muitos pontos com bolinha deixam o gráfico "carregado"
        showDots: data.length <= 14,
      ),
    );
  }

  Map<DateTime, double> _serieDiaria(FinancasProvider provider) {
    final despesas = provider
        .getGastosPorPeriodo(_periodoInicio, _periodoFim)
        .where((g) => g.tipo == TipoGasto.despesa);

    if (despesas.isEmpty) return {};

    final serie = <DateTime, double>{};
    for (final gasto in despesas) {
      final dia = gasto.data.startOfDay;
      serie[dia] = (serie[dia] ?? 0) + gasto.valor;
    }

    // Preenche os dias sem gasto para manter a linha contínua em períodos curtos
    final dias = _periodoFim.difference(_periodoInicio).inDays + 1;
    if (dias <= 92) {
      for (var i = 0; i < dias; i++) {
        final dia = _periodoInicio.startOfDay.add(Duration(days: i));
        serie.putIfAbsent(dia, () => 0);
      }
    }

    return serie;
  }

  Widget _buildListaSection(BuildContext context, FinancasProvider provider) {
    return Column(
      key: const ValueKey('list'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Lançamentos',
              style: AppTokens.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            _ListaFiltro(
              selecionado: _filtro,
              onSelecionar: (i) => setState(() => _filtro = i),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space3),
        Consumer<FinancasProvider>(
          builder: (context, provider, _) {
            final gastosFiltrados =
                provider.getGastosPorPeriodo(_periodoInicio, _periodoFim);

            List<Gasto> listaFiltrada;
            switch (_filtro) {
              case 1:
                listaFiltrada = gastosFiltrados
                    .where((g) => g.tipo == TipoGasto.despesa)
                    .toList();
                break;
              case 2:
                listaFiltrada = gastosFiltrados
                    .where((g) => g.tipo == TipoGasto.receita)
                    .toList();
                break;
              default:
                listaFiltrada = gastosFiltrados;
            }

            return GastosGroupedList(
              gastos: listaFiltrada,
              onTap: (gasto) => _editarGasto(gasto),
              onDelete: (gasto) => provider.removerGasto(gasto.id),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInvestimentosSection(
    BuildContext context,
    FinancasProvider provider,
  ) {
    final investimentos =
        provider.gastos.where((g) => g.tipo == TipoGasto.investimento).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          titulo: 'Investimentos',
          subtitulo: 'Total: ${AppFormatters.formatCurrency(provider.totalInvestimentos)}',
          acao: TextButton.icon(
            onPressed: () => AddGastoBottomSheet.show(
              context,
              onSalvar: (gasto) => provider
                  .adicionarGasto(gasto.copyWith(tipo: TipoGasto.investimento)),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Adicionar'),
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        if (investimentos.isEmpty)
          AppCard(
            child: EmptyState(
              icone: Icons.savings_outlined,
              titulo: 'Nenhum investimento ainda',
              mensagem:
                  'Comece a construir seu patrimônio registrando o primeiro aporte.',
              acaoTexto: 'Adicionar investimento',
              acaoIcone: Icons.add_rounded,
              onAcao: () => AddGastoBottomSheet.show(
                context,
                onSalvar: (gasto) => provider
                    .adicionarGasto(gasto.copyWith(tipo: TipoGasto.investimento)),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: investimentos.length > 5 ? 5 : investimentos.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppTokens.space2),
            itemBuilder: (context, index) {
              final inv = investimentos[index];
              return GastoTile(
                gasto: inv,
                onTap: () => _editarGasto(inv),
                onDelete: () => provider.removerGasto(inv.id),
              );
            },
          ),
        if (investimentos.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: AppTokens.space2),
            child: Center(
              child: TextButton(
                onPressed: () => setState(() {
                  _filtro = 0;
                  _mostrarGrafico = false;
                }),
                child: Text('Ver todos os ${investimentos.length} investimentos'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUltimosLancamentos(
    BuildContext context,
    FinancasProvider provider,
  ) {
    final ultimos = provider.gastos.take(5).toList();

    if (ultimos.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          titulo: 'Últimos lançamentos',
          acao: TextButton(
            onPressed: () => setState(() => _mostrarGrafico = false),
            child: const Text('Ver todos'),
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ultimos.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppTokens.space2),
          itemBuilder: (context, index) {
            return GastoTile(
              gasto: ultimos[index],
              onTap: () => _editarGasto(ultimos[index]),
              onDelete: () => provider.removerGasto(ultimos[index].id),
            );
          },
        ),
      ],
    );
  }

  void _aplicarPreset(_PeriodoPreset preset) {
    final hoje = DateTime.now();
    setState(() {
      _preset = preset;
      switch (preset) {
        case _PeriodoPreset.mesAtual:
          _periodoInicio = hoje.startOfMonth;
          _periodoFim = hoje.endOfMonth;
          break;
        case _PeriodoPreset.ultimos30:
          _periodoInicio = hoje.subtract(const Duration(days: 29)).startOfDay;
          _periodoFim = hoje.endOfDay;
          break;
        case _PeriodoPreset.anoAtual:
          _periodoInicio = hoje.startOfYear;
          _periodoFim = hoje.endOfYear;
          break;
        case _PeriodoPreset.personalizado:
          _selecionarPeriodo();
          break;
      }
    });
  }

  Future<void> _selecionarPeriodo() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _periodoInicio, end: _periodoFim),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppTokens.primary600,
              ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        _preset = _PeriodoPreset.personalizado;
        _periodoInicio = picked.start;
        _periodoFim = picked.end;
      });
    }
  }

  void _editarGasto(Gasto gasto) {
    AddGastoBottomSheet.show(
      context,
      gasto: gasto,
      onSalvar: (g) => context.read<FinancasProvider>().atualizarGasto(g),
    );
  }
}

/// ========== WIDGETS AUXILIARES ==========

class _PeriodoChips extends StatelessWidget {
  final _PeriodoPreset preset;
  final ValueChanged<_PeriodoPreset> onSelecionar;

  const _PeriodoChips({required this.preset, required this.onSelecionar});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final opcoes = <(_PeriodoPreset, String)>[
      (_PeriodoPreset.mesAtual, 'Este mês'),
      (_PeriodoPreset.ultimos30, '30 dias'),
      (_PeriodoPreset.anoAtual, 'Este ano'),
      (_PeriodoPreset.personalizado, 'Personalizado'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: opcoes.map((opcao) {
          final selecionado = preset == opcao.$1;
          return Padding(
            padding: const EdgeInsets.only(right: AppTokens.space2),
            child: Material(
              color: selecionado
                  ? AppTokens.primary600
                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                onTap: () => onSelecionar(opcao.$1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space4,
                    vertical: 9,
                  ),
                  child: Text(
                    opcao.$2,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selecionado
                          ? Colors.white
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ListaFiltro extends StatelessWidget {
  final int selecionado;
  final ValueChanged<int> onSelecionar;

  const _ListaFiltro({required this.selecionado, required this.onSelecionar});

  @override
  Widget build(BuildContext context) {
    const labels = ['Todos', 'Despesas', 'Receitas'];
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: labels.asMap().entries.map((entry) {
          final ativo = selecionado == entry.key;
          return GestureDetector(
            onTap: () => onSelecionar(entry.key),
            child: AnimatedContainer(
              duration: AppTokens.durationFast,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: ativo ? colorScheme.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                boxShadow: ativo
                    ? [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                entry.value,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: ativo ? FontWeight.w700 : FontWeight.w500,
                  color: ativo
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
