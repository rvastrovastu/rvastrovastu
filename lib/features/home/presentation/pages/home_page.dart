import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/time/app_clock_provider.dart';
import '../../../../core/widgets/celestial_background.dart';
import '../../../../pooja/family/family_strip.dart';
import '../../../ai_astrologer/presentation/widgets/ask_astrologer_box.dart';
import '../../../astrology/presentation/providers/astrology_provider.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../daily_loop/presentation/widgets/family_avatar_row.dart';
import '../../../daily_loop/presentation/widgets/night_check_in_card.dart';
import '../../../daily_loop/presentation/widgets/ritual_tiles.dart';
import '../../../angan/presentation/angan_card.dart';
import '../../../circles/presentation/circles_card.dart';
import '../../../horoscope/presentation/widgets/life_area_tiles.dart';
import '../../../pandit/presentation/widgets/pandit_links.dart';
import '../../../reminders/presentation/widgets/reminder_prompt_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/dashboard_state_widgets.dart';
import '../widgets/home_for_you_row.dart';
import '../widgets/home_more_links.dart';
import '../widgets/quick_actions.dart';
import '../../../help/getting_started_card.dart';
import '../widgets/today_hero.dart';

/// Today, built for the first five seconds.
///
/// The first screen answers "what is today for me?" without scrolling: the
/// scrolling strip, the logo row with the streak, and the sky card (the
/// greeting, a Rahu Kaal countdown, the real sun with today's tithi, the
/// day's line with its chips and Send to family). Right under it, the three
/// small rituals (remedy, japa, diya). Below, one short block each: the
/// next pooja, a swipeable row of what is coming, the evening check-in,
/// love and career today, a box to ask the AI astrologer, the tools as a
/// row of tiles, the family as a row of faces, Premium and a few links. The long sections that used to live
/// here (full horoscope, numerology, Panchang, timings, chart summary) are
/// one tap away from those links and the menu.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(birthProfileProvider);
    final kundaliAsync = ref.watch(kundaliProvider);
    final now = ref.watch(appClockProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hasChart = profile != null && kundaliAsync.value != null;

    return Scaffold(
      drawer: const AppDrawer(),
      body: CelestialBackground(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // The first five seconds: the sky, today's timings and the
            // user's lucky numbers and colour.
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) => TodayHero(
                  now: now,
                  onMenu: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 28 + bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                        // Today's three small rituals, right under the sky.
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: RitualTiles(),
                        );
                      },
                    ),
                    // New here: the first steps, ticked off as they're done.
                    const GettingStartedCard(),
                    // Tulsi Angan: the plant and today's three acts (Tara Path is one).
                    const AnganCard(),
                    // Family and friends: who leads this week.
                    const CirclesCard(),
                    // A pooja booked for this week, when there is one.
                    const PanditTodayCard(),
                    // Coming up for your family: shraddh, tithi birthdays,
                    // samskaras (the same dates as the iOS pooja app).
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: FamilyComingUpStrip(push: true),
                    ),
                    // What is coming: festival, dasha, year, week, Vastu.
                    const HomeForYouRow(),
                    const SizedBox(height: 16),
                    // The evening check-in, which brings its own space.
                    if (hasChart) const NightCheckInCard(),
                    const SizedBox(height: 4),
                    if (hasChart) ...[
                      const LifeAreaTiles(),
                      const SizedBox(height: 16),
                    ],
                    // Ask a question right here; the chat opens with it.
                    const AskAstrologerBox(),
                    const SizedBox(height: 14),
                    // The tools, as one swipeable row of tiles.
                    const QuickActions(),
                    const SizedBox(height: 12),
                    if (hasChart) ...[
                      const FamilyAvatarRow(),
                      const SizedBox(height: 12),
                    ],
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
