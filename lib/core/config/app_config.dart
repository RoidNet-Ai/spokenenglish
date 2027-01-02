import 'package:flutter/foundation.dart';

import '../ads/ad_config.dart';

/// Every app-wide value lives here; widgets never hardcode one.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.spokenenglish';
  static const String packageSuffix = 'spokenenglish';
  static const String appName = 'Spoken English';
  static const String appNameAr = 'الإنجليزية المحكية';
  static const String developerName = 'RoidNet';

  /// Release builds are built with real ad unit ids; a build without them
  /// shows no ads at all rather than a test ad.
  static bool get adsEnabled => AdConfig.configured;

  /// Store frames and the screenshot harness build with CAPTURE_MODE so no ad
  /// creative can ever land in a picture of the app. A release build cannot
  /// reach this: the flag is compiled out by `!kReleaseMode`.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  // Free tier: 35% of each section's items, never more than 100 per section.
  static const double freeSharePerSection = 0.35;
  static const int freeCapPerSection = 100;

  /// Items a rewarded ad unlocks at once, or one whole lesson.
  static const int rewardItems = 10;

  // RevenueCat product identifiers. Prices are never written in the app: the
  // paywall reads them from the store through RevenueCat.
  static const String productWeekly = 'pro_weekly';
  static const String productMonthly = 'pro_monthly';
  static const String productYearly = 'pro_yearly';
  static const String productLifetime = 'pro_lifetime';

  // Links (all external links carry UTM tracking).
  static const String website = 'https://roidnet.com/?utm_source=$packageSuffix';
  static const String supportEmail = 'info@roidnet.com';
  static const String whatsappNumber = '+963933025098';
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Brand: a warm speaking blue with an orange accent for the record button.
  static const int seedColorValue = 0xFF2563EB;
  static const int accentColorValue = 0xFFF97316;

  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appNameAr) وأرغب في الاستفسار.'
        : 'Hello, I am coming from the ($appName) app and I would like to ask a question.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}'
        '?text=${Uri.encodeComponent(message)}';
  }
}
