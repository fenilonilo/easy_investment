// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Finance Pro';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Name';

  @override
  String get birthDate => 'Birth Date';

  @override
  String get investorProfile => 'Investor Profile';

  @override
  String get conservative => 'Conservative';

  @override
  String get moderate => 'Moderate';

  @override
  String get aggressive => 'Aggressive';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get chat => 'Chat';

  @override
  String get settings => 'Settings';

  @override
  String get watchlist => 'Watchlist';

  @override
  String get searchAssets => 'Search assets...';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get logout => 'Logout';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get addFirstAsset => 'Add asset';

  @override
  String get noAssetsSubtitle =>
      'Add stocks, REITs, ETFs or crypto to follow prices, charts and news.';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get error => 'Error';

  @override
  String get period1D => '1D';

  @override
  String get period1W => '1W';

  @override
  String get period1M => '1M';

  @override
  String get period1Y => '1Y';

  @override
  String get periodAll => 'ALL';

  @override
  String get news => 'News';

  @override
  String get dividends => 'Dividends';

  @override
  String get financials => 'Financials';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get aiAssistant => 'Finance AI';

  @override
  String get configTab => 'Settings';

  @override
  String get aiChat => 'AI Chat';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkModeOn => 'On';

  @override
  String get darkModeOff => 'Off';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyDesc =>
      'Session and profile data are encrypted on this device.';

  @override
  String get languageName => 'English (US)';

  @override
  String get logoutAccount => 'Log out of account';

  @override
  String get logoutConfirm => 'Do you really want to log out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get emptyWatchlist => 'Build your watchlist';

  @override
  String get quoteError => 'Failed to load quote';

  @override
  String get charts => 'Charts';

  @override
  String get profileError => 'Failed to load profile.';

  @override
  String get searchAssetsHint => 'Name or ticker (e.g. AAPL, TSLA, BTC)';

  @override
  String get noAssetsFound => 'No assets found.';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get loginToContinue => 'Sign in to follow your assets.';

  @override
  String get noAccount => 'Don\'t have an account? ';

  @override
  String get signUp => 'Sign up';

  @override
  String get createAccount => 'Create account';

  @override
  String get yourInfo => 'Your information';

  @override
  String get fullName => 'Full name';

  @override
  String get selectBirthDate => 'Select your birth date';

  @override
  String get haveAccount => 'Already have an account? ';

  @override
  String get assetAdvisor => 'Assistant';

  @override
  String get liveMarketData => 'Online · live market data';

  @override
  String get thinking => 'Thinking…';

  @override
  String get previousChats => 'Previous chats';

  @override
  String get newChat => 'New chat';

  @override
  String get askAboutAsset => 'Ask about an asset...';

  @override
  String charLimitReached(int max) {
    return 'Limit of $max characters reached';
  }

  @override
  String get retryAgain => 'Try again';

  @override
  String get delete => 'Delete';

  @override
  String get deleteChat => 'Delete chat';

  @override
  String get deleteChatTitle => 'Delete chat?';

  @override
  String get deleteChatBody =>
      'This chat will be deleted and cannot be recovered.';

  @override
  String get deleteFailed => 'Failed to delete.';

  @override
  String get loadChatsFailed => 'Could not load your chats.';

  @override
  String get noChatsYet => 'No chats here yet.';

  @override
  String exchanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exchanges',
      one: '$count exchange',
    );
    return '$_temp0';
  }

  @override
  String get splashTagline => 'Markets, news and AI in one place.';

  @override
  String get chartError => 'Failed to load chart';

  @override
  String get noData => 'No data';

  @override
  String get dirUp => 'Up';

  @override
  String get dirFlat => 'Flat';

  @override
  String get dirDown => 'Down';

  @override
  String get field => 'Field';

  @override
  String fieldRequired(String label) {
    return '$label is required';
  }

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Invalid email';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordMin => 'Minimum 6 characters';

  @override
  String get chatGreeting =>
      'Hi! I\'m your investing assistant. I can review your watchlist, fetch live quotes, dividends and news, and explain metrics.';

  @override
  String get personalInfo => 'Information';

  @override
  String get watchlistHint => 'Search and select the assets you want to track.';

  @override
  String get market => 'Markets';

  @override
  String get assistant => 'Assistant';

  @override
  String get account => 'Account';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get watchlistToday => 'Your watchlist today';

  @override
  String gainersCount(int count) {
    return '$count up';
  }

  @override
  String losersCount(int count) {
    return '$count down';
  }

  @override
  String get topGainer => 'Best performer';

  @override
  String get topLoser => 'Worst performer';

  @override
  String get addAsset => 'Add asset';

  @override
  String updatedAt(String time) {
    return 'Updated at $time';
  }

  @override
  String get updating => 'Updating…';

  @override
  String get showingSaved => 'Offline — showing last saved data';

  @override
  String removedFromWatchlist(String ticker) {
    return '$ticker removed from watchlist';
  }

  @override
  String addedToWatchlist(String ticker) {
    return '$ticker added to watchlist';
  }

  @override
  String get undo => 'Undo';

  @override
  String get reorderHint => 'Hold to reorder · swipe to remove';

  @override
  String get newsUnavailable => 'News unavailable right now.';

  @override
  String get noNews => 'No recent news.';

  @override
  String get searchTitle => 'Add asset';

  @override
  String get searchEmptyTitle => 'Search by name or ticker';

  @override
  String get searchEmptySubtitle => 'Stocks, REITs, ETFs and crypto worldwide.';

  @override
  String get popular => 'Popular';

  @override
  String get inWatchlist => 'In watchlist';

  @override
  String get keyStats => 'Key stats';

  @override
  String get previousClose => 'Prev. close';

  @override
  String get marketCap => 'Market cap';

  @override
  String get peRatio => 'P/E';

  @override
  String get dividendYield => 'Dividend yield';

  @override
  String get targetPrice => 'Target price';

  @override
  String get recommendation => 'Analyst rating';

  @override
  String get noDividends => 'No dividends on record.';

  @override
  String get statsUnavailable => 'Stats unavailable.';

  @override
  String get askAi => 'Ask the assistant';

  @override
  String askAboutTicker(String ticker) {
    return 'Analyze $ticker for me: current price, recent trend and relevant news.';
  }

  @override
  String get addToWatchlist => 'Add to watchlist';

  @override
  String get removeFromWatchlist => 'Remove from watchlist';

  @override
  String get inPeriod => 'in period';

  @override
  String get today => 'today';

  @override
  String get recStrongBuy => 'Strong buy';

  @override
  String get recBuy => 'Buy';

  @override
  String get recHold => 'Hold';

  @override
  String get recSell => 'Sell';

  @override
  String get recStrongSell => 'Strong sell';

  @override
  String get recUnderperform => 'Underperform';

  @override
  String get recOutperform => 'Outperform';

  @override
  String get preferences => 'Preferences';

  @override
  String get investorProfileDesc =>
      'Used by the assistant to tailor its analysis.';

  @override
  String get conservativeDesc => 'Prioritizes safety and predictability';

  @override
  String get moderateDesc => 'Balances risk and return';

  @override
  String get aggressiveDesc => 'Accepts volatility for higher returns';

  @override
  String get save => 'Save';

  @override
  String get editEmail => 'Change e-mail';

  @override
  String get profileSaved => 'Profile updated!';

  @override
  String memberSince(String date) {
    return 'Born: $date';
  }

  @override
  String get chatSuggestion1 => 'How is my watchlist doing today?';

  @override
  String get chatSuggestion2 => 'What is P/E and how to read it?';

  @override
  String get chatSuggestion3 => 'Which of my assets pay dividends?';

  @override
  String get chatSuggestion4 => 'Summarize the latest news';

  @override
  String get chatDisclaimer => 'Informational only — not investment advice.';

  @override
  String get chatEmptyTitle => 'How can I help?';

  @override
  String get chatEmptySubtitle =>
      'Ask about your assets, metrics or market news.';

  @override
  String get dataDelayed => 'Quotes may be delayed up to 15 min.';

  @override
  String get yourAssets => 'Your assets';

  @override
  String get priceNow => 'Price now';

  @override
  String get seeAll => 'See all';

  @override
  String get tapToFlip => 'Tap to flip';

  @override
  String get return12m => '12-month return';

  @override
  String get analystRating => 'Analyst rating';

  @override
  String get bornLabel => 'Born';

  @override
  String get settingsHint => 'Settings';

  @override
  String get photoChange => 'Profile photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoCamera => 'Take photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get backToCard => 'Back to card';

  @override
  String get investorMember => 'Investor';

  @override
  String get tapForSettings => 'Tap to see settings';

  @override
  String positionOf(int current, int total) {
    return '$current of $total';
  }

  @override
  String assetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assets',
      one: '$count asset',
    );
    return '$_temp0';
  }
}
