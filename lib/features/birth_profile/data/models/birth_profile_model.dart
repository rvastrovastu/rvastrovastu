import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart';

import '../../domain/entities/birth_location.dart';

class BirthProfileModel {
  /// Stable identifier for this saved birth profile.
  final String id;

  final String name;
  final String gender;

  /// Optional relationship to the user.
  /// Examples: Self, Spouse, Child, Parent, Other.
  final String relationship;

  final DateTime dateOfBirth;

  /// Stable 24-hour `HH:mm`, independent of app language/locale.
  final String birthTime;

  /// False when the user doesn't know the exact time; [birthTime] is then
  /// the middle of the part of the day they picked.
  final bool birthTimeKnown;

  /// This is the person's BIRTH location.
  ///
  /// It must not be replaced by the user's current/device location.
  final BirthLocation location;

  /// Family gotra, said in the sankalp when a pandit performs a pooja.
  /// Optional; null or empty when not given.
  final String? gotra;

  final DateTime createdAt;
  final DateTime updatedAt;

  const BirthProfileModel({
    required this.id,
    required this.name,
    required this.gender,
    required this.relationship,
    required this.dateOfBirth,
    required this.birthTime,
    this.birthTimeKnown = true,
    required this.location,
    this.gotra,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BirthProfileModel.create({
    required String name,
    required String gender,
    String relationship = 'Self',
    required DateTime dateOfBirth,
    required String birthTime,
    bool birthTimeKnown = true,
    required BirthLocation location,
    String? gotra,
  }) {
    final now = DateTime.now();

    return BirthProfileModel(
      id: _generateId(),
      name: name,
      gender: gender,
      relationship: relationship,
      dateOfBirth: dateOfBirth,
      birthTime: birthTime,
      birthTimeKnown: birthTimeKnown,
      location: location,
      gotra: gotra,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// A saved profile without a time zone is recovered from its birth
  /// coordinates. It must never default to UTC: that would silently shift
  /// the chart by the place's UTC offset (5½ hours for India). Returns an
  /// empty string when neither is usable, so validation can flag it.
  static String _resolveTimezone(
    String? stored,
    double latitude,
    double longitude,
  ) {
    final value = stored?.trim() ?? '';
    if (value.isNotEmpty) return value;

    final hasCoordinates =
        latitude.isFinite &&
        longitude.isFinite &&
        !(latitude == 0 && longitude == 0) &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180;
    if (!hasCoordinates) return '';

    try {
      return latLngToTimezoneString(latitude, longitude);
    } catch (_) {
      return '';
    }
  }

  factory BirthProfileModel.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();

    final dateOfBirth = DateTime.parse(json['date_of_birth'] as String);

    final createdAt = _parseDate(json['created_at'], fallback: now);

    final updatedAt = _parseDate(json['updated_at'], fallback: createdAt);

    final latitude = (json['latitude'] as num?)?.toDouble() ?? 0;
    final longitude = (json['longitude'] as num?)?.toDouble() ?? 0;

    final location = BirthLocation(
      city: json['birth_city'] as String? ?? '',
      state: json['birth_state'] as String?,
      country: json['birth_country'] as String?,
      latitude: latitude,
      longitude: longitude,
      timezone: _resolveTimezone(
        json['timezone'] as String?,
        latitude,
        longitude,
      ),
    );

    return BirthProfileModel(
      id: (json['id'] as String?)?.trim().isNotEmpty == true
          ? json['id'] as String
          : _generateId(),
      name: json['name'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      relationship: json['relationship'] as String? ?? 'Self',
      dateOfBirth: dateOfBirth,
      birthTime: json['birth_time'] as String? ?? '',
      birthTimeKnown: json['birth_time_known'] as bool? ?? true,
      location: location,
      gotra: json['gotra'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'relationship': relationship,
      'date_of_birth': dateOfBirth.toIso8601String(),
      'birth_time': birthTime,
      'birth_time_known': birthTimeKnown,
      'birth_city': location.city,
      'birth_state': location.state,
      'birth_country': location.country,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'timezone': location.timezone,
      // Only sent once set, so saving works before the cloud knows gotra.
      'gotra': ?gotra,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  BirthProfileModel copyWith({
    String? id,
    String? name,
    String? gender,
    String? relationship,
    DateTime? dateOfBirth,
    String? birthTime,
    bool? birthTimeKnown,
    BirthLocation? location,
    String? gotra,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BirthProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      relationship: relationship ?? this.relationship,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      birthTime: birthTime ?? this.birthTime,
      birthTimeKnown: birthTimeKnown ?? this.birthTimeKnown,
      location: location ?? this.location,
      gotra: gotra ?? this.gotra,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// The gotra, or null when not given.
  String? get gotraOrNull {
    final g = gotra?.trim() ?? '';
    return g.isEmpty ? null : g;
  }

  static String _generateId() {
    return '${DateTime.now().microsecondsSinceEpoch}';
  }

  static DateTime _parseDate(dynamic value, {required DateTime fallback}) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? fallback;
    }

    return fallback;
  }
}
