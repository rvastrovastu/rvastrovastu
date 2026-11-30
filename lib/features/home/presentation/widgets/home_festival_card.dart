import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../festivals/guide/presentation/puja_guide_route.dart';
import '../../../festivals/presentation/providers/festival_calendar_provider.dart';
import '../../../festivals/presentation/widgets/observance_tile.dart';

/// The next festival, or every festival on that day when there are several,
/// each linking to its page. Renders nothing while loading or if dates
/// can't be calculated, so Home never waits on it.
class HomeFestivalCard extends ConsumerWidget {
  const HomeFestivalCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(upcomingAllFestivalsProvider).value;
    if (calendar == null) return const SizedBox.shrink();

    final today = ref.watch(festivalTodayProvider);
    final region = ref.watch(festivalRegionProvider).value;
    final next = calendar.nextFestivals(today, region);
    if (next.isEmpty) return const SizedBox.shrink();

    return NextFestivalCard(
      observances: next,
      today: today,
      onTap: (o) => context.push(pujaGuidePath(o.id, o.date)),
    );
  }
}
