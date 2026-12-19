/// Book a Pandit: poojas, pandits, their hours and bookings.
library;

import '../../../core/config/app_edition.dart';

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

  /// Poojas families can search for and book in this app. The App Store
  /// pooja app leaves out the planet shanti poojas and consultations.
  static List<Pooja> get offered => AppEdition.pooja
      ? [
          for (final p in values)
            if (p != navgraha && p != kaalSarp && p != consultation) p,
        ]
      : values;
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

/// Where a pandit works. In the US families pay by card through the app;
/// in India they pay the pandit directly (UPI or cash) and prices are in
/// rupees.
enum PanditCountry {
  us('US', 'usd'),
  india('IN', 'inr');

  /// "US" / "IN", as the database stores it.
  final String code;

  /// "usd" / "inr".
  final String currency;

  const PanditCountry(this.code, this.currency);

  static PanditCountry parse(String? code) =>
      code == 'IN' ? PanditCountry.india : PanditCountry.us;

  /// Families pay the pandit themselves; nothing is charged in the app.
  bool get paysDirect => this == PanditCountry.india;

  /// A 5-digit ZIP in the US, a 6-digit PIN in India.
  bool isPostalCode(String value) =>
      this == PanditCountry.us ? isUsZip(value) : isIndianPin(value);

  /// The lowest and highest price a pandit may set, in cents / paise.
  (int, int) get priceRange =>
      this == PanditCountry.us ? (1000, 1000000) : (10000, 50000000);

  /// India for devices set to Indian time, the US otherwise.
  static PanditCountry forTimeZone(String? zone) =>
      const {'Asia/Kolkata', 'Asia/Calcutta'}.contains(zone)
      ? PanditCountry.india
      : PanditCountry.us;

  /// The country of a postal code, or null when it is neither.
  static PanditCountry? ofPostalCode(String value) => isUsZip(value)
      ? PanditCountry.us
      : isIndianPin(value)
      ? PanditCountry.india
      : null;
}

/// A place in India for the search box: its PIN, area and district.
class IndiaPlace {
  final String pin;
  final String? area;
  final String? district;
  final String? state;

  const IndiaPlace({required this.pin, this.area, this.district, this.state});

  factory IndiaPlace.fromRow(Map<String, dynamic> row) => IndiaPlace(
    pin: row['pin'] as String,
    area: row['area'] as String?,
    district: row['district'] as String?,
    state: row['state'] as String?,
  );

  /// "Kothrud, Pune, MH".
  String get label => [
    area,
    if (district != null && district != area) district,
    state,
  ].whereType<String>().join(', ');
}

/// The lowest price of one pooja among the pandits on offer.
class PoojaPrice {
  final Pooja pooja;

  /// Null when every pandit quotes this pooja on request.
  final int? minPriceCents;
  final int pandits;
  final String currency;

  const PoojaPrice(
    this.pooja,
    this.minPriceCents,
    this.pandits, [
    this.currency = 'usd',
  ]);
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

  /// Null when all their poojas are priced on request.
  final int? fromPriceCents;
  final String currency;
  final PanditCountry country;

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
    this.currency = 'usd',
    this.country = PanditCountry.us,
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
    fromPriceCents: (row['from_price_cents'] as num?)?.toInt(),
    currency: row['currency'] as String? ?? 'usd',
    country: PanditCountry.parse(row['country'] as String?),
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

  /// Null when the pandit quotes the price on request (India).
  final int? priceCents;
  final int minutes;

  /// Path in the public pandit-photos bucket.
  final String? photoPath;
  final String? qualification;
  final bool priceOnRequest;
  final String currency;
  final PanditCountry country;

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
    this.priceOnRequest = false,
    this.currency = 'usd',
    this.country = PanditCountry.us,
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
    priceCents: (row['price_cents'] as num?)?.toInt(),
    minutes: (row['duration_minutes'] as num).toInt(),
    photoPath: row['photo_path'] as String?,
    qualification: row['qualification'] as String?,
    priceOnRequest: row['price_on_request'] as bool? ?? false,
    currency: row['currency'] as String? ?? 'usd',
    country: PanditCountry.parse(row['country'] as String?),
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

  /// Null when the price is given on request (India only).
  final int? priceCents;
  final int minutes;
  final bool active;

  /// Price when performed online; null when not offered online (or, with
  /// [priceOnRequest], quoted on request).
  final int? onlinePriceCents;

  /// India: the pandit quotes the price for each booking when accepting.
  final bool priceOnRequest;

  const PanditService({
    this.id,
    required this.pooja,
    required this.priceCents,
    required this.minutes,
    this.active = true,
    this.onlinePriceCents,
    this.priceOnRequest = false,
  });

  static PanditService? fromRow(Map<String, dynamic> row) {
    final pooja = Pooja.byName(row['pooja'] as String?);
    if (pooja == null) return null;
    return PanditService(
      id: row['id'] as String?,
      pooja: pooja,
      priceCents: (row['price_cents'] as num?)?.toInt(),
      minutes: (row['duration_minutes'] as num).toInt(),
      active: row['active'] as bool? ?? true,
      onlinePriceCents: (row['online_price_cents'] as num?)?.toInt(),
      priceOnRequest: row['price_on_request'] as bool? ?? false,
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

  /// US ZIP code (empty in India).
  final String zip;

  /// India: 6-digit PIN code.
  final String? pin;
  final PanditCountry country;

  /// India: where families pay the pandit.
  final String? upiId;

  /// India: the uploaded ID an admin checks.
  final String? idDocPath;
  final String? idDocType;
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

  /// Goes to families' homes (false: online only).
  final bool offersHome;

  /// A second number and email to reach the pandit (admins only).
  final String? altPhone;
  final String? altEmail;

  /// India: the selfie an admin matches with the uploaded ID.
  final String? idSelfiePath;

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
    this.pin,
    this.country = PanditCountry.us,
    this.upiId,
    this.idDocPath,
    this.idDocType,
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
    this.offersHome = true,
    this.altPhone,
    this.altEmail,
    this.idSelfiePath,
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
    zip: row['zip'] as String? ?? '',
    pin: row['pin'] as String?,
    country: PanditCountry.parse(row['country'] as String?),
    upiId: row['upi_id'] as String?,
    idDocPath: row['id_doc_path'] as String?,
    idDocType: row['id_doc_type'] as String?,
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
    offersHome: row['offers_home'] as bool? ?? true,
    altPhone: row['alt_phone'] as String?,
    altEmail: row['alt_email'] as String?,
    idSelfiePath: row['id_selfie_path'] as String?,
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
    'country': country.code,
    'zip': country == PanditCountry.us ? zip.trim() : null,
    'pin': country == PanditCountry.india ? pin?.trim() : null,
    'service_radius_miles': radiusMiles,
    'time_zone': timeZone,
  };

  /// Can appear in search: approved and able to be paid (Stripe payouts
  /// in the US, a UPI ID in India).
  bool get isListed =>
      status == PanditStatus.approved &&
      (country == PanditCountry.india ? upiId != null : payoutsEnabled);

  /// The ZIP or PIN of their home.
  String get postalCode => country == PanditCountry.india ? (pin ?? '') : zip;

  /// India: verified by an admin from an uploaded ID instead of Stripe.
  bool get usesIdUpload => country == PanditCountry.india;

  /// India: a selfie goes with the uploaded ID until an admin accepts it.
  bool get needsSelfie => usesIdUpload && idStatus != IdStatus.verified;

  bool get isSubmitted => submittedAt != null;

  /// Identity and address both checked: an admin may approve.
  bool get isVerified =>
      idStatus == IdStatus.verified && addressStatus.isVerified;

  /// The first registration step (1–8) still to do; 9 when all are done.
  int get nextStep {
    if (legalName == null || street == null || languages.isEmpty) return 2;
    if (training == null) return 3;
    if (currentWork == null || referees.length < 2) return 4;
    if (idStatus == IdStatus.notStarted ||
        idStatus == IdStatus.requiresInput ||
        (needsSelfie && idSelfiePath == null)) {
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

  /// "usd" or "inr".
  final String currency;

  /// India: the family pays the pandit directly (UPI or cash); no card.
  final bool payDirect;

  /// False while a pay-direct request waits for the pandit's price.
  final bool priceKnown;

  /// India: where to pay the pandit, once they accepted.
  final String? panditUpiId;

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
    this.currency = 'usd',
    this.payDirect = false,
    this.priceKnown = true,
    this.panditUpiId,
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
      currency: row['currency'] as String? ?? 'usd',
      payDirect: row['pay_direct'] as bool? ?? false,
      priceKnown: row['price_cents'] != null,
      panditUpiId: row['pandit_upi_id'] as String?,
      sankalp: [
        for (final e in row['sankalp'] is List ? row['sankalp'] as List : [])
          if (e is Map) SankalpName.fromJson(Map<String, dynamic>.from(e)),
      ],
    );
  }

  bool get isOnline => mode == PanditMode.online;

  /// What the pandit receives after the commission.
  int get earningsCents => priceCents - feeCents;

  /// "$251" or "₹2,100" (null when the price is still to be quoted).
  String? get priceLabel =>
      priceKnown ? formatMoney(priceCents, currency) : null;

  int get minutes => slotEnd.difference(slotStart).inMinutes;
}

/// A family's rating of a completed pooja.
/// A review a family wrote after a completed pooja (pandit reviews) or a
/// consultation with the RV Astro Vastu astrologer. Who wrote it is shown
/// only as a first name and initial.
class PanditReview {
  final int rating;
  final String? comment;
  final DateTime createdAt;

  /// "Meera S."; null for reviews from before names were kept.
  final String? reviewerName;

  /// The pooja's name ([Pooja.name]) or the consultation topic.
  final String? pooja;
  final String? topic;
  final DateTime? updatedAt;

  /// The pandit's (or RV Astro Vastu's) public answer.
  final String? reply;
  final DateTime? repliedAt;

  /// The booking (pandit reviews) or review id (consultations), for the
  /// pandit's and admin's lists.
  final String? id;

  /// Only in the pandit's own list: an admin hid it from families.
  final bool hidden;

  const PanditReview({
    required this.rating,
    this.comment,
    required this.createdAt,
    this.reviewerName,
    this.pooja,
    this.topic,
    this.updatedAt,
    this.reply,
    this.repliedAt,
    this.id,
    this.hidden = false,
  });

  factory PanditReview.fromRow(Map<String, dynamic> row) => PanditReview(
    rating: (row['rating'] as num).toInt(),
    comment: row['comment'] as String?,
    createdAt: DateTime.parse(row['created_at'] as String),
    reviewerName: row['reviewer_name'] as String?,
    pooja: row['pooja'] as String?,
    topic: row['topic'] as String?,
    updatedAt: _time(row['updated_at']),
    reply: row['reply'] as String?,
    repliedAt: _time(row['replied_at']),
    id: (row['booking_id'] ?? row['id']) as String?,
    hidden: row['hidden'] as bool? ?? false,
  );

  static DateTime? _time(Object? v) => v is String ? DateTime.parse(v) : null;
}

/// An average of 1–5 stars over [count] reviews; null average when none.
class RatingSummary {
  final double? average;
  final int count;

  const RatingSummary({this.average, this.count = 0});

  factory RatingSummary.fromRow(Map<String, dynamic> row) => RatingSummary(
    average: (row['rating_avg'] as num?)?.toDouble(),
    count: (row['rating_count'] as num?)?.toInt() ?? 0,
  );
}

/// What a review is about: a pandit booking or a house consultation.
enum ReviewKind { pandit, consultation }

/// How long a family can still change their review.
const reviewEditDays = 60;

/// The family's own review of a booking or consultation.
class MyReview {
  final ReviewKind kind;

  /// The booking or consultation request id.
  final String id;
  final int rating;
  final String? comment;
  final bool editable;

  const MyReview({
    required this.kind,
    required this.id,
    required this.rating,
    this.comment,
    this.editable = true,
  });

  factory MyReview.fromRow(Map<String, dynamic> row) => MyReview(
    kind: row['kind'] == 'consultation'
        ? ReviewKind.consultation
        : ReviewKind.pandit,
    id: row['id'] as String,
    rating: (row['rating'] as num).toInt(),
    comment: row['comment'] as String?,
    editable: row['editable'] as bool? ?? false,
  );
}

/// A review in the admin's list, with who it's about.
class AdminReview {
  final ReviewKind kind;
  final String id;
  final String? subject;
  final int rating;
  final String? comment;
  final String? reviewerName;
  final DateTime createdAt;
  final bool hidden;
  final String? hiddenReason;
  final String? reply;

  const AdminReview({
    required this.kind,
    required this.id,
    this.subject,
    required this.rating,
    this.comment,
    this.reviewerName,
    required this.createdAt,
    this.hidden = false,
    this.hiddenReason,
    this.reply,
  });

  factory AdminReview.fromRow(Map<String, dynamic> row) => AdminReview(
    kind: row['kind'] == 'consultation'
        ? ReviewKind.consultation
        : ReviewKind.pandit,
    id: row['id'] as String,
    subject: row['subject'] as String?,
    rating: (row['rating'] as num).toInt(),
    comment: row['comment'] as String?,
    reviewerName: row['reviewer_name'] as String?,
    createdAt: DateTime.parse(row['created_at'] as String),
    hidden: row['hidden'] as bool? ?? false,
    hiddenReason: row['hidden_reason'] as String?,
    reply: row['reply'] as String?,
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

/// What an Indian pandit owes the platform in commission, and where to pay.
class PanditCommission {
  /// Commission on every completed pooja paid directly.
  final int owedCents;
  final int confirmedCents;

  /// Reported payments an admin hasn't confirmed yet.
  final int pendingCents;

  /// What to pay now.
  final int dueCents;
  final DateTime? oldestUnpaid;

  /// Hidden from search until they pay.
  final bool blocked;
  final int limitCents;
  final int dueDays;
  final String? payToUpi;
  final String? payToName;
  final double commissionPct;

  const PanditCommission({
    this.owedCents = 0,
    this.confirmedCents = 0,
    this.pendingCents = 0,
    this.dueCents = 0,
    this.oldestUnpaid,
    this.blocked = false,
    this.limitCents = 100000,
    this.dueDays = 15,
    this.payToUpi,
    this.payToName,
    this.commissionPct = 15,
  });

  factory PanditCommission.fromRow(Map<String, dynamic> row) =>
      PanditCommission(
        owedCents: (row['owed_cents'] as num?)?.toInt() ?? 0,
        confirmedCents: (row['confirmed_cents'] as num?)?.toInt() ?? 0,
        pendingCents: (row['pending_cents'] as num?)?.toInt() ?? 0,
        dueCents: (row['due_cents'] as num?)?.toInt() ?? 0,
        oldestUnpaid: DateTime.tryParse('${row['oldest_unpaid'] ?? ''}'),
        blocked: row['blocked'] as bool? ?? false,
        limitCents: (row['due_limit_cents'] as num?)?.toInt() ?? 100000,
        dueDays: (row['due_days'] as num?)?.toInt() ?? 15,
        payToUpi: row['pay_to_upi'] as String?,
        payToName: row['pay_to_name'] as String?,
        commissionPct: (row['commission_pct'] as num?)?.toDouble() ?? 15,
      );

  /// The date by which the oldest unpaid commission must be paid.
  DateTime? get payBy => oldestUnpaid?.add(Duration(days: dueDays));

  /// A UPI payment link (opens PhonePe, Google Pay, Paytm…) for [amountCents].
  Uri? upiLink(int amountCents, {String? note}) => payToUpi == null
      ? null
      : upiPayLink(
          upi: payToUpi!,
          name: payToName ?? 'RV Astro Vastu',
          amountCents: amountCents,
          note: note,
        );
}

/// A commission payment the pandit reported (UPI transaction ID).
class CommissionPayment {
  final String id;
  final DateTime createdAt;
  final int amountCents;
  final String utr;

  /// submitted | confirmed | rejected.
  final String status;
  final String? note;

  /// Admin list only.
  final String? panditId;
  final String? panditName;
  final String? panditPhone;
  final int? panditDueCents;
  final bool panditBlocked;

  const CommissionPayment({
    required this.id,
    required this.createdAt,
    required this.amountCents,
    required this.utr,
    required this.status,
    this.note,
    this.panditId,
    this.panditName,
    this.panditPhone,
    this.panditDueCents,
    this.panditBlocked = false,
  });

  factory CommissionPayment.fromRow(Map<String, dynamic> row) =>
      CommissionPayment(
        id: row['id'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        amountCents: (row['amount_cents'] as num).toInt(),
        utr: row['utr'] as String,
        status: row['status'] as String? ?? 'submitted',
        note: row['note'] as String?,
        panditId: row['pandit_id'] as String?,
        panditName: row['pandit_name'] as String?,
        panditPhone: row['pandit_phone'] as String?,
        panditDueCents: (row['pandit_due_cents'] as num?)?.toInt(),
        panditBlocked: row['pandit_blocked'] as bool? ?? false,
      );
}

/// A UPI payment link: `upi://pay?pa=…&pn=…&am=2100.00&cu=INR&tn=…`.
Uri upiPayLink({
  required String upi,
  required String name,
  required int amountCents,
  String? note,
}) => Uri(
  scheme: 'upi',
  host: 'pay',
  queryParameters: {
    'pa': upi,
    'pn': name,
    'am': (amountCents / 100).toStringAsFixed(2),
    'cu': 'INR',
    if (note != null && note.isNotEmpty) 'tn': note,
  },
);

/// A UPI ID such as name@okicici, as the server accepts.
bool isUpiId(String value) => RegExp(
  r'^[a-zA-Z0-9._-]{2,64}@[a-zA-Z][a-zA-Z0-9.-]{1,32}$',
).hasMatch(value.trim());

/// A UPI transaction ID (UTR): 6–35 letters or digits, spaces ignored.
bool isUtr(String value) =>
    RegExp(r'^[A-Za-z0-9]{6,35}$').hasMatch(value.replaceAll(' ', ''));

/// "$251", "$251.50", "₹2,100" or "₹1,23,456.50".
String formatMoney(int cents, String currency) =>
    currency == 'inr' ? formatInr(cents) : formatUsd(cents);

/// Rupees in the Indian grouping: "₹2,100", "₹1,23,456.50".
String formatInr(int paise) {
  final rupees = paise ~/ 100;
  final rest = paise % 100;
  final digits = rupees.toString();
  final String whole;
  if (digits.length <= 3) {
    whole = digits;
  } else {
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    whole =
        '${head.replaceAllMapped(RegExp(r'\B(?=(\d{2})+(?!\d))'), (_) => ',')},$tail';
  }
  return rest == 0 ? '₹$whole' : '₹$whole.${rest.toString().padLeft(2, '0')}';
}

/// Kilometres from miles, for distances in India.
int milesToKm(double miles) => (miles * 1.609344).round();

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

/// An Indian PIN code: six digits, not starting with 0.
bool isIndianPin(String value) =>
    RegExp(r'^[1-9]\d{5}$').hasMatch(value.trim());

List<String> _strings(Object? value) =>
    value is List ? [for (final v in value) '$v'] : const [];
