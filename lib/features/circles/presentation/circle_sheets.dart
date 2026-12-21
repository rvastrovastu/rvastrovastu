import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../angan/presentation/angan_providers.dart';
import '../data/circles_repository.dart';
import '../domain/circle.dart';
import 'circle_labels.dart';
import 'circles_providers.dart';

String circleProblemText(AppLocalizations l10n, Object error) {
  final problem = error is CircleException ? error.problem : null;
  return switch (problem) {
    CircleProblem.accountNeeded => l10n.circNeedAccount,
    CircleProblem.noSuchCircle => l10n.circNoSuchCircle,
    CircleProblem.full => l10n.circFull,
    CircleProblem.tooMany => l10n.circTooMany,
    _ => l10n.circFailed,
  };
}

/// The name to suggest for me in a circle: my Tulsi Angan name, if any.
String _suggestedName(WidgetRef ref) =>
    ref.read(anganProvider).value?.name.trim() ?? '';

/// Shares a circle's invite: a WhatsApp-ready message with code and link.
Future<void> shareCircleInvite(BuildContext context, Circle circle) async {
  final l10n = AppLocalizations.of(context);
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  final text = l10n.circInviteMessage(
    l10n.circleKindName(circle.kind),
    circle.name,
    circle.inviteCode,
    circleInviteLink(circle.inviteCode),
  );
  await SharePlus.instance.share(
    ShareParams(text: text, subject: circle.name, sharePositionOrigin: origin),
  );
}

/// Makes a new circle: its name, what it's called (Parivaar, Mandali or
/// Circle) and my name in it; then offers to share the invite.
Future<void> showCreateCircle(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _CreateCircle(),
  );
}

class _CreateCircle extends ConsumerStatefulWidget {
  const _CreateCircle();

  @override
  ConsumerState<_CreateCircle> createState() => _CreateCircleState();
}

class _CreateCircleState extends ConsumerState<_CreateCircle> {
  final _name = TextEditingController();
  late final _me = TextEditingController(text: _suggestedName(ref));
  CircleKind _kind = CircleKind.parivaar;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _me.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final me = _me.text.trim();
    if (name.isEmpty || me.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final circle = await ref
          .read(circlesRepositoryProvider)
          .create(name, _kind, me);
      refreshCircles(ref);
      ref.read(selectedCircleIdProvider.notifier).select(circle.id);
      if (!mounted) return;
      final navigator = Navigator.of(context);
      await shareCircleInvite(context, circle);
      navigator.pop();
    } catch (error) {
      setState(() => _error = circleProblemText(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.circCardStart,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.circWhatCalled, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          for (final kind in CircleKind.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _KindTile(
                kind: kind,
                selected: kind == _kind,
                onTap: () => setState(() => _kind = kind),
              ),
            ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('circNameField'),
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.circNameLabel),
          ),
          TextField(
            key: const ValueKey('circMyNameField'),
            controller: _me,
            maxLength: 30,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.circMyNameLabel),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_error!, style: const TextStyle(color: AppColors.error)),
            ),
          const SizedBox(height: 4),
          SizedBox(
            height: 50,
            child: FilledButton(
              key: const ValueKey('circCreate'),
              onPressed: _busy ? null : _create,
              child: Text(l10n.circCreate),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.circInviteNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _KindTile extends StatelessWidget {
  final CircleKind kind;
  final bool selected;
  final VoidCallback onTap;

  const _KindTile({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: selected
          ? kind.color.withValues(alpha: 0.14)
          : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? kind.color : AppColors.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        key: ValueKey('circKind-${kind.name}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(kind.icon, color: kind.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.circleKindName(kind),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      l10n.circleKindHint(kind),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle_rounded, color: kind.color),
            ],
          ),
        ),
      ),
    );
  }
}

/// The members of a circle: the owner can remove people; anyone can hide
/// from the leaderboards or leave (the owner leaving closes the circle).
Future<void> showCircleMembers(BuildContext context, Circle circle) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _Members(circle: circle),
  );
}

class _Members extends ConsumerWidget {
  final Circle circle;

  const _Members({required this.circle});

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(
          circle.isOwner
              ? l10n.circCloseConfirm(circle.name)
              : l10n.circLeaveConfirm(circle.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.circCancel),
          ),
          FilledButton(
            key: const ValueKey('circLeaveYes'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(circle.isOwner ? l10n.circClose : l10n.circLeave),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(circlesRepositoryProvider).leave(circle.id);
    ref.read(selectedCircleIdProvider.notifier).select(null);
    refreshCircles(ref);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final members = ref.watch(circleMembersProvider(circle.id)).value ?? [];
    final meHidden = members.any((m) => m.isMe && m.hidden);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(
          '${circle.name} · ${l10n.circleKindName(circle.kind)}',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: Text(l10n.circCodeIs(circle.inviteCode))),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: circle.inviteCode));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.circCodeCopied)),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l10n.circCopyCode),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final m in members)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text(m.name.characters.first)),
            title: Text(m.isMe ? l10n.circYou(m.name) : m.name),
            trailing: circle.isOwner && !m.isMe
                ? TextButton(
                    key: ValueKey('circRemove-${m.userId}'),
                    onPressed: () async {
                      await ref
                          .read(circlesRepositoryProvider)
                          .remove(circle.id, m.userId);
                      refreshCircles(ref);
                    },
                    child: Text(l10n.circRemove),
                  )
                : null,
          ),
        const Divider(height: 24),
        SwitchListTile(
          key: const ValueKey('circHide'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.circHideMe),
          value: meHidden,
          onChanged: (hide) async {
            await ref.read(circlesRepositoryProvider).setHidden(hide);
            refreshCircles(ref);
          },
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const ValueKey('circLeave'),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
          onPressed: () => _leave(context, ref),
          child: Text(circle.isOwner ? l10n.circClose : l10n.circLeave),
        ),
      ],
    );
  }
}

/// Join a circle by its invite code (also opened by the invite link).
class JoinCirclePage extends ConsumerStatefulWidget {
  final String? code;

  const JoinCirclePage({super.key, this.code});

  @override
  ConsumerState<JoinCirclePage> createState() => _JoinCirclePageState();
}

class _JoinCirclePageState extends ConsumerState<JoinCirclePage> {
  late final _code = TextEditingController(text: widget.code ?? '');
  late final _me = TextEditingController(text: _suggestedName(ref));
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _me.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final l10n = AppLocalizations.of(context);
    final code = _code.text.trim().toUpperCase();
    final me = _me.text.trim();
    if (code.length != 6 || me.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final circle = await ref.read(circlesRepositoryProvider).join(code, me);
      refreshCircles(ref);
      ref.read(selectedCircleIdProvider.notifier).select(circle.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.circJoined(circle.name))));
      context.go('/circles');
    } catch (error) {
      setState(() => _error = circleProblemText(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final signedIn = ref.watch(circlesMeProvider) != null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.circJoinTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.groups_rounded, size: 56, color: AppColors.primary),
          const SizedBox(height: 16),
          if (!signedIn) ...[
            Text(l10n.circNeedAccount, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.push('/auth'),
              child: Text(l10n.circSignIn),
            ),
          ] else ...[
            TextField(
              key: const ValueKey('circCodeField'),
              controller: _code,
              maxLength: 6,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l10n.circCodeLabel),
            ),
            TextField(
              key: const ValueKey('circJoinName'),
              controller: _me,
              maxLength: 30,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.circMyNameLabel),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  key: const ValueKey('circJoinError'),
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                l10n.circJoinShared,
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: FilledButton(
                key: const ValueKey('circJoinButton'),
                onPressed: _busy ? null : _join,
                child: Text(l10n.circJoin),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// How both leaderboards are decided, what others see, and hiding.
class CircleRulesPage extends ConsumerWidget {
  const CircleRulesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget section(String title, List<Widget> children, {Color? color}) =>
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color ?? AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.primaryLight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        );
    Widget rule(String what, String points) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(child: Text(what)),
            const SizedBox(width: 8),
            Text(
              points,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.circHowDecided)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          section(l10n.circRulesTodayTitle, [
            Text(l10n.circRulesTodayBody),
            const SizedBox(height: 6),
            Text(l10n.circRulesTodayNote, style: muted),
          ]),
          section(l10n.circRulesWeekTitle, [
            Text(l10n.circRulesWeekBody),
            const SizedBox(height: 10),
            rule(l10n.circRuleFinish, '+10'),
            rule(l10n.circRulePurna, '+5'),
            rule(l10n.circRulePodium, '+5 / 3 / 2'),
            rule(l10n.circRuleAllWeek, '+15'),
            Text(l10n.circRulesTie, style: muted),
          ]),
          section(
            l10n.circRulesSpeedTitle,
            [Text(l10n.circRulesSpeedBody)],
            color: const Color(0xFF241E5C),
          ),
          section(l10n.circSeesTitle, [Text(l10n.circSeesBody)]),
        ],
      ),
    );
  }
}
