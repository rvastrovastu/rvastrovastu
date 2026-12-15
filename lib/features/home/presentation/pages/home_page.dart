import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/time/app_clock_provider.dart';
import '../../../../core/widgets/celestial_background.dart';
import '../../../../pooja/today/today_sky.dart';
import '../../../ai_astrologer/presentation/widgets/ask_ai_astrologer_fab.dart';
import '../../../astrology/presentation/providers/astrology_provider.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../daily_loop/presentation/widgets/daily_remedy_card.dart';
import '../../../daily_loop/presentation/widgets/family_day_card.dart';
import '../../../daily_loop/presentation/widgets/night_check_in_card.dart';
import '../../../daily_loop/presentation/widgets/today_for_you_card.dart';
import '../../../horoscope/presentation/widgets/life_area_tiles.dart';
import '../../../numerology/presentation/widgets/today_lucky_row.dart';
import '../../../pandit/presentation/widgets/pandit_links.dart';
import '../../../reminders/presentation/widgets/reminder_prompt_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/dashboard_state_widgets.dart';
import '../widgets/home_festival_card.dart';
import '../widgets/home_more_links.dart';
import '../widgets/quick_actions.dart';

/// Today, built for the first five seconds.
///
/// The first screen answers "what is today for me?" without scrolling: a
/// sky that follows the real sun, today's tithi, Rahu Kaal and Abhijit,
/// the user's lucky numbers and colour, then the day's reading with the
/// best hour and where the daily ritual stands. Below it, one short block
/// each: the next pooja, the ritual itself, love and career today, the
/// tools, the family and a few links. The long sections that used to live
/// here (full horoscope, numerology, Panchang, timings, chart summary) are
/// one tap away from those links and the menu.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(birthProfileProvider);
    final kundaliAsync = ref.watch(kundaliProvider);
    final now = ref.watch(appClockProvider);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hasChart = profile != null && kundaliAsync.value != null;

    return Scaffold(
      floatingActionButton: const AskAiAstrologerFab(),
      drawer: const AppDrawer(),
      body: CelestialBackground(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // The first five seconds: the sky, today's timings and the
            // user's lucky numbers and colour.
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) => TodaySky(
                  now: now,
                  brand: 'RV ASTRO VASTU',
                  onMenu: () => Scaffold.of(context).openDrawer(),
                  compactTimings: true,
                  footer: const TodayLuckyRow(),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 28 + bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Today's reading, the best hour and the ritual.
                    if (hasChart) ...[
                      const TodayForYouCard(),
                      const SizedBox(height: 12),
                    ],
                    // A pooja booked for this week, when there is one.
                    const PanditTodayCard(),
                    kundaliAsync.when(
                      loading: () => const DashboardLoading(),
                      error: (error, stack) => DashboardError(
                        onRetry: () => ref.invalidate(kundaliProvider),
                      ),
                      data: (kundali) {
                        if (profile == null || kundali == null) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: NoProfileCard(
                              onTap: () =>
                                  context.push('/birth-profile?edit=true'),
                            ),
                          );
                        }
                        // The daily loop: today's small remedy, then the
                        // evening check-in. Each brings its own space.
                        return const Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [DailyRemedyCard(), NightCheckInCard()],
                        );
                      },
                    ),
                    if (hasChart) ...[
                      const LifeAreaTiles(),
                      const SizedBox(height: 20),
                    ],
                    Text(
                      l10n.homeExplore,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const QuickActions(),
                    const SizedBox(height: 12),
                    if (hasChart) const FamilyDayCard(),
                    const HomeFestivalCard(),
                    const SizedBox(height: 12),
                    const ReminderPromptCard(),
                    const SizedBox(height: 16),
                    const HomeMoreLinks(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
