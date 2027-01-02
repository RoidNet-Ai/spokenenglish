import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// Package info is read once per app run, not once per rebuild.
final packageInfoProvider = FutureProvider<PackageInfo>((ref) =>
    PackageInfo.fromPlatform());

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final billing = ref.watch(billingProvider);
    final notifier = ref.read(progressProvider.notifier);
    final theme = Theme.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          if (billing.pro)
            Card(
              color: theme.colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.workspace_premium),
                title: Text(context.tr('proActive'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          const SizedBox(height: 8),
          _SectionLabel(context.tr('language')),
          Card(
            child: RadioGroup<String>(
              groupValue: progress.localeCode,
              onChanged: (v) {
                if (v != null) notifier.setLocale(v);
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'system',
                    title: Text(context.tr('system')),
                  ),
                  RadioListTile<String>(
                    value: 'ar',
                    title: const Text('العربية'),
                  ),
                  RadioListTile<String>(
                    value: 'en',
                    title: const Text('English'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel(context.tr('theme')),
          Card(
            child: RadioGroup<String>(
              groupValue: progress.themeCode,
              onChanged: (v) {
                if (v != null) notifier.setTheme(v);
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'system',
                    title: Text(context.tr('system')),
                  ),
                  RadioListTile<String>(
                    value: 'light',
                    title: Text(context.tr('light')),
                  ),
                  RadioListTile<String>(
                    value: 'dark',
                    title: Text(context.tr('dark')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: progress.showPron,
                  onChanged: notifier.setShowPron,
                  title: Text(context.tr('pron')),
                ),
                SwitchListTile(
                  value: progress.autoPlay,
                  onChanged: notifier.setAutoPlay,
                  title: Text(context.tr('autoplay')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: Text(context.tr('restore')),
                  onTap: () async {
                    final ok = await ref.read(billingProvider.notifier).restore();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(ok
                            ? context.tr('proActive')
                            : context.tr('purchaseFailed'))));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(context.tr('privacy')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(ctx.tr('privacy')),
                      content: Text(ctx.tr('privacyBody')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text(ctx.tr('close'))),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(context.tr('about')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(ctx.tr('about')),
                      content: Text(ctx.tr('disclaimerBody')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text(ctx.tr('close'))),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: Text(context.tr('share')),
                  onTap: () => SharePlus.instance.share(
                    ShareParams(text: AppConfig.playStoreUrl),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.chat_outlined),
                  title: Text(context.tr('contact')),
                  onTap: () => launchUrl(
                      Uri.parse(AppConfig.getWhatsappUrl(isAr ? 'ar' : 'en'))),
                ),
                ListTile(
                  leading: const Icon(Icons.public),
                  title: Text(context.tr('website')),
                  onTap: () => launchUrl(Uri.parse(AppConfig.website)),
                ),
                Consumer(
                  builder: (ctx, ref, _) => FutureBuilder<PackageInfo>(
                  // futurebuilder-ok: the provider caches one future per run, so this does not create a new one per rebuild
                  future: ref.watch(packageInfoProvider.future),
                  builder: (ctx, snap) => ListTile(
                    leading: const Icon(Icons.tag),
                    title: Text(
                        '${context.tr('developedBy')} · ${snap.data?.version ?? ''}'),
                    subtitle: Text(AppConfig.packageName),
                  ),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline,
                      color: theme.colorScheme.error),
                  title: Text(context.tr('reset'),
                      style: TextStyle(color: theme.colorScheme.error)),
                  onTap: () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(ctx.tr('reset')),
                        content: Text(ctx.tr('resetConfirm')),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: Text(ctx.tr('cancel'))),
                          FilledButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: Text(ctx.tr('resetYes'))),
                        ],
                      ),
                    );
                    if (yes == true) await notifier.resetAll();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}
