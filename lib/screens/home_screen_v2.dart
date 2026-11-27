import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/gasto.dart';
import '../models/orcamento.dart';
import '../providers/financas_provider.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';
import '../utils/date_range.dart';
import '../widgets/charts.dart';
import '../widgets/forms_extras.dart';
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
  final _buscaController = TextEditingController();
  String? _categoriaFiltro;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinancasProvider>().carregarDados();
    });
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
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
          final dias = diasNoPeriodo(_periodoInicio, _periodoFim);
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

              // Orçamentos por categoria (mês atual)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: _buildOrcamentosSection(context, provider),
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
    final dias = diasNoPeriodo(_periodoInicio, _periodoFim);
    if (dias <= 92) {
      for (var i = 0; i < dias; i++) {
        final dia = _periodoInicio.startOfDay.add(Duration(days: i));
        serie.putIfAbsent(dia, () => 0);
      }
    }

    return serie;
  }

  Widget _buildListaSection(BuildContext context, FinancasProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;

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
                color: colorScheme.onSurface,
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
            final gastosPeriodo =
                provider.getGastosPorPeriodo(_periodoInicio, _periodoFim);

            List<Gasto> listaFiltrada;
            switch (_filtro) {
              case 1:
                listaFiltrada = gastosPeriodo
                    .where((g) => g.tipo == TipoGasto.despesa)
                    .toList();
                break;
              case 2:
                listaFiltrada = gastosPeriodo
                    .where((g) => g.tipo == TipoGasto.receita)
                    .toList();
                break;
              default:
                listaFiltrada = gastosPeriodo;
            }

            final categorias = listaFiltrada
                .map((g) => g.categoria)
                .where((c) => c.trim().isNotEmpty)
                .toSet()
                .toList()
              ..sort();

            final termo = _normalizar(_buscaController.text.trim());
            final listaComBusca = listaFiltrada.where((gasto) {
              final combinaBusca = termo.isEmpty ||
                  _normalizar(gasto.nome).contains(termo) ||
                  _normalizar(gasto.categoria).contains(termo);
              final combinaCategoria = _categoriaFiltro == null ||
                  gasto.categoria == _categoriaFiltro;
              return combinaBusca && combinaCategoria;
            }).toList();

            final filtrando =
                termo.isNotEmpty || _categoriaFiltro != null;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _buscaController,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Buscar por descrição ou categoria',
                    hintStyle: AppTokens.bodyMedium.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    suffixIcon: _buscaController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar busca',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _buscaController.clear();
                              setState(() {});
                            },
                          ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.55),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space4,
                      vertical: AppTokens.space3,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppTokens.radiusFull),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (categorias.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space2),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _CategoriaChip(
                          label: 'Todas',
                          selecionado: _categoriaFiltro == null,
                          onTap: () =>
                              setState(() => _categoriaFiltro = null),
                        ),
                        for (final categoria in categorias)
                          _CategoriaChip(
                            label: categoria,
                            selecionado: _categoriaFiltro == categoria,
                            onTap: () => setState(
                              () => _categoriaFiltro =
                                  _categoriaFiltro == categoria
                                      ? null
                                      : categoria,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppTokens.space3),
                if (listaComBusca.isEmpty && filtrando)
                  AppCard(
                    child: EmptyState(
                      icone: Icons.search_off_rounded,
                      titulo: 'Nada encontrado',
                      mensagem:
                          'Nenhum lançamento combina com os filtros atuais.',
                      acaoTexto: 'Limpar filtros',
                      acaoIcone: Icons.filter_alt_off_rounded,
                      onAcao: () => setState(() {
                        _buscaController.clear();
                        _categoriaFiltro = null;
                      }),
                    ),
                  )
                else
                  GastosGroupedList(
                    gastos: listaComBusca,
                    onTap: (gasto) => _editarGasto(gasto),
                    onDelete: (gasto) => provider.removerGasto(gasto.id),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ================= ORÇAMENTOS =================

  static const List<String> _categoriasDespesaBase = [
    'Alimentação',
    'Transporte',
    'Moradia',
    'Saúde',
    'Educação',
    'Lazer',
    'Compras',
    'Serviços',
    'Outros',
  ];

  Widget _buildOrcamentosSection(
    BuildContext context,
    FinancasProvider provider,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final orcamentos = provider.orcamentos;
    final gastosMes = provider.gastosPorCategoriaNoMes();

    if (orcamentos.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(AppTokens.space4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTokens.space2),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              ),
              child: Icon(
                Icons.pie_chart_outline_rounded,
                size: 20,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Orçamentos do mês',
                    style: AppTokens.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Defina limites por categoria',
                    style: AppTokens.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _abrirFormOrcamento(context, provider),
              child: const Text('Criar'),
            ),
          ],
        ),
      );
    }

    final ordenados = List<Orcamento>.from(orcamentos)
      ..sort((a, b) {
        final pa = gastosMes[a.categoria] ?? 0;
        final pb = gastosMes[b.categoria] ?? 0;
        return (pb / (b.limite <= 0 ? 1 : b.limite))
            .compareTo(pa / (a.limite <= 0 ? 1 : a.limite));
      });
    final visiveis = ordenados.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          titulo: 'Orçamentos do mês',
          subtitulo: AppFormatters.formatMonth(DateTime.now()),
          acao: TextButton(
            onPressed: () => _mostrarOrcamentos(context, provider),
            child: const Text('Gerenciar'),
          ),
        ),
        const SizedBox(height: AppTokens.space2),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space4,
            vertical: AppTokens.space2,
          ),
          child: Column(
            children: [
              for (var i = 0; i < visiveis.length; i++) ...[
                _OrcamentoLinha(
                  orcamento: visiveis[i],
                  gasto: gastosMes[visiveis[i].categoria] ?? 0,
                  onTap: () => _abrirFormOrcamento(
                    context,
                    provider,
                    orcamento: visiveis[i],
                  ),
                ),
                if (i < visiveis.length - 1)
                  Divider(
                    height: 1,
                    color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _abrirFormOrcamento(
    BuildContext context,
    FinancasProvider provider, {
    Orcamento? orcamento,
  }) {
    final jaOrcadas = provider.orcamentos.map((o) => o.categoria).toSet();
    final categorias = <String>{
      ..._categoriasDespesaBase,
      ...provider.gastos
          .where((g) => g.tipo == TipoGasto.despesa)
          .map((g) => g.categoria),
    }.where((c) => c.trim().isNotEmpty).toList()
      ..sort();

    final disponiveis = orcamento == null
        ? categorias.where((c) => !jaOrcadas.contains(c)).toList()
        : categorias;

    if (disponiveis.isEmpty) {
      AppSnackBar.show(
        context,
        mensagem: 'Todas as categorias já têm um orçamento definido.',
        tipo: SnackBarType.info,
      );
      return;
    }

    AddOrcamentoBottomSheet.show(
      context,
      orcamento: orcamento,
      categorias: disponiveis,
      onSalvar: (novo) => orcamento == null
          ? provider.adicionarOrcamento(novo)
          : provider.atualizarOrcamento(novo),
    );
  }

  void _mostrarOrcamentos(
    BuildContext context,
    FinancasProvider provider,
  ) {
    final gastosMes = provider.gastosPorCategoriaNoMes();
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
            final orcamentos = provider.orcamentos;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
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
                            'Orçamentos do mês',
                            style: AppTokens.headlineSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _abrirFormOrcamento(screenContext, provider);
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Novo'),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: orcamentos.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              0,
                              20,
                              32,
                            ),
                            child: EmptyState(
                              icone: Icons.pie_chart_outline_rounded,
                              titulo: 'Nenhum orçamento',
                              mensagem:
                                  'Crie limites mensais para controlar seus gastos por categoria.',
                              acaoTexto: 'Criar orçamento',
                              acaoIcone: Icons.add_rounded,
                              onAcao: () {
                                Navigator.pop(sheetContext);
                                _abrirFormOrcamento(screenContext, provider);
                              },
                            ),
                          )
                        : ListView(
                            shrinkWrap: true,
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              0,
                              20,
                              24,
                            ),
                            children: [
                              for (final orcamento in orcamentos) ...[
                                Dismissible(
                                  key: ValueKey(orcamento.id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(
                                      right: AppTokens.space5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.errorContainer,
                                      borderRadius: BorderRadius.circular(
                                        AppTokens.radiusXl,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      color: colorScheme.onErrorContainer,
                                    ),
                                  ),
                                  confirmDismiss: (_) async {
                                    return await ConfirmationDialog.show(
                                      context,
                                      titulo: 'Remover orçamento?',
                                      mensagem:
                                          'O limite de "${orcamento.categoria}" será removido.',
                                      textoConfirmar: 'Remover',
                                      textoCancelar: 'Cancelar',
                                      isDestructive: true,
                                    );
                                  },
                                  onDismissed: (_) =>
                                      provider.removerOrcamento(orcamento.id),
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppTokens.space2,
                                    ),
                                    child: Material(
                                      color: colorScheme.surface,
                                      borderRadius: BorderRadius.circular(
                                        AppTokens.radiusXl,
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(
                                          AppTokens.radiusXl,
                                        ),
                                        onTap: () {
                                          Navigator.pop(sheetContext);
                                          _abrirFormOrcamento(
                                            screenContext,
                                            provider,
                                            orcamento: orcamento,
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppTokens.space4,
                                            vertical: AppTokens.space3,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              AppTokens.radiusXl,
                                            ),
                                            border: Border.all(
                                              color:
                                                  colorScheme.outlineVariant,
                                            ),
                                          ),
                                          child: _OrcamentoLinha(
                                            orcamento: orcamento,
                                            gasto: gastosMes[
                                                    orcamento.categoria] ??
                                                0,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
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

    // O período personalizado depende do seletor: só marcamos o chip depois
    // que o usuário confirmar uma data (evita ficar "Personalizado" sem efeito).
    if (preset == _PeriodoPreset.personalizado) {
      _selecionarPeriodo();
      return;
    }

    setState(() {
      _preset = preset;
      _categoriaFiltro = null;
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
        _categoriaFiltro = null;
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

class _CategoriaChip extends StatelessWidget {
  final String label;
  final bool selecionado;
  final VoidCallback onTap;

  const _CategoriaChip({
    required this.label,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: AppTokens.space2),
      child: Material(
        color: selecionado
            ? colorScheme.primary
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space3,
              vertical: 6,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selecionado
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrcamentoLinha extends StatelessWidget {
  final Orcamento orcamento;
  final double gasto;
  final VoidCallback? onTap;

  const _OrcamentoLinha({
    required this.orcamento,
    required this.gasto,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final limite = orcamento.limite <= 0 ? 1.0 : orcamento.limite;
    final percentual = gasto / limite;
    final cor = percentual >= 1
        ? colorScheme.error
        : percentual >= 0.8
            ? AppTokens.warning600
            : colorScheme.primary;
    final restante = orcamento.limite - gasto;

    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  orcamento.categoria,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTokens.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.space2),
              Text(
                '${AppFormatters.formatCurrency(gasto)} de ${AppFormatters.formatCurrency(orcamento.limite)}',
                style: AppTokens.bodySmall.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space2),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            child: LinearProgressIndicator(
              value: percentual.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: cor.withValues(alpha: 0.14),
              valueColor: AlwaysStoppedAnimation<Color>(cor),
            ),
          ),
          const SizedBox(height: AppTokens.space1),
          Row(
            children: [
              Icon(
                percentual >= 1
                    ? Icons.error_outline_rounded
                    : percentual >= 0.8
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline_rounded,
                size: 13,
                color: cor,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  percentual >= 1
                      ? 'Excedido em ${AppFormatters.formatCurrency(-restante)}'
                      : restante <= 0
                          ? 'Limite atingido'
                          : 'Restam ${AppFormatters.formatCurrency(restante)}',
                  style: AppTokens.labelSmall.copyWith(
                    color: cor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${(percentual * 100).clamp(0, 999).toStringAsFixed(0)}%',
                style: AppTokens.labelSmall.copyWith(
                  color: cor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) return conteudo;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      child: conteudo,
    );
  }
}

String _normalizar(String texto) {
  const mapa = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
  };
  var resultado = texto.toLowerCase();
  mapa.forEach((original, semAcento) {
    resultado = resultado.replaceAll(original, semAcento);
  });
  return resultado;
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
