import 'dart:async';
import 'dart:math' as math;
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/svg_lite/svg_lite.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/moon_phase_disc.dart' show tithiNames;
import '../../../l10n/app_localizations.dart';
import '../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../../daily_loop/presentation/widgets/family_day_card.dart';
import '../../panchang/presentation/utils/panchang_localization.dart';
import '../../reminders/domain/entities/reminder_settings.dart';
import '../../reminders/presentation/providers/reminder_providers.dart';
import '../data/angan_widget_sync.dart';
import '../domain/angan.dart';
import '../../circles/presentation/circles_providers.dart';
import 'angan_help.dart';
import 'angan_labels.dart';
import 'angan_providers.dart';
import 'angan_setup.dart';
import 'angan_sheets.dart';
import 'scene/angan_scene.dart';
import '../../../core/widgets/home_leading.dart';
import 'scene/angan_scene_input.dart';

/// Tulsi Angan: set up the plant once, then today's three acts.
class AnganPage extends ConsumerStatefulWidget {
  const AnganPage({super.key});

  @override
  ConsumerState<AnganPage> createState() => _AnganPageState();
}

class _AnganPageState extends ConsumerState<AnganPage> {
  bool _drops = false;
  Timer? _dropsTimer;
  final _scroll = ScrollController();
  String? _caption;
  Timer? _captionTimer;
  final _hold = ValueNotifier<double>(0);

  @override
  void dispose() {
    _dropsTimer?.cancel();
    _captionTimer?.cancel();
    _scroll.dispose();
    _hold.dispose();
    super.dispose();
  }

  /// Every act plays on the scene, so bring the whole scene back in view.
  void _toTop() {
    if (!_scroll.hasClients || _scroll.offset <= 0) return;
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (calm) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// A short line on the scene itself, where the act just happened.
  void _say(String text) {
    _captionTimer?.cancel();
    setState(() => _caption = text);
    _captionTimer = Timer(const Duration(milliseconds: 3800), () {
      if (mounted) setState(() => _caption = null);
    });
  }

  void _showDrops() {
    _dropsTimer?.cancel();
    setState(() => _drops = true);
    _dropsTimer = Timer(Duration(milliseconds: (wateringSeconds * 1000 + 1800).round()), () {
      if (mounted) setState(() => _drops = false);
    });
  }

  Future<void> _afterAct(AnganActResult? result) async {
    if (result == null || !mounted) return;
    final milestone = result.milestone;
    if (milestone != null) {
      await showAnganMilestone(context, milestone, ref);
      if (!mounted) return;
    }
    if (result.purnaNow) await _openPrasad(PrasadKind.purna);
  }

  Future<void> _openPrasad(PrasadKind kind) async {
    final today = ref.read(loopTodayProvider);
    final sky =
        ref.read(anganSkyProvider(today)).value ?? approximateSky(today);
    await showAnganPrasad(context, ref, kind, sky.nakshatra);
  }

  Future<void> _read() async {
    final today = ref.read(loopTodayProvider);
    final sky =
        ref.read(anganSkyProvider(today)).value ?? approximateSky(today);
    _toTop();
    final watered = await showAnganLine(context, ref, sky);
    if (watered != true || !mounted) return;
    _toTop();
    final result = await ref.read(anganProvider.notifier).act(AnganAct.read);
    if (!mounted) return;
    _showDrops();
    final name = _plantName(context, ref.read(anganProvider).value);
    _say(AppLocalizations.of(context).anganActReadDone(name));
    // Let the pour play before any milestone or prasad covers the scene.
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    await _afterAct(result);
  }

  Future<void> _diya() async {
    HapticFeedback.mediumImpact();
    _toTop();
    final result = await ref.read(anganProvider.notifier).act(AnganAct.diya);
    if (!mounted) return;
    _hold.value = 0;
    _say(AppLocalizations.of(context).anganActDiyaDone);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    await _afterAct(result);
  }

  Future<void> _puzzle() async {
    final before = ref.read(anganProvider).value;
    await context.push('/tara-path');
    if (!mounted || before == null) return;
    // The sync marks the act; show what it unlocked.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    final after = ref.read(anganProvider).value;
    final today = ref.read(loopTodayProvider);
    if (after == null || before.did(today, AnganAct.puzzle)) return;
    if (!after.did(today, AnganAct.puzzle)) return;
    _toTop();
    _say(AppLocalizations.of(context).anganActPuzzleDone);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    final milestone =
        !before.anyActOn(today) && anganMilestones.contains(after.sadhana)
        ? after.sadhana
        : null;
    await _afterAct(
      AnganActResult(
        after,
        milestone: milestone,
        purnaNow: !before.purnaOn(today) && after.purnaOn(today),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.watch(anganPuzzleSyncProvider);
    final async = ref.watch(anganProvider);
    final angan = async.value;

    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(l10n.anganTitle),
        actions: [
          IconButton(
            key: const ValueKey('anganHelp'),
            tooltip: l10n.anganHowToPlay,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => showAnganHowToPlay(context),
          ),
        ],
      ),
      body: angan == null
          ? const Center(child: CircularProgressIndicator())
          : !angan.setup
          ? AnganSetup(
              onPlanted: (name) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.anganPlanted(name))),
                );
                // First time in: show how a day works.
                showAnganHowToPlay(context);
              },
            )
          : _AnganBody(
              angan: angan,
              drops: _drops,
              scroll: _scroll,
              caption: _caption,
              hold: _hold,
              onRead: _read,
              onDiya: _diya,
              onPuzzle: _puzzle,
              onOpenPrasad: _openPrasad,
            ),
    );
  }
}

String _plantName(BuildContext context, AnganState? s) {
  final l10n = AppLocalizations.of(context);
  final plant = s?.plant ?? 'tulsi';
  return s?.displayName(l10n.anganPlantName(plant)) ??
      l10n.anganPlantName(plant);
}

class _AnganBody extends ConsumerWidget {
  final AnganState angan;
  final bool drops;
  final ScrollController scroll;
  final String? caption;
  final ValueNotifier<double> hold;
  final VoidCallback onRead;
  final VoidCallback onDiya;
  final VoidCallback onPuzzle;
  final ValueChanged<PrasadKind> onOpenPrasad;

  const _AnganBody({
    required this.angan,
    required this.drops,
    required this.scroll,
    required this.caption,
    required this.hold,
    required this.onRead,
    required this.onDiya,
    required this.onPuzzle,
    required this.onOpenPrasad,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(loopTodayProvider);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final sky = ref.watch(anganSkyProvider(today)).value ?? approximateSky(today);
    final tomorrowSky =
        ref.watch(anganSkyProvider(tomorrow)).value ?? approximateSky(tomorrow);
    final morning = ref.watch(anganMorningProvider);
    final input = anganSceneInput(
      state: angan,
      today: today,
      sky: sky,
      morning: morning,
      l10n: l10n,
      drops: drops,
    );
    final svg = anganSceneSvg(input);
    ref.read(anganWidgetSyncProvider).sync(angan, sky, morning, l10n);

    final plantName = _plantName(context, angan);
    final profileName = ref
        .watch(birthProfileProvider)
        ?.name
        .trim()
        .split(' ')
        .first;
    final title = profileName == null || profileName.isEmpty
        ? l10n.anganHeaderMine
        : l10n.anganHeaderName(profileName);
    final date = DateFormat.MMMEd(l10n.localeName).format(today);
    final done = angan.actsDoneOn(today);
    final away = angan.awayOn(today);
    final purnaReady = prasadReady(angan, today, PrasadKind.purna);
    final festival = sky.festival;

    final scene = _SceneView(
      svg: svg,
      plantName: plantName,
      title: title,
      countLabel: '$done/3',
      morning: morning,
      caption: caption,
      hold: hold,
      banner: away
          ? _WelcomeBanner(
              text: l10n.anganWelcomeBanner(plantName),
              action: l10n.anganOpenGift,
              onTap: () => onOpenPrasad(PrasadKind.welcome),
            )
          : null,
    );

    // On a wide screen (web, tablet) the page stays phone-width and
    // centred, so the scene isn't cropped down to its floor.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: _layout(context, ref, scene, svg, l10n, theme, today, tomorrow, sky,
            tomorrowSky, morning, plantName, date, done, purnaReady, festival),
      ),
    );
  }

  Widget _layout(
    BuildContext context,
    WidgetRef ref,
    Widget scene,
    String svg,
    AppLocalizations l10n,
    ThemeData theme,
    DateTime today,
    DateTime tomorrow,
    AnganSky sky,
    AnganSky tomorrowSky,
    bool morning,
    String plantName,
    String date,
    int done,
    bool purnaReady,
    AnganFestival? festival,
  ) {
    return LayoutBuilder(
      builder: (context, box) {
        // The scene keeps its own shape (360 by 440) and stays pinned: it
        // shrinks to a band as the page scrolls, cropped from the top, so
        // the plant's base and the diya are always in view.
        final width = box.maxWidth - 24;
        final full = width * 440 / 360;
        final maxH = math.min(full, box.maxHeight * 0.52);
        final minH = math.min(maxH, 170.0);
        return CustomScrollView(
          controller: scroll,
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _SceneHeader(
                minH: minH + 8,
                maxH: maxH + 8,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.outline),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: scene,
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                12,
                6,
                12,
                28 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverList.list(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.anganActsTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          '$done/3',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _ActTile(
                            key: const ValueKey('anganActRead'),
                            icon: Icons.menu_book_rounded,
                            title: l10n.anganActRead,
                            action: l10n.anganRead,
                            done: angan.did(today, AnganAct.read),
                            onTap: onRead,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ActTile(
                            key: const ValueKey('anganActDiya'),
                            icon: Icons.local_fire_department_rounded,
                            title: l10n.anganActDiya,
                            action: l10n.anganHold,
                            done: angan.did(today, AnganAct.diya),
                            hold: hold,
                            onTap: onDiya,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ActTile(
                            key: const ValueKey('anganActPuzzle'),
                            icon: Icons.auto_awesome_rounded,
                            title: l10n.anganActPuzzle,
                            action: l10n.anganPlay,
                            done: angan.did(today, AnganAct.puzzle),
                            onTap: onPuzzle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      children: [
                        for (final f in [
                          AnganAct.read,
                          AnganAct.diya,
                          AnganAct.puzzle,
                        ])
                          _Dot(on: angan.did(today, f)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            !angan.purnaOn(today)
                                ? l10n.anganPurnaTodo
                                : purnaReady
                                ? l10n.anganPurnaReady
                                : l10n.anganPurnaOpened,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        if (purnaReady)
                          FilledButton.tonal(
                            key: const ValueKey('anganOpenPrasad'),
                            onPressed: () => onOpenPrasad(PrasadKind.purna),
                            child: Text(l10n.anganOpenBox),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _Chip(
                        text:
                            '$date · ${l10n.anganPlantName(angan.plant)} · ${l10n.anganDayOf(angan.sadhana)}',
                        icon: Icons.event_rounded,
                      ),
                      _Chip(
                        text: localizedTithi(l10n, tithiNames[sky.tithiIndex]),
                        icon: Icons.brightness_3_rounded,
                      ),
                      _Chip(
                        text: l10n.nakshatraName(nakshatraKey(sky.nakshatra)),
                        icon: Icons.star_rounded,
                      ),
                      _Chip(
                        text: l10n.anganLucky(
                          l10n.anganColour(luckyColourOf(today).name),
                        ),
                        icon: Icons.palette_rounded,
                      ),
                      if (festival != null)
                        _Chip(
                          text: l10n.anganFestival(festival.name),
                          icon: Icons.auto_awesome_rounded,
                          highlight: true,
                        ),
                    ],
                  ),
                  const _BlessingsNote(),
                  _NudgeCard(
                    angan: angan,
                    today: today,
                    morning: morning,
                    name: plantName,
                    prasadWaiting: purnaReady,
                  ),
        _TomorrowCard(
          sign: tomorrowSign(
            sadhana: angan.sadhana,
            tomorrow: tomorrow,
            sky: tomorrowSky,
          ),
        ),
        _JourneyCard(angan: angan, today: today),
        _WidgetCard(svg: svg, title: plantName, done: done, purna: angan.purnaOn(today)),
        _CollectionCard(angan: angan, sky: sky, plantName: plantName),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          key: const ValueKey('anganChangeHome'),
          onPressed: () => showAnganHomePicker(context, ref),
          icon: const Icon(Icons.home_rounded, size: 18),
          label: Text(l10n.anganChangeHome),
        ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Keeps the scene pinned at the top, between [minH] and [maxH] tall.
class _SceneHeader extends SliverPersistentHeaderDelegate {
  final double minH;
  final double maxH;
  final Widget child;

  _SceneHeader({required this.minH, required this.maxH, required this.child});

  @override
  double get minExtent => minH;

  @override
  double get maxExtent => maxH;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      ColoredBox(color: AppColors.background, child: child);

  @override
  bool shouldRebuild(_SceneHeader old) => true;
}

/// The angan picture, cropped from the top to fit its box, with the day's
/// count, the diya's glow while it is held, and a line about the act just
/// done, all on the picture.
class _SceneView extends StatelessWidget {
  final String svg;
  final String plantName;
  final String title;
  final String countLabel;
  final bool morning;
  final String? caption;
  final ValueNotifier<double> hold;
  final Widget? banner;

  const _SceneView({
    required this.svg,
    required this.plantName,
    required this.title,
    required this.countLabel,
    required this.morning,
    required this.caption,
    required this.hold,
    this.banner,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final full = w * 440 / 360;
        final cut = full - box.maxHeight; // cropped off the top
        // The main diya's flame, in scene units (see angan_scene.dart).
        final diya = Offset(190 / 360 * w, 380 / 440 * full - cut);
        return Stack(
          fit: StackFit.expand,
          children: [
            OverflowBox(
              alignment: Alignment.bottomCenter,
              minHeight: full,
              maxHeight: full,
              child: SizedBox(
                width: w,
                height: full,
                child: SvgLiteView(
                  key: const ValueKey('anganScene'),
                  svg: svg,
                  semanticLabel: plantName,
                ),
              ),
            ),
            // While the diya is held, its light grows on the picture.
            Positioned(
              left: diya.dx - 70,
              top: diya.dy - 70,
              width: 140,
              height: 140,
              child: ValueListenableBuilder<double>(
                valueListenable: hold,
                builder: (context, v, _) => v <= 0
                    ? const SizedBox.shrink()
                    : IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFFFC760).withValues(alpha: .85 * v),
                                const Color(0xFFFF9A3A).withValues(alpha: .25 * v),
                                const Color(0x00FF9A3A),
                              ],
                              stops: const [0, .45, 1],
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              top: 10,
              child:
                  banner ??
                  Row(
                    children: [
                      Flexible(
                        child: _ScenePill(
                          icon: morning
                              ? Icons.wb_twilight_rounded
                              : Icons.nightlight_round,
                          text: title,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ScenePill(
                        icon: Icons.check_circle_rounded,
                        text: countLabel,
                        strong: true,
                      ),
                    ],
                  ),
            ),
            if (caption != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Semantics(
                  liveRegion: true,
                  child: Container(
                    key: const ValueKey('anganSceneCaption'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: .86),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Text(
                      caption!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ScenePill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool strong;
  const _ScenePill({required this.icon, required this.text, this.strong = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                color: strong ? AppColors.primaryLight : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool highlight;
  const _Chip({required this.text, required this.icon, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.outline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: highlight ? AppColors.primaryLight : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final String text;
  final String action;
  final VoidCallback onTap;
  const _WelcomeBanner({
    required this.text,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_florist_rounded, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
          FilledButton(
            key: const ValueKey('anganWelcomeGift'),
            onPressed: onTap,
            child: Text(action),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String? trailing;
  final Widget child;
  const _Section({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceLight, AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// One of the day's three acts, as a tile under the scene. The diya's tile
/// is pressed and held; its progress also lights the scene ([hold]).
class _ActTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String action;
  final bool done;
  final ValueNotifier<double>? hold;
  final VoidCallback onTap;

  const _ActTile({
    super.key,
    required this.icon,
    required this.title,
    required this.action,
    required this.done,
    required this.onTap,
    this.hold,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget face(double progress) => Container(
      constraints: const BoxConstraints(minHeight: 108),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      decoration: BoxDecoration(
        color: done
            ? AppColors.success.withValues(alpha: 0.14)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: done
              ? AppColors.success.withValues(alpha: 0.6)
              : AppColors.outline,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                done ? Icons.check_circle_rounded : icon,
                size: 26,
                color: done ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                done ? l10n.anganDone : action,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: done ? AppColors.success : AppColors.primaryLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (progress > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: -12,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(height: 4, color: AppColors.primary),
              ),
            ),
        ],
      ),
    );

    if (done) {
      return Semantics(label: '$title, ${l10n.anganDone}', child: face(0));
    }
    if (hold != null) {
      return HoldToLightButton(
        label: title,
        onDone: onTap,
        progress: hold,
        builder: (context, p) => face(p),
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Semantics(button: true, label: title, child: face(0)),
      ),
    );
  }
}

/// Press and hold for a second to light the diya.
class HoldToLightButton extends StatefulWidget {
  final String label;
  final VoidCallback onDone;

  /// Reports how far the hold has got (0 to 1), e.g. to light the scene.
  final ValueNotifier<double>? progress;

  /// Draws the button from the hold's progress; a pill by default.
  final Widget Function(BuildContext context, double progress)? builder;

  const HoldToLightButton({
    super.key,
    required this.label,
    required this.onDone,
    this.progress,
    this.builder,
  });

  @override
  State<HoldToLightButton> createState() => _HoldToLightButtonState();
}

class _HoldToLightButtonState extends State<HoldToLightButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )
    ..addStatusListener(_status)
    ..addListener(_report);
  bool _fired = false;

  void _report() {
    final p = widget.progress;
    if (p != null && !_fired) p.value = _c.value;
  }

  void _status(AnimationStatus s) {
    if (s == AnimationStatus.completed && !_fired) {
      _fired = true;
      widget.onDone();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      onTap: () {
        if (_fired) return;
        _fired = true;
        widget.onDone();
      },
      child: Listener(
        onPointerDown: (_) {
          if (!_fired) _c.forward();
        },
        onPointerUp: (_) {
          if (!_fired) _c.reverse();
        },
        onPointerCancel: (_) {
          if (!_fired) _c.reverse();
        },
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => widget.builder != null
              ? KeyedSubtree(
                  key: const ValueKey('anganHoldDiya'),
                  child: widget.builder!(context, _c.value),
                )
              : ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              key: const ValueKey('anganHoldDiya'),
              constraints: const BoxConstraints(minWidth: 84, minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: const [AppColors.primaryLight, AppColors.primary],
                  stops: [_c.value, _c.value],
                ),
                color: AppColors.primary,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.touch_app_rounded,
                    size: 16,
                    color: AppColors.onPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool on;
  const _Dot({required this.on});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? AppColors.primary : null,
        border: Border.all(color: AppColors.primary, width: 1.5),
        boxShadow: on
            ? [BoxShadow(color: AppColors.primary.withValues(alpha: .6), blurRadius: 8)]
            : null,
      ),
    );
  }
}

class _TomorrowCard extends StatelessWidget {
  final AnganSign sign;
  const _TomorrowCard({required this.sign});

  static const _weekdays = {
    DateTime.sunday: 'sunday',
    DateTime.monday: 'monday',
    DateTime.tuesday: 'tuesday',
    DateTime.wednesday: 'wednesday',
    DateTime.thursday: 'thursday',
    DateTime.friday: 'friday',
    DateTime.saturday: 'saturday',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final nak = l10n.nakshatraName(nakshatraKey(sign.nakshatra));
    final (icon, text) = switch (sign.kind) {
      AnganSignKind.milestone => (
        Icons.redeem_rounded,
        l10n.anganSignMilestone(
          sign.daysLeft,
          l10n.anganMilestoneName('m${sign.milestone}'),
        ),
      ),
      AnganSignKind.ekadashi => (
        Icons.local_fire_department_rounded,
        l10n.anganSignEkadashi,
      ),
      AnganSignKind.purnima => (Icons.brightness_1_rounded, l10n.anganSignPurnima),
      AnganSignKind.amavasya => (
        Icons.brightness_2_rounded,
        l10n.anganSignAmavasya,
      ),
      AnganSignKind.chaturthi => (Icons.cake_rounded, l10n.anganSignChaturthi),
      AnganSignKind.weekday => (
        Icons.event_rounded,
        l10n.anganSignWeekday(_weekdays[sign.weekday] ?? 'other'),
      ),
      AnganSignKind.moon => (
        Icons.star_rounded,
        l10n.anganSignMoon(nak, l10n.anganNakQuality(nakshatraKey(sign.nakshatra))),
      ),
    };
    return _Section(
      title: l10n.anganTomorrow,
      child: Row(
        children: [
          Icon(icon, size: 30, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  final AnganState angan;
  final DateTime today;
  const _JourneyCard({required this.angan, required this.today});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = angan.sadhana;
    final next = nextMilestone(days);
    return _Section(
      title: l10n.anganJourney,
      trailing: l10n.anganJourneyStats(angan.purna, angan.run(today)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              return SizedBox(
                height: 40,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 5,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 5,
                      child: Container(
                        height: 10,
                        width: w * (days / 108).clamp(0.0, 1.0),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.success, AppColors.primary],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    for (final m in anganMilestones)
                      Positioned(
                        left: (w * m / 108 - 10).clamp(0.0, w - 20),
                        top: 0,
                        child: Column(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: days >= m
                                    ? AppColors.primary
                                    : AppColors.background,
                                border: Border.all(
                                  color: days >= m
                                      ? AppColors.primary
                                      : AppColors.outline,
                                  width: 2,
                                ),
                              ),
                              child: days >= m
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 12,
                                      color: AppColors.onPrimary,
                                    )
                                  : null,
                            ),
                            Text(
                              '$m',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            next == null
                ? l10n.anganMalaDone
                : l10n.anganNextMilestone(
                    next,
                    l10n.anganMilestoneName('m$next'),
                    next - days,
                  ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetCard extends StatefulWidget {
  final String svg;
  final String title;
  final int done;
  final bool purna;
  const _WidgetCard({
    required this.svg,
    required this.title,
    required this.done,
    required this.purna,
  });

  @override
  State<_WidgetCard> createState() => _WidgetCardState();
}

class _WidgetCardState extends State<_WidgetCard> {
  bool _canPin = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final ok = await HomeWidget.isRequestPinWidgetSupported();
      if (mounted) setState(() => _canPin = ok ?? false);
    } catch (_) {}
  }

  Future<void> _pin() async {
    try {
      await HomeWidget.requestPinWidget(
        qualifiedAndroidName: AnganWidgetIds.androidProvider,
      );
    } catch (_) {
      if (mounted) setState(() => _canPin = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mobile = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    if (!mobile) return const SizedBox.shrink();
    return _Section(
      title: l10n.anganWidgetTitle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              width: 132,
              height: 132,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SvgLiteView(
                    svg: cropScene(widget.svg, anganWidgetViewBox),
                    animate: false,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0xAA000000)],
                        ),
                      ),
                      child: Text(
                        widget.purna
                            ? '${widget.title} · ✨'
                            : '${widget.title} · ${widget.done}/3',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.anganWidgetText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                if (_canPin)
                  FilledButton.tonal(
                    onPressed: _pin,
                    child: Text(l10n.anganAddWidget),
                  )
                else
                  Text(l10n.anganWidgetHow, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  final AnganState angan;
  final AnganSky sky;
  final String plantName;
  const _CollectionCard({
    required this.angan,
    required this.sky,
    required this.plantName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _Section(
      title: l10n.anganCollection,
      trailing: l10n.anganCardsCount(angan.cards.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GridView.count(
            crossAxisCount: 9,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 3 / 4,
            children: [
              for (var i = 0; i < 27; i++)
                Tooltip(
                  message: angan.cards.containsKey(i)
                      ? l10n.nakshatraName(nakshatraKey(i))
                      : '?',
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      gradient: angan.gold.contains(i)
                          ? const LinearGradient(
                              colors: [Color(0xFFF6D488), Color(0xFFB8822A)],
                            )
                          : angan.cards.containsKey(i)
                          ? const LinearGradient(
                              colors: [Color(0xFF2D3F86), Color(0xFF16224A)],
                            )
                          : null,
                      color: angan.cards.containsKey(i)
                          ? null
                          : AppColors.background,
                      border: Border.all(
                        color: angan.cards.containsKey(i)
                            ? AppColors.primary
                            : AppColors.outline,
                      ),
                    ),
                    child: Text(
                      angan.cards.containsKey(i) ? '✦\n${i + 1}' : '?',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        height: 1.1,
                        color: angan.gold.contains(i)
                            ? AppColors.onPrimary
                            : angan.cards.containsKey(i)
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final v in anganVisitors)
                _Tag(
                  text: '${anganVisitorEmoji(v)} ${l10n.anganVisitorName(v)}',
                  on: angan.visitors.contains(v),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final d in anganDecor)
                _Tag(
                  text: '${anganDecorEmoji(d)} ${l10n.anganDecorName(d)}',
                  on: angan.decor.contains(d),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Builder(
            builder: (buttonContext) => OutlinedButton.icon(
              key: const ValueKey('anganShare'),
              onPressed: () => FamilyDayCard.shareFamilyDay(
                buttonContext,
                l10n.anganShareText(
                  plantName,
                  angan.sadhana,
                  localizedTithi(l10n, tithiNames[sky.tithiIndex]),
                  l10n.nakshatraName(nakshatraKey(sky.nakshatra)),
                  angan.cards.length,
                  anganShareLink,
                ),
              ),
              icon: const Icon(Icons.share_rounded, size: 18),
              label: Text(l10n.anganShare),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final bool on;
  const _Tag({required this.text, required this.on});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: on ? 1 : 0.35,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: AppColors.outline),
        ),
        child: Text(text, style: Theme.of(context).textTheme.labelMedium),
      ),
    );
  }
}

/// What to do next, by the time of day; Back to Home once all three are
/// done; and a way to turn on the daily nudges.
class _NudgeCard extends ConsumerWidget {
  final AnganState angan;
  final DateTime today;
  final bool morning;
  final String name;
  final bool prasadWaiting;

  const _NudgeCard({
    required this.angan,
    required this.today,
    required this.morning,
    required this.name,
    required this.prasadWaiting,
  });

  static bool get _mobile =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> _remind(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final current = await ref.read(reminderSettingsProvider.future);
    final next = current.configured
        ? current.copyWith(anganEnabled: true)
        : const ReminderSettings(configured: true);
    final granted = await ref.read(reminderSettingsProvider.notifier).save(next);
    if (granted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.anganRemindOn)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final read = angan.did(today, AnganAct.read);
    final diya = angan.did(today, AnganAct.diya);
    final puzzle = angan.did(today, AnganAct.puzzle);
    final allDone = read && diya && puzzle;

    final (IconData icon, String text) = allDone
        ? (Icons.check_circle_rounded, l10n.anganAllDone)
        : !diya && !morning
        ? (Icons.local_fire_department_rounded, l10n.anganNudgeSandhya(name))
        : !read
        ? (Icons.water_drop_rounded, l10n.anganNudgeMorning(name))
        : !diya
        ? (Icons.local_fire_department_rounded, l10n.anganNudgeSandhya(name))
        : (Icons.auto_awesome_rounded, l10n.anganNudgePuzzle);

    final settings = ref.watch(reminderSettingsProvider).value;
    final offerReminders =
        _mobile &&
        settings != null &&
        (!settings.configured || !settings.anganEnabled);
    final showHome = allDone && !prasadWaiting;

    return Container(
      key: const ValueKey('anganNudge'),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: allDone ? 0.08 : 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: allDone ? AppColors.success : AppColors.primary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: allDone ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (showHome || offerReminders) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (showHome)
                  FilledButton.icon(
                    key: const ValueKey('anganBackHome'),
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.home_rounded, size: 18),
                    label: Text(l10n.anganBackHome),
                  ),
                if (offerReminders)
                  OutlinedButton.icon(
                    key: const ValueKey('anganRemindMe'),
                    onPressed: () => _remind(context, ref),
                    icon: const Icon(
                      Icons.notifications_active_rounded,
                      size: 18,
                    ),
                    label: Text(l10n.anganRemindMe),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Blessings circle friends sent today, as golden words over the angan.
class _BlessingsNote extends ConsumerWidget {
  const _BlessingsNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final names = {
      for (final n in ref.watch(circleNotesProvider).value ?? const [])
        if (n.blessing) n.fromName,
    };
    if (names.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('anganBlessings'),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.volunteer_activism_rounded,
            color: AppColors.primaryLight,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n.circBlessedYou(names.join(', ')))),
        ],
      ),
    );
  }
}
