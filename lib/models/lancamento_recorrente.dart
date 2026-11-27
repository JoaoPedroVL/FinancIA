import 'package:uuid/uuid.dart';

import 'gasto.dart';

/// Lançamento que se repete todo mês em um dia fixo.
class LancamentoRecorrente {
  final String id;
  final String nome;
  final double valor;
  final String categoria;
  final TipoGasto tipo;

  /// Dia do mês desejado (1 a 31). Em meses mais curtos, usa o último dia.
  final int diaDoMes;
  final bool ativo;
  final DateTime criadoEm;

  /// Mês da última geração no formato `yyyy-MM`. Nulo se nunca gerou.
  final String? ultimaGeracao;

  LancamentoRecorrente({
    String? id,
    required this.nome,
    required this.valor,
    required this.categoria,
    required this.diaDoMes,
    this.tipo = TipoGasto.despesa,
    this.ativo = true,
    DateTime? criadoEm,
    this.ultimaGeracao,
  })  : id = id ?? const Uuid().v4(),
        criadoEm = criadoEm ?? DateTime.now();

  factory LancamentoRecorrente.fromMap(Map<String, dynamic> map) {
    return LancamentoRecorrente(
      id: map['id'] as String?,
      nome: (map['nome'] ?? '') as String,
      valor: (map['valor'] as num?)?.toDouble() ?? 0.0,
      categoria: (map['categoria'] ?? 'Outros') as String,
      tipo: TipoGasto.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoGasto.despesa,
      ),
      diaDoMes: ((map['dia_do_mes'] as num?)?.toInt() ?? 1).clamp(1, 31),
      ativo: map['ativo'] == 1 || map['ativo'] == true,
      criadoEm:
          DateTime.tryParse(map['criado_em'] as String? ?? '') ?? DateTime.now(),
      ultimaGeracao: map['ultima_geracao'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'valor': valor,
        'categoria': categoria,
        'tipo': tipo.name,
        'dia_do_mes': diaDoMes,
        'ativo': ativo ? 1 : 0,
        'criado_em': criadoEm.toIso8601String(),
        'ultima_geracao': ultimaGeracao,
      };

  LancamentoRecorrente copyWith({
    String? id,
    String? nome,
    double? valor,
    String? categoria,
    TipoGasto? tipo,
    int? diaDoMes,
    bool? ativo,
    DateTime? criadoEm,
    String? ultimaGeracao,
  }) {
    return LancamentoRecorrente(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      valor: valor ?? this.valor,
      categoria: categoria ?? this.categoria,
      tipo: tipo ?? this.tipo,
      diaDoMes: diaDoMes ?? this.diaDoMes,
      ativo: ativo ?? this.ativo,
      criadoEm: criadoEm ?? this.criadoEm,
      ultimaGeracao: ultimaGeracao ?? this.ultimaGeracao,
    );
  }

  /// Chave do mês no formato `yyyy-MM`.
  static String chaveMes(DateTime data) =>
      '${data.year}-${data.month.toString().padLeft(2, '0')}';

  /// Dia efetivo considerando meses mais curtos (ex.: dia 31 em fevereiro).
  static int diaEfetivo(int ano, int mes, int diaDesejado) {
    final ultimoDia = DateTime(ano, mes + 1, 0).day;
    return diaDesejado > ultimoDia ? ultimoDia : diaDesejado;
  }

  /// Data de vencimento neste mês/ano.
  DateTime vencimentoEm(int ano, int mes) =>
      DateTime(ano, mes, diaEfetivo(ano, mes, diaDoMes));

  /// Verdadeiro quando o lançamento deve ser gerado para o mês de [hoje].
  bool deveGerarEm(DateTime hoje) {
    if (!ativo || valor <= 0) return false;
    final chave = chaveMes(hoje);
    if (ultimaGeracao == chave) return false;
    // Não gera em meses anteriores ao da criação.
    if (chaveMes(criadoEm).compareTo(chave) > 0) return false;
    return hoje.day >= diaEfetivo(hoje.year, hoje.month, diaDoMes);
  }

  /// ID determinístico do gasto gerado (evita duplicatas).
  String idGastoNoMes(DateTime data) => '$id-${chaveMes(data)}';
}
