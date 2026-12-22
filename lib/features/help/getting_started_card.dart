import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../pooja/family/family_dates_providers.dart';
import '../angan/presentation/angan_providers.dart';
import '../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../circles/presentation/circles_providers.dart';
import '../games/presentation/tara_path_providers.dart';

/// The first steps for someone new, on Today: each ticks itself off when
/// done, and the card goes once all are done or it is hidden.
class GettingStartedCard extends ConsumerStatefulWidget {
  const GettingStartedCard({super.key});

  static const hiddenKey = 'getting_started_hidden';

  /// Off in tests (see test/flutter_test_config.dart) so Today opens as is.
  static bool enabled = true;

  @override
  ConsumerState<GettingStartedCard> createState() => _GettingStartedCardState();
}

class _GettingStartedCardState extends ConsumerState<GettingStartedCard> {
  bool? _hidden;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance()
        .then((p) => p.getBool(GettingStartedCard.hiddenKey) ?? false)
        .catchError((_) => true)
        .then((h) {
          if (mounted) setState(() => _hidden = h);
        });
  }

  Future<void> _hide() async {
    setState(() => _hidden = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(GettingStartedCard.hiddenKey, true);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (!GettingStartedCard.enabled || _hidden != false) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final steps = [
      (
        'birth',
        Icons.person_add_alt_1_rounded,
        l10n.gsBirth,
        ref.watch(birthProfileProvider) != null,
        '/birth-profile?edit=true',
      ),
      (
        'tulsi',
        Icons.spa_rounded,
        l10n.gsTulsi,
        ref.watch(anganProvider).value?.setup ?? false,
        '/angan',
      ),
      (
        'tara',
        Icons.auto_awesome_rounded,
        l10n.gsTara,
        ref.watch(taraPlaysProvider).value?.isNotEmpty ?? false,
        '/tara-path',
      ),
      (
        'family',
        Icons.event_note_rounded,
        l10n.gsFamily,
        ref.watch(familyDatesProvider).value?.isNotEmpty ?? false,
        '/family/date',
      ),
      (
        'circle',
        Icons.groups_rounded,
        l10n.gsCircle,
        ref.watch(myCirclesProvider).value?.isNotEmpty ?? false,
        '/circles',
      ),
    ];
    final done = steps.where((s) => s.$4).length;
    if (done == steps.length) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        key: const ValueKey('gettingStarted'),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: .6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.gsTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        l10n.gsProgress('$done', '${steps.length}'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const ValueKey('gettingStartedHide'),
                  onPressed: _hide,
                  child: Text(l10n.gsHide),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: done / steps.length,
                minHeight: 6,
                backgroundColor: AppColors.outline,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            for (final (id, icon, label, isDone, route) in steps)
              ListTile(
                key: ValueKey('gettingStarted-$id'),
                contentPadding: const EdgeInsets.only(right: 8),
                dense: true,
                leading: Icon(
                  isDone ? Icons.check_circle_rounded : icon,
                  color: isDone ? AppColors.success : AppColors.primary,
                ),
                title: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    decoration: isDone ? TextDecoration.lineThrough : null,
                    color: isDone ? AppColors.textSecondary : null,
                    fontWeight: isDone ? null : FontWeight.w600,
                  ),
                ),
                trailing: isDone
                    ? null
                    : const Icon(Icons.chevron_right_rounded),
                onTap: isDone ? null : () => context.push(route),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('gettingStartedTour'),
                onPressed: () => context.push('/help'),
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: Text(l10n.gsTour),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
