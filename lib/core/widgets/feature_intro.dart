import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// A short "How it works" for one feature: a few steps and the questions
/// people ask first. Shown once, the first time the feature opens
/// ([FeatureIntroOnce]), and any time from a "?" in its app bar
/// ([FeatureIntroButton]).
class FeatureIntro {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final List<String> steps;
  final List<(String, String)> faqs;

  const FeatureIntro({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.steps,
    this.faqs = const [],
  });
}

String _seenKey(String id) => 'intro_seen_$id';

/// Whether [id]'s intro has been shown on this device.
Future<bool> featureIntroSeen(String id) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seenKey(id)) ?? false;
  } catch (_) {
    return true;
  }
}

Future<void> markFeatureIntroSeen(String id) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenKey(id), true);
  } catch (_) {}
}

/// Opens [intro] as a sheet.
Future<void> showFeatureIntro(BuildContext context, FeatureIntro intro) {
  markFeatureIntroSeen(intro.id);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .72,
      minChildSize: .4,
      maxChildSize: .95,
      builder: (context, scroll) => FeatureIntroView(
        intro: intro,
        controller: scroll,
      ),
    ),
  );
}

/// The intro's content: a heading, numbered steps, then the questions.
class FeatureIntroView extends StatelessWidget {
  final FeatureIntro intro;
  final ScrollController? controller;

  const FeatureIntroView({super.key, required this.intro, this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      key: ValueKey('featureIntro-${intro.id}'),
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: intro.color.withValues(alpha: .18),
              child: Icon(intro.icon, color: intro.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                intro.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.introHowItWorks.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: .6,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < intro.steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: intro.color,
                  child: Text(
                    '${i + 1}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.background,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    intro.steps[i],
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        if (intro.faqs.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l10n.introQuestions.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: .6,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final (q, a) in intro.faqs)
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 10),
                expandedAlignment: Alignment.centerLeft,
                title: Text(
                  q,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                children: [Text(a, style: theme.textTheme.bodyMedium)],
              ),
            ),
        ],
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('featureIntroDone'),
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(l10n.introGotIt),
        ),
      ],
    );
  }
}

/// A "?" that opens [intro]; for an app bar.
class FeatureIntroButton extends StatelessWidget {
  final FeatureIntro intro;

  const FeatureIntroButton({super.key, required this.intro});

  @override
  Widget build(BuildContext context) => IconButton(
    key: ValueKey('featureIntroButton-${intro.id}'),
    tooltip: AppLocalizations.of(context).introHelpTooltip,
    icon: const Icon(Icons.help_outline_rounded),
    onPressed: () => showFeatureIntro(context, intro),
  );
}

/// Shows an intro the first time [child] appears on this device. [show]
/// opens it (by default [showFeatureIntro] with [intro]).
class FeatureIntroOnce extends StatefulWidget {
  final String id;
  final FeatureIntro Function(BuildContext context)? intro;
  final Future<void> Function(BuildContext context)? show;
  final Widget child;

  const FeatureIntroOnce({
    super.key,
    required this.id,
    required this.child,
    this.intro,
    this.show,
  }) : assert(intro != null || show != null);

  /// Off in tests (see test/flutter_test_config.dart) so screens open as is.
  static bool autoShow = true;

  @override
  State<FeatureIntroOnce> createState() => _FeatureIntroOnceState();
}

class _FeatureIntroOnceState extends State<FeatureIntroOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!FeatureIntroOnce.autoShow) return;
      if (await featureIntroSeen(widget.id) || !mounted) return;
      await markFeatureIntroSeen(widget.id);
      if (!mounted) return;
      final show = widget.show;
      if (show != null) {
        await show(context);
      } else {
        await showFeatureIntro(context, widget.intro!(context));
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
