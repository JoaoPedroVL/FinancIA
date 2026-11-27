import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

/// ========== COMPONENTES REUTILIZÁVEIS ACESSÍVEIS ==========

// ---- ResumoCard - Card de métrica principal ----
class ResumoCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final Color corFundo;
  final String? subtitulo;
  final VoidCallback? onTap;
  final bool carregando;

  const ResumoCard({
    super.key,
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
    required this.corFundo,
    this.subtitulo,
    this.onTap,
    this.carregando = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Semantics(
      label: '$titulo, $valor${subtitulo != null ? ', $subtitulo' : ''}',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        hoverColor: cor.withValues(alpha: AppTokens.opacityHover),
        focusColor: cor.withValues(alpha: AppTokens.opacityFocus),
        highlightColor: cor.withValues(alpha: AppTokens.opacityPressed),
        child: Container(
          padding: EdgeInsets.all(AppTokens.space5),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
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
                      color: corFundo,
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    ),
                    child: carregando
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(cor),
                            ),
                          )
                        : Icon(icone, color: cor, size: 22),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                ],
              ),
              SizedBox(height: AppTokens.space3),
              if (carregando)
                _buildSkeletonValor(context)
              else
                Text(
                  valor,
                  style: AppTokens.headlineMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              SizedBox(height: AppTokens.space1),
              Text(
                titulo,
                style: AppTokens.labelMedium.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitulo != null) ...[
                SizedBox(height: AppTokens.space1),
                Text(
                  subtitulo!,
                  style: AppTokens.labelSmall.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonValor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 28,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: const _ShimmerEffect(),
    );
  }
}

// ---- EmptyState - Estado vazio padronizado ----
class EmptyState extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String mensagem;
  final String? acaoTexto;
  final VoidCallback? onAcao;
  final IconData? acaoIcone;

  const EmptyState({
    super.key,
    required this.icone,
    required this.titulo,
    required this.mensagem,
    this.acaoTexto,
    this.onAcao,
    this.acaoIcone,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppTokens.space8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(AppTokens.space6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icone,
                size: 48,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            SizedBox(height: AppTokens.space5),
            Text(
              titulo,
              style: AppTokens.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppTokens.space2),
            Text(
              mensagem,
              style: AppTokens.bodyMedium.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (acaoTexto != null && onAcao != null) ...[
              SizedBox(height: AppTokens.space5),
              FilledButton.icon(
                onPressed: onAcao,
                icon: Icon(acaoIcone ?? Icons.add, size: 20),
                label: Text(acaoTexto!),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppTokens.space6,
                    vertical: AppTokens.space4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---- SectionHeader - Cabeçalho de seção padronizado ----
class SectionHeader extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final Widget? acao;
  final bool showDivider;

  const SectionHeader({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.acao,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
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
                  if (subtitulo != null) ...[
                    SizedBox(height: AppTokens.space1),
                    Text(
                      subtitulo!,
                      style: AppTokens.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ?acao,
          ],
        ),
        if (showDivider) ...[
          SizedBox(height: AppTokens.space3),
          Divider(
            color: colorScheme.outlineVariant,
            height: 1,
            thickness: 1,
          ),
        ],
      ],
    );
  }
}

// ---- MetricCard - Card de métrica para grids ----
class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icone;
  final Color cor;
  final String? trend;
  final bool isPositiveTrend;

  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icone,
    required this.cor,
    this.trend,
    this.isPositiveTrend = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(
          color: cor.withValues(alpha: 0.15),
          width: AppTokens.borderWidthThin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppTokens.space2),
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                ),
                child: Icon(icone, color: cor, size: 20),
              ),
              const Spacer(),
              if (trend != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppTokens.space2,
                    vertical: AppTokens.space1,
                  ),
                  decoration: BoxDecoration(
                    color: (isPositiveTrend ? colorScheme.secondary : colorScheme.error)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositiveTrend ? Icons.trending_up : Icons.trending_down,
                        size: 12,
                        color: isPositiveTrend ? colorScheme.secondary : colorScheme.error,
                      ),
                      SizedBox(width: AppTokens.space1),
                      Text(
                        trend!,
                        style: AppTokens.labelSmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isPositiveTrend ? colorScheme.secondary : colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: AppTokens.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: cor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: AppTokens.space1),
          Text(
            label,
            style: AppTokens.labelSmall.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ---- ProgressBarLinear - Barra de progresso acessível ----
class ProgressBarLinear extends StatelessWidget {
  final double progresso; // 0.0 a 1.0+
  final Color? corProgresso;
  final Color? corFundo;
  final double altura;
  final bool animado;
  final String? labelProgresso;
  final String? labelMeta;
  final bool mostrarMarcadorMeta;

  const ProgressBarLinear({
    super.key,
    required this.progresso,
    this.corProgresso,
    this.corFundo,
    this.altura = 10,
    this.animado = true,
    this.labelProgresso,
    this.labelMeta,
    this.mostrarMarcadorMeta = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final corProg = corProgresso ?? colorScheme.primary;
    final corFnd = corFundo ?? colorScheme.surfaceContainerHighest;
    final passouMeta = progresso > 1.0;
    final corFinal = passouMeta ? colorScheme.error : corProg;
    
    return Semantics(
      label: 'Progresso da meta, ${(progresso * 100).clamp(0, 999).toStringAsFixed(0)} por cento',
      value: '${(progresso * 100).clamp(0, 999).toStringAsFixed(0)}%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (labelProgresso != null || labelMeta != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (labelProgresso != null)
                  Text(
                    labelProgresso!,
                    style: AppTokens.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                if (labelMeta != null)
                  Text(
                    labelMeta!,
                    style: AppTokens.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: corFinal,
                    ),
                  ),
              ],
            ),
          if ((labelProgresso != null || labelMeta != null))
            SizedBox(height: AppTokens.space2),
          Stack(
            children: [
              // Barra de fundo
              Container(
                height: altura,
                decoration: BoxDecoration(
                  color: corFnd,
                  borderRadius: BorderRadius.circular(altura / 2),
                ),
              ),
              // Barra de progresso animada
              AnimatedContainer(
                duration: animado ? AppTokens.durationSlow : Duration.zero,
                curve: AppTokens.curveEmphasized,
                height: altura,
                width: MediaQuery.of(context).size.width * progresso.clamp(0.0, 1.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(altura / 2),
                  gradient: LinearGradient(
                    colors: passouMeta
                        ? [colorScheme.error, colorScheme.error.withValues(alpha: 0.7)]
                        : [corProg, corProg.withValues(alpha: 0.8)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: corFinal.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
              ),
              // Marcador da meta (100%)
              if (mostrarMarcadorMeta && progresso < 1.0)
                Positioned(
                  left: MediaQuery.of(context).size.width * 1.0,
                  top: -2,
                  bottom: -2,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          colorScheme.tertiary,
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: AppTokens.space2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'R\$ 0',
                style: AppTokens.labelSmall.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (labelMeta != null)
                Text(
                  labelMeta!,
                  style: AppTokens.labelSmall.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---- Shimmer Effect para skeletons ----
class _ShimmerEffect extends StatefulWidget {
  const _ShimmerEffect();

  @override
  State<_ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<_ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.surfaceContainerHighest,
                Theme.of(context).colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.5),
                Theme.of(context).colorScheme.surfaceContainerHighest,
              ],
              stops: [
                (_controller.value - 0.3).clamp(0.0, 1.0),
                _controller.value.clamp(0.0, 1.0),
                (_controller.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---- Skeleton Loader genérico ----
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const SkeletonLoader({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = AppTokens.radiusMd,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: const _ShimmerEffect(),
    );
  }
}

// ---- Card Skeleton para listas ----
class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: AppTokens.borderWidthThin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonLoader(
                width: 44,
                height: 44,
                borderRadius: AppTokens.radiusLg,
              ),
              SizedBox(width: AppTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoader(
                      width: double.infinity,
                      height: 18,
                      borderRadius: AppTokens.radiusMd,
                    ),
                    SizedBox(height: AppTokens.space2),
                    SkeletonLoader(
                      width: 120,
                      height: 14,
                      borderRadius: AppTokens.radiusMd,
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppTokens.space3),
              SkeletonLoader(
                width: 80,
                height: 22,
                borderRadius: AppTokens.radiusMd,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---- LoadingOverlay para estados de carregamento full-screen ----
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? mensagem;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.mensagem,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          ModalBarrier(
            color: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.3),
            dismissible: false,
          ),
        if (isLoading)
          Center(
            child: Container(
              padding: EdgeInsets.all(AppTokens.space6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(AppTokens.radius2xl),
                boxShadow: AppTokens.shadowLevel3,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  if (mensagem != null) ...[
                    SizedBox(height: AppTokens.space4),
                    Text(
                      mensagem!,
                      style: AppTokens.bodyMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---- Snackbar personalizado ----
class AppSnackBar {
  static void show(
    BuildContext context, {
    required String mensagem,
    String? acaoTexto,
    VoidCallback? onAcao,
    SnackBarType tipo = SnackBarType.info,
    Duration duracao = const Duration(seconds: 4),
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    Color backgroundColor;
    Color textColor;
    IconData icone;
    
    switch (tipo) {
      case SnackBarType.sucesso:
        backgroundColor = colorScheme.secondary;
        textColor = colorScheme.onSecondary;
        icone = Icons.check_circle_outline_rounded;
        break;
      case SnackBarType.erro:
        backgroundColor = colorScheme.error;
        textColor = colorScheme.onError;
        icone = Icons.error_outline_rounded;
        break;
      case SnackBarType.alerta:
        backgroundColor = colorScheme.tertiary;
        textColor = colorScheme.onTertiary;
        icone = Icons.warning_amber_rounded;
        break;
      default:
        backgroundColor = colorScheme.inverseSurface;
        textColor = colorScheme.onInverseSurface;
        icone = Icons.info_outline_rounded;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icone, color: textColor, size: 22),
            SizedBox(width: AppTokens.space3),
            Expanded(
              child: Text(
                mensagem,
                style: AppTokens.bodyMedium.copyWith(color: textColor),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        duration: duracao,
        action: acaoTexto != null && onAcao != null
            ? SnackBarAction(
                label: acaoTexto,
                textColor: textColor,
                onPressed: onAcao,
              )
            : null,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }
}

enum SnackBarType {
  info,
  sucesso,
  erro,
  alerta,
}

// ========== LAYOUT / SUPERFÍCIES ==========

// ---- GradientHeader - Cabeçalho em gradiente com conteúdo livre ----
class GradientHeader extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final Widget? trailing;
  final Widget? child;
  final EdgeInsetsGeometry padding;

  const GradientHeader({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.trailing,
    this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 26),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF14296B),
              Color(0xFF1D4ED8),
              Color(0xFF3B82F6),
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -70,
              right: -50,
              child: _DecorCircle(size: 190, opacity: 0.10),
            ),
            Positioned(
              bottom: -100,
              left: -70,
              child: _DecorCircle(size: 240, opacity: 0.06),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (subtitulo != null) ...[
                                Text(
                                  subtitulo!.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    letterSpacing: 1.4,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.72),
                                  ),
                                ),
                                const SizedBox(height: 3),
                              ],
                              Text(
                                titulo,
                                style: const TextStyle(
                                  fontSize: 25,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                    if (child != null) ...[
                      const SizedBox(height: 18),
                      child!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _DecorCircle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

// ---- HeaderIconButton - botão circular para uso sobre gradiente ----
class HeaderIconButton extends StatelessWidget {
  final IconData icone;
  final String tooltip;
  final VoidCallback onPressed;

  const HeaderIconButton({
    super.key,
    required this.icone,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icone, color: Colors.white, size: 21),
          tooltip: tooltip,
          constraints: const BoxConstraints(
            minWidth: AppTokens.minTouchTarget,
            minHeight: AppTokens.minTouchTarget,
          ),
        ),
      ),
    );
  }
}

// ---- HeaderStat - métrica translúcida dentro do gradiente ----
class HeaderStat extends StatelessWidget {
  final String label;
  final String valor;
  final IconData icone;

  const HeaderStat({
    super.key,
    required this.label,
    required this.valor,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space3,
        vertical: AppTokens.space3,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            ),
            child: Icon(icone, color: Colors.white, size: 18),
          ),
          const SizedBox(width: AppTokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    valor,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- AppCard - superfície padrão para blocos de conteúdo ----
class AppCard extends StatelessWidget {
  final String? titulo;
  final IconData? icone;
  final String? subtitulo;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppCard({
    super.key,
    this.titulo,
    this.icone,
    this.subtitulo,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.space5),
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titulo != null) ...[
            Row(
              children: [
                if (icone != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppTokens.space2),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    ),
                    child: Icon(
                      icone,
                      color: colorScheme.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppTokens.space3),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo!,
                        style: AppTokens.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (subtitulo != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitulo!,
                          style: AppTokens.bodySmall.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: AppTokens.space4),
          ],
          child,
        ],
      ),
    );
  }
}

// ---- MiniStatCard - métrica compacta em linha ----
class MiniStatCard extends StatelessWidget {
  final IconData icone;
  final String valor;
  final String label;
  final Color cor;

  const MiniStatCard({
    super.key,
    required this.icone,
    required this.valor,
    required this.label,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppTokens.space3),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(color: cor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Icon(icone, size: 16, color: cor),
          ),
          const SizedBox(height: AppTokens.space2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              maxLines: 1,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ---- ConfirmationDialog acessível ----
class ConfirmationDialog extends StatelessWidget {
  final String titulo;
  final String mensagem;
  final String textoConfirmar;
  final String textoCancelar;
  final bool isDestructive;
  final IconData? icone;

  const ConfirmationDialog({
    super.key,
    required this.titulo,
    required this.mensagem,
    this.textoConfirmar = 'Confirmar',
    this.textoCancelar = 'Cancelar',
    this.isDestructive = false,
    this.icone,
  });

  static Future<bool?> show(BuildContext context, {
    required String titulo,
    required String mensagem,
    String textoConfirmar = 'Confirmar',
    String textoCancelar = 'Cancelar',
    bool isDestructive = false,
    IconData? icone,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        titulo: titulo,
        mensagem: mensagem,
        textoConfirmar: textoConfirmar,
        textoCancelar: textoCancelar,
        isDestructive: isDestructive,
        icone: icone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final corAcao = isDestructive ? colorScheme.error : colorScheme.primary;
    
    return AlertDialog(
      title: Row(
        children: [
          if (icone != null) ...[
            Container(
              padding: EdgeInsets.all(AppTokens.space2),
              decoration: BoxDecoration(
                color: corAcao.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              ),
              child: Icon(icone, color: corAcao, size: 24),
            ),
            SizedBox(width: AppTokens.space3),
          ],
          Expanded(
            child: Text(
              titulo,
              style: AppTokens.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        mensagem,
        style: AppTokens.bodyMedium.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        AppTokens.space4,
        0,
        AppTokens.space4,
        AppTokens.space4,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(textoCancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: corAcao,
          ),
          child: Text(textoConfirmar),
        ),
      ],
    );
  }
}