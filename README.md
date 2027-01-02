# Spoken English — الإنجليزية المحكية

Practical spoken English for Arabic speakers: 12 everyday situations, 48 short
lessons, 384 phrases and dialogue lines. Each line carries its meaning in simple
Modern Standard Arabic, how it sounds written in Arabic letters, a model voice
from the device's English speech engine, and the learner's own recording beside
it. Nothing scores the learner's voice: the comparison is their own ear.

Package `com.roidnet.spokenenglish`. Offline. English and Arabic UI, Latin digits
in both. Nothing here is published: his review is the gate.

## What is in the app

- **12 situations**: greetings, directions, airport, hotel, restaurant, shopping,
  doctor and pharmacy, phone calls, work and meetings, job interview, small talk,
  emergencies and help.
- **48 lessons**, each with a four-line dialogue, four phrases, a one-sentence
  goal and a short tip in Arabic.
- **384 items**, every one with `en`, `ar` and `pron`.
- **Daily plan and spaced review**: an item comes back after 1 day, then 2, 4, 8,
  16, 30 and 60 as it is remembered, and tomorrow when it is not.
- **Free tier**: 35% of each section's items, capped at 100 items per section.
  A rewarded ad opens exactly 10 more items. Pro opens everything and removes
  every ad.
- **Five ad formats** on the release build: banner above the bottom bar that
  collapses when it has nothing to show, interstitial at a lesson break,
  app-open ad on return from the background, a native card in the lesson list
  labelled as an ad, and a rewarded ad offered before the free items run out.

## Content

`tools/gen_content.py` writes `assets/content/course.json`. The generator is the
source of truth: run it and the asset must come out identical (the shared check
regenerates and diffs it).

    python3 tools/gen_content.py

## Build and check

    flutter pub get
    flutter analyze
    flutter test

Store frames are rendered from the app itself, in both languages:

    STORE_SHOTS=1 flutter test test/store_screenshots_test.dart

They land in `store/screenshots/<lang>/` at 1080x1920 and are copied into
`fastlane/metadata/android/<lang>/images/phoneScreenshots/`.

## Products

The product and price matrix, the trials and the competitor study are in
`docs/`. Prices are never written in the app: the paywall reads them from the
store through RevenueCat and shows a trial only when the store product really
carries one.
