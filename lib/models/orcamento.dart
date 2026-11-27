import 'package:uuid/uuid.dart';

/// Limite mensal de gasto para uma categoria.
class Orcamento {
  final String id;
  final String categoria;
  final double limite;

  Orcamento({
    String? id,
    required this.categoria,
    required this.limite,
  }) : id = id ?? const Uuid().v4();

  factory Orcamento.fromMap(Map<String, dynamic> map) {
    return Orcamento(
      id: map['id'] as String?,
      categoria: (map['categoria'] ?? 'Outros') as String,
      limite: (map['limite'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'categoria': categoria,
        'limite': limite,
      };

  Orcamento copyWith({String? id, String? categoria, double? limite}) {
    return Orcamento(
      id: id ?? this.id,
      categoria: categoria ?? this.categoria,
      limite: limite ?? this.limite,
    );
  }
}
