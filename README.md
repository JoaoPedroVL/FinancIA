# FinancIA

App de controle financeiro pessoal feito em Flutter (Android, iOS, Web e Linux).

## Funcionalidades

- **Lançamentos** de despesas, receitas e investimentos com categoria, descrição e data.
- **Metas de gastos** (semanal, mensal, anual ou personalizada) com acompanhamento de progresso.
- **Gráficos** de evolução diária e por período (linha e barras) usando `fl_chart`.
- **Filtros de período** (mês atual, últimos 30 dias, ano atual, personalizado).
- **Tema claro/escuro** automático, paleta azul moderna e componentes acessíveis.

## Persistência

| Plataforma | Armazenamento |
|------------|---------------|
| Android / iOS | SQLite (`sqflite`) |
| Web / Linux / Windows / macOS | `shared_preferences` (JSON / `localStorage`) |

## Stack

- Flutter 3.47 / Dart 3.13
- `provider` (estado), `fl_chart` (gráficos), `sqflite`, `shared_preferences`, `intl`, `uuid`

## Como rodar

```bash
flutter pub get
flutter run -d chrome        # Web
flutter run -d linux         # Desktop
flutter build web --release  # Build web
```

## Testes e análise

```bash
dart analyze lib/
flutter test
```

## Estrutura

```
lib/
  main.dart                 # App, navegação e tema
  models/                   # Gasto, Meta
  providers/                # FinancasProvider (estado global)
  services/                 # DatabaseService (persistência multiplataforma)
  screens/                  # Home e Progresso
  widgets/                  # Gráficos, componentes, formulários, tiles
  theme/                    # Tokens e temas claro/escuro
  utils/                    # Formatadores
```

## Referências visuais

Imagens de inspiração de design em `referencias/`.
