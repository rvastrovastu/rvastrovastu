import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../domain/circle.dart';
import 'circle_labels.dart';
import 'circle_sheets.dart';
import '../../../core/widgets/feature_intro.dart';
import '../../help/feature_intros.dart';
import '../../../core/widgets/home_leading.dart';
import 'circles_providers.dart';

/// Circles: the user's family and friends groups, with today's Tara Path
/// times and this week's points.
class CirclesPage extends ConsumerStatefulWidget {
  const CirclesPage({super.key});

  @override
  ConsumerState<CirclesPage> createState() => _CirclesPageState();
}

class _CirclesPageState extends ConsumerState<CirclesPage> {
  bool _week = false;

  @override
  void initState() {
    super.initState();
    // Fresh boards each visit: someone may have just played.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) refreshCircles(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(circlesMeProvider);
    final circles = ref.watch(myCirclesProvider);
    final circle = ref.watch(selectedCircleProvider);

    return FeatureIntroOnce(
      id: 'circles',
      intro: circlesIntro,
      child: Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(l10n.circYourCircles),
        actions: [
          FeatureIntroButton(intro: circlesIntro(context)),
          if (circle != null)
            IconButton(
              key: const ValueKey('circMembers'),
              tooltip: l10n.circMembers,
              icon: const Icon(Icons.manage_accounts_rounded),
              onPressed: () => showCircleMembers(context, circle),
            ),
          IconButton(
            key: const ValueKey('circRules'),
            tooltip: l10n.circHowDecided,
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => context.push('/circles/rules'),
          ),
        ],
      ),
      body: me == null
          ? const _NeedAccount()
          : circles.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _Problem(onRetry: () => refreshCircles(ref)),
              data: (list) => list.isEmpty
                  ? const _NoCircles()
                  : RefreshIndicator(
                      onRefresh: () async => refreshCircles(ref),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          _CircleChips(circles: list, selected: circle!),
                          const SizedBox(height: 12),
                          const _NotesBanner(),
                          _BoardSwitch(
                            week: _week,
                            onChanged: (week) => setState(() => _week = week),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _week ? l10n.circWeekRule : l10n.circTodayRule,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          if (_week)
                            _WeekBoard(circle: circle)
                          else
                            _DayBoard(circle: circle),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 50,
                            child: FilledButton.icon(
                              key: const ValueKey('circInvite'),
                              onPressed: () => shareCircleInvite(
                                context,
                                circle,
                              ),
                              icon: const Icon(Icons.person_add_alt_1_rounded),
                              label: Text(l10n.circInvite),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  key: const ValueKey('circNew'),
                                  onPressed: () => showCreateCircle(context),
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(l10n.circNewCircle),
                                ),
                              ),
                              Expanded(
                                child: TextButton.icon(
                                  key: const ValueKey('circJoinCode'),
                                  onPressed: () => context.push('/join'),
                                  icon: const Icon(Icons.vpn_key_rounded),
                                  label: Text(l10n.circJoinWithCode),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
    ),
    );
  }
}

class _NeedAccount extends StatelessWidget {
  const _NeedAccount();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Centered(
      icon: Icons.groups_rounded,
      title: l10n.circYourCircles,
      body: l10n.circNeedAccount,
      children: [
        FilledButton(
          key: const ValueKey('circSignIn'),
          onPressed: () => context.push('/auth'),
          child: Text(l10n.circSignIn),
        ),
      ],
    );
  }
}

class _NoCircles extends StatelessWidget {
  const _NoCircles();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Centered(
      icon: Icons.family_restroom_rounded,
      title: l10n.circYourCircles,
      body: l10n.circCardEmpty,
      children: [
        FilledButton.icon(
          key: const ValueKey('circStart'),
          onPressed: () => showCreateCircle(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.circCardStart),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.push('/join'),
          icon: const Icon(Icons.vpn_key_rounded),
          label: Text(l10n.circJoinWithCode),
        ),
      ],
    );
  }
}

class _Problem extends StatelessWidget {
  final VoidCallback onRetry;

  const _Problem({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Centered(
      icon: Icons.cloud_off_rounded,
      title: l10n.circYourCircles,
      body: l10n.circFailed,
      children: [
        OutlinedButton(onPressed: onRetry, child: Text(l10n.circRetry)),
      ],
    );
  }
}

class _Centered extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final List<Widget> children;

  const _Centered({
    required this.icon,
    required this.title,
    required this.body,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, size: 56, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _CircleChips extends ConsumerWidget {
  final List<Circle> circles;
  final Circle selected;

  const _CircleChips({required this.circles, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: circles.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final c = circles[index];
          final on = c.id == selected.id;
          return ChoiceChip(
            key: ValueKey('circChip-${c.id}'),
            selected: on,
            avatar: Icon(c.kind.icon, size: 18, color: c.kind.color),
            label: Text('${c.name} · ${l10n.circleKindName(c.kind)}'),
            onSelected: (_) =>
                ref.read(selectedCircleIdProvider.notifier).select(c.id),
          );
        },
      ),
    );
  }
}

class _BoardSwitch extends StatelessWidget {
  final bool week;
  final ValueChanged<bool> onChanged;

  const _BoardSwitch({required this.week, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<bool>(
      key: const ValueKey('circBoardSwitch'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, label: Text(l10n.circToday)),
        ButtonSegment(value: true, label: Text(l10n.circWeek)),
      ],
      selected: {week},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

/// Blessings and nudges others sent me today.
class _NotesBanner extends ConsumerWidget {
  const _NotesBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notes = ref.watch(circleNotesProvider).value ?? const [];
    if (notes.isEmpty) return const SizedBox.shrink();
    String names(bool blessing) => notes
        .where((n) => n.blessing == blessing)
        .map((n) => n.fromName)
        .toSet()
        .join(', ');
    final blessed = names(true);
    final nudged = names(false);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        key: const ValueKey('circNotes'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (blessed.isNotEmpty) Text(l10n.circBlessedYou(blessed)),
            if (nudged.isNotEmpty) Text(l10n.circNudgedYou(nudged)),
          ],
        ),
      ),
    );
  }
}

const _medals = [Color(0xFFF0B43C), Color(0xFFC9CBDA), Color(0xFFD08A5A)];

class _Row extends StatelessWidget {
  final int rank;
  final String name;
  final String detail;
  final String score;
  final String unit;
  final bool isMe;
  final VoidCallback? onTap;

  const _Row({
    super.key,
    required this.rank,
    required this.name,
    required this.detail,
    required this.score,
    required this.unit,
    required this.isMe,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isMe ? const Color(0xFF2A2560) : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: isMe ? AppColors.primary : AppColors.outline),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    '$rank',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: rank <= 3
                          ? _medals[rank - 1]
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.25),
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      score,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      unit,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _openFriend(BuildContext context, String userId, String name) {
  context.push(
    Uri(
      path: '/circles/friend/$userId',
      queryParameters: {'name': name},
    ).toString(),
  );
}

class _DayBoard extends ConsumerWidget {
  final Circle circle;

  const _DayBoard({required this.circle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(circleDayBoardProvider(circle.id));
    final members = ref.watch(circleMembersProvider(circle.id)).value;
    return board.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Text(l10n.circFailed),
      data: (rows) {
        final played = {for (final r in rows) r.userId};
        final waiting = [
          for (final m in members ?? const <CircleMember>[])
            if (!played.contains(m.userId) && !m.hidden) m,
        ];
        final iHavePlayed = rows.any((r) => r.isMe);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.circNobodyYet),
              ),
            for (final (i, r) in rows.indexed)
              _Row(
                key: ValueKey('circDay-${r.userId}'),
                rank: i + 1,
                name: r.isMe ? l10n.circYou(r.name) : r.name,
                detail: r.hints == 0
                    ? l10n.circTimeDetail(circleTime(r.seconds))
                    : l10n.circTimeHints(
                        circleTime(r.seconds),
                        '${r.hints}',
                      ),
                score: circleTime(r.score),
                unit: l10n.circTimeUnit,
                isMe: r.isMe,
                onTap: r.isMe ? null : () => _openFriend(context, r.userId, r.name),
              ),
            if (!iHavePlayed) ...[
              const SizedBox(height: 4),
              OutlinedButton.icon(
                key: const ValueKey('circPlay'),
                onPressed: () => context.push('/tara-path'),
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(l10n.circPlayNow),
              ),
            ],
            if (waiting.any((m) => !m.isMe)) ...[
              const SizedBox(height: 12),
              Text(
                l10n.circYetToPlay,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              for (final m in waiting)
                if (!m.isMe) _Waiting(member: m),
            ],
          ],
        );
      },
    );
  }
}

class _Waiting extends ConsumerStatefulWidget {
  final CircleMember member;

  const _Waiting({required this.member});

  @override
  ConsumerState<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends ConsumerState<_Waiting> {
  bool _nudged = false;

  Future<void> _nudge() async {
    final today = ref.read(loopTodayProvider);
    setState(() => _nudged = true);
    try {
      await ref
          .read(circlesRepositoryProvider)
          .nudge(widget.member.userId, today);
    } catch (_) {
      // Shown as nudged either way; one try a day.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = widget.member;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        key: ValueKey('circWaiting-${m.userId}'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.outline),
        ),
        leading: CircleAvatar(child: Text(m.name.characters.first)),
        title: Text(m.name),
        onTap: () => _openFriend(context, m.userId, m.name),
        trailing: OutlinedButton(
          key: ValueKey('circNudge-${m.userId}'),
          onPressed: _nudged ? null : _nudge,
          child: Text(_nudged ? l10n.circNudged : l10n.circNudge),
        ),
      ),
    );
  }
}

class _WeekBoard extends ConsumerWidget {
  final Circle circle;

  const _WeekBoard({required this.circle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(circleWeekBoardProvider(circle.id))
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Text(l10n.circFailed),
          data: (rows) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, r) in rows.indexed)
                _Row(
                  key: ValueKey('circWeek-${r.userId}'),
                  rank: i + 1,
                  name: r.isMe ? l10n.circYou(r.name) : r.name,
                  detail: l10n.circWeekDetail(
                    '${r.playedDays}',
                    '${r.purnaDays}',
                  ),
                  score: '${r.points}',
                  unit: l10n.circPointsUnit,
                  isMe: r.isMe,
                  onTap: r.isMe
                      ? null
                      : () => _openFriend(context, r.userId, r.name),
                ),
            ],
          ),
        );
  }
}
