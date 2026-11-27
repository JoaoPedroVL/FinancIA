import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gasto.dart';
import '../models/lancamento_recorrente.dart';
import '../models/orcamento.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';
import 'app_components.dart';

// ========== BOTTOM SHEET: ORÇAMENTO POR CATEGORIA ==========

class AddOrcamentoBottomSheet extends StatefulWidget {
  final Orcamento? orcamento;
  final List<String> categorias;
  final Future<void> Function(Orcamento) onSalvar;

  const AddOrcamentoBottomSheet({
    super.key,
    this.orcamento,
    required this.categorias,
    required this.onSalvar,
  });

  static Future<void> show(
    BuildContext context, {
    Orcamento? orcamento,
    required List<String> categorias,
    required Future<void> Function(Orcamento) onSalvar,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddOrcamentoBottomSheet(
        orcamento: orcamento,
        categorias: categorias,
        onSalvar: onSalvar,
      ),
    );
  }

  @override
  State<AddOrcamentoBottomSheet> createState() => _AddOrcamentoBottomSheetState();
}

class _AddOrcamentoBottomSheetState extends State<AddOrcamentoBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _limiteController = TextEditingController();
  String? _categoria;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final existente = widget.orcamento;
    if (existente != null) {
      _categoria = existente.categoria;
      _limiteController.text = existente.limite.toStringAsFixed(2).replaceAll('.', ',');
    }
  }

  @override
  void dispose() {
    _limiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HandleBar(),
              SizedBox(height: AppTokens.space5),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(AppTokens.space3),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    ),
                    child: Icon(
                      Icons.pie_chart_outline_rounded,
                      color: colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: AppTokens.space3),
                  Expanded(
                    child: Text(
                      widget.orcamento != null
                          ? 'Editar orçamento'
                          : 'Novo orçamento',
                      style: AppTokens.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppTokens.space5),

              Text('Categoria', style: AppTokens.labelLarge),
              SizedBox(height: AppTokens.space2),
              InkWell(
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                onTap: _escolherCategoria,
                child: InputDecorator(
                  decoration: InputDecoration(
                    hintText: 'Selecione uma categoria',
                    prefixIcon: Icon(
                      Icons.category_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    suffixIcon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    ),
                  ),
                  child: Text(
                    _categoria ?? 'Selecione uma categoria',
                    style: AppTokens.bodyLarge.copyWith(
                      color: _categoria == null
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppTokens.space4),

              Text('Limite mensal', style: AppTokens.labelLarge),
              SizedBox(height: AppTokens.space2),
              TextFormField(
                controller: _limiteController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                ],
                style: AppTokens.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
                decoration: InputDecoration(
                  hintText: '0,00',
                  prefixText: 'R\$ ',
                  prefixStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                  filled: true,
                  fillColor: colorScheme.primary.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppTokens.space4,
                    vertical: AppTokens.space4,
                  ),
                ),
                validator: (value) {
                  final parsed = _parseValor(value ?? '');
                  if (parsed == null || parsed <= 0) return 'Informe um limite válido';
                  return null;
                },
              ),
              SizedBox(height: AppTokens.space3),
              Text(
                'O limite vale para todos os meses e considera apenas despesas.',
                style: AppTokens.bodySmall.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppTokens.space5),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _salvar,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: AppTokens.space4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.orcamento != null
                              ? 'Salvar alterações'
                              : 'Definir orçamento',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _escolherCategoria() async {
    final colorScheme = Theme.of(context).colorScheme;
    final escolhida = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.all(AppTokens.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HandleBar(),
            SizedBox(height: AppTokens.space4),
            Text(
              'Selecione a categoria',
              style: AppTokens.titleLarge.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppTokens.space4),
            Wrap(
              spacing: AppTokens.space2,
              runSpacing: AppTokens.space2,
              children: widget.categorias.map((categoria) {
                final selecionada = _categoria == categoria;
                return ChoiceChip(
                  label: Text(categoria),
                  selected: selecionada,
                  onSelected: (_) => Navigator.pop(context, categoria),
                );
              }).toList(),
            ),
            SizedBox(height: AppTokens.space4),
          ],
        ),
      ),
    );

    if (escolhida != null) setState(() => _categoria = escolhida);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoria == null) {
      AppSnackBar.show(
        context,
        mensagem: 'Escolha uma categoria para o orçamento.',
        tipo: SnackBarType.alerta,
      );
      return;
    }

    setState(() => _isLoading = true);

    final orcamento = Orcamento(
      id: widget.orcamento?.id,
      categoria: _categoria!,
      limite: _parseValor(_limiteController.text)!,
    );

    try {
      await widget.onSalvar(orcamento);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.orcamento != null
                ? 'Orçamento atualizado'
                : 'Orçamento definido',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackBar.show(
        context,
        mensagem: 'Não foi possível salvar o orçamento.',
        tipo: SnackBarType.erro,
      );
    }
  }
}

// ========== BOTTOM SHEET: LANÇAMENTO RECORRENTE ==========

class AddRecorrenteBottomSheet extends StatefulWidget {
  final LancamentoRecorrente? recorrente;
  final List<String> categoriasExtras;
  final Future<void> Function(LancamentoRecorrente) onSalvar;

  const AddRecorrenteBottomSheet({
    super.key,
    this.recorrente,
    this.categoriasExtras = const [],
    required this.onSalvar,
  });

  static Future<void> show(
    BuildContext context, {
    LancamentoRecorrente? recorrente,
    List<String> categoriasExtras = const [],
    required Future<void> Function(LancamentoRecorrente) onSalvar,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddRecorrenteBottomSheet(
        recorrente: recorrente,
        categoriasExtras: categoriasExtras,
        onSalvar: onSalvar,
      ),
    );
  }

  @override
  State<AddRecorrenteBottomSheet> createState() => _AddRecorrenteBottomSheetState();
}

class _AddRecorrenteBottomSheetState extends State<AddRecorrenteBottomSheet> {
  static const List<String> _categoriasDespesa = [
    'Alimentação', 'Transporte', 'Moradia', 'Saúde', 'Educação',
    'Lazer', 'Compras', 'Serviços', 'Outros',
  ];
  static const List<String> _categoriasReceita = [
    'Salário', 'Freelance', 'Investimentos', 'Vendas', 'Outros',
  ];
  static const List<String> _categoriasInvestimento = [
    'Ações', 'Fundos', 'Renda Fixa', 'Crypto', 'Imóveis', 'Outros',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _valorController = TextEditingController();
  TipoGasto _tipo = TipoGasto.despesa;
  String? _categoria;
  int _diaDoMes = 1;
  bool _ativo = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final existente = widget.recorrente;
    if (existente != null) {
      _nomeController.text = existente.nome;
      _valorController.text =
          existente.valor.toStringAsFixed(2).replaceAll('.', ',');
      _tipo = existente.tipo;
      _categoria = existente.categoria;
      _diaDoMes = existente.diaDoMes;
      _ativo = existente.ativo;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  List<String> get _categorias {
    final base = switch (_tipo) {
      TipoGasto.despesa => _categoriasDespesa,
      TipoGasto.receita => _categoriasReceita,
      TipoGasto.investimento => _categoriasInvestimento,
    };
    return {...base, ...widget.categoriasExtras}.toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HandleBar(),
              SizedBox(height: AppTokens.space5),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(AppTokens.space3),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    ),
                    child: Icon(
                      Icons.autorenew_rounded,
                      color: colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: AppTokens.space3),
                  Expanded(
                    child: Text(
                      widget.recorrente != null
                          ? 'Editar recorrência'
                          : 'Nova recorrência',
                      style: AppTokens.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppTokens.space5),

              Text('Tipo', style: AppTokens.labelLarge),
              SizedBox(height: AppTokens.space2),
              Wrap(
                spacing: AppTokens.space2,
                runSpacing: AppTokens.space2,
                children: TipoGasto.values.map((tipo) {
                  return ChoiceChip(
                    label: Text(tipo.label),
                    selected: _tipo == tipo,
                    onSelected: (_) => setState(() {
                      _tipo = tipo;
                      if (!_categorias.contains(_categoria)) _categoria = null;
                    }),
                  );
                }).toList(),
              ),
              SizedBox(height: AppTokens.space4),

              Text('Descrição', style: AppTokens.labelLarge),
              SizedBox(height: AppTokens.space2),
              TextFormField(
                controller: _nomeController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Ex: Aluguel, Salário, Netflix...',
                  prefixIcon: const Icon(Icons.edit_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a descrição';
                  }
                  return null;
                },
              ),
              SizedBox(height: AppTokens.space4),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Valor', style: AppTokens.labelLarge),
                        SizedBox(height: AppTokens.space2),
                        TextFormField(
                          controller: _valorController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                          ],
                          decoration: InputDecoration(
                            hintText: '0,00',
                            prefixText: 'R\$ ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                            ),
                          ),
                          validator: (value) {
                            final parsed = _parseValor(value ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Valor inválido';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppTokens.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dia do mês', style: AppTokens.labelLarge),
                        SizedBox(height: AppTokens.space2),
                        DropdownButtonFormField<int>(
                          initialValue: _diaDoMes,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: AppTokens.space4,
                              vertical: AppTokens.space4,
                            ),
                          ),
                          items: List.generate(31, (i) => i + 1)
                              .map((dia) => DropdownMenuItem(
                                    value: dia,
                                    child: Text('Dia $dia'),
                                  ))
                              .toList(),
                          onChanged: (valor) {
                            if (valor != null) setState(() => _diaDoMes = valor);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppTokens.space4),

              Text('Categoria', style: AppTokens.labelLarge),
              SizedBox(height: AppTokens.space2),
              Wrap(
                spacing: AppTokens.space2,
                runSpacing: AppTokens.space2,
                children: _categorias.map((categoria) {
                  return ChoiceChip(
                    label: Text(categoria),
                    selected: _categoria == categoria,
                    onSelected: (_) => setState(() => _categoria = categoria),
                  );
                }).toList(),
              ),
              if (_categoria == null)
                Padding(
                  padding: EdgeInsets.only(top: AppTokens.space2),
                  child: Text(
                    'Selecione uma categoria',
                    style: AppTokens.bodySmall.copyWith(color: colorScheme.error),
                  ),
                ),
              SizedBox(height: AppTokens.space4),

              SwitchListTile(
                title: Text('Recorrência ativa', style: AppTokens.bodyLarge),
                subtitle: Text(
                  'Gera um lançamento automaticamente todo mês.',
                  style: AppTokens.bodySmall.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                value: _ativo,
                onChanged: (v) => setState(() => _ativo = v),
                contentPadding: EdgeInsets.zero,
              ),
              SizedBox(height: AppTokens.space4),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _salvar,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: AppTokens.space4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.recorrente != null
                              ? 'Salvar alterações'
                              : 'Criar recorrência',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoria == null) {
      AppSnackBar.show(
        context,
        mensagem: 'Escolha uma categoria para a recorrência.',
        tipo: SnackBarType.alerta,
      );
      return;
    }

    setState(() => _isLoading = true);

    final recorrente = LancamentoRecorrente(
      id: widget.recorrente?.id,
      nome: _nomeController.text.trim(),
      valor: _parseValor(_valorController.text)!,
      categoria: _categoria!,
      tipo: _tipo,
      diaDoMes: _diaDoMes,
      ativo: _ativo,
      criadoEm: widget.recorrente?.criadoEm,
      ultimaGeracao: widget.recorrente?.ultimaGeracao,
    );

    try {
      await widget.onSalvar(recorrente);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.recorrente != null
                ? 'Recorrência atualizada'
                : 'Recorrência criada',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackBar.show(
        context,
        mensagem: 'Não foi possível salvar a recorrência.',
        tipo: SnackBarType.erro,
      );
    }
  }
}

// ========== AUXILIARES ==========

class _HandleBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Converte "1500,00" ou "1500" em double.
double? _parseValor(String texto) {
  final limpo = texto.trim().replaceAll('.', '').replaceAll(',', '.');
  if (limpo.isEmpty) return null;
  return double.tryParse(limpo);
}

/// Rótulo amigável do dia de vencimento.
String rotuloDiaRecorrente(int dia) => 'Todo dia $dia';

/// Resumo da recorrência para listas.
String resumoRecorrente(LancamentoRecorrente r) =>
    '${rotuloDiaRecorrente(r.diaDoMes)} • ${AppFormatters.formatCurrency(r.valor)}';
