import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/gasto.dart';
import '../models/meta.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_components.dart';

// ========== BOTTOM SHEET PARA ADICIONAR GASTO ==========

class AddGastoBottomSheet extends StatefulWidget {
  final Gasto? gastoExistente;
  final Future<void> Function(Gasto) onSalvar;

  const AddGastoBottomSheet({
    super.key,
    this.gastoExistente,
    required this.onSalvar,
  });

  static Future<void> show(BuildContext context, {Gasto? gasto, required Future<void> Function(Gasto) onSalvar}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddGastoBottomSheet(gastoExistente: gasto, onSalvar: onSalvar),
    );
  }

  @override
  State<AddGastoBottomSheet> createState() => _AddGastoBottomSheetState();
}

class _AddGastoBottomSheetState extends State<AddGastoBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _valorController = TextEditingController();
  final _nomeController = TextEditingController();
  final _categoriaController = TextEditingController();
  DateTime _dataSelecionada = DateTime.now();
  TipoGasto _tipoSelecionado = TipoGasto.despesa;
  bool _isLoading = false;

  static const List<String> _categoriasDespesa = [
    'Alimentação', 'Transporte', 'Moradia', 'Saúde', 'Educação',
    'Lazer', 'Compras', 'Serviços', 'Outros'
  ];

  static const List<String> _categoriasReceita = [
    'Salário', 'Freelance', 'Investimentos', 'Vendas', 'Outros'
  ];

  static const List<String> _categoriasInvestimento = [
    'Ações', 'Fundos', 'Renda Fixa', 'Crypto', 'Imóveis', 'Outros'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.gastoExistente != null) {
      final g = widget.gastoExistente!;
      _valorController.text = g.valor.toStringAsFixed(2).replaceAll('.', ',');
      _nomeController.text = g.nome;
      _categoriaController.text = g.categoria;
      _dataSelecionada = g.data;
      _tipoSelecionado = g.tipo;
    }
  }

  @override
  void dispose() {
    _valorController.dispose();
    _nomeController.dispose();
    _categoriaController.dispose();
    super.dispose();
  }

  List<String> get _categoriasAtuais {
    switch (_tipoSelecionado) {
      case TipoGasto.despesa:
        return _categoriasDespesa;
      case TipoGasto.receita:
        return _categoriasReceita;
      case TipoGasto.investimento:
        return _categoriasInvestimento;
    }
  }

  Color get _corTipo {
    switch (_tipoSelecionado) {
      case TipoGasto.despesa:
        return AppTheme.accentRed;
      case TipoGasto.receita:
        return AppTheme.secondaryTeal;
      case TipoGasto.investimento:
        return AppTheme.accentPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.neutral300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Título
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _corTipo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _tipoSelecionado == TipoGasto.despesa ? Icons.remove_circle_outline :
                    _tipoSelecionado == TipoGasto.receita ? Icons.add_circle_outline :
                    Icons.trending_up,
                    color: _corTipo,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.gastoExistente != null ? 'Editar Lançamento' : 'Novo Lançamento',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Tipo selector
            Text('Tipo', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildTipoChip(TipoGasto.despesa, 'Despesa', Icons.remove_circle_outline, AppTheme.accentRed),
                const SizedBox(width: 8),
                _buildTipoChip(TipoGasto.receita, 'Receita', Icons.add_circle_outline, AppTheme.secondaryTeal),
                const SizedBox(width: 8),
                _buildTipoChip(TipoGasto.investimento, 'Investimento', Icons.trending_up, AppTheme.accentPurple),
              ],
            ),
            const SizedBox(height: 20),

            // Valor
            Text('Valor', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextFormField(
              controller: _valorController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
              ],
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: _corTipo,
              ),
              decoration: InputDecoration(
                hintText: '0,00',
                prefixText: 'R\$ ',
                prefixStyle: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: _corTipo,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: _corTipo.withValues(alpha: 0.05),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Informe o valor';
                final numValue = _parseMoeda(value);
                if (numValue == null || numValue <= 0) return 'Valor inválido';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Nome
            Text('Descrição', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nomeController,
              textCapitalization: TextCapitalization.sentences,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Ex: Supermercado, Uber, Salário...',
                prefixIcon: Icon(Icons.edit_outlined, color: context.neutral400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Informe a descrição';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Categoria
            Text('Categoria', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextFormField(
              controller: _categoriaController,
              readOnly: true,
              onTap: _mostrarCategorias,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Selecione uma categoria',
                prefixIcon: Icon(Icons.category_outlined, color: context.neutral400),
                suffixIcon: Icon(Icons.keyboard_arrow_down, color: context.neutral400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Selecione uma categoria';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Data
            Text('Data', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selecionarData,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: context.neutral200),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: context.neutral400, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      AppFormatters.formatDate(_dataSelecionada),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const Spacer(),
                    Icon(Icons.keyboard_arrow_down, color: context.neutral400),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Botão salvar
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _salvar,
                style: FilledButton.styleFrom(
                  backgroundColor: _corTipo,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        widget.gastoExistente != null ? 'Salvar Alterações' : 'Adicionar Lançamento',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipoChip(TipoGasto tipo, String label, IconData icon, Color color) {
    final isSelected = _tipoSelecionado == tipo;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tipoSelecionado = tipo),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : color.withValues(alpha: 0.3),
              width: isSelected ? 0 : 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? Colors.white : color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarCategorias() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.neutral300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Selecione a categoria', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categoriasAtuais.map((cat) => FilterChip(
                label: Text(cat),
                selected: _categoriaController.text == cat,
                onSelected: (_) {
                  setState(() => _categoriaController.text = cat);
                  Navigator.pop(context);
                },
                selectedColor: _corTipo.withValues(alpha: 0.2),
                checkmarkColor: _corTipo,
                labelStyle: TextStyle(
                  color: _categoriaController.text == cat ? _corTipo : context.neutral700,
                  fontWeight: _categoriaController.text == cat ? FontWeight.w600 : FontWeight.w500,
                ),
                side: BorderSide(color: _corTipo.withValues(alpha: 0.3)),
              )).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _selecionarData() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: _corTipo,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      setState(() => _dataSelecionada = date);
    }
  }

  Future<void> _salvar() async {
    debugPrint('AddGastoBottomSheet._salvar: started');
    if (!_formKey.currentState!.validate()) {
      debugPrint('AddGastoBottomSheet._salvar: validation failed');
      return;
    }

    setState(() => _isLoading = true);

    final valor = _parseMoeda(_valorController.text)!;
    final gasto = Gasto(
      id: widget.gastoExistente?.id,
      valor: valor,
      nome: _nomeController.text.trim(),
      categoria: _categoriaController.text,
      data: _dataSelecionada,
      tipo: _tipoSelecionado,
    );

    try {
      debugPrint('AddGastoBottomSheet._salvar: calling onSalvar');
      await widget.onSalvar(gasto);
      debugPrint('AddGastoBottomSheet._salvar: onSalvar returned');
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.gastoExistente != null
                ? 'Lançamento atualizado'
                : 'Lançamento adicionado',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint('AddGastoBottomSheet._salvar: error $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackBar.show(
        context,
        mensagem: 'Não foi possível salvar. Tente novamente.',
        tipo: SnackBarType.erro,
      );
    }
  }
}

// ========== BOTTOM SHEET PARA ADICIONAR META ==========

class AddMetaBottomSheet extends StatefulWidget {
  final Meta? metaExistente;
  final Future<void> Function(Meta) onSalvar;

  const AddMetaBottomSheet({
    super.key,
    this.metaExistente,
    required this.onSalvar,
  });

  static Future<void> show(BuildContext context, {Meta? meta, required Future<void> Function(Meta) onSalvar}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddMetaBottomSheet(metaExistente: meta, onSalvar: onSalvar),
    );
  }

  @override
  State<AddMetaBottomSheet> createState() => _AddMetaBottomSheetState();
}

class _AddMetaBottomSheetState extends State<AddMetaBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _valorController = TextEditingController();
  final _nomeController = TextEditingController();
  DateTime _dataInicio = DateTime.now().startOfMonth;
  DateTime _dataFim = DateTime.now().endOfMonth;
  TipoMeta _tipoSelecionado = TipoMeta.mensal;
  bool _ativa = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.metaExistente != null) {
      final m = widget.metaExistente!;
      _valorController.text = m.valor.toStringAsFixed(2).replaceAll('.', ',');
      _nomeController.text = m.nome;
      _dataInicio = m.dataInicio;
      _dataFim = m.dataFim;
      _tipoSelecionado = m.tipo;
      _ativa = m.ativa;
    }
  }

  @override
  void dispose() {
    _valorController.dispose();
    _nomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cor = colorScheme.primary;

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
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.neutral300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.flag_outlined, color: cor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.metaExistente != null ? 'Editar Meta' : 'Nova Meta de Gastos',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Valor da meta
            Text('Valor da Meta', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextFormField(
              controller: _valorController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
              ],
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: cor,
              ),
              decoration: InputDecoration(
                hintText: '0,00',
                prefixText: 'R\$ ',
                prefixStyle: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: cor,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: cor.withValues(alpha: 0.05),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Informe o valor';
                final numValue = _parseMoeda(value);
                if (numValue == null || numValue <= 0) return 'Valor inválido';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Nome da meta
            Text('Nome da Meta', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nomeController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Ex: Meta mensal, Viagem, Reserva...',
                prefixIcon: Icon(Icons.flag_outlined, color: context.neutral400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Informe o nome';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Período
            Text('Período', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    'Início',
                    _dataInicio,
                    () => _selecionarData(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDateField(
                    'Fim',
                    _dataFim,
                    () => _selecionarData(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tipo de meta (chips rápidos)
            Text('Tipo', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TipoMeta.values.map((tipo) => FilterChip(
                label: Text(tipo.label),
                selected: _tipoSelecionado == tipo,
                onSelected: (_) {
                  setState(() {
                    _tipoSelecionado = tipo;
                    _atualizarDatasPorTipo();
                  });
                },
                selectedColor: cor.withValues(alpha: 0.18),
                checkmarkColor: cor,
                labelStyle: TextStyle(
                  color: _tipoSelecionado == tipo ? cor : colorScheme.onSurfaceVariant,
                  fontWeight: _tipoSelecionado == tipo ? FontWeight.w600 : FontWeight.w500,
                ),
                side: BorderSide(color: cor.withValues(alpha: 0.35)),
              )).toList(),
            ),
            const SizedBox(height: 20),

            // Switch ativa
            SwitchListTile(
              title: Text('Meta ativa', style: Theme.of(context).textTheme.bodyLarge),
              subtitle: Text('Apenas uma meta pode estar ativa por vez', style: Theme.of(context).textTheme.bodySmall),
              value: _ativa,
              onChanged: (v) => setState(() => _ativa = v),
              activeThumbColor: cor,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 24),

            // Botão salvar
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _salvar,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        widget.metaExistente != null ? 'Salvar Alterações' : 'Criar Meta',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: context.neutral200),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: context.neutral500, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(AppFormatters.formatShortDate(date), style: Theme.of(context).textTheme.bodyLarge),
                const Spacer(),
                Icon(Icons.calendar_today, size: 16, color: context.neutral400),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selecionarData(bool isInicio) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isInicio ? _dataInicio : _dataFim,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: Theme.of(context).colorScheme.primary,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      setState(() {
        if (isInicio) {
          _dataInicio = date;
          if (_dataFim.isBefore(_dataInicio)) _dataFim = _dataInicio;
        } else {
          _dataFim = date;
        }
      });
    }
  }

  void _atualizarDatasPorTipo() {
    final now = DateTime.now();
    switch (_tipoSelecionado) {
      case TipoMeta.semanal:
        _dataInicio = now.startOfWeek;
        _dataFim = now.endOfWeek;
        break;
      case TipoMeta.mensal:
        _dataInicio = now.startOfMonth;
        _dataFim = now.endOfMonth;
        break;
      case TipoMeta.anual:
        _dataInicio = now.startOfYear;
        _dataFim = now.endOfYear;
        break;
      case TipoMeta.personalizada:
        break;
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dataFim.isBefore(_dataInicio)) {
      AppSnackBar.show(
        context,
        mensagem: 'Data fim deve ser posterior à data início',
        tipo: SnackBarType.erro,
      );
      return;
    }

    setState(() => _isLoading = true);

    final valor = _parseMoeda(_valorController.text)!;
    final meta = Meta(
      id: widget.metaExistente?.id,
      valor: valor,
      nome: _nomeController.text.trim(),
      dataInicio: _dataInicio,
      dataFim: _dataFim,
      tipo: _tipoSelecionado,
      ativa: _ativa,
    );

    try {
      await widget.onSalvar(meta);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.metaExistente != null ? 'Meta atualizada' : 'Meta criada',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackBar.show(
        context,
        mensagem: 'Não foi possível salvar a meta. Tente novamente.',
        tipo: SnackBarType.erro,
      );
    }
  }
}

// ========== PARSER DE MOEDA ==========

/// Converte o texto digitado (ex.: "1.500,00" não é permitido, mas
/// "1500,00" e "1500" são) em `double`.
double? _parseMoeda(String texto) {
  final limpo = texto.trim().replaceAll(',', '.');
  if (limpo.isEmpty) return null;
  if ('.'.allMatches(limpo).length > 1) return null;
  return double.tryParse(limpo);
}