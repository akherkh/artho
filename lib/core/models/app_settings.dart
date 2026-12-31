class AppSettings {
  String currency;
  String language; // 'en' or 'bn'
  String country;
  double openingBalance;
  String defaultAccount;
  double monthlyBudget;
  double savingsTarget;

  AppSettings({
    this.currency = 'BDT',
    this.language = 'en',
    this.country = 'Bangladesh',
    this.openingBalance = 0,
    this.defaultAccount = 'Cash',
    this.monthlyBudget = 0,
    this.savingsTarget = 0,
  });

  Map<String, dynamic> toMap() => {
        'currency': currency,
        'language': language,
        'country': country,
        'openingBalance': openingBalance,
        'defaultAccount': defaultAccount,
        'monthlyBudget': monthlyBudget,
        'savingsTarget': savingsTarget,
      };

  factory AppSettings.fromMap(Map<String, dynamic> m) => AppSettings(
        currency: m['currency'] ?? 'BDT',
        language: m['language'] ?? 'en',
        country: m['country'] ?? 'Bangladesh',
        openingBalance: (m['openingBalance'] ?? 0).toDouble(),
        defaultAccount: m['defaultAccount'] ?? 'Cash',
        monthlyBudget: (m['monthlyBudget'] ?? 0).toDouble(),
        savingsTarget: (m['savingsTarget'] ?? 0).toDouble(),
      );
}