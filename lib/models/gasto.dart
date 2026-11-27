import 'package:uuid/uuid.dart';

class Gasto {
  final String id;
  final double valor;
  final String nome;
  final String categoria;
  final DateTime data;
  final TipoGasto tipo;

  Gasto({
    String? id,
    required this.valor,
    required this.nome,
    required this.categoria,
    required this.data,
    this.tipo = TipoGasto.despesa,
  }) : id = id ?? const Uuid().v4();

  factory Gasto.fromMap(Map<String, dynamic> map) {
    return Gasto(
      id: map['id'] as String?,
      valor: (map['valor'] as num?)?.toDouble() ?? 0.0,
      nome: (map['nome'] ?? '') as String,
      categoria: (map['categoria'] ?? 'Outros') as String,
      data: DateTime.tryParse(map['data'] as String? ?? '') ?? DateTime.now(),
      tipo: TipoGasto.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoGasto.despesa,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'valor': valor,
      'nome': nome,
      'categoria': categoria,
      'data': data.toIso8601String(),
      'tipo': tipo.name,
    };
  }

  Gasto copyWith({
    String? id,
    double? valor,
    String? nome,
    String? categoria,
    DateTime? data,
    TipoGasto? tipo,
  }) {
    return Gasto(
      id: id ?? this.id,
      valor: valor ?? this.valor,
      nome: nome ?? this.nome,
      categoria: categoria ?? this.categoria,
      data: data ?? this.data,
      tipo: tipo ?? this.tipo,
    );
  }
}

enum TipoGasto { despesa, receita, investimento }

extension TipoGastoExtension on TipoGasto {
  String get label {
    switch (this) {
      case TipoGasto.despesa:
        return 'Despesa';
      case TipoGasto.receita:
        return 'Receita';
      case TipoGasto.investimento:
        return 'Investimento';
    }
  }

  String get icon {
    switch (this) {
      case TipoGasto.despesa:
        return '💸';
      case TipoGasto.receita:
        return '💰';
      case TipoGasto.investimento:
        return '📈';
    }
  }
}