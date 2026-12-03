// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Finance Pro';

  @override
  String get login => 'Entrar';

  @override
  String get register => 'Cadastrar';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get name => 'Nome';

  @override
  String get birthDate => 'Data de Nascimento';

  @override
  String get investorProfile => 'Perfil de Investidor';

  @override
  String get conservative => 'Conservador';

  @override
  String get moderate => 'Moderado';

  @override
  String get aggressive => 'Agressivo';

  @override
  String get home => 'Início';

  @override
  String get profile => 'Perfil';

  @override
  String get chat => 'Chat';

  @override
  String get settings => 'Configurações';

  @override
  String get watchlist => 'Watchlist';

  @override
  String get searchAssets => 'Buscar ativos...';

  @override
  String get saveChanges => 'Salvar Alterações';

  @override
  String get logout => 'Sair';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get darkMode => 'Modo Escuro';

  @override
  String get addFirstAsset => 'Adicionar ativo';

  @override
  String get noAssetsSubtitle =>
      'Adicione ações, FIIs, ETFs ou criptomoedas para acompanhar preços, gráficos e notícias.';

  @override
  String get loading => 'Carregando...';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get error => 'Erro';

  @override
  String get period1D => '1D';

  @override
  String get period1W => '1S';

  @override
  String get period1M => '1M';

  @override
  String get period1Y => '1A';

  @override
  String get periodAll => 'MAX';

  @override
  String get news => 'Notícias';

  @override
  String get dividends => 'Dividendos';

  @override
  String get financials => 'Financeiros';

  @override
  String get typeMessage => 'Digite uma mensagem...';

  @override
  String get aiAssistant => 'IA Financeira';

  @override
  String get configTab => 'Config';

  @override
  String get aiChat => 'IA Chat';

  @override
  String get appearance => 'Aparência';

  @override
  String get darkModeOn => 'Ativado';

  @override
  String get darkModeOff => 'Desativado';

  @override
  String get about => 'Sobre';

  @override
  String get version => 'Versão';

  @override
  String get privacy => 'Privacidade';

  @override
  String get privacyDesc =>
      'Sessão e dados de perfil ficam criptografados neste dispositivo.';

  @override
  String get languageName => 'Português (BR)';

  @override
  String get logoutAccount => 'Sair da conta';

  @override
  String get logoutConfirm => 'Deseja realmente sair da sua conta?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get emptyWatchlist => 'Monte sua watchlist';

  @override
  String get quoteError => 'Erro ao carregar cotação';

  @override
  String get charts => 'Gráficos';

  @override
  String get profileError => 'Erro ao carregar perfil.';

  @override
  String get searchAssetsHint => 'Nome ou ticker (ex.: PETR4, AAPL, BTC)';

  @override
  String get noAssetsFound => 'Nenhum ativo encontrado.';

  @override
  String get welcomeBack => 'Bem-vindo de volta';

  @override
  String get loginToContinue => 'Entre para acompanhar seus ativos.';

  @override
  String get noAccount => 'Não tem conta? ';

  @override
  String get signUp => 'Cadastre-se';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get yourInfo => 'Suas informações';

  @override
  String get fullName => 'Nome completo';

  @override
  String get selectBirthDate => 'Selecione sua data de nascimento';

  @override
  String get haveAccount => 'Já tem conta? ';

  @override
  String get assetAdvisor => 'Assistente';

  @override
  String get liveMarketData => 'Online · dados de mercado ao vivo';

  @override
  String get thinking => 'Pensando…';

  @override
  String get previousChats => 'Conversas anteriores';

  @override
  String get newChat => 'Nova conversa';

  @override
  String get askAboutAsset => 'Pergunte sobre um ativo...';

  @override
  String charLimitReached(int max) {
    return 'Limite de $max caracteres atingido';
  }

  @override
  String get retryAgain => 'Tentar de novo';

  @override
  String get delete => 'Apagar';

  @override
  String get deleteChat => 'Apagar conversa';

  @override
  String get deleteChatTitle => 'Apagar conversa?';

  @override
  String get deleteChatBody =>
      'Esta conversa será apagada e não poderá ser recuperada.';

  @override
  String get deleteFailed => 'Falha ao apagar.';

  @override
  String get loadChatsFailed => 'Não foi possível carregar suas conversas.';

  @override
  String get noChatsYet => 'Nenhuma conversa por aqui ainda.';

  @override
  String exchanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trocas',
      one: '$count troca',
    );
    return '$_temp0';
  }

  @override
  String get splashTagline => 'Mercado, notícias e IA em um só lugar.';

  @override
  String get chartError => 'Erro ao carregar o gráfico';

  @override
  String get noData => 'Sem dados';

  @override
  String get dirUp => 'Alta';

  @override
  String get dirFlat => 'Estável';

  @override
  String get dirDown => 'Baixa';

  @override
  String get field => 'Campo';

  @override
  String fieldRequired(String label) {
    return '$label obrigatório';
  }

  @override
  String get emailRequired => 'Email obrigatório';

  @override
  String get emailInvalid => 'Email inválido';

  @override
  String get passwordRequired => 'Senha obrigatória';

  @override
  String get passwordMin => 'Mínimo 6 caracteres';

  @override
  String get chatGreeting =>
      'Olá! Sou seu assistente de investimentos. Posso analisar sua watchlist, buscar cotações, dividendos e notícias ao vivo, e explicar indicadores.';

  @override
  String get personalInfo => 'Informações';

  @override
  String get watchlistHint =>
      'Busque e selecione os ativos que deseja monitorar.';

  @override
  String get market => 'Mercado';

  @override
  String get assistant => 'Assistente';

  @override
  String get account => 'Conta';

  @override
  String get goodMorning => 'Bom dia';

  @override
  String get goodAfternoon => 'Boa tarde';

  @override
  String get goodEvening => 'Boa noite';

  @override
  String get watchlistToday => 'Sua watchlist hoje';

  @override
  String gainersCount(int count) {
    return '$count em alta';
  }

  @override
  String losersCount(int count) {
    return '$count em queda';
  }

  @override
  String get topGainer => 'Melhor desempenho';

  @override
  String get topLoser => 'Pior desempenho';

  @override
  String get addAsset => 'Adicionar ativo';

  @override
  String updatedAt(String time) {
    return 'Atualizado às $time';
  }

  @override
  String get updating => 'Atualizando…';

  @override
  String get showingSaved => 'Sem conexão — exibindo os últimos dados salvos';

  @override
  String removedFromWatchlist(String ticker) {
    return '$ticker removido da watchlist';
  }

  @override
  String addedToWatchlist(String ticker) {
    return '$ticker adicionado à watchlist';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String get reorderHint => 'Segure para reordenar · deslize para remover';

  @override
  String get newsUnavailable => 'Notícias indisponíveis no momento.';

  @override
  String get noNews => 'Nenhuma notícia recente.';

  @override
  String get searchTitle => 'Adicionar ativo';

  @override
  String get searchEmptyTitle => 'Busque por nome ou ticker';

  @override
  String get searchEmptySubtitle =>
      'Ações, FIIs, ETFs e criptomoedas do mundo todo.';

  @override
  String get popular => 'Populares';

  @override
  String get inWatchlist => 'Na watchlist';

  @override
  String get keyStats => 'Indicadores';

  @override
  String get previousClose => 'Fech. anterior';

  @override
  String get marketCap => 'Valor de mercado';

  @override
  String get peRatio => 'P/L';

  @override
  String get dividendYield => 'Dividend yield';

  @override
  String get targetPrice => 'Preço-alvo';

  @override
  String get recommendation => 'Recomendação';

  @override
  String get noDividends => 'Nenhum dividendo registrado.';

  @override
  String get statsUnavailable => 'Indicadores indisponíveis.';

  @override
  String get askAi => 'Perguntar ao assistente';

  @override
  String askAboutTicker(String ticker) {
    return 'Analise $ticker para mim: preço atual, tendência recente e notícias relevantes.';
  }

  @override
  String get addToWatchlist => 'Adicionar à watchlist';

  @override
  String get removeFromWatchlist => 'Remover da watchlist';

  @override
  String get inPeriod => 'no período';

  @override
  String get today => 'hoje';

  @override
  String get recStrongBuy => 'Compra forte';

  @override
  String get recBuy => 'Compra';

  @override
  String get recHold => 'Manter';

  @override
  String get recSell => 'Venda';

  @override
  String get recStrongSell => 'Venda forte';

  @override
  String get recUnderperform => 'Abaixo do mercado';

  @override
  String get recOutperform => 'Acima do mercado';

  @override
  String get preferences => 'Preferências';

  @override
  String get investorProfileDesc =>
      'Usado pelo assistente para adequar as análises.';

  @override
  String get conservativeDesc => 'Prioriza segurança e previsibilidade';

  @override
  String get moderateDesc => 'Equilíbrio entre risco e retorno';

  @override
  String get aggressiveDesc => 'Aceita volatilidade por mais retorno';

  @override
  String get save => 'Salvar';

  @override
  String get editEmail => 'Alterar e-mail';

  @override
  String get profileSaved => 'Perfil atualizado!';

  @override
  String memberSince(String date) {
    return 'Nascimento: $date';
  }

  @override
  String get chatSuggestion1 => 'Como está minha watchlist hoje?';

  @override
  String get chatSuggestion2 => 'O que é P/L e como interpretar?';

  @override
  String get chatSuggestion3 => 'Quais ativos da minha lista pagam dividendos?';

  @override
  String get chatSuggestion4 => 'Resuma as notícias mais recentes';

  @override
  String get chatDisclaimer =>
      'Conteúdo informativo — não é recomendação de investimento.';

  @override
  String get chatEmptyTitle => 'Como posso ajudar?';

  @override
  String get chatEmptySubtitle =>
      'Pergunte sobre seus ativos, indicadores ou notícias do mercado.';

  @override
  String get dataDelayed => 'Cotações podem ter atraso de até 15 min.';

  @override
  String get yourAssets => 'Seus ativos';

  @override
  String get priceNow => 'Preço agora';

  @override
  String get seeAll => 'Ver todos';

  @override
  String get tapToFlip => 'Toque para virar';

  @override
  String get return12m => 'Retorno 12 m';

  @override
  String get analystRating => 'Recomendação dos analistas';

  @override
  String get bornLabel => 'Nascimento';

  @override
  String get settingsHint => 'Configurações';

  @override
  String get photoChange => 'Foto de perfil';

  @override
  String get photoGallery => 'Escolher da galeria';

  @override
  String get photoCamera => 'Tirar foto';

  @override
  String get photoRemove => 'Remover foto';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get backToCard => 'Voltar ao cartão';

  @override
  String get investorMember => 'Investidor';

  @override
  String get tapForSettings => 'Toque para ver as configurações';

  @override
  String positionOf(int current, int total) {
    return '$current de $total';
  }

  @override
  String assetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativos',
      one: '$count ativo',
    );
    return '$_temp0';
  }
}
