import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/presentation/providers/auth_provider.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';

/// Retries a failed load twice, but never for answers that retrying won't
/// change (sign in needed, server not set up, a refusal): those show at
/// once instead of a spinner.
Duration? panditRetry(int count, Object error) {
  if (error is PanditNeedsSignIn ||
      error is PanditNotSetUp ||
      error is PanditRefused ||
      count >= 2) {
    return null;
  }
  return Duration(milliseconds: 400 * (count + 1));
}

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

/// What the family searched for. [zip] may be empty for online poojas.
typedef PanditQuery = ({
  String zip,
  Pooja pooja,
  String? language,
  PanditMode mode,
});

final panditSearchProvider = FutureProvider.autoDispose
    .family<List<PanditMatch>, PanditQuery>(
      (ref, q) => ref
          .watch(panditRepositoryProvider)
          .search(
            zip: q.zip,
            pooja: q.pooja,
            language: q.language,
            mode: q.mode,
          ),
      retry: panditRetry,
    );

/// Where the family looks: a ZIP code (may be empty) and home or online.
typedef PanditArea = ({String zip, PanditMode mode});

/// "From $151" for each pooja on offer.
final poojaPricesProvider = FutureProvider.autoDispose
    .family<Map<Pooja, PoojaPrice>, PanditArea>(
      (ref, a) => ref
          .watch(panditRepositoryProvider)
          .poojaPrices(zip: a.zip, mode: a.mode),
      retry: panditRetry,
    );

/// Best-rated pandits near the ZIP code (or online).
final topPanditsProvider = FutureProvider.autoDispose
    .family<List<TopPandit>, PanditArea>(
      (ref, a) => ref
          .watch(panditRepositoryProvider)
          .topPandits(zip: a.zip, mode: a.mode),
      retry: panditRetry,
    );

/// The ZIP code the family searched with last, saved on this device.
final savedPanditZipProvider = AsyncNotifierProvider<SavedPanditZip, String?>(
  SavedPanditZip.new,
);

class SavedPanditZip extends AsyncNotifier<String?> {
  static const key = 'pandit_zip';

  @override
  Future<String?> build() async =>
      (await SharedPreferences.getInstance()).getString(key);

  Future<void> set(String zip) async {
    state = AsyncData(zip);
    await (await SharedPreferences.getInstance()).setString(key, zip);
  }
}

/// At my home or online, as last chosen on the Pandit tab.
final panditModeProvider = NotifierProvider<PanditModeNotifier, PanditMode>(
  PanditModeNotifier.new,
);

class PanditModeNotifier extends Notifier<PanditMode> {
  @override
  PanditMode build() => PanditMode.home;

  void set(PanditMode mode) => state = mode;
}

/// "Dallas, TX" for a ZIP; null if unknown.
final zipPlaceProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, zip) => ref.watch(panditRepositoryProvider).place(zip),
  retry: panditRetry,
);

final panditReviewsProvider = FutureProvider.autoDispose
    .family<List<PanditReview>, String>(
      (ref, id) => ref.watch(panditRepositoryProvider).reviews(id),
      retry: panditRetry,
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
    }, retry: panditRetry);

final myPanditBookingsProvider =
    FutureProvider.autoDispose<List<PanditBooking>>((ref) {
      ref.watch(authUserIdProvider);
      return ref.watch(panditRepositoryProvider).myBookings();
    }, retry: panditRetry);

/// Live status and vidhi step of one booking.
final panditBookingStreamProvider = StreamProvider.autoDispose
    .family<PanditBooking?, String>(
      (ref, id) => ref.watch(panditRepositoryProvider).watch(id),
      retry: panditRetry,
    );

// ---------------------------------------------------------------- pandits

/// The signed-in pandit's profile; null when they haven't signed up.
/// Throws [PanditNeedsSignIn] for guests.
final myPanditProfileProvider = FutureProvider.autoDispose<PanditProfile?>((
  ref,
) {
  ref.watch(authUserIdProvider);
  return ref.watch(panditRepositoryProvider).myProfile();
}, retry: panditRetry);

final panditInboxProvider = FutureProvider.autoDispose<List<PanditBooking>>(
  (ref) => ref.watch(panditRepositoryProvider).inbox(),
  retry: panditRetry,
);

final myPanditServicesProvider = FutureProvider.autoDispose
    .family<List<PanditService>, String>(
      (ref, id) => ref.watch(panditRepositoryProvider).myServices(id),
      retry: panditRetry,
    );

final myPanditHoursProvider = FutureProvider.autoDispose
    .family<(List<WeeklyHours>, Set<DateTime>), String>(
      (ref, id) => ref.watch(panditRepositoryProvider).myHours(id),
      retry: panditRetry,
    );

final isAppAdminProvider = FutureProvider.autoDispose<bool>((ref) {
  ref.watch(authUserIdProvider);
  return ref.watch(panditRepositoryProvider).isAdmin();
}, retry: panditRetry);
