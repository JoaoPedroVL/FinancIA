import 'package:flutter/material.dart';
import '../models/gasto.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';

class GastoTile extends StatelessWidget {
  final Gasto gasto;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const GastoTile({
    super.key,
    required this.gasto,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDespesa = gasto.tipo == TipoGasto.despesa;
    final isReceita = gasto.tipo == TipoGasto.receita;

    final Color corTipo;
    if (isDespesa) {
      corTipo = colorScheme.error;
    } else if (isReceita) {
      corTipo = AppTokens.success600;
    } else {
      corTipo = AppTokens.info600;
    }

    final sinal = isDespesa ? '-' : '+';

    return Dismissible(
      key: Key(gasto.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.white, size: 24),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Excluir lançamento?'),
                content: Text('"${gasto.nome}" será removido permanentemente.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                    ),
                    child: const Text('Excluir'),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => onDelete?.call(),
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space3,
              vertical: AppTokens.space3,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.radiusXl),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: corTipo.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                  ),
                  child: Icon(_iconeCategoria(gasto), color: corTipo, size: 21),
                ),
                const SizedBox(width: AppTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gasto.nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                gasto.categoria,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppFormatters.formatShortDate(gasto.data),
                            style: TextStyle(
                              fontSize: 10.5,
                              color: colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTokens.space2),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$sinal${AppFormatters.formatCurrency(gasto.valor)}',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: corTipo,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      gasto.tipo.label,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        color: colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconeCategoria(Gasto gasto) {
    final c = gasto.categoria.toLowerCase();
    if (gasto.tipo == TipoGasto.investimento) return Icons.trending_up_rounded;
    if (gasto.tipo == TipoGasto.receita) return Icons.payments_rounded;
    if (c.contains('aliment') || c.contains('comida') || c.contains('restaur')) {
      return Icons.restaurant_rounded;
    }
    if (c.contains('transp') || c.contains('combust') || c.contains('carro')) {
      return Icons.directions_car_rounded;
    }
    if (c.contains('moradia') || c.contains('casa') || c.contains('aluguel')) {
      return Icons.home_rounded;
    }
    if (c.contains('saúde') || c.contains('saude') || c.contains('farmác')) {
      return Icons.favorite_rounded;
    }
    if (c.contains('educ') || c.contains('curso') || c.contains('escola')) {
      return Icons.school_rounded;
    }
    if (c.contains('lazer') || c.contains('diver') || c.contains('filme')) {
      return Icons.sports_esports_rounded;
    }
    if (c.contains('compra') || c.contains('mercado') || c.contains('supermerc')) {
      return Icons.shopping_bag_rounded;
    }
    if (c.contains('conta') || c.contains('luz') || c.contains('água') || c.contains('agua')) {
      return Icons.receipt_long_rounded;
    }
    return Icons.category_rounded;
  }
}

// ========== LISTA DE GASTOS AGRUPADA POR DATA ==========

class GastosGroupedList extends StatelessWidget {
  final List<Gasto> gastos;
  final Function(Gasto)? onTap;
  final Function(Gasto)? onDelete;
  final bool showTipo;

  const GastosGroupedList({
    super.key,
    required this.gastos,
    this.onTap,
    this.onDelete,
    this.showTipo = true,
  });

  @override
  Widget build(BuildContext context) {
    if (gastos.isEmpty) {
      return _buildEmptyState(context);
    }

    // Agrupar por data
    final Map<DateTime, List<Gasto>> grouped = {};
    for (final gasto in gastos) {
      final dateKey = gasto.data.startOfDay;
      grouped.putIfAbsent(dateKey, () => []).add(gasto);
    }

    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final date = sortedDates[index];
        final dayGastos = grouped[date]!;

        // Calcular total do dia
        double totalDespesas = 0;
        double totalReceitas = 0;
        double totalInvestimentos = 0;

        for (final g in dayGastos) {
          switch (g.tipo) {
            case TipoGasto.despesa:
              totalDespesas += g.valor;
              break;
            case TipoGasto.receita:
              totalReceitas += g.valor;
              break;
            case TipoGasto.investimento:
              totalInvestimentos += g.valor;
              break;
          }
        }

        final saldoDia = totalReceitas - totalDespesas;
        final colorScheme = Theme.of(context).colorScheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header da data
            Padding(
              padding: const EdgeInsets.fromLTRB(2, AppTokens.space4, 2, AppTokens.space2),
              child: Row(
                children: [
                  Text(
                    _formatDateHeader(date),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: AppTokens.space2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space2,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: (saldoDia >= 0 ? AppTokens.success600 : colorScheme.error)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                    ),
                    child: Text(
                      '${saldoDia >= 0 ? '+' : ''}${AppFormatters.formatCurrency(saldoDia)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: saldoDia >= 0
                            ? AppTokens.success600
                            : colorScheme.error,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (showTipo) ...[
                    _buildMiniStat(Icons.arrow_upward_rounded, totalDespesas,
                        colorScheme.error),
                    if (totalReceitas > 0) ...[
                      const SizedBox(width: AppTokens.space2),
                      _buildMiniStat(Icons.arrow_downward_rounded, totalReceitas,
                          AppTokens.success600),
                    ],
                    if (totalInvestimentos > 0) ...[
                      const SizedBox(width: AppTokens.space2),
                      _buildMiniStat(Icons.trending_up_rounded,
                          totalInvestimentos, AppTokens.info600),
                    ],
                  ],
                ],
              ),
            ),

            // Lista de gastos do dia
            ...dayGastos.map(
              (gasto) => Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space2),
                child: GastoTile(
                  gasto: gasto,
                  onTap: () => onTap?.call(gasto),
                  onDelete: () => onDelete?.call(gasto),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMiniStat(IconData icon, double value, Color color) {
    if (value == 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 2),
        Text(
          AppFormatters.formatCurrencyCompact(value),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now().startOfDay;
    final yesterday = now.subtract(const Duration(days: 1));

    if (date == now) return 'Hoje';
    if (date == yesterday) return 'Ontem';
    if (date.isAfter(now.subtract(const Duration(days: 7)))) {
      return AppFormatters.formatDay(date);
    }
    return AppFormatters.formatDate(date);
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTokens.space4),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 32,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            'Nenhum lançamento',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Toque em “Novo lançamento” para registrar\no seu primeiro gasto ou receita.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
