/// Utilitários de intervalo de datas usados nos cálculos financeiros.
///
/// Todos os intervalos são **inclusivos por dia** (ignorando horas).
library;

/// Normaliza para meia-noite (início do dia).
DateTime apenasData(DateTime data) => DateTime(data.year, data.month, data.day);

/// Verdadeiro se [data] cai entre [inicio] e [fim], incluindo os dois dias.
bool dataNoPeriodo(DateTime data, DateTime inicio, DateTime fim) {
  final d = apenasData(data);
  final i = apenasData(inicio);
  final f = apenasData(fim);
  return !d.isBefore(i) && !d.isAfter(f);
}

/// Quantidade de dias do intervalo (inclusivo). Nunca menor que 1.
int diasNoPeriodo(DateTime inicio, DateTime fim) {
  final dias = apenasData(fim).difference(apenasData(inicio)).inDays + 1;
  return dias < 1 ? 1 : dias;
}

/// Dias já decorridos do intervalo até [agora] (inclusivo).
///
/// Se o período ainda não começou, retorna 1. Se já terminou, retorna o
/// total de dias do período.
int diasDecorridos(DateTime inicio, DateTime fim, {DateTime? agora}) {
  final hoje = apenasData(agora ?? DateTime.now());
  final i = apenasData(inicio);
  final f = apenasData(fim);
  if (hoje.isBefore(i)) return 1;
  if (hoje.isAfter(f)) return diasNoPeriodo(inicio, fim);
  return diasNoPeriodo(inicio, hoje);
}
