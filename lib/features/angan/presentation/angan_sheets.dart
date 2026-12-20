import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/svg_lite/svg_lite.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/moon_phase_disc.dart' show tithiNames;
import '../../../l10n/app_localizations.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../../daily_loop/presentation/widgets/family_day_card.dart';
import '../../panchang/presentation/utils/panchang_localization.dart';
import '../domain/angan.dart';
import 'angan_labels.dart';
import 'angan_providers.dart';
import 'scene/angan_scene.dart';
import 'scene/angan_scene_input.dart';

String anganLineText(AppLocalizations l10n, String focus, int index) {
  final n = 'n$index';
  return switch (focus) {
    'career' => l10n.anganLineCareer(n),
    'love' => l10n.anganLineLove(n),
    'studies' => l10n.anganLineStudies(n),
    'devotion' => l10n.anganLineDevotion(n),
    'health' => l10n.anganLineHealth(n),
    _ => l10n.anganLineFamily(n),
  };
}

Widget _sheetFrame(BuildContext context, List<Widget> children) {
  return SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// Today's line. Returns true when the user waters the plant.
Future<bool?> showAnganLine(BuildContext context, WidgetRef ref, AnganSky sky) {
  final angan = ref.read(anganProvider).value ?? const AnganState();
  final today = ref.read(loopTodayProvider);
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final pick = pickLine(angan.focus, today, sky.nakshatra);
      final nakKey = nakshatraKey(sky.nakshatra);
      final name = angan.displayName(l10n.anganPlantName(angan.plant));
      return _sheetFrame(context, [
        Text(
          DateFormat.MMMMEEEEd(l10n.localeName).format(today),
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.anganLineTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${localizedTithi(l10n, tithiNames[sky.tithiIndex])} · ${l10n.anganSignMoon(l10n.nakshatraName(nakKey), l10n.anganNakQuality(nakKey))}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '“${anganLineText(l10n, pick.focus, pick.index)}”',
          key: const ValueKey('anganLineText'),
          style: theme.textTheme.titleLarge?.copyWith(
            fontFamily: 'serif',
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.anganLineFor(l10n.anganFocusName(pick.focus)),
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const ValueKey('anganWater'),
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.water_drop_rounded),
          label: Text(l10n.anganWater(name)),
        ),
      ]);
    },
  );
}

/// The prasad box: tap to open; shows and keeps what's inside.
Future<void> showAnganPrasad(
  BuildContext context,
  WidgetRef ref,
  PrasadKind kind,
  int nakshatra,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (context) => _PrasadSheet(kind: kind, nakshatra: nakshatra),
  );
}

class _PrasadSheet extends ConsumerStatefulWidget {
  final PrasadKind kind;
  final int nakshatra;
  const _PrasadSheet({required this.kind, required this.nakshatra});

  @override
  ConsumerState<_PrasadSheet> createState() => _PrasadSheetState();
}

class _PrasadSheetState extends ConsumerState<_PrasadSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  AnganReward? _reward;
  bool _opening = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_opening || _reward != null) return;
    setState(() => _opening = true);
    HapticFeedback.mediumImpact();
    await _shake.forward(from: 0);
    final reward = await ref
        .read(anganProvider.notifier)
        .openPrasad(widget.kind, widget.nakshatra);
    if (!mounted) return;
    if (reward == null) {
      Navigator.of(context).pop();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _reward = reward);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final angan = ref.watch(anganProvider).value ?? const AnganState();
    final name = angan.displayName(l10n.anganPlantName(angan.plant));
    final reward = _reward;
    return _sheetFrame(context, [
      Text(
        widget.kind == PrasadKind.welcome
            ? l10n.anganWelcomeTitle
            : l10n.anganPrasadTitle,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        widget.kind == PrasadKind.welcome
            ? l10n.anganWelcomeSub(name)
            : l10n.anganTapBox,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(height: 18),
      if (reward == null)
        Center(
          child: GestureDetector(
            key: const ValueKey('anganPrasadBox'),
            onTap: _open,
            child: AnimatedBuilder(
              animation: _shake,
              builder: (context, child) => Transform.rotate(
                angle: math.sin(_shake.value * math.pi * 5) *
                    0.1 *
                    (1 - _shake.value),
                child: child,
              ),
              child: const _GiftBox(),
            ),
          ),
        )
      else
        _RewardView(reward: reward, angan: angan),
      const SizedBox(height: 18),
      if (reward != null) ...[
        FilledButton(
          key: const ValueKey('anganLovely'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.anganLovely),
        ),
        // The day's acts are complete: straight back to Today.
        if (widget.kind == PrasadKind.purna) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('anganPrasadHome'),
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              router.go('/home');
            },
            icon: const Icon(Icons.home_rounded, size: 18),
            label: Text(l10n.anganBackHome),
          ),
        ],
      ],
    ]);
  }
}

class _GiftBox extends StatelessWidget {
  const _GiftBox();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 136,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 32,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFD23A50), Color(0xFF8F1F33)],
                ),
              ),
            ),
          ),
          Positioned(
            left: -6,
            right: -6,
            top: 4,
            height: 34,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFE2445A), Color(0xFFB52C42)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 66,
            width: 18,
            top: 4,
            bottom: 0,
            child: Container(color: AppColors.primary),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: -22,
            child: Center(child: Text('🎀', style: TextStyle(fontSize: 36))),
          ),
        ],
      ),
    );
  }
}

class _RewardView extends StatelessWidget {
  final AnganReward reward;
  final AnganState angan;
  const _RewardView({required this.reward, required this.angan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: switch (reward) {
        CardReward(:final nakshatra, :final gold) => Column(
          children: [
            Container(
              width: 200,
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary, width: 2),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gold
                      ? const [Color(0xFFFBE3A0), Color(0xFFC08A2A)]
                      : const [Color(0xFF2D3F86), Color(0xFF121C42)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    gold
                        ? '${l10n.anganGold} · ${l10n.anganCardLabel(nakshatra + 1)}'
                        : l10n.anganCardLabel(nakshatra + 1),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: gold ? AppColors.onPrimary : AppColors.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '✦',
                    style: TextStyle(
                      fontSize: 34,
                      color: gold ? AppColors.onPrimary : AppColors.primaryLight,
                    ),
                  ),
                  Text(
                    l10n.nakshatraName(nakshatraKey(nakshatra)),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontFamily: 'serif',
                      color: gold ? AppColors.onPrimary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.anganNakQuality(nakshatraKey(nakshatra)),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: gold ? AppColors.onPrimary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              (angan.cards[nakshatra] ?? 0) > 1
                  ? l10n.anganDupCard
                  : l10n.anganNewCard(angan.cards.length),
              textAlign: TextAlign.center,
              style: body,
            ),
          ],
        ),
        DecorReward(:final id) => Column(
          children: [
            Text(anganDecorEmoji(id), style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 6),
            Text(l10n.anganDecorName(id), style: theme.textTheme.titleMedium),
            Text(l10n.anganDecorAdded, style: body),
          ],
        ),
        VisitorReward(:final id) => Column(
          children: [
            Text(anganVisitorEmoji(id), style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 6),
            Text(l10n.anganVisitorTitle, style: theme.textTheme.titleMedium),
            Text(
              '${l10n.anganVisitorMsg(id)}. ${l10n.anganVisitorSub}',
              textAlign: TextAlign.center,
              style: body,
            ),
          ],
        ),
        BlessingReward(:final index) => Column(
          children: [
            const Text('🙏', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 8),
            Text(
              '“${l10n.anganBlessing('b$index')}”',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(fontFamily: 'serif'),
            ),
            const SizedBox(height: 4),
            Text(l10n.anganBlessingTitle, style: body),
          ],
        ),
      },
    );
  }
}

/// A milestone reached today.
Future<void> showAnganMilestone(
  BuildContext context,
  int milestone,
  WidgetRef ref,
) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final angan = ref.read(anganProvider).value ?? const AnganState();
      final name = angan.displayName(l10n.anganPlantName(angan.plant));
      final key = 'm$milestone';
      final text = l10n.anganMilestoneText(key, name);
      return AlertDialog(
        backgroundColor: AppColors.surface,
        title: Column(
          children: [
            Text(
              switch (milestone) {
                108 => '🏆',
                40 => '🌸',
                21 => '🏺',
                _ => '🌱',
              },
              style: const TextStyle(fontSize: 54),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.anganMilestoneTitle(milestone, l10n.anganMilestoneName(key)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(fontFamily: 'serif'),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Builder(
            builder: (buttonContext) => TextButton(
              onPressed: () => FamilyDayCard.shareFamilyDay(
                buttonContext,
                '🌿 $text\n$anganShareLink',
              ),
              child: Text(l10n.anganShareFamily),
            ),
          ),
          FilledButton(
            key: const ValueKey('anganSeePlant'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.anganSeePlant),
          ),
        ],
      );
    },
  );
}

/// Picks a home; the plant and progress stay the same.
Future<void> showAnganHomePicker(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final angan = ref.read(anganProvider).value ?? const AnganState();
      return _sheetFrame(context, [
        Text(
          l10n.anganChangeHome,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          l10n.anganChangeHomeSub,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        AnganHomeGrid(
          plant: angan.plant,
          selected: angan.home,
          onSelect: (home) async {
            Navigator.of(context).pop();
            await ref.read(anganProvider.notifier).setHome(home);
          },
        ),
      ]);
    },
  );
}

/// The four homes, each drawn with the user's plant.
class AnganHomeGrid extends ConsumerWidget {
  final String plant;
  final String selected;
  final ValueChanged<String> onSelect;

  const AnganHomeGrid({
    super.key,
    required this.plant,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(loopTodayProvider);
    final sky = ref.watch(anganSkyProvider(today)).value ?? approximateSky(today);
    final morning = ref.watch(anganMorningProvider);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: .82,
      children: [
        for (final home in anganHomes)
          InkWell(
            key: ValueKey('anganHome-$home'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => onSelect(home),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: home == selected ? AppColors.primary : AppColors.outline,
                  width: home == selected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SvgLiteView(
                        animate: false,
                        svg: cropScene(
                          anganSceneSvg(
                            anganSceneInput(
                              state: AnganState(plant: plant, home: home),
                              today: today,
                              sky: sky,
                              morning: morning,
                              l10n: l10n,
                              growth: 14,
                            ),
                          ),
                          '0 120 360 320',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.anganHomeName(home),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.anganHomeSub(home),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
