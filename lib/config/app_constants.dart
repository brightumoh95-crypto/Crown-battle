class AppConstants {
  static const String appName = 'Crown Battle';
  static const String appVersion = '1.0.0';
  
  static const int subscriptionPriceNaira = 1000;
  static const int referralBonusNaira = 200;
  static const int soloModeFreePlaysPerDay = 7;
  static const int soloModeMonthlyCapNaira = 300;
  
  static const double crownToMBRatio = 1.0;
  static const double crownToNairaRatio = 1.0;
  
  static const double pvpRakeFeePercent = 10.0;
  static const double tournamentRakeFeePercent = 20.0;
  
  static const int minimumWithdrawalCrowns = 500;
  
  static const List<String> gamesList = [
    'Whot',
    'Ludo',
    'Chess',
    'Draft',
    'Trivia',
    'Tic Tac Toe',
  ];
  
  static const List<String> avatarTiers = [
    'Bronze',
    'Silver',
    'Gold',
    'Legendary',
  ];
  
  static const Map<String, bool> micEnabledGames = {
    'Whot': true,
    'Draft': true,
    'Chess': true,
    'Ludo': false,
    'Trivia': false,
    'Tic Tac Toe': false,
  };
}
