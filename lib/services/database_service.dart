import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/gasto.dart';
import '../models/meta.dart';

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
      version: 1,
      onCreate: _onCreate,
    );
    return _database!;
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
  }

  // ========== HELPERS DE ARMAZENAMENTO EM JSON ==========

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Map<String, dynamic>>> _readJsonList(String key) async {
    final prefs = await _prefs;
    final raw = prefs.getStringList(key) ?? const <String>[];
    debugPrint('DatabaseService._readJsonList: key=$key, raw.length=${raw.length}');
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
    debugPrint('DatabaseService._writeJsonList: key=$key, items=${items.length}');
    await prefs.setStringList(key, encoded);
    debugPrint('DatabaseService._writeJsonList: done');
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

    debugPrint('DatabaseService.insertGasto: starting for ${gasto.id}');
    final items = await _readJsonList(_kGastos);
    debugPrint('DatabaseService.insertGasto: read ${items.length} existing items');
    items.removeWhere((e) => e['id'] == gasto.id);
    items.add(gasto.toMap());
    debugPrint('DatabaseService.insertGasto: writing ${items.length} items');
    await _writeJsonList(_kGastos, items);
    debugPrint('DatabaseService.insertGasto: done');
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
}
