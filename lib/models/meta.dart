import 'package:uuid/uuid.dart';

class Meta {
  final String id;
  final double valor;
  final String nome;
  final DateTime dataInicio;
  final DateTime dataFim;
  final TipoMeta tipo;
  final bool ativa;

  Meta({
    String? id,
    required this.valor,
    required this.nome,
    required this.dataInicio,
    required this.dataFim,
    this.tipo = TipoMeta.mensal,
    this.ativa = true,
  }) : id = id ?? const Uuid().v4();

  factory Meta.fromMap(Map<String, dynamic> map) {
    return Meta(
      id: map['id'],
      valor: map['valor'],
      nome: map['nome'],
      dataInicio: DateTime.parse(map['data_inicio']),
      dataFim: DateTime.parse(map['data_fim']),
      tipo: TipoMeta.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoMeta.mensal,
      ),
      ativa: map['ativa'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'valor': valor,
      'nome': nome,
      'data_inicio': dataInicio.toIso8601String(),
      'data_fim': dataFim.toIso8601String(),
      'tipo': tipo.name,
      'ativa': ativa ? 1 : 0,
    };
  }

  Meta copyWith({
    String? id,
    double? valor,
    String? nome,
    DateTime? dataInicio,
    DateTime? dataFim,
    TipoMeta? tipo,
    bool? ativa,
  }) {
    return Meta(
      id: id ?? this.id,
      valor: valor ?? this.valor,
      nome: nome ?? this.nome,
      dataInicio: dataInicio ?? this.dataInicio,
      dataFim: dataFim ?? this.dataFim,
      tipo: tipo ?? this.tipo,
      ativa: ativa ?? this.ativa,
    );
  }

  bool get isVigente {
    final now = DateTime.now();
    return now.isAfter(dataInicio) && now.isBefore(dataFim);
  }

  int get diasRestantes {
    final now = DateTime.now();
    return dataFim.difference(now).inDays.clamp(0, 999);
  }
}

enum TipoMeta { semanal, mensal, anual, personalizada }

extension TipoMetaExtension on TipoMeta {
  String get label {
    switch (this) {
      case TipoMeta.semanal:
        return 'Semanal';
      case TipoMeta.mensal:
        return 'Mensal';
      case TipoMeta.anual:
        return 'Anual';
      case TipoMeta.personalizada:
        return 'Personalizada';
    }
  }
}