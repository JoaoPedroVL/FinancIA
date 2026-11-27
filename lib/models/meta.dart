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
      id: map['id'] as String?,
      valor: (map['valor'] as num?)?.toDouble() ?? 0.0,
      nome: (map['nome'] ?? 'Meta') as String,
      dataInicio:
          DateTime.tryParse(map['data_inicio'] as String? ?? '') ??
              DateTime.now(),
      dataFim:
          DateTime.tryParse(map['data_fim'] as String? ?? '') ?? DateTime.now(),
      tipo: TipoMeta.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoMeta.mensal,
      ),
      ativa: map['ativa'] == 1 || map['ativa'] == true,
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

  /// Considera o dia inteiro do início e do fim (inclusive).
  bool get isVigente {
    final agora = DateTime.now();
    final inicio = DateTime(dataInicio.year, dataInicio.month, dataInicio.day);
    final fim = DateTime(
      dataFim.year,
      dataFim.month,
      dataFim.day,
      23,
      59,
      59,
      999,
    );
    return !agora.isBefore(inicio) && !agora.isAfter(fim);
  }

  /// Dias de calendário até o fim da meta (0 se já terminou).
  int get diasRestantes {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final fim = DateTime(dataFim.year, dataFim.month, dataFim.day);
    return fim.difference(hoje).inDays.clamp(0, 999);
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