// Teste de fumaça: as telas principais montam sem exceções.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'package:financas_app/providers/financas_provider.dart';
import 'package:financas_app/screens/ajustes_screen_v2.dart';
import 'package:financas_app/screens/home_screen_v2.dart';
import 'package:financas_app/screens/progresso_screen_v2.dart';
import 'package:financas_app/theme/app_theme_v2.dart';

Widget _wrap(Widget child, {bool dark = false}) {
  return ChangeNotifierProvider(
    create: (_) => FinancasProvider(),
    child: MaterialApp(
      theme: dark ? AppThemeV2.darkTheme : AppThemeV2.lightTheme,
      home: child,
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR', null);
  });

  testWidgets('Início monta sem exceções (claro)', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const HomeScreenV2()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('Saldo do período'), findsOneWidget);
  });

  testWidgets('Início monta sem exceções (escuro)', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const HomeScreenV2(), dark: true));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
  });

  testWidgets('Progresso monta sem exceções', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const ProgressoScreenV2()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('Progresso'), findsOneWidget);
  });

  testWidgets('Ajustes monta sem exceções', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const AjustesScreenV2()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('Ajustes'), findsOneWidget);
  });
}
