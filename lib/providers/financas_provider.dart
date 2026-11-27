import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../models/gasto.dart';
import '../models/lancamento_recorrente.dart';
import '../models/meta.dart';
import '../models/orcamento.dart';
import '../services/database_service.dart';
import '../utils/date_range.dart';

class FinancasProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  List<Gasto> _gastos = [];
  List<Meta> _metas = [];
  List<Orcamento> _orcamentos = [];
  List<LancamentoRecorrente> _recorrentes = [];
  Meta? _metaAtiva;
  bool _isLoading = false;
  bool _carregando = false;
  String? _error;

  List<Gasto> get gastos => _gastos;
  List<Meta> get metas => _metas;
  List<Orcamento> get orcamentos => _orcamentos;
  List<LancamentoRecorrente> get recorrentes => _recorrentes;
  Meta? get metaAtiva => _metaAtiva;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Totais
  double get totalDespesas => _gastos
      .where((g) => g.tipo == TipoGasto.despesa)
      .fold(0.0, (sum, g) => sum + g.valor);
  
  double get totalReceitas => _gastos
      .where((g) => g.tipo == TipoGasto.receita)
      .fold(0.0, (sum, g) => sum + g.valor);
  
  double get totalInvestimentos => _gastos
      .where((g) => g.tipo == TipoGasto.investimento)
      .fold(0.0, (sum, g) => sum + g.valor);
  
  double get saldo => totalReceitas - totalDespesas;

  Future<void> carregarDados() async {
    // Início e Progresso disparam o carregamento; evita execuções concorrentes
    // (que duplicariam a geração dos lançamentos recorrentes).
    if (_carregando) return;
    _carregando = true;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _gastos = await _db.getAllGastos();
      _metas = await _db.getAllMetas();
      _metaAtiva = await _db.getMetaAtiva();
      _orcamentos = await _db.getAllOrcamentos();
      _recorrentes = await _db.getAllRecorrentes();
      await _gerarRecorrentesPendentes();
    } catch (e) {
      _error = 'Erro ao carregar dados: $e';
    } finally {
      _carregando = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== GASTOS ==========
  
  Future<void> adicionarGasto(Gasto gasto) async {
    try {
      await _db.insertGasto(gasto);
      _gastos.insert(0, gasto);
      _ordenarGastos();
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao adicionar gasto: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> atualizarGasto(Gasto gasto) async {
    try {
      await _db.updateGasto(gasto);
      final index = _gastos.indexWhere((g) => g.id == gasto.id);
      if (index != -1) {
        _gastos[index] = gasto;
      } else {
        _gastos.add(gasto);
      }
      _ordenarGastos();
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao atualizar gasto: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removerGasto(String id) async {
    try {
      await _db.deleteGasto(id);
      _gastos.removeWhere((g) => g.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao remover gasto: $e';
      notifyListeners();
      rethrow;
    }
  }

  List<Gasto> getGastosPorPeriodo(DateTime inicio, DateTime fim) {
    return _gastos
        .where((g) => dataNoPeriodo(g.data, inicio, fim))
        .toList();
  }

  void _ordenarGastos() {
    _gastos.sort((a, b) => b.data.compareTo(a.data));
  }

  // ========== METAS ==========
  
  Future<void> adicionarMeta(Meta meta) async {
    try {
      if (meta.ativa) {
        await _db.desativarTodasMetas();
        _metas = _metas.map((m) => m.copyWith(ativa: false)).toList();
      }
      await _db.insertMeta(meta);
      _metas.insert(0, meta);
      if (meta.ativa) _metaAtiva = meta;
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao adicionar meta: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> atualizarMeta(Meta meta) async {
    try {
      if (meta.ativa) {
        await _db.desativarTodasMetas();
        _metas = _metas.map((m) => m.copyWith(ativa: false)).toList();
      }
      await _db.updateMeta(meta);
      final index = _metas.indexWhere((m) => m.id == meta.id);
      if (index != -1) {
        _metas[index] = meta;
      }
      if (meta.ativa) _metaAtiva = meta;
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao atualizar meta: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removerMeta(String id) async {
    try {
      await _db.deleteMeta(id);
      _metas.removeWhere((m) => m.id == id);
      if (_metaAtiva?.id == id) _metaAtiva = null;
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao remover meta: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> definirMetaAtiva(String id) async {
    final meta = _metas.firstWhere((m) => m.id == id);
    await atualizarMeta(meta.copyWith(ativa: true));
  }

  // ========== ORÇAMENTOS ==========

  Orcamento? orcamentoDaCategoria(String categoria) {
    for (final orcamento in _orcamentos) {
      if (orcamento.categoria == categoria) return orcamento;
    }
    return null;
  }

  Future<void> adicionarOrcamento(Orcamento orcamento) async {
    try {
      await _db.insertOrcamento(orcamento);
      _orcamentos.removeWhere((o) => o.id == orcamento.id);
      _orcamentos.add(orcamento);
      _ordenarOrcamentos();
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao adicionar orçamento: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> atualizarOrcamento(Orcamento orcamento) async {
    try {
      await _db.updateOrcamento(orcamento);
      final index = _orcamentos.indexWhere((o) => o.id == orcamento.id);
      if (index != -1) {
        _orcamentos[index] = orcamento;
      } else {
        _orcamentos.add(orcamento);
      }
      _ordenarOrcamentos();
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao atualizar orçamento: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removerOrcamento(String id) async {
    try {
      await _db.deleteOrcamento(id);
      _orcamentos.removeWhere((o) => o.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao remover orçamento: $e';
      notifyListeners();
      rethrow;
    }
  }

  void _ordenarOrcamentos() {
    _orcamentos.sort((a, b) => a.categoria.compareTo(b.categoria));
  }

  /// Total de despesas por categoria no mês de [referencia].
  Map<String, double> gastosPorCategoriaNoMes([DateTime? referencia]) {
    final ref = referencia ?? DateTime.now();
    final inicio = DateTime(ref.year, ref.month, 1);
    final fim = DateTime(ref.year, ref.month + 1, 0);
    final resultado = <String, double>{};
    for (final gasto in getGastosPorPeriodo(inicio, fim)) {
      if (gasto.tipo != TipoGasto.despesa) continue;
      resultado[gasto.categoria] =
          (resultado[gasto.categoria] ?? 0) + gasto.valor;
    }
    return resultado;
  }

  // ========== LANÇAMENTOS RECORRENTES ==========

  Future<void> adicionarRecorrente(LancamentoRecorrente recorrente) async {
    try {
      await _db.insertRecorrente(recorrente);
      _recorrentes.removeWhere((r) => r.id == recorrente.id);
      _recorrentes.add(recorrente);
      _ordenarRecorrentes();
      await _gerarRecorrentesPendentes();
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao adicionar recorrência: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> atualizarRecorrente(LancamentoRecorrente recorrente) async {
    try {
      await _db.updateRecorrente(recorrente);
      final index = _recorrentes.indexWhere((r) => r.id == recorrente.id);
      if (index != -1) {
        _recorrentes[index] = recorrente;
      } else {
        _recorrentes.add(recorrente);
      }
      _ordenarRecorrentes();
      await _gerarRecorrentesPendentes();
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao atualizar recorrência: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removerRecorrente(String id) async {
    try {
      await _db.deleteRecorrente(id);
      _recorrentes.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao remover recorrência: $e';
      notifyListeners();
      rethrow;
    }
  }

  void _ordenarRecorrentes() {
    _recorrentes.sort((a, b) => a.diaDoMes.compareTo(b.diaDoMes));
  }

  /// Gera os lançamentos do mês para as recorrências já vencidas.
  Future<void> _gerarRecorrentesPendentes({DateTime? agora}) async {
    final hoje = agora ?? DateTime.now();
    var alterou = false;

    for (final recorrente in List<LancamentoRecorrente>.from(_recorrentes)) {
      if (!recorrente.deveGerarEm(hoje)) continue;

      final gasto = Gasto(
        id: recorrente.idGastoNoMes(hoje),
        valor: recorrente.valor,
        nome: recorrente.nome,
        categoria: recorrente.categoria,
        data: recorrente.vencimentoEm(hoje.year, hoje.month),
        tipo: recorrente.tipo,
      );

      await _db.insertGasto(gasto);
      final gastoIndex = _gastos.indexWhere((g) => g.id == gasto.id);
      if (gastoIndex != -1) {
        _gastos[gastoIndex] = gasto;
      } else {
        _gastos.add(gasto);
      }

      final atualizado = recorrente.copyWith(
        ultimaGeracao: LancamentoRecorrente.chaveMes(hoje),
      );
      await _db.updateRecorrente(atualizado);
      final index = _recorrentes.indexWhere((r) => r.id == recorrente.id);
      if (index != -1) _recorrentes[index] = atualizado;
      alterou = true;
    }

    if (alterou) _ordenarGastos();
  }

  // ========== BACKUP / RESTAURAÇÃO ==========

  /// Serializa todos os dados locais em JSON legível.
  String exportarBackup() {
    final dados = <String, dynamic>{
      'app': 'FinancIA',
      'versao': 1,
      'exportado_em': DateTime.now().toIso8601String(),
      'gastos': _gastos.map((e) => e.toMap()).toList(),
      'metas': _metas.map((e) => e.toMap()).toList(),
      'orcamentos': _orcamentos.map((e) => e.toMap()).toList(),
      'recorrentes': _recorrentes.map((e) => e.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(dados);
  }

  /// Substitui os dados atuais pelo backup em JSON.
  ///
  /// Retorna a quantidade de registros restaurados.
  Future<int> importarBackup(String texto) async {
    dynamic decoded;
    try {
      decoded = jsonDecode(texto);
    } catch (_) {
      throw const FormatException('O conteúdo não é um JSON válido.');
    }
    if (decoded is! Map) {
      throw const FormatException('O backup deve ser um objeto JSON.');
    }

    final map = Map<String, dynamic>.from(decoded);
    if (map['gastos'] is! List && map['metas'] is! List) {
      throw const FormatException(
        'Backup inválido: faltam as listas de gastos/metas.',
      );
    }

    List<Map<String, dynamic>> mapsDe(String chave) {
      final raw = map[chave];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    final gastos = mapsDe('gastos').map(Gasto.fromMap).toList();
    final metas = mapsDe('metas').map(Meta.fromMap).toList();
    final orcamentos = mapsDe('orcamentos').map(Orcamento.fromMap).toList();
    final recorrentes =
        mapsDe('recorrentes').map(LancamentoRecorrente.fromMap).toList();

    await _db.substituirTudo(
      gastos: gastos,
      metas: metas,
      orcamentos: orcamentos,
      recorrentes: recorrentes,
    );

    await carregarDados();
    return gastos.length + metas.length + orcamentos.length + recorrentes.length;
  }

  // ========== ESTATÍSTICAS ==========
  
  Future<Map<DateTime, double>> getGastosPorDiaPeriodo(DateTime inicio, DateTime fim) async {
    final resultado = <DateTime, double>{};
    for (final gasto in getGastosPorPeriodo(inicio, fim)) {
      if (gasto.tipo != TipoGasto.despesa) continue;
      final dia = DateTime(gasto.data.year, gasto.data.month, gasto.data.day);
      resultado[dia] = (resultado[dia] ?? 0) + gasto.valor;
    }
    return resultado;
  }

  Future<Map<String, double>> getGastosPorCategoriaPeriodo(DateTime inicio, DateTime fim) async {
    final resultado = <String, double>{};
    for (final gasto in getGastosPorPeriodo(inicio, fim)) {
      if (gasto.tipo != TipoGasto.despesa) continue;
      resultado[gasto.categoria] =
          (resultado[gasto.categoria] ?? 0) + gasto.valor;
    }
    return resultado;
  }

  double getProgressoMeta() {
    if (_metaAtiva == null || _metaAtiva!.valor <= 0) return 0.0;
    return (totalDespesasMeta / _metaAtiva!.valor).clamp(0.0, 2.0);
  }

  /// Total de despesas dentro do período da meta ativa.
  double get totalDespesasMeta {
    final meta = _metaAtiva;
    if (meta == null) return 0.0;
    return getGastosPorPeriodo(meta.dataInicio, meta.dataFim)
        .where((g) => g.tipo == TipoGasto.despesa)
        .fold(0.0, (soma, g) => soma + g.valor);
  }

  /// Gasto médio por dia já decorrido no período da meta ativa.
  double get mediaDiariaMeta {
    final meta = _metaAtiva;
    if (meta == null) return 0.0;
    return totalDespesasMeta / diasDecorridos(meta.dataInicio, meta.dataFim);
  }

  /// Projeção de gasto ao final do período da meta, no ritmo atual.
  double get projecaoMeta {
    final meta = _metaAtiva;
    if (meta == null) return 0.0;
    return mediaDiariaMeta * diasNoPeriodo(meta.dataInicio, meta.dataFim);
  }

  /// Substitui os dados em memória. Existe para testes.
  @visibleForTesting
  void definirDadosParaTeste({
    List<Gasto>? gastos,
    List<Meta>? metas,
    List<Orcamento>? orcamentos,
    List<LancamentoRecorrente>? recorrentes,
  }) {
    if (gastos != null) {
      _gastos = List<Gasto>.from(gastos);
      _ordenarGastos();
    }
    if (metas != null) {
      _metas = List<Meta>.from(metas);
      _metaAtiva = null;
      for (final meta in _metas) {
        if (meta.ativa) {
          _metaAtiva = meta;
          break;
        }
      }
    }
    if (orcamentos != null) {
      _orcamentos = List<Orcamento>.from(orcamentos);
      _ordenarOrcamentos();
    }
    if (recorrentes != null) {
      _recorrentes = List<LancamentoRecorrente>.from(recorrentes);
      _ordenarRecorrentes();
    }
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
