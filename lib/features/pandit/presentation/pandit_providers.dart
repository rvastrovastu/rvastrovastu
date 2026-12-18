import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/location/device_time_zone.dart';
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

/// What the family searched for. [zip] is a US ZIP or an Indian PIN, and
/// may be empty for online poojas; [country] picks online pandits.
typedef PanditQuery = ({
  String zip,
  Pooja pooja,
  String? language,
  PanditMode mode,
  PanditCountry country,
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
            country: q.country,
          ),
      retry: panditRetry,
    );

/// Where the family looks: a ZIP or PIN (may be empty), home or online,
/// and the country.
typedef PanditArea = ({String zip, PanditMode mode, PanditCountry country});

/// "From $151" for each pooja on offer.
final poojaPricesProvider = FutureProvider.autoDispose
    .family<Map<Pooja, PoojaPrice>, PanditArea>(
      (ref, a) => ref
          .watch(panditRepositoryProvider)
          .poojaPrices(zip: a.zip, mode: a.mode, country: a.country),
      retry: panditRetry,
    );

/// Best-rated pandits near the ZIP code (or online).
final topPanditsProvider = FutureProvider.autoDispose
    .family<List<TopPandit>, PanditArea>(
      (ref, a) => ref
          .watch(panditRepositoryProvider)
          .topPandits(zip: a.zip, mode: a.mode, country: a.country),
      retry: panditRetry,
    );

/// USA or India on the Pandit tab: chosen by the family, else India for
/// devices on Indian time. Saved on this device.
final panditCountryProvider =
    AsyncNotifierProvider<PanditCountryNotifier, PanditCountry>(
      PanditCountryNotifier.new,
    );

class PanditCountryNotifier extends AsyncNotifier<PanditCountry> {
  static const key = 'pandit_country';

  @override
  Future<PanditCountry> build() async {
    final saved = (await SharedPreferences.getInstance()).getString(key);
    if (saved != null) return PanditCountry.parse(saved);
    String? zone;
    try {
      zone = await ref
          .watch(deviceTimeZoneProvider.future)
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
    return PanditCountry.forTimeZone(zone);
  }

  Future<void> set(PanditCountry country) async {
    state = AsyncData(country);
    await (await SharedPreferences.getInstance()).setString(key, country.code);
  }
}

/// The country chosen now (the US until it's known).
PanditCountry currentPanditCountry(WidgetRef ref) =>
    ref.watch(panditCountryProvider).value ?? PanditCountry.us;

/// The family's own time zone, for times of online poojas and
/// consultations: the phone's setting, else India's for the India tab,
/// else US Central.
final viewerTimeZoneProvider = Provider<String>((ref) {
  final device = ref.watch(deviceTimeZoneProvider).value;
  if (device != null) {
    for (final name in {device, canonicalZone(device)}) {
      try {
        tz.getLocation(name);
        return name;
      } catch (_) {}
    }
  }
  return ref.watch(panditCountryProvider).value == PanditCountry.india
      ? 'Asia/Kolkata'
      : 'America/Chicago';
});

/// Pandits and astrologers who take consultations online, in any country.
final consultPanditsProvider = FutureProvider.autoDispose<List<PanditMatch>>(
  (ref) => ref
      .watch(panditRepositoryProvider)
      .search(
        zip: '',
        pooja: Pooja.consultation,
        mode: PanditMode.online,
        country: null,
      ),
  retry: panditRetry,
);

/// The postal code the family searched with last, saved on this device:
/// the ZIP for the US, the PIN for India (each kept separately).
final savedPanditZipProvider = AsyncNotifierProvider<SavedPanditZip, String?>(
  SavedPanditZip.new,
);

class SavedPanditZip extends AsyncNotifier<String?> {
  static const key = 'pandit_zip';
  static const pinKey = 'pandit_pin';

  @override
  Future<String?> build() async {
    // The US until the country is known; rebuilt when it is.
    final country = ref.watch(panditCountryProvider).value ?? PanditCountry.us;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(country == PanditCountry.india ? pinKey : key);
  }

  /// Saves a ZIP or PIN under its own country (and switches to it).
  Future<void> set(String code) async {
    final country = PanditCountry.ofPostalCode(code);
    if (country == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(country == PanditCountry.india ? pinKey : key, code);
    if (ref.read(panditCountryProvider).value != country) {
      await ref.read(panditCountryProvider.notifier).set(country);
    }
    state = AsyncData(code);
  }
}

/// Places in India for a typed city, area or PIN.
final indiaPlacesProvider = FutureProvider.autoDispose
    .family<List<IndiaPlace>, String>((ref, query) {
      if (query.trim().length < 2) return const [];
      return ref.watch(panditRepositoryProvider).indiaPlaces(query);
    });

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

/// Reviews of the RV Astro Vastu astrologer's consultations.
final houseReviewsProvider = FutureProvider.autoDispose<List<PanditReview>>(
  (ref) => ref.watch(panditRepositoryProvider).houseReviews(),
  retry: panditRetry,
);

/// The RV Astro Vastu astrologer's rating.
final houseRatingProvider = FutureProvider.autoDispose<RatingSummary>(
  (ref) => ref.watch(panditRepositoryProvider).houseRating(),
  retry: panditRetry,
);

/// The family's own reviews, to show "Your rating" and offer an edit.
final myReviewsProvider = FutureProvider.autoDispose<List<MyReview>>(
  (ref) => ref.watch(panditRepositoryProvider).myReviews(),
  retry: panditRetry,
);

/// The signed-in pandit's reviews, for the partner portal.
final partnerReviewsProvider = FutureProvider.autoDispose<List<PanditReview>>(
  (ref) => ref.watch(panditRepositoryProvider).partnerReviews(),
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

/// India: the signed-in pandit's commission due.
final myCommissionProvider = FutureProvider.autoDispose<PanditCommission>(
  (ref) => ref.watch(panditRepositoryProvider).myCommission(),
  retry: panditRetry,
);

final myCommissionPaymentsProvider = FutureProvider.autoDispose
    .family<List<CommissionPayment>, String>(
      (ref, id) => ref.watch(panditRepositoryProvider).myCommissionPayments(id),
      retry: panditRetry,
    );

final isAppAdminProvider = FutureProvider.autoDispose<bool>((ref) {
  ref.watch(authUserIdProvider);
  return ref.watch(panditRepositoryProvider).isAdmin();
}, retry: panditRetry);
