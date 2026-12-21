import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../astrology/presentation/providers/astrology_provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../data/circles_repository.dart';
import '../domain/circle.dart';

final circlesRepositoryProvider = Provider<CirclesRepository>(
  (ref) => SupabaseCirclesRepository(),
);

/// The signed-in email account's id, or null (guest or signed out).
final circlesMeProvider = Provider<String?>((ref) {
  // Re-read on every sign-in and sign-out.
  ref.watch(authUserIdProvider);
  return ref.watch(circlesRepositoryProvider).me;
});

final myCirclesProvider = FutureProvider<List<Circle>>((ref) async {
  if (ref.watch(circlesMeProvider) == null) return const [];
  return ref.watch(circlesRepositoryProvider).myCircles();
});

/// The circle open on the Circles page; the first one when unset.
final selectedCircleIdProvider = NotifierProvider<SelectedCircle, String?>(
  SelectedCircle.new,
);

class SelectedCircle extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedCircleProvider = Provider<Circle?>((ref) {
  final circles = ref.watch(myCirclesProvider).value ?? const [];
  if (circles.isEmpty) return null;
  final id = ref.watch(selectedCircleIdProvider);
  return circles.firstWhere((c) => c.id == id, orElse: () => circles.first);
});

final circleMembersProvider = FutureProvider.family<List<CircleMember>, String>(
  (ref, circleId) => ref.watch(circlesRepositoryProvider).members(circleId),
);

final circleDayBoardProvider = FutureProvider.family<List<DayRow>, String>((
  ref,
  circleId,
) {
  final today = ref.watch(loopTodayProvider);
  return ref.watch(circlesRepositoryProvider).dayBoard(circleId, today);
});

final circleWeekBoardProvider = FutureProvider.family<List<WeekRow>, String>((
  ref,
  circleId,
) {
  final today = ref.watch(loopTodayProvider);
  return ref
      .watch(circlesRepositoryProvider)
      .weekBoard(circleId, weekStartOf(today));
});

/// Blessings and nudges sent to me today.
final circleNotesProvider = FutureProvider<List<CircleNote>>((ref) async {
  if (ref.watch(circlesMeProvider) == null) return const [];
  final today = ref.watch(loopTodayProvider);
  try {
    return await ref.watch(circlesRepositoryProvider).notesFor(today);
  } catch (_) {
    return const [];
  }
});

final friendAnganProvider =
    FutureProvider.family<Map<String, dynamic>?, String>(
      (ref, userId) => ref.watch(circlesRepositoryProvider).friendAngan(userId),
    );

final chartSharesProvider = FutureProvider<List<MoonShare>>((ref) async {
  if (ref.watch(circlesMeProvider) == null) return const [];
  return ref.watch(circlesRepositoryProvider).chartShares();
});

/// My Moon sign and nakshatra, from the active birth profile.
final myMoonProvider = FutureProvider<({int rashi, int nakshatra})?>((
  ref,
) async {
  final kundali = await ref.watch(kundaliProvider.future);
  if (kundali == null) return null;
  return moonPlace(kundali.moonLongitude);
});

/// Re-reads everything after a change (join, leave, bless, share).
void refreshCircles(WidgetRef ref) {
  ref.invalidate(myCirclesProvider);
  ref.invalidate(circleMembersProvider);
  ref.invalidate(circleDayBoardProvider);
  ref.invalidate(circleWeekBoardProvider);
  ref.invalidate(chartSharesProvider);
  ref.invalidate(circleNotesProvider);
}
