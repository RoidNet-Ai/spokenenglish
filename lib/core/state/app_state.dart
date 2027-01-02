import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'srs.dart';

final prefsProvider = Provider<SharedPreferences>(
    (_) => throw UnimplementedError('override in main()'));

class ProgressData {
  const ProgressData({
    this.themeCode = 'system',
    this.localeCode = 'system',
    this.onboarded = false,
    this.disclaimerAccepted = false,
    this.firstPaywallShown = false,
    this.discountOffered = false,
    this.showPron = true,
    this.autoPlay = true,
    this.streakDays = 0,
    this.lastActiveDay = '',
    this.doneIds = const <String>[],
    this.learnedIds = const <String>[],
    this.reviews = const <String, ReviewState>{},
    this.savedIds = const <String>[],
    this.unlockedItems = const <String>[],
    this.rewardsWatched = 0,
    this.lastPlanDay = '',
  });

  final String themeCode; // system | light | dark
  final String localeCode; // system | en | ar
  final bool onboarded;
  final bool disclaimerAccepted;
  final bool firstPaywallShown;
  final bool discountOffered;
  final bool showPron;
  final bool autoPlay;
  final int streakDays;
  final String lastActiveDay; // yyyy-mm-dd local
  final List<String> doneIds;
  final List<String> learnedIds;
  final Map<String, ReviewState> reviews;
  final List<String> savedIds;
  final List<String> unlockedItems;
  final int rewardsWatched;
  final String lastPlanDay;

  ProgressData copyWith({
    String? themeCode,
    String? localeCode,
    bool? onboarded,
    bool? disclaimerAccepted,
    bool? firstPaywallShown,
    bool? discountOffered,
    bool? showPron,
    bool? autoPlay,
    int? streakDays,
    String? lastActiveDay,
    List<String>? doneIds,
    List<String>? learnedIds,
    Map<String, ReviewState>? reviews,
    List<String>? savedIds,
    List<String>? unlockedItems,
    int? rewardsWatched,
    String? lastPlanDay,
  }) =>
      ProgressData(
        themeCode: themeCode ?? this.themeCode,
        localeCode: localeCode ?? this.localeCode,
        onboarded: onboarded ?? this.onboarded,
        disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
        firstPaywallShown: firstPaywallShown ?? this.firstPaywallShown,
        discountOffered: discountOffered ?? this.discountOffered,
        showPron: showPron ?? this.showPron,
        autoPlay: autoPlay ?? this.autoPlay,
        streakDays: streakDays ?? this.streakDays,
        lastActiveDay: lastActiveDay ?? this.lastActiveDay,
        doneIds: doneIds ?? this.doneIds,
        learnedIds: learnedIds ?? this.learnedIds,
        reviews: reviews ?? this.reviews,
        savedIds: savedIds ?? this.savedIds,
        unlockedItems: unlockedItems ?? this.unlockedItems,
        rewardsWatched: rewardsWatched ?? this.rewardsWatched,
        lastPlanDay: lastPlanDay ?? this.lastPlanDay,
      );

  Map<String, dynamic> toJson() => {
        'themeCode': themeCode,
        'localeCode': localeCode,
        'onboarded': onboarded,
        'disclaimerAccepted': disclaimerAccepted,
        'firstPaywallShown': firstPaywallShown,
        'discountOffered': discountOffered,
        'showPron': showPron,
        'autoPlay': autoPlay,
        'streakDays': streakDays,
        'lastActiveDay': lastActiveDay,
        'doneIds': doneIds,
        'learnedIds': learnedIds,
        'reviews': reviews.map((k, v) => MapEntry(k, v.toJson())),
        'savedIds': savedIds,
        'unlockedItems': unlockedItems,
        'rewardsWatched': rewardsWatched,
        'lastPlanDay': lastPlanDay,
      };

  static ProgressData fromJson(Map<String, dynamic> j) => ProgressData(
        themeCode: j['themeCode'] as String? ?? 'system',
        localeCode: j['localeCode'] as String? ?? 'system',
        onboarded: j['onboarded'] as bool? ?? false,
        disclaimerAccepted: j['disclaimerAccepted'] as bool? ?? false,
        firstPaywallShown: j['firstPaywallShown'] as bool? ?? false,
        discountOffered: j['discountOffered'] as bool? ?? false,
        showPron: j['showPron'] as bool? ?? true,
        autoPlay: j['autoPlay'] as bool? ?? true,
        streakDays: j['streakDays'] as int? ?? 0,
        lastActiveDay: j['lastActiveDay'] as String? ?? '',
        doneIds: (j['doneIds'] as List? ?? const []).cast<String>(),
        learnedIds: (j['learnedIds'] as List? ?? const []).cast<String>(),
        reviews: (j['reviews'] as Map? ?? const {}).map(
            (k, v) => MapEntry('$k', ReviewState.fromJson(
                (v as Map).cast<String, dynamic>()))),
        savedIds: (j['savedIds'] as List? ?? const []).cast<String>(),
        unlockedItems:
            (j['unlockedItems'] as List? ?? const []).cast<String>(),
        rewardsWatched: j['rewardsWatched'] as int? ?? 0,
        lastPlanDay: j['lastPlanDay'] as String? ?? '',
      );
}

class ProgressNotifier extends Notifier<ProgressData> {
  static const _key = 'spokenenglish_progress_v2';

  @override
  ProgressData build() {
    final prefs = ref.watch(prefsProvider);
    final raw = prefs.getString(_key);
    if (raw == null) return const ProgressData();
    try {
      return ProgressData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ProgressData();
    }
  }

  Future<void> _save() async {
    await ref.read(prefsProvider).setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> setTheme(String code) async {
    state = state.copyWith(themeCode: code);
    await _save();
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    await _save();
  }

  Future<void> setShowPron(bool v) async {
    state = state.copyWith(showPron: v);
    await _save();
  }

  Future<void> setAutoPlay(bool v) async {
    state = state.copyWith(autoPlay: v);
    await _save();
  }

  Future<void> setOnboarded() async {
    state = state.copyWith(onboarded: true);
    await _save();
  }

  Future<void> acceptDisclaimer() async {
    state = state.copyWith(disclaimerAccepted: true);
    await _save();
  }

  Future<void> markPaywallShown() async {
    state = state.copyWith(firstPaywallShown: true);
    await _save();
  }

  Future<void> markDiscountOffered() async {
    state = state.copyWith(discountOffered: true);
    await _save();
  }

  /// Records a rewarded unlock: exactly the item ids the reward opened.
  Future<void> unlockItems(List<String> itemIds) async {
    if (itemIds.isEmpty) return;
    final set = <String>{...state.unlockedItems, ...itemIds};
    state = state.copyWith(
      unlockedItems: set.toList(),
      rewardsWatched: state.rewardsWatched + 1,
    );
    await _save();
  }

  Future<void> markLessonDone(String lessonId) async {
    if (!state.doneIds.contains(lessonId)) {
      state = state.copyWith(doneIds: [...state.doneIds, lessonId]);
    }
    _touchStreak();
    await _save();
  }

  /// Called when a learner finishes an item: it joins the review queue.
  Future<void> markLearned(String itemId) async {
    if (!state.learnedIds.contains(itemId)) {
      state = state.copyWith(learnedIds: [...state.learnedIds, itemId]);
    }
    final reviews = Map<String, ReviewState>.from(state.reviews);
    reviews.putIfAbsent(itemId, () => startReview(DateTime.now()));
    state = state.copyWith(reviews: reviews);
    _touchStreak();
    await _save();
  }

  Future<void> reviewItem(String itemId, bool remembered) async {
    final reviews = Map<String, ReviewState>.from(state.reviews);
    final current = reviews[itemId] ?? startReview(DateTime.now());
    reviews[itemId] = afterReview(current, remembered, DateTime.now());
    state = state.copyWith(reviews: reviews);
    _touchStreak();
    await _save();
  }

  Future<void> toggleSaved(String itemId) async {
    final s = List<String>.from(state.savedIds);
    s.contains(itemId) ? s.remove(itemId) : s.add(itemId);
    state = state.copyWith(savedIds: s);
    await _save();
  }

  Future<void> setPlanDay(String day) async {
    state = state.copyWith(lastPlanDay: day);
    await _save();
  }

  void _touchStreak() {
    final now = DateTime.now();
    final today = ymd(now);
    if (state.lastActiveDay == today) return;
    final yesterday = ymd(DateTime(now.year, now.month, now.day - 1));
    final streak = state.lastActiveDay == yesterday ? state.streakDays + 1 : 1;
    state = state.copyWith(streakDays: streak, lastActiveDay: today);
  }

  Future<void> resetAll() async {
    state = const ProgressData();
    await _save();
  }
}

final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressData>(ProgressNotifier.new);
