import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../features/birth_profile/data/models/birth_profile_model.dart';
import '../../features/birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../features/festivals/month/hindu_month.dart';
import '../../features/panchang/presentation/utils/panchang_localization.dart';
import '../../l10n/app_localizations.dart';
import '../pooja_text.dart';
import 'family_date.dart';
import '../../core/widgets/feature_intro.dart';
import '../../features/help/feature_intros.dart';
import '../../core/widgets/home_leading.dart';
import 'family_dates_providers.dart';

/// The Family tab: the people poojas are done for (names and gotra for the
/// sankalp) and the dates the family keeps, with each one's next day. The
/// main app keeps its people as birth profiles, so it shows only the dates.
class FamilyPage extends ConsumerWidget {
  final bool showMembers;

  const FamilyPage({super.key, this.showMembers = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final members = ref.watch(birthProfilesProvider);
    final upcoming = ref.watch(upcomingFamilyDatesProvider);

    return FeatureIntroOnce(
      id: 'family',
      intro: familyIntro,
      child: Scaffold(
      appBar: AppBar(
        // The main app's /family can be opened from a link.
        leading: showMembers ? null : homeLeading(context),
        title: Text(showMembers ? t.familyTitle : t.dates),
        actions: [FeatureIntroButton(intro: familyIntro(context))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (showMembers) ..._members(context, t, theme, members),
          _Header(
            // The app bar already says "Family dates" without members.
            title: showMembers ? t.dates : t.familyDatesHint,
            action: t.addDate,
            onAction: () => context.push('/family/date'),
          ),
          upcoming.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => _Empty(text: t.noDates),
            data: (list) => list.isEmpty
                ? _Empty(text: t.noDates)
                : Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, u) in list.indexed) ...[
                          if (i > 0) const Divider(height: 1),
                          FamilyDateTile(item: u),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    ),
    );
  }

  List<Widget> _members(
    BuildContext context,
    PoojaText t,
    ThemeData theme,
    List<BirthProfileModel> members,
  ) => [
    _Header(
      title: t.members,
      action: t.addMember,
      onAction: () => context.push('/family/member'),
    ),
    Text(t.sankalpNote, style: theme.textTheme.bodySmall),
    const SizedBox(height: 8),
    if (members.isEmpty)
      _Empty(text: t.noMembers)
    else
      Card(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, m) in members.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _MemberTile(member: m),
            ],
          ],
        ),
      ),
    const SizedBox(height: 24),
  ];
}

class _Header extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;

  const _Header({
    required this.title,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      TextButton.icon(
        onPressed: onAction,
        icon: const Icon(Icons.add_rounded),
        label: Text(action),
      ),
    ],
  );
}

class _Empty extends StatelessWidget {
  final String text;

  const _Empty({required this.text});

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    ),
  );
}

class _MemberTile extends ConsumerWidget {
  final BirthProfileModel member;

  const _MemberTile({required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final gotra = member.gotraOrNull;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.surfaceLight,
        child: Text(
          member.name.isEmpty ? '?' : member.name.characters.first,
          style: const TextStyle(color: AppColors.primary),
        ),
      ),
      title: Text(member.name),
      subtitle: Text([t.relationName(member.relationship), ?gotra].join(' · ')),
      trailing: PopupMenuButton<String>(
        onSelected: (choice) async {
          if (choice == 'edit') {
            context.push('/family/member?id=${member.id}');
            return;
          }
          final ok = await _confirmDelete(context, t, member.name);
          if (ok) {
            await ref
                .read(birthProfilesProvider.notifier)
                .deleteProfile(member.id);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(t.edit)),
          PopupMenuItem(value: 'delete', child: Text(t.delete)),
        ],
      ),
    );
  }
}

Future<bool> _confirmDelete(
  BuildContext context,
  PoojaText t,
  String name,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteQuestion(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.delete),
          ),
        ],
      ),
    ) ??
    false;

/// How a family date is kept, e.g. "Pausha · Shukla Dwadashi" or "3 Feb".
String familyDateRule(AppLocalizations l10n, FamilyDate d) {
  if (d.byTithi) {
    return '${l10n.hinduMonthName(d.month!.name)} · '
        '${localizedTithi(l10n, tithiCanonicalName(d.tithi!))}';
  }
  final date = d.date;
  if (date == null) return '';
  return d.kind == FamilyDateKind.samskara
      ? DateFormat.yMMMd(l10n.localeName).format(date)
      : DateFormat.MMMd(l10n.localeName).format(date);
}

/// One family date with its next day; also used on Today.
class FamilyDateTile extends ConsumerWidget {
  final UpcomingFamilyDate item;
  final bool compact;

  const FamilyDateTile({super.key, required this.item, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final d = item.entry;
    final next = item.next;
    final when = next == null
        ? t.dateUnknown
        : t.nextOn(DateFormat.yMMMEd(l10n.localeName).format(next));
    final icon = switch (d.kind) {
      FamilyDateKind.shraddh => Icons.local_florist_outlined,
      FamilyDateKind.birthday => Icons.cake_outlined,
      FamilyDateKind.anniversary => Icons.favorite_outline,
      FamilyDateKind.samskara => Icons.child_care_outlined,
      FamilyDateKind.other => Icons.event_outlined,
    };
    final rule = familyDateRule(l10n, d);

    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text('${d.person} · ${t.kindName(d.kind.name)}'),
      subtitle: Text(compact ? when : [rule, when].join('\n')),
      isThreeLine: !compact,
      onTap: compact ? () => context.go('/family') : null,
      trailing: compact
          ? null
          : IconButton(
              tooltip: t.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final ok = await _confirmDelete(context, t, d.person);
                if (ok) {
                  await ref.read(familyDatesProvider.notifier).remove(d.id);
                }
              },
            ),
    );
  }
}
