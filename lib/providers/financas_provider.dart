import 'package:flutter/foundation.dart';
import '../models/gasto.dart';
import '../models/meta.dart';
import '../services/database_service.dart';

class FinancasProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  List<Gasto> _gastos = [];
  List<Meta> _metas = [];
  Meta? _metaAtiva;
  bool _isLoading = false;
  String? _error;

  List<Gasto> get gastos => _gastos;
  List<Meta> get metas => _metas;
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
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _gastos = await _db.getAllGastos();
      _metas = await _db.getAllMetas();
      _metaAtiva = await _db.getMetaAtiva();
    } catch (e) {
      _error = 'Erro ao carregar dados: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== GASTOS ==========
  
  Future<void> adicionarGasto(Gasto gasto) async {
    try {
      debugPrint('FinancasProvider.adicionarGasto: inserting gasto ${gasto.id}');
      await _db.insertGasto(gasto);
      debugPrint('FinancasProvider.adicionarGasto: inserted, updating local list');
      _gastos.insert(0, gasto);
      notifyListeners();
      debugPrint('FinancasProvider.adicionarGasto: done');
    } catch (e) {
      debugPrint('FinancasProvider.adicionarGasto: error $e');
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
      }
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
    return _gastos.where((g) => 
      g.data.isAfter(inicio.subtract(const Duration(days: 1))) && 
      g.data.isBefore(fim.add(const Duration(days: 1)))
    ).toList();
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
    if (_metaAtiva == null) return 0.0;
    final gastosPeriodo = getGastosPorPeriodo(_metaAtiva!.dataInicio, _metaAtiva!.dataFim);
    final totalDespesas = gastosPeriodo
        .where((g) => g.tipo == TipoGasto.despesa)
        .fold(0.0, (sum, g) => sum + g.valor);
    return (totalDespesas / _metaAtiva!.valor).clamp(0.0, 2.0);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
