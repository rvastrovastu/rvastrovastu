import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/svg_lite/svg_lite.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../angan/domain/angan.dart';
import '../../angan/presentation/angan_card.dart';
import '../../angan/presentation/angan_providers.dart';
import '../../angan/presentation/scene/angan_scene.dart';
import '../../angan/presentation/scene/angan_scene_input.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../domain/circle.dart';
import 'circle_labels.dart';
import 'circles_providers.dart';

final _myBlessingsProvider =
    FutureProvider.family<({int total, bool today}), String>((ref, userId) {
      final today = ref.watch(loopTodayProvider);
      return ref
          .watch(circlesRepositoryProvider)
          .myBlessingsTo(userId, today);
    });

/// A circle friend: their Tulsi Angan, a daily blessing, and comparing
/// charts (Moon sign and nakshatra only, both must agree).
class FriendPage extends ConsumerWidget {
  final String userId;
  final String name;

  const FriendPage({super.key, required this.userId, required this.name});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _FriendAngan(userId: userId, name: name),
          const SizedBox(height: 20),
          Text(
            l10n.circCompare,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          _Compare(userId: userId, name: name),
        ],
      ),
    );
  }
}

class _FriendAngan extends ConsumerStatefulWidget {
  final String userId;
  final String name;

  const _FriendAngan({required this.userId, required this.name});

  @override
  ConsumerState<_FriendAngan> createState() => _FriendAnganState();
}

class _FriendAnganState extends ConsumerState<_FriendAngan> {
  bool _sending = false;
  bool _justSent = false;

  Future<void> _bless() async {
    setState(() => _sending = true);
    try {
      await ref
          .read(circlesRepositoryProvider)
          .bless(widget.userId, ref.read(loopTodayProvider));
      _justSent = true;
      ref.invalidate(_myBlessingsProvider(widget.userId));
    } catch (_) {
      // Leave the button as it was; they can try again.
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(loopTodayProvider);
    final raw = ref.watch(friendAnganProvider(widget.userId));
    final mine = ref.watch(_myBlessingsProvider(widget.userId)).value;
    final blessedToday = _justSent || (mine?.today ?? false);

    return raw.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Text(l10n.circFailed),
      data: (json) {
        final angan = json == null ? null : AnganState.fromJson(json);
        if (angan == null || !angan.setup) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.circNoAngan(widget.name)),
          );
        }
        final sky =
            ref.watch(anganSkyProvider(today)).value ?? approximateSky(today);
        final svg = anganSceneSvg(
          anganSceneInput(
            state: angan,
            today: today,
            sky: sky,
            morning: ref.watch(anganMorningProvider),
            l10n: l10n,
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: AspectRatio(
                aspectRatio: 1.44,
                child: SvgLiteView(
                  key: const ValueKey('circFriendScene'),
                  svg: cropScene(svg, anganCardViewBox),
                  animate: false,
                  semanticLabel: l10n.circVisitAngan(widget.name),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Stat(value: '${angan.sadhana}', label: l10n.circDaysSadhana),
                const SizedBox(width: 8),
                _Stat(
                  value: '${angan.actsDoneOn(today)} / 3',
                  label: l10n.circActsToday,
                ),
                const SizedBox(width: 8),
                _Stat(
                  value: '${mine?.total ?? 0}',
                  label: l10n.circYourBlessings,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (blessedToday && _justSent)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.circBlessSent(widget.name),
                  key: const ValueKey('circBlessSent'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                key: const ValueKey('circBless'),
                onPressed: blessedToday || _sending ? null : _bless,
                icon: const Icon(Icons.volunteer_activism_rounded),
                label: Text(
                  blessedToday
                      ? l10n.circBlessed
                      : l10n.circBless(widget.name),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.circBlessNote,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Compare extends ConsumerStatefulWidget {
  final String userId;
  final String name;

  const _Compare({required this.userId, required this.name});

  @override
  ConsumerState<_Compare> createState() => _CompareState();
}

class _CompareState extends ConsumerState<_Compare> {
  bool _busy = false;

  Future<void> _share(({int rashi, int nakshatra}) moon) async {
    setState(() => _busy = true);
    try {
      await ref
          .read(circlesRepositoryProvider)
          .shareChart(widget.userId, moon.rashi, moon.nakshatra);
      ref.invalidate(chartSharesProvider);
    } catch (_) {
      // The button stays; they can try again.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unshare() async {
    await ref.read(circlesRepositoryProvider).unshareChart(widget.userId);
    ref.invalidate(chartSharesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = ref.watch(circlesMeProvider);
    final shares = ref.watch(chartSharesProvider).value ?? const [];
    final moon = ref.watch(myMoonProvider).value;
    MoonShare? find(String owner, String viewer) => shares
        .where((s) => s.owner == owner && s.viewer == viewer)
        .firstOrNull;
    final mine = me == null ? null : find(me, widget.userId);
    final theirs = me == null ? null : find(widget.userId, me);
    final note = Text(
      l10n.circCompareNote,
      style: theme.textTheme.bodySmall?.copyWith(
        color: AppColors.textSecondary,
      ),
    );

    if (moon == null) return Text(l10n.circNeedChart);

    if (mine == null && theirs == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          note,
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('circCompareAsk'),
            onPressed: _busy ? null : () => _share(moon),
            icon: const Icon(Icons.compare_arrows_rounded),
            label: Text(l10n.circCompareAsk(widget.name)),
          ),
        ],
      );
    }
    if (theirs == null) {
      return Text(
        l10n.circCompareWaiting(widget.name),
        key: const ValueKey('circCompareWaiting'),
      );
    }
    if (mine == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.circCompareAsked(widget.name)),
          const SizedBox(height: 6),
          note,
          const SizedBox(height: 10),
          FilledButton(
            key: const ValueKey('circCompareYes'),
            onPressed: _busy ? null : () => _share(moon),
            child: Text(l10n.circCompareYes),
          ),
        ],
      );
    }

    final a = (rashi: moon.rashi, nakshatra: moon.nakshatra);
    final b = (rashi: theirs.rashi, nakshatra: theirs.nakshatra);
    final match = friendshipMatch(a, b);
    final question = l10n.circShagunQuestion(
      '${l10n.moonSignName(a.rashi)} (${l10n.moonNakshatraName(a.nakshatra)})',
      '${l10n.moonSignName(b.rashi)} (${l10n.moonNakshatraName(b.nakshatra)})',
    );
    Widget moonCard(String who, int rashi, int nak) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(who, style: theme.textTheme.bodySmall),
            Text(
              l10n.circMoonSign(l10n.moonSignName(rashi)),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              l10n.moonNakshatraName(nak),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.primaryLight,
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      key: const ValueKey('circMatch'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF241E5C),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF6B5A2E)),
          ),
          child: Column(
            children: [
              Text(
                l10n.circMatchTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.primaryLight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                l10n.circMatchScore('${match.score}'),
                key: const ValueKey('circMatchScore'),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                l10n.matchLabel(match.score),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            moonCard(l10n.circMe, a.rashi, a.nakshatra),
            const SizedBox(width: 8),
            moonCard(widget.name, b.rashi, b.nakshatra),
          ],
        ),
        const SizedBox(height: 10),
        Text(l10n.matchSignsLine(match.signsApart)),
        const SizedBox(height: 6),
        Text(l10n.matchTaraLine(match.tara)),
        const SizedBox(height: 6),
        Text(
          l10n.circMatchBasis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          key: const ValueKey('circAskShagun'),
          onPressed: () => context.push(
            Uri(
              path: '/ask',
              queryParameters: {'guide': 'shagun', 'q': question},
            ).toString(),
          ),
          icon: const Icon(Icons.favorite_rounded),
          label: Text(l10n.circAskShagun),
        ),
        TextButton(
          onPressed: () => context.push('/compatibility'),
          child: Text(l10n.circMarriageHint),
        ),
        TextButton(
          key: const ValueKey('circUnshare'),
          onPressed: _unshare,
          child: Text(l10n.circStopSharing),
        ),
      ],
    );
  }
}
