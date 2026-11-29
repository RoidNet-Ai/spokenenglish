/// Central app configuration. All app-wide values flow through here;
/// nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.spokenenglish';
  static const String packageSuffix = 'spokenenglish';
  static const String appName = 'Spoken English';
  static const String storeTitle = 'Spoken English Course in Hindi';
  static const String developerName = 'RoidNet';

  // Monetization: AdMob banner + RevenueCat Pro.
  // Free: first 10 lessons (unit 1). Pro: all 60 lessons, no ads.
  static const bool adsEnabled = true;
  static const int freeLessons = 10;

  // Links (all external links carry UTM tracking).
  static const String website =
      'https://roidnet.com/?utm_source=$packageSuffix';
  static const String whatsapp =
      'https://wa.me/905417121571?utm_source=$packageSuffix';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Brand color (seed for the Material 3 scheme): energetic orange,
  // paired with blue accents in the theme.
  static const int seedColorValue = 0xFFF97316;
  static const int accentColorValue = 0xFF2563EB;
}
