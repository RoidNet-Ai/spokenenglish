# Store metadata — Spoken English (`com.roidnet.spokenenglish`)

Every field below is copy-paste ready. Character counts are checked by
`tools/check_store_copy.py`, which fails under the floors the fleet rule sets:
Google Play 2500-3900 characters, Apple 1800-3500, per launch language.

## Google Play

| Field | English | Arabic |
| --- | --- | --- |
| Title (30 max) | Spoken English: Speak Daily | الإنجليزية المحكية: تحدث يوميًا |
| Short description (80 max) | Speak English in 12 everyday situations: dialogues, pronunciation and review. | تحدث الإنجليزية في 12 موقفًا يوميًا: حوارات ونطق ومراجعة. |
| Full description | `docs/store/play-en.txt` (3897) | `docs/store/play-ar.txt` |

Primary keyword in the first 200 characters: "speak English" / "تحدث الإنجليزية",
with the situation list carrying the secondary keywords (airport, hotel,
restaurant, interview, pharmacy, directions).

## Apple App Store

| Field | English | Arabic |
| --- | --- | --- |
| Name (30 max) | Spoken English: Speak Daily | الإنجليزية المحكية: تحدث يوميًا |
| Subtitle (30 max) | 12 situations, 384 phrases | 12 موقفًا و384 عبارة |
| Keywords (100 max, no spaces) | spokenenglish,learnenglish,englishspeaking,conversation,phrases,arabic,interview,travel,hotel,airport,dialogues,pronunciation | تعلم_الإنجليزية,محادثة,عبارات,نطق,السفر,المطار,الفندق,مقابلة_عمل,الطبيب,التسوق,الحياة_اليومية,تحدث |
| Promotional text | Free: 35% of every situation. New: the interview situation now has four lessons with a real salary conversation. | مجاني: 35% من كل موقف. جديد: موقف مقابلة العمل بأربعة دروس تشمل حوارًا حقيقيًا عن الراتب. |
| Description | `docs/store/apple-en.txt` | `docs/store/apple-ar.txt` |

## Frames

Two sets, rendered from the running app, not one upscaled into the other:

- Google Play: `store/play/<lang>/01..06` at 1080x1920, mirrored into
  `fastlane/metadata/android/<lang>/images/phoneScreenshots/`.
- App Store: `store/apple/<lang>/01..06` at 1290x2796 (6.7-inch).

## Notes

- The app name never wraps onto two lines: 29 characters in English, 27 in
  Arabic, checked on a 320 dp screen in both languages.
- Play subscription disclosure and the privacy/terms links are at the end of
  every description, as the fleet rule requires.
- No claim of AI scoring appears anywhere, because the app does not score.
