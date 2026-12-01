import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers/auth_provider.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';

final panditRepositoryProvider = Provider<PanditRepository>(
  (ref) => const PanditRepository(),
);

/// Commission, notice and cancellation rules (defaults if offline).
final panditRulesProvider = FutureProvider<PanditRules>((ref) async {
  try {
    return await ref.watch(panditRepositoryProvider).rules();
  } catch (_) {
    return const PanditRules();
  }
});

/// What the family searched for.
typedef PanditQuery = ({String zip, Pooja pooja, String? language});

final panditSearchProvider = FutureProvider.autoDispose
    .family<List<PanditMatch>, PanditQuery>(
      (ref, q) => ref
          .watch(panditRepositoryProvider)
          .search(zip: q.zip, pooja: q.pooja, language: q.language),
    );

/// "Dallas, TX" for a ZIP; null if unknown.
final zipPlaceProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, zip) => ref.watch(panditRepositoryProvider).place(zip),
);

final panditReviewsProvider = FutureProvider.autoDispose
    .family<List<PanditReview>, String>(
      (ref, id) => ref.watch(panditRepositoryProvider).reviews(id),
    );

typedef PanditAvailability = (
  List<WeeklyHours> hours,
  Set<DateTime> daysOff,
  List<(DateTime, DateTime)> busy,
);

/// A pandit's hours and booked times for the booking window, read once
/// per visit; the server re-checks when the booking is made.
final panditAvailabilityProvider = FutureProvider.autoDispose
    .family<PanditAvailability, String>((ref, id) async {
      final rules = await ref.watch(panditRulesProvider.future);
      final now = DateTime.now();
      return ref
          .watch(panditRepositoryProvider)
          .availability(
            id,
            from: now,
            to: now.add(Duration(days: rules.bookingDays + 1)),
          );
    });

final myPanditBookingsProvider =
    FutureProvider.autoDispose<List<PanditBooking>>((ref) {
      ref.watch(authUserIdProvider);
      return ref.watch(panditRepositoryProvider).myBookings();
    });

/// Live status and vidhi step of one booking.
final panditBookingStreamProvider = StreamProvider.autoDispose
    .family<PanditBooking?, String>(
      (ref, id) => ref.watch(panditRepositoryProvider).watch(id),
    );

// ---------------------------------------------------------------- pandits

/// The signed-in pandit's profile; null when they haven't signed up.
/// Throws [PanditNeedsSignIn] for guests.
final myPanditProfileProvider = FutureProvider.autoDispose<PanditProfile?>((
  ref,
) {
  ref.watch(authUserIdProvider);
  return ref.watch(panditRepositoryProvider).myProfile();
});

final panditInboxProvider = FutureProvider.autoDispose<List<PanditBooking>>(
  (ref) => ref.watch(panditRepositoryProvider).inbox(),
);

final myPanditServicesProvider = FutureProvider.autoDispose
    .family<List<PanditService>, String>(
      (ref, id) => ref.watch(panditRepositoryProvider).myServices(id),
    );

final myPanditHoursProvider = FutureProvider.autoDispose
    .family<(List<WeeklyHours>, Set<DateTime>), String>(
      (ref, id) => ref.watch(panditRepositoryProvider).myHours(id),
    );

final isAppAdminProvider = FutureProvider.autoDispose<bool>((ref) {
  ref.watch(authUserIdProvider);
  return ref.watch(panditRepositoryProvider).isAdmin();
});
