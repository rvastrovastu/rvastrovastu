import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_initialization.dart';
import '../domain/pandit.dart';

/// The server side isn't there yet (Supabase not configured, or the
/// pandit tables / functions not deployed).
class PanditNotSetUp implements Exception {
  final Object? cause;
  const PanditNotSetUp([this.cause]);
  @override
  String toString() => 'PanditNotSetUp($cause)';
}

/// The action needs a signed-in account (pandits must not be guests).
class PanditNeedsSignIn implements Exception {
  const PanditNeedsSignIn();
}

/// Someone else took the time first.
class PanditSlotTaken implements Exception {
  const PanditSlotTaken();
}

/// The server refused, with its reason (e.g. `wrong_status`, `too_early`,
/// `payment_expired`, `slot_not_offered`).
class PanditRefused implements Exception {
  final String code;
  const PanditRefused(this.code);
  @override
  String toString() => 'PanditRefused($code)';
}

/// Everything about Book a Pandit in Supabase: search, booking and paying
/// for families; profile, hours, prices and requests for pandits; and the
/// admin's approvals.
class PanditRepository {
  static const checkoutFunction = 'pandit-checkout';
  static const bookingFunction = 'pandit-booking';
  static const connectFunction = 'pandit-connect';
  static const identityFunction = 'pandit-identity';
  static const photoBucket = 'pandit-photos';
  static const docsBucket = 'pandit-docs';

  const PanditRepository();

  SupabaseClient _plain() {
    if (!AppInitialization.supabaseAvailable) {
      throw const PanditNotSetUp('Supabase is not configured');
    }
    return AppInitialization.supabase;
  }

  /// A client with a session, starting a guest session for families who
  /// haven't signed in (like consultations).
  Future<SupabaseClient> _session() async {
    final client = _plain();
    if (client.auth.currentSession == null) {
      try {
        await client.auth.signInAnonymously();
      } catch (error) {
        debugPrint('[PANDIT] guest sign-in failed: $error');
      }
    }
    if (client.auth.currentSession == null) throw const PanditNeedsSignIn();
    return client;
  }

  /// A real account (not a guest), for pandits and admins.
  SupabaseClient _account() {
    final client = _plain();
    final user = client.auth.currentUser;
    if (user == null || user.isAnonymous) throw const PanditNeedsSignIn();
    return client;
  }

  static Never _rethrow(Object error, StackTrace stack) {
    debugPrint('[PANDIT] $error');
    if (error is PostgrestException) {
      const missing = {'PGRST205', 'PGRST202', '42P01', '42883', 'PGRST204'};
      if (error.code == '23P01' || error.code == '23505') {
        throw const PanditSlotTaken();
      }
      if (missing.contains(error.code)) throw PanditNotSetUp(error);
      if (error.code == '28000') throw const PanditNeedsSignIn();
      if (error.code == '22023' ||
          error.code == 'P0002' ||
          error.code == '42501') {
        throw PanditRefused(error.message);
      }
    }
    if (error is FunctionException) {
      if (error.status == 404) throw PanditNotSetUp(error);
      if (error.status == 401) throw const PanditNeedsSignIn();
      final details = error.details;
      if (details is Map && details['error'] is String) {
        throw PanditRefused(details['error'] as String);
      }
    }
    Error.throwWithStackTrace(error, stack);
  }

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on PanditNotSetUp {
      rethrow;
    } on PanditNeedsSignIn {
      rethrow;
    } catch (error, stack) {
      _rethrow(error, stack);
    }
  }

  // ------------------------------------------------------------ families

  Future<PanditRules> rules() => _run(() async {
    final row = await _plain().from('pandit_settings').select().maybeSingle();
    return row == null ? const PanditRules() : PanditRules.fromRow(row);
  });

  /// "Dallas, TX" for a US ZIP or "Pune, MH" for an Indian PIN; null when
  /// the code isn't known.
  Future<String?> place(String zip) => _run(() async {
    if (isUsZip(zip)) {
      final row = await _plain()
          .from('zip_codes')
          .select('city, state')
          .eq('zip', zip)
          .maybeSingle();
      if (row == null) return null;
      return [row['city'], row['state']].whereType<String>().join(', ');
    }
    if (!isIndianPin(zip)) return null;
    final row = await _plain()
        .from('in_pin_codes')
        .select('area, district, state')
        .eq('pin', zip)
        .maybeSingle();
    if (row == null) return null;
    return [
      row['district'] ?? row['area'],
      row['state'],
    ].whereType<String>().join(', ');
  });

  /// Places in India matching a city, area or the first digits of a PIN.
  Future<List<IndiaPlace>> indiaPlaces(String query) => _run(() async {
    final rows = await _plain().rpc(
      'india_places',
      params: {'p_query': query.trim()},
    );
    return [
      for (final row in rows as List)
        IndiaPlace.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  Future<List<PanditMatch>> search({
    required String zip,
    required Pooja pooja,
    String? language,
    PanditMode mode = PanditMode.home,

    /// Online pandits of this country; null for any country.
    PanditCountry? country = PanditCountry.us,
  }) => _run(() async {
    final rows = await _plain().rpc(
      'search_pandits',
      params: {
        'p_zip': zip,
        'p_pooja': pooja.name,
        'p_language': language,
        'p_mode': mode.name,
        'p_country': country?.code,
      },
    );
    return [
      for (final row in rows as List)
        PanditMatch.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  /// The lowest price of each pooja on offer near [zip] (or online).
  Future<Map<Pooja, PoojaPrice>> poojaPrices({
    required String zip,
    required PanditMode mode,
    PanditCountry country = PanditCountry.us,
  }) => _run(() async {
    final rows = await _plain().rpc(
      'pandit_pooja_prices',
      params: {'p_zip': zip, 'p_mode': mode.name, 'p_country': country.code},
    );
    final prices = <Pooja, PoojaPrice>{};
    for (final row in (rows as List).cast<Map>()) {
      final pooja = Pooja.byName(row['pooja'] as String?);
      if (pooja == null) continue;
      prices[pooja] = PoojaPrice(
        pooja,
        (row['min_price_cents'] as num?)?.toInt(),
        (row['pandit_count'] as num?)?.toInt() ?? 0,
        row['currency'] as String? ?? country.currency,
      );
    }
    return prices;
  });

  /// The poojas one listed pandit offers (for "Top pandits").
  Future<List<PanditService>> panditServices(String panditId) => _run(() async {
    final rows = await _plain()
        .from('pandit_services')
        .select()
        .eq('pandit_id', panditId)
        .eq('active', true);
    return [for (final row in rows) ?PanditService.fromRow(row)]
      ..sort((a, b) => a.pooja.index - b.pooja.index);
  });

  /// Best-rated pandits near [zip] (or online).
  Future<List<TopPandit>> topPandits({
    required String zip,
    required PanditMode mode,
    PanditCountry country = PanditCountry.us,
  }) => _run(() async {
    final rows = await _plain().rpc(
      'top_pandits',
      params: {'p_zip': zip, 'p_mode': mode.name, 'p_country': country.code},
    );
    return [
      for (final row in rows as List)
        TopPandit.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  /// Weekly hours, days off and booked times of one pandit.
  Future<(List<WeeklyHours>, Set<DateTime>, List<(DateTime, DateTime)>)>
  availability(
    String panditId, {
    required DateTime from,
    required DateTime to,
  }) => _run(() async {
    final client = _plain();
    final results = await Future.wait([
      client.from('pandit_hours').select().eq('pandit_id', panditId),
      client.from('pandit_days_off').select('day').eq('pandit_id', panditId),
      client.rpc(
        'pandit_busy',
        params: {
          'p_pandit': panditId,
          'from_time': from.toUtc().toIso8601String(),
          'to_time': to.toUtc().toIso8601String(),
        },
      ),
    ]);
    return (
      [
        for (final row in results[0] as List)
          WeeklyHours.fromRow(Map<String, dynamic>.from(row as Map)),
      ],
      {
        for (final row in results[1] as List)
          DateTime.parse((row as Map)['day'] as String),
      },
      [
        for (final row in results[2] as List)
          (
            DateTime.parse((row as Map)['slot_start'] as String).toUtc(),
            DateTime.parse(row['slot_end'] as String).toUtc(),
          ),
      ],
    );
  });

  static const _reviewColumns =
      'rating, comment, created_at, reviewer_name, pooja, updated_at, '
      'reply, replied_at';

  /// A pandit's reviews, newest first (hidden ones are never returned).
  Future<List<PanditReview>> reviews(String panditId, {int limit = 50}) =>
      _run(() async {
        final rows = await _plain()
            .from('pandit_reviews')
            .select(_reviewColumns)
            .eq('pandit_id', panditId)
            .order('created_at', ascending: false)
            .limit(limit);
        return [for (final row in rows) PanditReview.fromRow(row)];
      });

  /// Reviews of consultations with the RV Astro Vastu astrologer.
  Future<List<PanditReview>> houseReviews({int limit = 50}) => _run(() async {
    final rows = await _plain()
        .from('consultation_reviews')
        .select(
          'id, rating, comment, created_at, reviewer_name, topic, '
          'updated_at, reply, replied_at',
        )
        .order('created_at', ascending: false)
        .limit(limit);
    return [for (final row in rows) PanditReview.fromRow(row)];
  });

  /// The RV Astro Vastu astrologer's average and number of reviews.
  Future<RatingSummary> houseRating() => _run(() async {
    final rows = await _plain().rpc('house_rating') as List;
    return rows.isEmpty
        ? const RatingSummary()
        : RatingSummary.fromRow(Map<String, dynamic>.from(rows.first as Map));
  });

  /// The family's own reviews; empty without a session.
  Future<List<MyReview>> myReviews() => _run(() async {
    final client = _plain();
    if (client.auth.currentSession == null) return const <MyReview>[];
    final rows = await client.rpc('my_reviews') as List;
    return [
      for (final row in rows)
        MyReview.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  /// Writes the family's review of a completed booking or consultation,
  /// or changes it (for [reviewEditDays] days).
  Future<void> saveReview(
    ReviewKind kind,
    String id, {
    required int rating,
    String? comment,
  }) async {
    final client = await _session();
    await _run(
      () => client.rpc(
        kind == ReviewKind.pandit
            ? 'save_pandit_review'
            : 'save_consultation_review',
        params: {
          kind == ReviewKind.pandit ? 'p_booking' : 'p_request': id,
          'p_rating': rating,
          'p_comment': comment?.trim(),
        },
      ),
    );
  }

  /// The signed-in pandit's reviews, hidden ones included (marked).
  Future<List<PanditReview>> partnerReviews() => _run(() async {
    final rows = await _account().rpc('pandit_my_reviews') as List;
    return [
      for (final row in rows)
        PanditReview.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  /// The pandit's public answer to a review (empty removes it).
  Future<void> replyToReview(String bookingId, String reply) => _run(
    () => _account().rpc(
      'pandit_reply_review',
      params: {'p_booking': bookingId, 'p_reply': reply.trim()},
    ),
  );

  /// Admin: every review, newest first, hidden ones included.
  Future<List<AdminReview>> adminReviews() => _run(() async {
    final rows = await _account().rpc('admin_reviews') as List;
    return [
      for (final row in rows)
        AdminReview.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  /// Admin: hide a review (it stops counting) or show it again.
  Future<void> adminHideReview(
    AdminReview review, {
    required bool hidden,
    String? reason,
  }) => _run(
    () => _account().rpc(
      'admin_hide_review',
      params: {
        'p_kind': review.kind.name,
        'p_id': review.id,
        'p_hidden': hidden,
        'p_reason': reason,
      },
    ),
  );

  /// Admin: RV Astro Vastu's answer to a consultation review.
  Future<void> adminReplyHouseReview(String id, String reply) => _run(
    () => _account().rpc(
      'admin_reply_consultation_review',
      params: {'p_id': id, 'p_reply': reply.trim()},
    ),
  );

  /// Creates the booking (price from the server) and returns its id.
  Future<String> book({
    required String serviceId,
    required DateTime start,
    required String name,
    required String phone,
    String? email,
    String? address,
    String? zip,
    String? notes,
    required Set<ContactChannel> contact,
    required RepeatRule repeat,
    PanditMode mode = PanditMode.home,
    List<SankalpName> sankalp = const [],
    bool shipPrasad = false,

    /// The family's time zone, for messages about online poojas.
    String? familyZone,
  }) async {
    final client = await _session();
    return _run(() async {
      final row = await client.rpc(
        'create_pandit_booking',
        params: {
          'p_service': serviceId,
          'p_slot_start': start.toUtc().toIso8601String(),
          'p_name': name.trim(),
          'p_phone': phone.trim(),
          'p_email': email?.trim(),
          'p_address': address?.trim(),
          'p_zip': zip?.trim(),
          'p_notes': notes?.trim(),
          'p_contact_pref': [for (final c in contact) c.name],
          'p_repeat': repeat.name,
          'p_mode': mode.name,
          'p_sankalp': [
            for (final n in sankalp)
              if (n.name.trim().isNotEmpty) n.toJson(),
          ],
          'p_ship_prasad': shipPrasad,
          'p_family_zone': ?familyZone,
        },
      );
      return (row as Map)['id'] as String;
    });
  }

  /// The Stripe page that holds the card for [bookingId]; null when the
  /// family pays the pandit directly (India) and the request was sent.
  Future<Uri?> checkout(String bookingId) async {
    final client = await _session();
    return _run(() async {
      final res = await client.functions.invoke(
        checkoutFunction,
        body: {'booking_id': bookingId},
      );
      final data = res.data as Map?;
      final url = data?['url'];
      if (url is String) return Uri.parse(url);
      if (data?['status'] == 'requested') return null;
      throw const PanditRefused('no_url');
    });
  }

  Future<List<PanditBooking>> myBookings() async {
    final SupabaseClient client;
    try {
      client = await _session();
    } on PanditNeedsSignIn {
      return const [];
    }
    return _run(() async {
      final rows = await client.rpc('my_pandit_bookings');
      return [
        for (final row in rows as List)
          PanditBooking.fromRow(Map<String, dynamic>.from(row as Map)),
      ];
    });
  }

  /// Live updates of one booking (status and the vidhi step).
  Stream<PanditBooking?> watch(String bookingId) {
    final client = _plain();
    return client
        .from('pandit_bookings')
        .stream(primaryKey: ['id'])
        .eq('id', bookingId)
        .map((rows) => rows.isEmpty ? null : PanditBooking.fromRow(rows.first));
  }

  /// accept | decline | cancel | on_the_way | start | complete | report |
  /// refund | resolve. Returns the new status.
  Future<String?> act(
    String bookingId,
    String action, {
    String? note,
    int? amountCents,
    String? videoLink,
    int? priceCents,
  }) async {
    final client = _plain();
    if (client.auth.currentSession == null) throw const PanditNeedsSignIn();
    return _run(() async {
      final res = await client.functions.invoke(
        bookingFunction,
        body: {
          'booking_id': bookingId,
          'action': action,
          'note': ?note,
          'amount_cents': ?amountCents,
          'video_link': ?videoLink,
          'price_cents': ?priceCents,
        },
      );
      return (res.data as Map?)?['status'] as String?;
    });
  }

  Future<void> review(
    PanditBooking booking, {
    required int rating,
    String? comment,
  }) => saveReview(
    ReviewKind.pandit,
    booking.id,
    rating: rating,
    comment: comment,
  );

  // ------------------------------------------------------------- pandits

  /// The signed-in pandit's profile, or null if they haven't signed up.
  Future<PanditProfile?> myProfile() async {
    final client = _account();
    return _run(() async {
      final row = await client
          .from('pandits')
          .select()
          .eq('user_id', client.auth.currentUser!.id)
          .maybeSingle();
      return row == null ? null : PanditProfile.fromRow(row);
    });
  }

  Future<void> register(PanditProfile profile) async {
    final client = _account();
    await _run(() => client.from('pandits').insert(profile.toWrite()));
  }

  Future<void> updateProfile(PanditProfile profile) async {
    final client = _account();
    await _run(
      () => client
          .from('pandits')
          .update(profile.toWrite())
          .eq('id', profile.id!),
    );
  }

  Future<List<PanditService>> myServices(String panditId) => _run(() async {
    final rows = await _account()
        .from('pandit_services')
        .select()
        .eq('pandit_id', panditId);
    return [for (final row in rows) ?PanditService.fromRow(row)]
      ..sort((a, b) => a.pooja.index - b.pooja.index);
  });

  Future<void> saveService(String panditId, PanditService service) => _run(
    () => _account().from('pandit_services').upsert({
      'pandit_id': panditId,
      'pooja': service.pooja.name,
      'price_cents': service.priceCents,
      'duration_minutes': service.minutes,
      'active': service.active,
      'online_price_cents': service.onlinePriceCents,
      'price_on_request': service.priceOnRequest,
    }, onConflict: 'pandit_id,pooja'),
  );

  Future<void> removeService(String panditId, Pooja pooja) => _run(
    () => _account()
        .from('pandit_services')
        .delete()
        .eq('pandit_id', panditId)
        .eq('pooja', pooja.name),
  );

  Future<(List<WeeklyHours>, Set<DateTime>)> myHours(String panditId) async {
    final (hours, off, _) = await availability(
      panditId,
      from: DateTime.now(),
      to: DateTime.now(),
    );
    return (hours, off);
  }

  /// Replaces the weekly hours.
  Future<void> saveHours(String panditId, List<WeeklyHours> hours) =>
      _run(() async {
        final client = _account();
        await client.from('pandit_hours').delete().eq('pandit_id', panditId);
        if (hours.isNotEmpty) {
          await client.from('pandit_hours').insert([
            for (final h in hours) h.toRow(panditId),
          ]);
        }
      });

  Future<void> setDayOff(
    String panditId,
    DateTime day,
    bool off,
  ) => _run(() async {
    final date =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final table = _account().from('pandit_days_off');
    if (off) {
      await table.upsert({'pandit_id': panditId, 'day': date});
    } else {
      await table.delete().eq('pandit_id', panditId).eq('day', date);
    }
  });

  /// The pandit's requests and bookings, newest first.
  Future<List<PanditBooking>> inbox() => _run(() async {
    final rows = await _account().rpc('pandit_inbox');
    return [
      for (final row in rows as List)
        PanditBooking.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  /// Changes the meeting link of an accepted online booking.
  Future<void> setVideoLink(String bookingId, String link) => _run(
    () => _account().rpc(
      'pandit_set_video_link',
      params: {'p_booking': bookingId, 'p_link': link.trim()},
    ),
  );

  Future<void> setVidhiStep(String bookingId, int step) => _run(
    () => _account().rpc(
      'pandit_set_vidhi_step',
      params: {'p_booking': bookingId, 'p_step': step},
    ),
  );

  /// Stripe Connect: `onboard` / `dashboard` return a link; `status`
  /// returns whether payouts are on.
  Future<Object?> connect(String action) async {
    final client = _account();
    return _run(() async {
      final res = await client.functions.invoke(
        connectFunction,
        body: {'action': action},
      );
      final data = res.data as Map?;
      if (data?['url'] case final String url) return Uri.parse(url);
      return data?['payouts_enabled'] as bool?;
    });
  }

  // -------------------------------------------------------- registration

  /// Saves registration fields (only the columns the pandit may write).
  Future<void> updateFields(String panditId, Map<String, Object?> fields) =>
      _run(() => _account().from('pandits').update(fields).eq('id', panditId));

  /// Uploads a file into the pandit's own folder and returns its path,
  /// e.g. `<user id>/address-1712345678.jpg`.
  Future<String> uploadFile({
    required String bucket,
    required String name,
    required Uint8List bytes,
    required String contentType,
  }) => _run(() async {
    final client = _account();
    final path = '${client.auth.currentUser!.id}/$name';
    await client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return path;
  });

  /// Public address of a photo in the pandit-photos bucket.
  String? photoUrl(String? path) {
    if (path == null || !AppInitialization.supabaseAvailable) return null;
    return AppInitialization.supabase.storage
        .from(photoBucket)
        .getPublicUrl(path);
  }

  /// A short-lived link to a private document (the owner or an admin).
  Future<Uri> documentLink(String path) => _run(() async {
    final url = await _account().storage
        .from(docsBucket)
        .createSignedUrl(path, 300);
    return Uri.parse(url);
  });

  /// Stripe Identity: `start` returns the verification page (or null when
  /// already verified); `status` refreshes the result.
  Future<Uri?> identity(String action) async {
    final client = _account();
    return _run(() async {
      final res = await client.functions.invoke(
        identityFunction,
        body: {'action': action},
      );
      final url = (res.data as Map?)?['url'];
      return url is String ? Uri.parse(url) : null;
    });
  }

  /// Records an uploaded proof of address; returns the address status.
  Future<String?> submitAddressDocument(String path, String type) => _run(
    () async =>
        await _account().rpc(
              'pandit_submit_address_doc',
              params: {'p_path': path, 'p_type': type},
            )
            as String?,
  );

  /// India: records an uploaded ID for an admin to check (also the proof
  /// of address when [showsAddress]); returns the identity status.
  Future<String?> submitIdDocument(
    String path,
    String type, {
    bool showsAddress = false,
  }) => _run(
    () async =>
        await _account().rpc(
              'pandit_submit_id_doc',
              params: {
                'p_path': path,
                'p_type': type,
                'p_shows_address': showsAddress,
              },
            )
            as String?,
  );

  /// India: records the selfie that goes with the uploaded ID.
  Future<String?> submitIdSelfie(String path) => _run(
    () async =>
        await _account().rpc(
              'pandit_submit_id_selfie',
              params: {'p_path': path},
            )
            as String?,
  );

  /// India: the commission due and where to pay it.
  Future<PanditCommission> myCommission() => _run(() async {
    final rows = await _account().rpc('my_commission');
    final list = rows as List;
    return list.isEmpty
        ? const PanditCommission()
        : PanditCommission.fromRow(
            Map<String, dynamic>.from(list.first as Map),
          );
  });

  /// India: the pandit's reported commission payments, newest first.
  Future<List<CommissionPayment>> myCommissionPayments(String panditId) =>
      _run(() async {
        final rows = await _account()
            .from('pandit_commission_payments')
            .select()
            .eq('pandit_id', panditId)
            .order('created_at', ascending: false)
            .limit(30);
        return [for (final row in rows) CommissionPayment.fromRow(row)];
      });

  /// India: reports a UPI payment of commission (amount and UTR).
  Future<void> reportCommissionPayment(int amountCents, String utr) => _run(
    () => _account().rpc(
      'pandit_report_commission_payment',
      params: {'p_amount_cents': amountCents, 'p_utr': utr.trim()},
    ),
  );

  /// Sends the application for review. Throws [PanditRefused] with
  /// `incomplete:<part>` when something is missing.
  Future<void> submitApplication() =>
      _run(() => _account().rpc('pandit_submit_application'));

  /// Admin: address document verdict, references checked, or an identity
  /// decision after a mismatch.
  Future<void> adminReview(
    String panditId, {
    AddressStatus? address,
    bool? refereesChecked,
    IdStatus? identity,
    String? note,
  }) => _run(
    () => _account().rpc(
      'admin_review_pandit',
      params: {
        'p_pandit': panditId,
        'p_address_status': address?.db,
        'p_referees_checked': refereesChecked,
        'p_id_status': identity?.db,
        'p_note': note,
      },
    ),
  );

  // --------------------------------------------------------------- admin

  Future<bool> isAdmin() async {
    try {
      final client = _account();
      return await client.rpc('is_app_admin') == true;
    } catch (_) {
      return false;
    }
  }

  Future<List<PanditProfile>> adminPandits() => _run(() async {
    final rows = await _account().rpc('admin_pandits');
    return [
      for (final row in rows as List)
        PanditProfile.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  Future<void> setPanditStatus(
    String panditId,
    PanditStatus status, {
    String? note,
  }) => _run(
    () => _account().rpc(
      'admin_set_pandit_status',
      params: {'p_pandit': panditId, 'p_status': status.name, 'p_note': note},
    ),
  );

  /// Admin: reported commission payments, waiting ones first.
  Future<List<CommissionPayment>> adminCommissionPayments() => _run(() async {
    final rows = await _account().rpc('admin_commission_payments');
    return [
      for (final row in rows as List)
        CommissionPayment.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  });

  /// Admin: what each Indian pandit owes, by pandit id.
  Future<Map<String, PanditCommission>> adminPanditDues() => _run(() async {
    final rows = await _account().rpc('admin_pandit_dues');
    return {
      for (final row in (rows as List).cast<Map>())
        row['pandit_id'] as String: PanditCommission.fromRow(
          Map<String, dynamic>.from(row),
        ),
    };
  });

  /// Admin: the money arrived (confirm) or didn't (reject, with a reason).
  Future<void> decideCommissionPayment(
    String paymentId, {
    required bool confirm,
    String? note,
  }) => _run(
    () => _account().rpc(
      'admin_decide_commission_payment',
      params: {'p_payment': paymentId, 'p_confirm': confirm, 'p_note': note},
    ),
  );

  Future<List<Map<String, dynamic>>> adminIssues() => _run(() async {
    final rows = await _account().rpc('admin_pandit_issues');
    return [
      for (final row in rows as List) Map<String, dynamic>.from(row as Map),
    ];
  });
}
