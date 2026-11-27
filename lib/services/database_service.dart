import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/gasto.dart';
import '../models/lancamento_recorrente.dart';
import '../models/meta.dart';
import '../models/orcamento.dart';

/// Persistência local dos lançamentos e metas.
///
/// - Android / iOS: banco SQLite via `sqflite`.
/// - Web e desktop (Linux, Windows, macOS): `SharedPreferences`
///   (no web, `localStorage`), já que `sqflite` não funciona nessas
///   plataformas.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static const String _kGastos = 'financas.gastos.v1';
  static const String _kMetas = 'financas.metas.v1';
  static const String _kOrcamentos = 'financas.orcamentos.v1';
  static const String _kRecorrentes = 'financas.recorrentes.v1';

  sqflite.Database? _database;

  /// SQLite só está disponível em Android e iOS.
  bool get _useSqflite =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<sqflite.Database> get _db async {
    if (_database != null) return _database!;
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'financas_app.db');
    _database = await sqflite.openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }

  Future<void> _onUpgrade(
    sqflite.Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _criarTabelasExtras(db);
    }
  }

  Future<void> _criarTabelasExtras(sqflite.Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS orcamentos (
        id TEXT PRIMARY KEY,
        categoria TEXT NOT NULL,
        limite REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS recorrentes (
        id TEXT PRIMARY KEY,
        nome TEXT NOT NULL,
        valor REAL NOT NULL,
        categoria TEXT NOT NULL,
        tipo TEXT NOT NULL,
        dia_do_mes INTEGER NOT NULL,
        ativo INTEGER NOT NULL,
        criado_em TEXT NOT NULL,
        ultima_geracao TEXT
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_orcamentos_categoria ON orcamentos(categoria)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_recorrentes_ativo ON recorrentes(ativo)',
    );
  }

  Future<void> _onCreate(sqflite.Database db, int version) async {
    await db.execute('''
      CREATE TABLE gastos (
        id TEXT PRIMARY KEY,
        valor REAL NOT NULL,
        nome TEXT NOT NULL,
        categoria TEXT NOT NULL,
        data TEXT NOT NULL,
        tipo TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE metas (
        id TEXT PRIMARY KEY,
        valor REAL NOT NULL,
        nome TEXT NOT NULL,
        data_inicio TEXT NOT NULL,
        data_fim TEXT NOT NULL,
        tipo TEXT NOT NULL,
        ativa INTEGER NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_gastos_data ON gastos(data)');
    await db.execute('CREATE INDEX idx_gastos_tipo ON gastos(tipo)');
    await db.execute('CREATE INDEX idx_metas_ativa ON metas(ativa)');

    await _criarTabelasExtras(db);
  }

  // ========== HELPERS DE ARMAZENAMENTO EM JSON ==========

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Map<String, dynamic>>> _readJsonList(String key) async {
    final prefs = await _prefs;
    final raw = prefs.getStringList(key) ?? const <String>[];
    final result = <Map<String, dynamic>>[];
    for (final item in raw) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map) result.add(Map<String, dynamic>.from(decoded));
      } catch (_) {
        // Registro corrompido: ignora para não travar o app.
      }
    }
    return result;
  }

  Future<void> _writeJsonList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    final prefs = await _prefs;
    final encoded = items.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList(key, encoded);
  }

  // ========== GASTOS ==========

  Future<void> insertGasto(Gasto gasto) async {
    if (_useSqflite) {
      final db = await _db;
      await db.insert(
        'gastos',
        gasto.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
      return;
    }

    final items = await _readJsonList(_kGastos);
    items.removeWhere((e) => e['id'] == gasto.id);
    items.add(gasto.toMap());
    await _writeJsonList(_kGastos, items);
  }

  Future<List<Gasto>> getAllGastos() async {
    if (_useSqflite) {
      final db = await _db;
      final maps = await db.query('gastos', orderBy: 'data DESC');
      return maps.map(Gasto.fromMap).toList();
    }

    final items = await _readJsonList(_kGastos);
    final gastos = <Gasto>[];
    for (final item in items) {
      try {
        gastos.add(Gasto.fromMap(item));
      } catch (_) {
        // Ignora registros inválidos.
      }
    }
    gastos.sort((a, b) => b.data.compareTo(a.data));
    return gastos;
  }

  Future<List<Gasto>> getGastosByPeriodo(DateTime inicio, DateTime fim) async {
    final todos = await getAllGastos();
    return todos
        .where((g) => !g.data.isBefore(inicio) && !g.data.isAfter(fim))
        .toList();
  }

  Future<List<Gasto>> getGastosByTipo(TipoGasto tipo) async {
    final todos = await getAllGastos();
    return todos.where((g) => g.tipo == tipo).toList();
  }

  Future<void> updateGasto(Gasto gasto) async {
    if (_useSqflite) {
      final db = await _db;
      await db.update(
        'gastos',
        gasto.toMap(),
        where: 'id = ?',
        whereArgs: [gasto.id],
      );
      return;
    }

    final items = await _readJsonList(_kGastos);
    final index = items.indexWhere((e) => e['id'] == gasto.id);
    if (index == -1) {
      items.add(gasto.toMap());
    } else {
      items[index] = gasto.toMap();
    }
    await _writeJsonList(_kGastos, items);
  }

  Future<void> deleteGasto(String id) async {
    if (_useSqflite) {
      final db = await _db;
      await db.delete('gastos', where: 'id = ?', whereArgs: [id]);
      return;
    }

    final items = await _readJsonList(_kGastos);
    items.removeWhere((e) => e['id'] == id);
    await _writeJsonList(_kGastos, items);
  }

  // ========== METAS ==========

  Future<void> insertMeta(Meta meta) async {
    if (_useSqflite) {
      final db = await _db;
      await db.insert(
        'metas',
        meta.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
      return;
    }

    final items = await _readJsonList(_kMetas);
    items.removeWhere((e) => e['id'] == meta.id);
    items.add(meta.toMap());
    await _writeJsonList(_kMetas, items);
  }

  Future<List<Meta>> getAllMetas() async {
    if (_useSqflite) {
      final db = await _db;
      final maps = await db.query('metas', orderBy: 'data_inicio DESC');
      return maps.map(Meta.fromMap).toList();
    }

    final items = await _readJsonList(_kMetas);
    final metas = <Meta>[];
    for (final item in items) {
      try {
        metas.add(Meta.fromMap(item));
      } catch (_) {
        // Ignora registros inválidos.
      }
    }
    metas.sort((a, b) => b.dataInicio.compareTo(a.dataInicio));
    return metas;
  }

  Future<Meta?> getMetaAtiva() async {
    final metas = await getAllMetas();
    for (final meta in metas) {
      if (meta.ativa) return meta;
    }
    return null;
  }

  Future<void> updateMeta(Meta meta) async {
    if (_useSqflite) {
      final db = await _db;
      await db.update(
        'metas',
        meta.toMap(),
        where: 'id = ?',
        whereArgs: [meta.id],
      );
      return;
    }

    final items = await _readJsonList(_kMetas);
    final index = items.indexWhere((e) => e['id'] == meta.id);
    if (index == -1) {
      items.add(meta.toMap());
    } else {
      items[index] = meta.toMap();
    }
    await _writeJsonList(_kMetas, items);
  }

  Future<void> deleteMeta(String id) async {
    if (_useSqflite) {
      final db = await _db;
      await db.delete('metas', where: 'id = ?', whereArgs: [id]);
      return;
    }

    final items = await _readJsonList(_kMetas);
    items.removeWhere((e) => e['id'] == id);
    await _writeJsonList(_kMetas, items);
  }

  Future<void> desativarTodasMetas() async {
    if (_useSqflite) {
      final db = await _db;
      await db.update('metas', {'ativa': 0});
      return;
    }

    final items = await _readJsonList(_kMetas);
    for (final item in items) {
      item['ativa'] = 0;
    }
    await _writeJsonList(_kMetas, items);
  }

  // ========== ORÇAMENTOS ==========

  Future<void> insertOrcamento(Orcamento orcamento) async {
    if (_useSqflite) {
      final db = await _db;
      await db.insert(
        'orcamentos',
        orcamento.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
      return;
    }

    final items = await _readJsonList(_kOrcamentos);
    items.removeWhere((e) => e['id'] == orcamento.id);
    items.add(orcamento.toMap());
    await _writeJsonList(_kOrcamentos, items);
  }

  Future<List<Orcamento>> getAllOrcamentos() async {
    if (_useSqflite) {
      final db = await _db;
      final maps = await db.query('orcamentos', orderBy: 'categoria ASC');
      return maps.map(Orcamento.fromMap).toList();
    }

    final items = await _readJsonList(_kOrcamentos);
    final orcamentos = <Orcamento>[];
    for (final item in items) {
      try {
        orcamentos.add(Orcamento.fromMap(item));
      } catch (_) {
        // Ignora registros inválidos.
      }
    }
    orcamentos.sort((a, b) => a.categoria.compareTo(b.categoria));
    return orcamentos;
  }

  Future<void> updateOrcamento(Orcamento orcamento) async {
    if (_useSqflite) {
      final db = await _db;
      await db.update(
        'orcamentos',
        orcamento.toMap(),
        where: 'id = ?',
        whereArgs: [orcamento.id],
      );
      return;
    }
    await insertOrcamento(orcamento);
  }

  Future<void> deleteOrcamento(String id) async {
    if (_useSqflite) {
      final db = await _db;
      await db.delete('orcamentos', where: 'id = ?', whereArgs: [id]);
      return;
    }

    final items = await _readJsonList(_kOrcamentos);
    items.removeWhere((e) => e['id'] == id);
    await _writeJsonList(_kOrcamentos, items);
  }

  // ========== LANÇAMENTOS RECORRENTES ==========

  Future<void> insertRecorrente(LancamentoRecorrente recorrente) async {
    if (_useSqflite) {
      final db = await _db;
      await db.insert(
        'recorrentes',
        recorrente.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
      return;
    }

    final items = await _readJsonList(_kRecorrentes);
    items.removeWhere((e) => e['id'] == recorrente.id);
    items.add(recorrente.toMap());
    await _writeJsonList(_kRecorrentes, items);
  }

  Future<List<LancamentoRecorrente>> getAllRecorrentes() async {
    if (_useSqflite) {
      final db = await _db;
      final maps = await db.query('recorrentes', orderBy: 'dia_do_mes ASC');
      return maps.map(LancamentoRecorrente.fromMap).toList();
    }

    final items = await _readJsonList(_kRecorrentes);
    final recorrentes = <LancamentoRecorrente>[];
    for (final item in items) {
      try {
        recorrentes.add(LancamentoRecorrente.fromMap(item));
      } catch (_) {
        // Ignora registros inválidos.
      }
    }
    recorrentes.sort((a, b) => a.diaDoMes.compareTo(b.diaDoMes));
    return recorrentes;
  }

  Future<void> updateRecorrente(LancamentoRecorrente recorrente) async {
    if (_useSqflite) {
      final db = await _db;
      await db.update(
        'recorrentes',
        recorrente.toMap(),
        where: 'id = ?',
        whereArgs: [recorrente.id],
      );
      return;
    }
    await insertRecorrente(recorrente);
  }

  Future<void> deleteRecorrente(String id) async {
    if (_useSqflite) {
      final db = await _db;
      await db.delete('recorrentes', where: 'id = ?', whereArgs: [id]);
      return;
    }

    final items = await _readJsonList(_kRecorrentes);
    items.removeWhere((e) => e['id'] == id);
    await _writeJsonList(_kRecorrentes, items);
  }

  // ========== BACKUP / RESTAURAÇÃO ==========

  /// Substitui todos os dados locais pelos informados no backup.
  Future<void> substituirTudo({
    required List<Gasto> gastos,
    required List<Meta> metas,
    required List<Orcamento> orcamentos,
    required List<LancamentoRecorrente> recorrentes,
  }) async {
    if (_useSqflite) {
      final db = await _db;
      await db.transaction((txn) async {
        await txn.delete('gastos');
        await txn.delete('metas');
        await txn.delete('orcamentos');
        await txn.delete('recorrentes');

        for (final gasto in gastos) {
          await txn.insert('gastos', gasto.toMap());
        }
        for (final meta in metas) {
          await txn.insert('metas', meta.toMap());
        }
        for (final orcamento in orcamentos) {
          await txn.insert('orcamentos', orcamento.toMap());
        }
        for (final recorrente in recorrentes) {
          await txn.insert('recorrentes', recorrente.toMap());
        }
      });
      return;
    }

    await _writeJsonList(_kGastos, gastos.map((e) => e.toMap()).toList());
    await _writeJsonList(_kMetas, metas.map((e) => e.toMap()).toList());
    await _writeJsonList(
      _kOrcamentos,
      orcamentos.map((e) => e.toMap()).toList(),
    );
    await _writeJsonList(
      _kRecorrentes,
      recorrentes.map((e) => e.toMap()).toList(),
    );
  }
}
