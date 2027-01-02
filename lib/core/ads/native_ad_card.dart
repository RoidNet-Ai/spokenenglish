import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/billing.dart';
import '../config/app_config.dart';
import '../l10n/strings.dart';
import 'ad_config.dart';

/// A native ad inside the lesson list, labelled as an ad in both languages.
/// The creative is drawn by Google's native template; the label above it is
/// ours, so nobody mistakes it for a lesson.
class NativeAdCard extends ConsumerStatefulWidget {
  const NativeAdCard({super.key});

  @override
  ConsumerState<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends ConsumerState<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  bool _dismissed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested || AppConfig.captureMode) return;
    if (!AppConfig.adsEnabled) return;
    _requested = true;
    if (AdConfig.adsReady.value) {
      _load();
    } else {
      AdConfig.adsReady.addListener(_onReady);
    }
  }

  void _onReady() {
    if (AdConfig.adsReady.value) {
      AdConfig.adsReady.removeListener(_onReady);
      if (mounted) _load();
    }
  }

  Future<void> _load() async {
    final ad = NativeAd(
      adUnitId: AdConfig.nativeUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      nativeTemplateStyle:
          NativeTemplateStyle(templateType: TemplateType.medium),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    AdConfig.adsReady.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(billingProvider).pro || _dismissed) {
      return const SizedBox.shrink();
    }
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
            child: Row(
              children: [
                Text(context.tr('adsLabel'),
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => setState(() => _dismissed = true),
                  icon: const Icon(Icons.close, size: 16),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 300,
            child: AdWidget(ad: ad),
          ),
        ],
      ),
    );
  }
}
