/// Book a Pandit: poojas, pandits, their hours and bookings.
library;

/// Poojas a pandit can be booked for. The names match the `pooja` column.
enum Pooja {
  satyanarayan(120),
  grihaPravesh(180),
  ganesh(90),
  lakshmi(90),
  rudrabhishek(120),
  navgraha(150),
  havan(90),
  vastuShanti(180),
  sundarkand(150),
  mahamrityunjaya(120),
  namkaran(60),
  mundan(60),
  annaprashan(60),
  upanayana(240),
  vivah(300),
  shraddh(120),
  kaalSarp(150),
  consultation(60);

  /// A typical length, offered as the default when a pandit adds it.
  final int typicalMinutes;

  const Pooja(this.typicalMinutes);

  static Pooja? byName(String? name) => values.asNameMap()[name];
}

/// Languages a pandit can perform in, with their own names.
const panditLanguages = <String, String>{
  'hi': 'हिन्दी',
  'en': 'English',
  'sa': 'संस्कृतम्',
  'mr': 'मराठी',
  'gu': 'ગુજરાતી',
  'bn': 'বাংলা',
  'pa': 'ਪੰਜਾਬੀ',
  'ta': 'தமிழ்',
  'te': 'తెలుగు',
  'kn': 'ಕನ್ನಡ',
  'ml': 'മലയാളം',
  'or': 'ଓଡ଼ିଆ',
};

/// Life of a booking, as with a ride request.
enum PanditBookingStatus {
  /// Next date of a monthly / yearly booking, waiting for the family.
  due('due'),
  pendingPayment('pending_payment'),
  requested('requested'),
  accepted('accepted'),
  onTheWay('on_the_way'),
  inProgress('in_progress'),
  completed('completed'),
  declined('declined'),
  expired('expired'),
  cancelled('cancelled');

  final String db;

  const PanditBookingStatus(this.db);

  static PanditBookingStatus parse(String? value) => values.firstWhere(
    (s) => s.db == value,
    orElse: () => PanditBookingStatus.cancelled,
  );

  /// Still going ahead (or waiting to).
  bool get isOpen => const {
    PanditBookingStatus.due,
    PanditBookingStatus.pendingPayment,
    PanditBookingStatus.requested,
    PanditBookingStatus.accepted,
    PanditBookingStatus.onTheWay,
    PanditBookingStatus.inProgress,
  }.contains(this);

  /// The family can follow the live vidhi.
  bool get isConfirmed => const {
    PanditBookingStatus.accepted,
    PanditBookingStatus.onTheWay,
    PanditBookingStatus.inProgress,
    PanditBookingStatus.completed,
  }.contains(this);
}

enum RepeatRule { none, monthly, yearly }

/// Where the pooja happens: the pandit comes to the family's home, or
/// performs it live on video.
enum PanditMode {
  home,
  online;

  static PanditMode parse(String? value) =>
      value == 'online' ? PanditMode.online : PanditMode.home;
}

/// One name the pandit takes in the sankalp, with the family's gotra.
class SankalpName {
  final String name;
  final String? gotra;
  final String? relation;

  const SankalpName({required this.name, this.gotra, this.relation});

  factory SankalpName.fromJson(Map<String, dynamic> json) => SankalpName(
    name: json['name'] as String? ?? '',
    gotra: json['gotra'] as String?,
    relation: json['relation'] as String?,
  );

  Map<String, Object> toJson() => {
    'name': name.trim(),
    if ((gotra ?? '').trim().isNotEmpty) 'gotra': gotra!.trim(),
    if ((relation ?? '').trim().isNotEmpty) 'relation': relation!.trim(),
  };

  /// "Ritesh (Kashyap gotra)".
  String label(String Function(String gotra) gotraLabel) =>
      (gotra ?? '').isEmpty ? name : '$name (${gotraLabel(gotra!)})';
}

/// The lowest price of one pooja among the pandits on offer.
class PoojaPrice {
  final Pooja pooja;
  final int minPriceCents;
  final int pandits;

  const PoojaPrice(this.pooja, this.minPriceCents, this.pandits);
}

/// A pandit in "Top pandits near you".
class TopPandit {
  final String id;
  final String name;
  final List<String> languages;
  final int? yearsExperience;
  final double? rating;
  final int ratingCount;
  final String? city;
  final String? state;
  final double? distanceMiles;
  final String? photoPath;
  final int fromPriceCents;

  const TopPandit({
    required this.id,
    required this.name,
    this.languages = const [],
    this.yearsExperience,
    this.rating,
    this.ratingCount = 0,
    this.city,
    this.state,
    this.distanceMiles,
    this.photoPath,
    required this.fromPriceCents,
  });

  factory TopPandit.fromRow(Map<String, dynamic> row) => TopPandit(
    id: row['id'] as String,
    name: row['display_name'] as String,
    languages: _strings(row['languages']),
    yearsExperience: (row['years_experience'] as num?)?.toInt(),
    rating: (row['rating_avg'] as num?)?.toDouble(),
    ratingCount: (row['rating_count'] as num?)?.toInt() ?? 0,
    city: row['city'] as String?,
    state: row['state'] as String?,
    distanceMiles: (row['distance_miles'] as num?)?.toDouble(),
    photoPath: row['photo_path'] as String?,
    fromPriceCents: (row['from_price_cents'] as num?)?.toInt() ?? 0,
  );

  String get place => [city, state].whereType<String>().join(', ');
}

/// Ways to send booking updates.
enum ContactChannel { email, sms, whatsapp }

/// A pandit in search results, with the price of the chosen pooja.
class PanditMatch {
  final String id;
  final String name;
  final String? bio;
  final List<String> languages;
  final int? yearsExperience;
  final double? rating;
  final int ratingCount;
  final String timeZone;
  final String? city;
  final String? state;

  /// Null for online searches without a ZIP code.
  final double? distanceMiles;
  final String serviceId;
  final int priceCents;
  final int minutes;

  /// Path in the public pandit-photos bucket.
  final String? photoPath;
  final String? qualification;

  const PanditMatch({
    required this.id,
    required this.name,
    this.bio,
    this.languages = const [],
    this.yearsExperience,
    this.rating,
    this.ratingCount = 0,
    this.timeZone = 'America/Chicago',
    this.city,
    this.state,
    this.distanceMiles,
    required this.serviceId,
    required this.priceCents,
    required this.minutes,
    this.photoPath,
    this.qualification,
  });

  factory PanditMatch.fromRow(Map<String, dynamic> row) => PanditMatch(
    id: row['id'] as String,
    name: row['display_name'] as String,
    bio: row['bio'] as String?,
    languages: _strings(row['languages']),
    yearsExperience: (row['years_experience'] as num?)?.toInt(),
    rating: (row['rating_avg'] as num?)?.toDouble(),
    ratingCount: (row['rating_count'] as num?)?.toInt() ?? 0,
    timeZone: row['time_zone'] as String? ?? 'America/Chicago',
    city: row['city'] as String?,
    state: row['state'] as String?,
    distanceMiles: (row['distance_miles'] as num?)?.toDouble(),
    serviceId: row['service_id'] as String,
    priceCents: (row['price_cents'] as num).toInt(),
    minutes: (row['duration_minutes'] as num).toInt(),
    photoPath: row['photo_path'] as String?,
    qualification: row['qualification'] as String?,
  );

  String get place => [city, state].whereType<String>().join(', ');
}

/// Opening hours on one weekday (1 = Monday … 7 = Sunday), in minutes
/// from local midnight in the pandit's time zone.
class WeeklyHours {
  final int weekday;
  final int startMinute;
  final int endMinute;

  const WeeklyHours(this.weekday, this.startMinute, this.endMinute);

  factory WeeklyHours.fromRow(Map<String, dynamic> row) => WeeklyHours(
    (row['weekday'] as num).toInt(),
    (row['start_minute'] as num).toInt(),
    (row['end_minute'] as num).toInt(),
  );

  Map<String, Object> toRow(String panditId) => {
    'pandit_id': panditId,
    'weekday': weekday,
    'start_minute': startMinute,
    'end_minute': endMinute,
  };

  @override
  bool operator ==(Object other) =>
      other is WeeklyHours &&
      other.weekday == weekday &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute;

  @override
  int get hashCode => Object.hash(weekday, startMinute, endMinute);
}

/// One pooja a pandit offers.
class PanditService {
  final String? id;
  final Pooja pooja;
  final int priceCents;
  final int minutes;
  final bool active;

  /// Price when performed online; null when not offered online.
  final int? onlinePriceCents;

  const PanditService({
    this.id,
    required this.pooja,
    required this.priceCents,
    required this.minutes,
    this.active = true,
    this.onlinePriceCents,
  });

  static PanditService? fromRow(Map<String, dynamic> row) {
    final pooja = Pooja.byName(row['pooja'] as String?);
    if (pooja == null) return null;
    return PanditService(
      id: row['id'] as String?,
      pooja: pooja,
      priceCents: (row['price_cents'] as num).toInt(),
      minutes: (row['duration_minutes'] as num).toInt(),
      active: row['active'] as bool? ?? true,
      onlinePriceCents: (row['online_price_cents'] as num?)?.toInt(),
    );
  }
}

enum PanditStatus { pending, approved, suspended }

/// The signed-in pandit's own profile.
class PanditProfile {
  final String? id;
  final String name;
  final String? bio;
  final String phone;
  final String? email;
  final List<ContactChannel> contact;
  final List<String> languages;
  final int? yearsExperience;
  final String zip;
  final int radiusMiles;
  final String timeZone;
  final PanditStatus status;
  final String? adminNote;
  final bool hasStripeAccount;
  final bool payoutsEnabled;
  final double? rating;
  final int ratingCount;

  // Registration details.
  final String? legalName;
  final DateTime? dateOfBirth;
  final String? street;
  final String? city;
  final String? state;
  final String? photoPath;
  final String? training;
  final String? institution;
  final String? qualification;
  final List<String> specialities;
  final List<String> certificatePaths;
  final String? currentWork;
  final String? templeName;
  final String? templeRole;
  final int? templeSince;
  final String? freeDays;
  final List<Referee> referees;

  // Verification (set by the server and admins).
  final IdStatus idStatus;
  final String? idVerifiedName;
  final String? idNote;
  final AddressStatus addressStatus;
  final String? addressDocPath;
  final String? addressNote;
  final bool refereesChecked;
  final DateTime? submittedAt;

  /// Also performs poojas live on video.
  final bool offersOnline;

  /// Default meeting link for online poojas.
  final String? videoLink;

  const PanditProfile({
    this.id,
    required this.name,
    this.bio,
    required this.phone,
    this.email,
    this.contact = ContactChannel.values,
    this.languages = const [],
    this.yearsExperience,
    required this.zip,
    this.radiusMiles = 25,
    this.timeZone = 'America/Chicago',
    this.status = PanditStatus.pending,
    this.adminNote,
    this.hasStripeAccount = false,
    this.payoutsEnabled = false,
    this.rating,
    this.ratingCount = 0,
    this.legalName,
    this.dateOfBirth,
    this.street,
    this.city,
    this.state,
    this.photoPath,
    this.training,
    this.institution,
    this.qualification,
    this.specialities = const [],
    this.certificatePaths = const [],
    this.currentWork,
    this.templeName,
    this.templeRole,
    this.templeSince,
    this.freeDays,
    this.referees = const [],
    this.idStatus = IdStatus.notStarted,
    this.idVerifiedName,
    this.idNote,
    this.addressStatus = AddressStatus.notStarted,
    this.addressDocPath,
    this.addressNote,
    this.refereesChecked = false,
    this.submittedAt,
    this.offersOnline = false,
    this.videoLink,
  });

  factory PanditProfile.fromRow(Map<String, dynamic> row) => PanditProfile(
    id: row['id'] as String?,
    name: row['display_name'] as String,
    bio: row['bio'] as String?,
    phone: row['phone'] as String,
    email: row['email'] as String?,
    contact: [
      for (final c in _strings(row['contact_pref']))
        ?ContactChannel.values.asNameMap()[c],
    ],
    languages: _strings(row['languages']),
    yearsExperience: (row['years_experience'] as num?)?.toInt(),
    zip: row['zip'] as String,
    radiusMiles: (row['service_radius_miles'] as num?)?.toInt() ?? 25,
    timeZone: row['time_zone'] as String? ?? 'America/Chicago',
    status:
        PanditStatus.values.asNameMap()[row['status']] ?? PanditStatus.pending,
    adminNote: row['admin_note'] as String?,
    hasStripeAccount: row['stripe_account_id'] != null,
    payoutsEnabled: row['payouts_enabled'] as bool? ?? false,
    rating: (row['rating_avg'] as num?)?.toDouble(),
    ratingCount: (row['rating_count'] as num?)?.toInt() ?? 0,
    legalName: row['legal_name'] as String?,
    dateOfBirth: DateTime.tryParse('${row['date_of_birth'] ?? ''}'),
    street: row['street'] as String?,
    city: row['city'] as String?,
    state: row['state'] as String?,
    photoPath: row['photo_path'] as String?,
    training: row['training'] as String?,
    institution: row['institution'] as String?,
    qualification: row['qualification'] as String?,
    specialities: _strings(row['specialities']),
    certificatePaths: _strings(row['certificate_paths']),
    currentWork: row['current_work'] as String?,
    templeName: row['temple_name'] as String?,
    templeRole: row['temple_role'] as String?,
    templeSince: (row['temple_since'] as num?)?.toInt(),
    freeDays: row['free_days'] as String?,
    referees: [
      for (final r
          in row['referees'] is List ? row['referees'] as List : const [])
        if (r is Map) Referee.fromJson(Map<String, dynamic>.from(r)),
    ],
    idStatus: IdStatus.parse(row['id_status'] as String?),
    idVerifiedName: row['id_verified_name'] as String?,
    idNote: row['id_note'] as String?,
    addressStatus: AddressStatus.parse(row['address_status'] as String?),
    addressDocPath: row['address_doc_path'] as String?,
    addressNote: row['address_note'] as String?,
    refereesChecked: row['referees_checked'] as bool? ?? false,
    submittedAt: DateTime.tryParse('${row['submitted_at'] ?? ''}'),
    offersOnline: row['offers_online'] as bool? ?? false,
    videoLink: row['video_link'] as String?,
  );

  /// Columns the pandit may write themselves.
  Map<String, Object?> toWrite() => {
    'display_name': name.trim(),
    'bio': bio?.trim().isEmpty ?? true ? null : bio!.trim(),
    'phone': phone.trim(),
    'email': email?.trim().isEmpty ?? true ? null : email!.trim(),
    'contact_pref': [for (final c in contact) c.name],
    'languages': languages,
    'years_experience': yearsExperience,
    'zip': zip.trim(),
    'service_radius_miles': radiusMiles,
    'time_zone': timeZone,
  };

  /// Can appear in search: approved and able to receive payments.
  bool get isListed => status == PanditStatus.approved && payoutsEnabled;

  bool get isSubmitted => submittedAt != null;

  /// Identity and address both checked: an admin may approve.
  bool get isVerified =>
      idStatus == IdStatus.verified && addressStatus.isVerified;

  /// The first registration step (1–8) still to do; 9 when all are done.
  int get nextStep {
    if (legalName == null || street == null || languages.isEmpty) return 2;
    if (training == null) return 3;
    if (currentWork == null || referees.length < 2) return 4;
    if (idStatus == IdStatus.notStarted || idStatus == IdStatus.requiresInput) {
      return 5;
    }
    if (addressStatus == AddressStatus.notStarted ||
        addressStatus == AddressStatus.rejected) {
      return 6;
    }
    return isSubmitted ? 9 : 7;
  }
}

/// Someone who can vouch for a pandit.
class Referee {
  final String name;
  final String phone;
  final String relation;

  const Referee({required this.name, required this.phone, this.relation = ''});

  factory Referee.fromJson(Map<String, dynamic> json) => Referee(
    name: '${json['name'] ?? ''}',
    phone: '${json['phone'] ?? ''}',
    relation: '${json['relation'] ?? ''}',
  );

  Map<String, String> toJson() => {
    'name': name.trim(),
    'phone': phone.trim(),
    'relation': relation.trim(),
  };
}

/// Stripe Identity check of the pandit's ID and selfie.
enum IdStatus {
  notStarted('not_started'),
  pending('pending'),
  processing('processing'),
  verified('verified'),
  requiresInput('requires_input'),

  /// Stripe verified the ID but the name or age doesn't fit: an admin decides.
  review('review');

  final String db;

  const IdStatus(this.db);

  static IdStatus parse(String? v) =>
      values.firstWhere((s) => s.db == v, orElse: () => IdStatus.notStarted);
}

enum AddressStatus {
  notStarted('not_started'),

  /// The address on the ID equals the home address.
  idMatch('id_match'),

  /// Proof of address uploaded, waiting for an admin.
  submitted('submitted'),
  verified('verified'),
  rejected('rejected');

  final String db;

  const AddressStatus(this.db);

  static AddressStatus parse(String? v) => values.firstWhere(
    (s) => s.db == v,
    orElse: () => AddressStatus.notStarted,
  );

  bool get isVerified =>
      this == AddressStatus.idMatch || this == AddressStatus.verified;
}

/// A booking, as the family or the pandit sees it. For the pandit, the
/// address and phone are empty until they accept.
class PanditBooking {
  final String id;
  final String? panditId;
  final String? panditName;

  /// Shown to the family once the pandit has accepted.
  final String? panditPhone;
  final String panditTimeZone;
  final Pooja? pooja;
  final String poojaKey;
  final DateTime slotStart;
  final DateTime slotEnd;
  final PanditBookingStatus status;
  final DateTime? respondBy;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String zip;
  final String? city;
  final String? notes;
  final RepeatRule repeat;
  final int priceCents;
  final int feeCents;
  final int refundedCents;
  final int vidhiStep;
  final String? issueStatus;
  final String? panditNote;
  final String? cancelledBy;
  final bool reviewed;
  final PanditMode mode;

  /// The pandit's meeting link for an online pooja, once accepted.
  final String? videoLink;
  final bool shipPrasad;
  final List<SankalpName> sankalp;

  /// When the pandit's share was sent (24 hours after the pooja).
  final DateTime? paidOutAt;
  final int? payoutCents;

  const PanditBooking({
    required this.id,
    this.panditId,
    this.panditName,
    this.panditPhone,
    this.panditTimeZone = 'America/Chicago',
    required this.pooja,
    required this.poojaKey,
    required this.slotStart,
    required this.slotEnd,
    required this.status,
    this.respondBy,
    required this.name,
    this.phone,
    this.email,
    this.address,
    required this.zip,
    this.city,
    this.notes,
    this.repeat = RepeatRule.none,
    required this.priceCents,
    this.feeCents = 0,
    this.refundedCents = 0,
    this.vidhiStep = 0,
    this.issueStatus,
    this.panditNote,
    this.cancelledBy,
    this.reviewed = false,
    this.mode = PanditMode.home,
    this.videoLink,
    this.shipPrasad = false,
    this.sankalp = const [],
    this.paidOutAt,
    this.payoutCents,
  });

  factory PanditBooking.fromRow(Map<String, dynamic> row) {
    return PanditBooking(
      id: row['id'] as String,
      panditId: row['pandit_id'] as String?,
      panditName: row['pandit_name'] as String?,
      panditPhone: row['pandit_phone'] as String?,
      panditTimeZone: row['pandit_time_zone'] as String? ?? 'America/Chicago',
      pooja: Pooja.byName(row['pooja'] as String?),
      poojaKey: row['pooja'] as String? ?? '',
      slotStart: DateTime.parse(row['slot_start'] as String).toUtc(),
      slotEnd: DateTime.parse(row['slot_end'] as String).toUtc(),
      status: PanditBookingStatus.parse(row['status'] as String?),
      respondBy: row['respond_by'] == null
          ? null
          : DateTime.parse(row['respond_by'] as String).toUtc(),
      name: row['name'] as String? ?? '',
      phone: row['phone'] as String?,
      email: row['email'] as String?,
      address: row['address'] as String?,
      zip: row['zip'] as String? ?? '',
      city: row['city'] as String?,
      notes: row['notes'] as String?,
      repeat: RepeatRule.values.asNameMap()[row['repeat']] ?? RepeatRule.none,
      priceCents: (row['price_cents'] as num?)?.toInt() ?? 0,
      feeCents: (row['fee_cents'] as num?)?.toInt() ?? 0,
      refundedCents: (row['refunded_cents'] as num?)?.toInt() ?? 0,
      vidhiStep: (row['vidhi_step'] as num?)?.toInt() ?? 0,
      issueStatus: row['issue_status'] as String?,
      panditNote: row['pandit_note'] as String?,
      cancelledBy: row['cancelled_by'] as String?,
      reviewed: row['reviewed'] as bool? ?? false,
      mode: PanditMode.parse(row['mode'] as String?),
      videoLink: row['video_link'] as String?,
      shipPrasad: row['ship_prasad'] as bool? ?? false,
      paidOutAt: DateTime.tryParse('${row['paid_out_at'] ?? ''}'),
      payoutCents: (row['payout_cents'] as num?)?.toInt(),
      sankalp: [
        for (final e in row['sankalp'] is List ? row['sankalp'] as List : [])
          if (e is Map) SankalpName.fromJson(Map<String, dynamic>.from(e)),
      ],
    );
  }

  bool get isOnline => mode == PanditMode.online;

  /// What the pandit receives after the commission.
  int get earningsCents => priceCents - feeCents;

  int get minutes => slotEnd.difference(slotStart).inMinutes;
}

/// A family's rating of a completed pooja.
class PanditReview {
  final int rating;
  final String? comment;
  final DateTime createdAt;

  const PanditReview({
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory PanditReview.fromRow(Map<String, dynamic> row) => PanditReview(
    rating: (row['rating'] as num).toInt(),
    comment: row['comment'] as String?,
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}

/// Marketplace rules from the `pandit_settings` row.
class PanditRules {
  final double commissionPct;
  final int respondHours;
  final int minNoticeHours;
  final int bookingDays;
  final int freeCancelHours;

  const PanditRules({
    this.commissionPct = 15,
    this.respondHours = 12,
    this.minNoticeHours = 24,
    this.bookingDays = 60,
    this.freeCancelHours = 24,
  });

  /// The pandit's share of their price, in percent (85 at 15% commission).
  int get keepPct => (100 - commissionPct).round();

  factory PanditRules.fromRow(Map<String, dynamic> row) => PanditRules(
    commissionPct: (row['commission_pct'] as num?)?.toDouble() ?? 15,
    respondHours: (row['respond_hours'] as num?)?.toInt() ?? 12,
    minNoticeHours: (row['min_notice_hours'] as num?)?.toInt() ?? 24,
    bookingDays: (row['booking_days'] as num?)?.toInt() ?? 60,
    freeCancelHours: (row['free_cancel_hours'] as num?)?.toInt() ?? 24,
  );
}

/// "$251" or "$251.50".
String formatUsd(int cents) {
  final dollars = cents ~/ 100;
  final rest = cents % 100;
  final whole = dollars.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return rest == 0 ? '\$$whole' : '\$$whole.${rest.toString().padLeft(2, '0')}';
}

/// An https meeting link (Zoom, Google Meet…), as the server accepts.
bool isMeetingLink(String value) {
  final v = value.trim();
  return v.length <= 300 && RegExp(r'^https://\S+$').hasMatch(v);
}

/// A US ZIP code: exactly five digits.
bool isUsZip(String value) => RegExp(r'^\d{5}$').hasMatch(value.trim());

List<String> _strings(Object? value) =>
    value is List ? [for (final v in value) '$v'] : const [];
