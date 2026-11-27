import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/gasto.dart';
import '../models/lancamento_recorrente.dart';
import '../providers/financas_provider.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_components.dart';
import '../widgets/forms_extras.dart';

class AjustesScreenV2 extends StatelessWidget {
  const AjustesScreenV2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<FinancasProvider>(
        builder: (context, provider, _) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: GradientHeader(
                  titulo: 'Ajustes',
                  subtitulo: 'Recorrências, backup e dados',
                  child: Text(
                    'Seus dados ficam salvos apenas neste dispositivo.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.space4,
                    AppTokens.space5,
                    AppTokens.space4,
                    0,
                  ),
                  child: _buildRecorrentes(context, provider),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.space4,
                    AppTokens.space5,
                    AppTokens.space4,
                    0,
                  ),
                  child: _buildBackup(context, provider),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.space4,
                    AppTokens.space5,
                    AppTokens.space4,
                    0,
                  ),
                  child: _buildSobre(context),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 112)),
            ],
          );
        },
      ),
    );
  }

  // ================= RECORRÊNCIAS =================

  Widget _buildRecorrentes(BuildContext context, FinancasProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;
    final recorrentes = provider.recorrentes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          titulo: 'Lançamentos recorrentes',
          subtitulo: 'Aluguel, salário, assinaturas e contas fixas',
          acao: TextButton.icon(
            onPressed: () => _abrirFormRecorrente(context, provider),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Adicionar'),
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        if (recorrentes.isEmpty)
          AppCard(
            child: EmptyState(
              icone: Icons.autorenew_rounded,
              titulo: 'Nenhuma recorrência',
              mensagem:
                  'Cadastre contas fixas para que o lançamento seja criado automaticamente todo mês.',
              acaoTexto: 'Criar recorrência',
              acaoIcone: Icons.add_rounded,
              onAcao: () => _abrirFormRecorrente(context, provider),
            ),
          )
        else
          Column(
            children: [
              for (final recorrente in recorrentes) ...[
                _RecorrenteTile(
                  recorrente: recorrente,
                  onEditar: () => _abrirFormRecorrente(
                    context,
                    provider,
                    recorrente: recorrente,
                  ),
                  onExcluir: () => _excluirRecorrente(
                    context,
                    provider,
                    recorrente,
                  ),
                  onAlternarAtivo: (ativo) => provider.atualizarRecorrente(
                    recorrente.copyWith(ativo: ativo),
                  ),
                ),
                const SizedBox(height: AppTokens.space2),
              ],
              const SizedBox(height: AppTokens.space1),
              Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppTokens.space2),
                  Expanded(
                    child: Text(
                      'O lançamento é criado no dia escolhido, uma vez por mês.',
                      style: AppTokens.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  void _abrirFormRecorrente(
    BuildContext context,
    FinancasProvider provider, {
    LancamentoRecorrente? recorrente,
  }) {
    final categoriasExtras = provider.gastos
        .map((g) => g.categoria)
        .where((c) => c.trim().isNotEmpty)
        .toSet()
        .toList();

    AddRecorrenteBottomSheet.show(
      context,
      recorrente: recorrente,
      categoriasExtras: categoriasExtras,
      onSalvar: (novo) => recorrente == null
          ? provider.adicionarRecorrente(novo)
          : provider.atualizarRecorrente(novo),
    );
  }

  Future<void> _excluirRecorrente(
    BuildContext context,
    FinancasProvider provider,
    LancamentoRecorrente recorrente,
  ) async {
    final confirmou = await ConfirmationDialog.show(
      context,
      titulo: 'Excluir recorrência?',
      mensagem:
          '"${recorrente.nome}" deixará de gerar lançamentos. Os lançamentos já criados serão mantidos.',
      textoConfirmar: 'Excluir',
      textoCancelar: 'Cancelar',
      isDestructive: true,
      icone: Icons.delete_outline_rounded,
    );
    if (confirmou == true) {
      await provider.removerRecorrente(recorrente.id);
      if (context.mounted) {
        AppSnackBar.show(
          context,
          mensagem: 'Recorrência excluída',
          tipo: SnackBarType.sucesso,
          acaoTexto: 'Desfazer',
          onAcao: () => provider.adicionarRecorrente(recorrente),
        );
      }
    }
  }

  // ================= BACKUP =================

  Widget _buildBackup(BuildContext context, FinancasProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          titulo: 'Backup e restauração',
          subtitulo: 'Leve seus dados para outro aparelho',
        ),
        const SizedBox(height: AppTokens.space3),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _IconeRedondo(
                    icone: Icons.shield_outlined,
                    cor: colorScheme.primary,
                  ),
                  const SizedBox(width: AppTokens.space3),
                  Expanded(
                    child: Text(
                      'Seus dados são locais. Faça um backup antes de trocar de aparelho ou limpar o navegador.',
                      style: AppTokens.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _exportar(context, provider),
                      icon: const Icon(Icons.ios_share_rounded, size: 18),
                      label: const Text('Exportar'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppTokens.space3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space3),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _importar(context, provider),
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: const Text('Importar'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppTokens.space3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _exportar(
    BuildContext context,
    FinancasProvider provider,
  ) async {
    final json = provider.exportarBackup();
    final total = provider.gastos.length +
        provider.metas.length +
        provider.orcamentos.length +
        provider.recorrentes.length;

    await showDialog<void>(
      context: context,
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Exportar backup'),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$total registros. Copie o conteúdo abaixo e guarde em um lugar seguro.',
                  style: AppTokens.bodySmall.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppTokens.space3),
                Container(
                  constraints: const BoxConstraints(maxHeight: 280),
                  padding: const EdgeInsets.all(AppTokens.space3),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      json,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar'),
            ),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: json));
                if (!context.mounted) return;
                Navigator.pop(context);
                AppSnackBar.show(
                  context,
                  mensagem: 'Backup copiado para a área de transferência',
                  tipo: SnackBarType.sucesso,
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copiar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _importar(
    BuildContext context,
    FinancasProvider provider,
  ) async {
    final texto = await showDialog<String>(
      context: context,
      builder: (context) => const _ImportarBackupDialog(),
    );
    if (texto == null || texto.trim().isEmpty) return;

    if (!context.mounted) return;
    final confirmou = await ConfirmationDialog.show(
      context,
      titulo: 'Substituir dados atuais?',
      mensagem:
          'A importação apaga todos os lançamentos, metas, orçamentos e recorrências atuais deste dispositivo.',
      textoConfirmar: 'Importar',
      textoCancelar: 'Cancelar',
      isDestructive: true,
      icone: Icons.warning_amber_rounded,
    );
    if (confirmou != true) return;

    try {
      final restaurados = await provider.importarBackup(texto);
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        mensagem: 'Backup restaurado: $restaurados registros',
        tipo: SnackBarType.sucesso,
      );
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        mensagem: e is FormatException
            ? e.message
            : 'Não foi possível importar o backup.',
        tipo: SnackBarType.erro,
      );
    }
  }

  // ================= SOBRE =================

  Widget _buildSobre(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final plataforma = kIsWeb
        ? 'Web (localStorage)'
        : switch (defaultTargetPlatform) {
            TargetPlatform.android || TargetPlatform.iOS => 'SQLite local',
            _ => 'Arquivo local (SharedPreferences)',
          };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(titulo: 'Sobre'),
        const SizedBox(height: AppTokens.space3),
        AppCard(
          child: Column(
            children: [
              _LinhaInfo(
                icone: Icons.apps_rounded,
                titulo: 'FinancIA',
                valor: 'Versão 1.0.0',
              ),
              const Divider(height: AppTokens.space6),
              _LinhaInfo(
                icone: Icons.storage_rounded,
                titulo: 'Armazenamento',
                valor: plataforma,
              ),
              const Divider(height: AppTokens.space6),
              _LinhaInfo(
                icone: Icons.lock_outline_rounded,
                titulo: 'Privacidade',
                valor: '100% local, sem envio para servidores',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        Text(
          'Dica: exporte um backup periodicamente para não perder seu histórico.',
          style: AppTokens.bodySmall.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ================= COMPONENTES AUXILIARES =================

class _RecorrenteTile extends StatelessWidget {
  final LancamentoRecorrente recorrente;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;
  final ValueChanged<bool> onAlternarAtivo;

  const _RecorrenteTile({
    required this.recorrente,
    required this.onEditar,
    required this.onExcluir,
    required this.onAlternarAtivo,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final corTipo = switch (recorrente.tipo) {
      TipoGasto.receita => AppTokens.success600,
      TipoGasto.investimento => AppTokens.info600,
      TipoGasto.despesa => colorScheme.error,
    };

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onEditar,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space4),
          child: Row(
            children: [
              _IconeRedondo(
                icone: Icons.autorenew_rounded,
                cor: corTipo,
                tamanho: 20,
              ),
              const SizedBox(width: AppTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recorrente.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${resumoRecorrente(recorrente)} • ${recorrente.categoria}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: recorrente.ativo,
                onChanged: onAlternarAtivo,
              ),
              PopupMenuButton<String>(
                tooltip: 'Opções da recorrência',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
                onSelected: (valor) {
                  if (valor == 'editar') onEditar();
                  if (valor == 'excluir') onExcluir();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'editar',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Editar'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'excluir',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: colorScheme.error,
                      ),
                      title: Text(
                        'Excluir',
                        style: TextStyle(color: colorScheme.error),
                      ),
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

class _IconeRedondo extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final double tamanho;

  const _IconeRedondo({
    required this.icone,
    required this.cor,
    this.tamanho = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space3),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      ),
      child: Icon(icone, color: cor, size: tamanho),
    );
  }
}

class _LinhaInfo extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String valor;

  const _LinhaInfo({
    required this.icone,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icone, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: AppTokens.space3),
        Expanded(
          child: Text(
            titulo,
            style: AppTokens.bodyMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Flexible(
          child: Text(
            valor,
            textAlign: TextAlign.right,
            style: AppTokens.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _ImportarBackupDialog extends StatefulWidget {
  const _ImportarBackupDialog();

  @override
  State<_ImportarBackupDialog> createState() => _ImportarBackupDialogState();
}

class _ImportarBackupDialogState extends State<_ImportarBackupDialog> {
  final _controller = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _colar() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final texto = data?.text;
    if (texto == null || texto.isEmpty) return;
    setState(() {
      _controller.text = texto;
      _erro = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Importar backup'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cole abaixo o conteúdo do backup em JSON.',
              style: AppTokens.bodySmall.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTokens.space3),
            TextField(
              controller: _controller,
              minLines: 6,
              maxLines: 8,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
              decoration: InputDecoration(
                hintText: '{ "gastos": [...], "metas": [...] }',
                errorText: _erro,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_erro != null) setState(() => _erro = null);
              },
            ),
            const SizedBox(height: AppTokens.space2),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _colar,
                icon: const Icon(Icons.content_paste_rounded, size: 18),
                label: const Text('Colar da área de transferência'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final texto = _controller.text.trim();
            if (texto.isEmpty) {
              setState(() => _erro = 'Cole o conteúdo do backup.');
              return;
            }
            Navigator.pop(context, texto);
          },
          child: const Text('Continuar'),
        ),
      ],
    );
  }
}
