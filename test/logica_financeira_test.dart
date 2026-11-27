// Testes de regressão da lógica financeira (períodos, progresso e projeção).
import 'package:flutter_test/flutter_test.dart';

import 'package:financas_app/models/gasto.dart';
import 'package:financas_app/models/lancamento_recorrente.dart';
import 'package:financas_app/models/meta.dart';
import 'package:financas_app/models/orcamento.dart';
import 'package:financas_app/providers/financas_provider.dart';
import 'package:financas_app/utils/date_range.dart';

Gasto _gasto(
  double valor,
  DateTime data, {
  TipoGasto tipo = TipoGasto.despesa,
}) {
  return Gasto(
    valor: valor,
    nome: 'Teste',
    categoria: 'Outros',
    data: data,
    tipo: tipo,
  );
}

void main() {
  group('date_range', () {
    final inicio = DateTime(2026, 11, 1);
    final fim = DateTime(2026, 11, 30, 23, 59, 59, 999);

    test('dataNoPeriodo é inclusivo e ignora horas', () {
      expect(dataNoPeriodo(DateTime(2026, 10, 31, 23, 59), inicio, fim), isFalse);
      expect(dataNoPeriodo(DateTime(2026, 11, 1), inicio, fim), isTrue);
      expect(dataNoPeriodo(DateTime(2026, 11, 15, 12), inicio, fim), isTrue);
      expect(dataNoPeriodo(DateTime(2026, 11, 30, 23, 59), inicio, fim), isTrue);
      expect(dataNoPeriodo(DateTime(2026, 12, 1, 0, 1), inicio, fim), isFalse);
    });

    test('diasNoPeriodo conta os dois extremos', () {
      expect(diasNoPeriodo(DateTime(2026, 11, 1), DateTime(2026, 11, 1)), 1);
      expect(diasNoPeriodo(DateTime(2026, 11, 1), DateTime(2026, 11, 30)), 30);
      // Intervalo invertido nunca retorna zero/negativo.
      expect(diasNoPeriodo(DateTime(2026, 11, 30), DateTime(2026, 11, 1)), 1);
    });

    test('diasDecorridos respeita o período', () {
      final agora = DateTime(2026, 11, 10, 15);
      expect(diasDecorridos(inicio, fim, agora: agora), 10);
      // Antes do início: 1 dia (evita divisão por zero).
      expect(
        diasDecorridos(inicio, fim, agora: DateTime(2026, 10, 20)),
        1,
      );
      // Depois do fim: total do período.
      expect(
        diasDecorridos(inicio, fim, agora: DateTime(2026, 12, 15)),
        30,
      );
    });
  });

  group('FinancasProvider', () {
    test('não inclui dias vizinhos ao período', () {
      final provider = FinancasProvider();
      provider.definirDadosParaTeste(
        gastos: [
          _gasto(100, DateTime(2026, 10, 31, 10)), // fora (antes)
          _gasto(200, DateTime(2026, 11, 1, 8)), // dentro
          _gasto(300, DateTime(2026, 11, 30, 22)), // dentro
          _gasto(400, DateTime(2026, 12, 1, 9)), // fora (depois)
        ],
      );

      final filtrados = provider.getGastosPorPeriodo(
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 30),
      );

      expect(filtrados.length, 2);
      expect(filtrados.map((g) => g.valor), containsAll([200.0, 300.0]));
    });

    test('ordena gastos por data decrescente', () {
      final provider = FinancasProvider();
      provider.definirDadosParaTeste(
        gastos: [
          _gasto(1, DateTime(2026, 11, 5)),
          _gasto(2, DateTime(2026, 11, 20)),
          _gasto(3, DateTime(2026, 11, 10)),
        ],
      );

      expect(
        provider.gastos.map((g) => g.valor).toList(),
        [2.0, 3.0, 1.0],
      );
    });

    test('progresso, média e projeção consideram apenas despesas', () {
      final provider = FinancasProvider();
      final hoje = DateTime.now();
      final inicio = DateTime(hoje.year, hoje.month, 1);
      final fim = DateTime(hoje.year, hoje.month + 1, 0);

      provider.definirDadosParaTeste(
        gastos: [
          _gasto(150, inicio),
          _gasto(150, hoje),
          _gasto(1000, hoje, tipo: TipoGasto.receita),
        ],
        metas: [
          Meta(
            valor: 1000,
            nome: 'Meta do mês',
            dataInicio: inicio,
            dataFim: fim,
            ativa: true,
          ),
        ],
      );

      expect(provider.totalDespesasMeta, 300);
      // 30% de 1000 (a receita não entra no cálculo).
      expect(provider.getProgressoMeta(), closeTo(0.3, 0.0001));

      final dias = diasNoPeriodo(inicio, fim);
      final decorridos = diasDecorridos(inicio, fim);
      expect(provider.mediaDiariaMeta, closeTo(300 / decorridos, 0.0001));
      expect(
        provider.projecaoMeta,
        closeTo(300 / decorridos * dias, 0.0001),
      );
    });

    test('meta sem valor não causa divisão por zero', () {
      final provider = FinancasProvider();
      final hoje = DateTime.now();
      provider.definirDadosParaTeste(
        gastos: [_gasto(50, hoje)],
        metas: [
          Meta(
            valor: 0,
            nome: 'Meta inválida',
            dataInicio: DateTime(hoje.year, hoje.month, 1),
            dataFim: DateTime(hoje.year, hoje.month + 1, 0),
          ),
        ],
      );

      expect(provider.getProgressoMeta(), 0);
      // A projeção não depende do valor da meta — deve apenas ser finita.
      expect(provider.projecaoMeta.isFinite, isTrue);
    });
  });

  group('models', () {
    test('Gasto.fromMap aceita num (int) e data inválida sem quebrar', () {
      final gasto = Gasto.fromMap({
        'id': 'abc',
        'valor': 150, // int vindo de JSON
        'nome': 'Mercado',
        'categoria': 'Alimentação',
        'data': '2026-11-15T10:00:00.000',
        'tipo': 'despesa',
      });
      expect(gasto.valor, 150.0);
      expect(gasto.data.month, 11);

      final invalido = Gasto.fromMap({
        'id': 'x',
        'valor': null,
        'nome': null,
        'categoria': null,
        'data': 'não é data',
        'tipo': 'desconhecido',
      });
      expect(invalido.valor, 0.0);
      expect(invalido.tipo, TipoGasto.despesa);
    });

    test('Meta.fromMap aceita ativa booleana (compatibilidade)', () {
      final meta = Meta.fromMap({
        'id': 'm1',
        'valor': 500.0,
        'nome': 'Meta',
        'data_inicio': '2026-11-01T00:00:00.000',
        'data_fim': '2026-11-30T23:59:59.999',
        'tipo': 'mensal',
        'ativa': true,
      });
      expect(meta.ativa, isTrue);
      expect(meta.valor, 500.0);
    });

    test('diasRestantes não fica negativo', () {
      final passado = Meta(
        valor: 100,
        nome: 'Antiga',
        dataInicio: DateTime(2020, 1, 1),
        dataFim: DateTime(2020, 1, 31),
      );
      expect(passado.diasRestantes, 0);
      expect(passado.isVigente, isFalse);
    });

    test('Orcamento.fromMap aceita num e trata campos ausentes', () {
      final orcamento = Orcamento.fromMap({
        'id': 'o1',
        'categoria': 'Alimentação',
        'limite': 600,
      });
      expect(orcamento.categoria, 'Alimentação');
      expect(orcamento.limite, 600.0);

      final vazio = Orcamento.fromMap({});
      expect(vazio.categoria, 'Outros');
      expect(vazio.limite, 0.0);
    });
  });

  group('LancamentoRecorrente', () {
    LancamentoRecorrente criar({
      int dia = 10,
      bool ativo = true,
      String? ultima,
      DateTime? criadoEm,
    }) {
      return LancamentoRecorrente(
        nome: 'Aluguel',
        valor: 1500,
        categoria: 'Moradia',
        diaDoMes: dia,
        ativo: ativo,
        criadoEm: criadoEm ?? DateTime(2026, 1, 1),
        ultimaGeracao: ultima,
      );
    }

    test('gera apenas depois do dia escolhido', () {
      final recorrente = criar(dia: 10);
      expect(recorrente.deveGerarEm(DateTime(2026, 11, 9)), isFalse);
      expect(recorrente.deveGerarEm(DateTime(2026, 11, 10)), isTrue);
    });

    test('não gera duas vezes no mesmo mês', () {
      final recorrente = criar(dia: 10, ultima: '2026-11');
      expect(recorrente.deveGerarEm(DateTime(2026, 11, 20)), isFalse);
      expect(recorrente.deveGerarEm(DateTime(2026, 12, 20)), isTrue);
    });

    test('não gera se inativo', () {
      expect(
        criar(ativo: false).deveGerarEm(DateTime(2026, 11, 20)),
        isFalse,
      );
    });

    test('dia 31 vira o último dia em meses curtos', () {
      final recorrente = criar(dia: 31);
      expect(recorrente.vencimentoEm(2026, 2).day, 28);
      expect(recorrente.vencimentoEm(2028, 2).day, 29);
      expect(recorrente.vencimentoEm(2026, 4).day, 30);
    });

    test('não gera em meses anteriores ao da criação', () {
      final recorrente = criar(
        dia: 1,
        criadoEm: DateTime(2026, 12, 1),
      );
      expect(recorrente.deveGerarEm(DateTime(2026, 11, 15)), isFalse);
    });

    test('id do gasto é determinístico por mês', () {
      final recorrente = criar();
      expect(
        recorrente.idGastoNoMes(DateTime(2026, 11, 10)),
        '${recorrente.id}-2026-11',
      );
    });
  });

  group('orçamentos e backup', () {
    test('gastosPorCategoriaNoMes soma só despesas do mês', () {
      final provider = FinancasProvider();
      provider.definirDadosParaTeste(
        gastos: [
          _gasto(100, DateTime(2026, 11, 2), tipo: TipoGasto.despesa),
          _gasto(50, DateTime(2026, 11, 20), tipo: TipoGasto.despesa),
          _gasto(999, DateTime(2026, 11, 20), tipo: TipoGasto.receita),
          _gasto(300, DateTime(2026, 10, 31), tipo: TipoGasto.despesa),
        ],
        orcamentos: [
          Orcamento(categoria: 'Outros', limite: 500),
        ],
      );

      final resultado =
          provider.gastosPorCategoriaNoMes(DateTime(2026, 11, 15));
      expect(resultado['Outros'], 150.0);
      expect(provider.orcamentoDaCategoria('Outros')?.limite, 500.0);
      expect(provider.orcamentoDaCategoria('Lazer'), isNull);
    });

    test('exportarBackup gera JSON com todas as seções', () {
      final provider = FinancasProvider();
      provider.definirDadosParaTeste(
        gastos: [_gasto(10, DateTime(2026, 11, 1))],
        metas: [
          Meta(
            valor: 100,
            nome: 'Meta',
            dataInicio: DateTime(2026, 11, 1),
            dataFim: DateTime(2026, 11, 30),
          ),
        ],
      );

      final json = provider.exportarBackup();
      expect(json, contains('"gastos"'));
      expect(json, contains('"metas"'));
      expect(json, contains('"orcamentos"'));
      expect(json, contains('"recorrentes"'));
    });

    test('importarBackup rejeita JSON inválido antes de tocar no banco', () async {
      final provider = FinancasProvider();
      await expectLater(
        provider.importarBackup('não é json'),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        provider.importarBackup('[1, 2, 3]'),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        provider.importarBackup('{"foo": 1}'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
