# Finance Pro

App Flutter para acompanhar ações, FIIs, ETFs e criptomoedas: watchlist com cotações em lote e sparklines, detalhe do ativo com gráfico, indicadores, dividendos e notícias, e um assistente de IA que conhece a sua carteira e o seu perfil de investidor.

O backend é a [API_Financeira](../../API_Financeira) (FastAPI + yfinance + Redis + Postgres).

## Funcionalidades

- **Mercado (Home):** resumo do dia (altas/quedas, média, melhor e pior desempenho), watchlist reordenável (segurar e arrastar) e removível (deslizar, com desfazer), notícias dos seus ativos. Abre na hora com o último snapshot salvo e atualiza em segundo plano.
- **Detalhe do ativo:** preço, variação do dia e do período, gráfico 1D/1S/1M/1A/MAX com toque, indicadores (P/L, valor de mercado, dividend yield, preço-alvo, recomendação), dividendos, notícias e um atalho para perguntar ao assistente.
- **Busca:** com debounce, tipo e bolsa de cada resultado, e inclusão na watchlist num toque.
- **Assistente:** respostas em streaming, sugestões iniciais, histórico de conversas, cancelamento.
- **Conta:** perfil de investidor, e-mail, tema claro/escuro e idioma (PT/EN).

## Rodando

Pré-requisitos: Flutter 3.41+ e a API rodando (`docker compose up` em `API_Financeira`).

```bash
flutter pub get
flutter run -d web-server --web-port 8080      # http://localhost:8080
# outra URL de API:
flutter run --dart-define=API_BASE=https://api.exemplo.com
```

## Testes

```bash
flutter analyze
flutter test
```

`test/regression/` cobre os bugs encontrados no QA (ver `docs/qa/`), um arquivo por área.

## Arquitetura

```
lib/
  core/          tema (AppPalette, Inter), rotas (go_router), formatadores, widgets base (ui_kit)
  data/          Dio + interceptor de auth, modelos freezed, repositórios
  domain/        contratos dos repositórios
  presentation/  viewmodels (Riverpod StateNotifier) e views por tela
  l10n/          textos PT/EN (gen-l10n)
```

- **Estado:** Riverpod. A Home guarda um snapshot em `SharedPreferences`, e login/logout limpam a sessão anterior.
- **Rede:** cotações da watchlist num único `GET /assets/quotes?tickers=`. O backend responde do cache com stale-while-revalidate.
- **Sessão:** token no `flutter_secure_storage`. Um 401 desloga e volta ao login.
