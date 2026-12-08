import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';

String poojaLabel(AppLocalizations l10n, Pooja? pooja) => switch (pooja) {
  Pooja.satyanarayan => l10n.poojaSatyanarayan,
  Pooja.grihaPravesh => l10n.poojaGrihaPravesh,
  Pooja.ganesh => l10n.poojaGanesh,
  Pooja.lakshmi => l10n.poojaLakshmi,
  Pooja.rudrabhishek => l10n.poojaRudrabhishek,
  Pooja.navgraha => l10n.poojaNavgraha,
  Pooja.havan => l10n.poojaHavan,
  Pooja.vastuShanti => l10n.poojaVastuShanti,
  Pooja.sundarkand => l10n.poojaSundarkand,
  Pooja.mahamrityunjaya => l10n.poojaMahamrityunjaya,
  Pooja.namkaran => l10n.poojaNamkaran,
  Pooja.mundan => l10n.poojaMundan,
  Pooja.annaprashan => l10n.poojaAnnaprashan,
  Pooja.upanayana => l10n.poojaUpanayana,
  Pooja.vivah => l10n.poojaVivah,
  Pooja.shraddh => l10n.poojaShraddh,
  Pooja.kaalSarp => l10n.poojaKaalSarp,
  Pooja.consultation => l10n.poojaConsultation,
  null => '—',
};

String bookingStatusLabel(AppLocalizations l10n, PanditBookingStatus s) =>
    switch (s) {
      PanditBookingStatus.due => l10n.panditStatusDue,
      PanditBookingStatus.pendingPayment => l10n.panditStatusPendingPayment,
      PanditBookingStatus.requested => l10n.panditStatusRequested,
      PanditBookingStatus.accepted => l10n.panditStatusAccepted,
      PanditBookingStatus.onTheWay => l10n.panditStatusOnTheWay,
      PanditBookingStatus.inProgress => l10n.panditStatusInProgress,
      PanditBookingStatus.completed => l10n.panditStatusCompleted,
      PanditBookingStatus.declined => l10n.panditStatusDeclined,
      PanditBookingStatus.expired => l10n.panditStatusExpired,
      PanditBookingStatus.cancelled => l10n.panditStatusCancelled,
    };

Color bookingStatusColor(PanditBookingStatus s) => switch (s) {
  PanditBookingStatus.accepted ||
  PanditBookingStatus.onTheWay ||
  PanditBookingStatus.inProgress ||
  PanditBookingStatus.completed => AppColors.success,
  PanditBookingStatus.declined ||
  PanditBookingStatus.expired ||
  PanditBookingStatus.cancelled => AppColors.textMuted,
  _ => AppColors.primary,
};

/// Where a booking's times are shown to the family: their own zone for an
/// online pooja or consultation, the pandit's for a pooja at a place (it
/// happens there).
String bookingZone(PanditBooking b, String viewerZone) =>
    b.isOnline ? viewerZone : b.panditTimeZone;

/// The time zone a name stands for, or US Central when it is unknown.
tz.Location zoneOf(String name) {
  try {
    return tz.getLocation(name);
  } catch (_) {
    return tz.getLocation('America/Chicago');
  }
}

/// "IST · Kolkata" or "CST · Chicago".
String zoneLabel(String name) {
  final zone = zoneOf(name);
  final city = zone.name.split('/').last.replaceAll('_', ' ');
  return '${tz.TZDateTime.now(zone).timeZoneName} · $city';
}

/// "Sat, Dec 5 · 10:00 AM CST" in [zone].
String formatSlot(BuildContext context, DateTime utc, String zone) {
  final locale = context.l10n.localeName;
  tz.Location location;
  try {
    location = tz.getLocation(zone);
  } catch (_) {
    location = tz.getLocation('America/Chicago');
  }
  final local = tz.TZDateTime.from(utc, location);
  return '${DateFormat.MMMEd(locale).format(local)} · '
      '${DateFormat.jm(locale).format(local)} ${local.timeZoneName}';
}

class StatusChip extends StatelessWidget {
  final PanditBookingStatus status;

  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = bookingStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        bookingStatusLabel(context.l10n, status),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// ★ 4.8 (23) or "New".
class RatingLabel extends StatelessWidget {
  final double? rating;
  final int count;

  const RatingLabel({super.key, this.rating, this.count = 0});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    if (rating == null || count == 0) {
      return Text(
        context.l10n.panditNew,
        style: style?.copyWith(color: AppColors.accent),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 16, color: AppColors.primary),
        const SizedBox(width: 2),
        Text('${rating!.toStringAsFixed(1)} ($count)', style: style),
      ],
    );
  }
}

/// Five tappable stars.
class StarPicker extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const StarPicker({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            key: ValueKey('star$i'),
            tooltip: '$i',
            onPressed: () => onChanged(i),
            icon: Icon(
              i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
              color: AppColors.primary,
              size: 34,
            ),
          ),
      ],
    );
  }
}

/// A short message shown when the server isn't reachable or set up.
class PanditMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  const PanditMessage({
    super.key,
    required this.icon,
    required this.text,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// A readable reason for a server refusal code.
String refusalText(AppLocalizations l10n, String code) => switch (code) {
  'too_early' => l10n.panditTooEarly,
  'payment_expired' => l10n.panditPaymentExpired,
  'wrong_status' => l10n.panditWrongStatus,
  'slot_not_offered' || 'slot_out_of_range' => l10n.panditSlotTaken,
  'pandit_unavailable' || 'service_not_found' => l10n.panditUnavailable,
  'not_offered_online' => l10n.panditNotOnline,
  'identity_locked' => l10n.joinIdLocked,
  'too_many_holds' => l10n.panditTooManyHolds,
  'address_required' => l10n.panditAddressNeeded,
  'video_link_required' || 'bad_link' => l10n.partnerVideoLinkNeeded,
  'price_required' => l10n.partnerPriceNeeded,
  'price_out_of_range' => l10n.partnerPriceOutOfRange,
  'bad_postal_code' => l10n.panditPostalInvalid,
  'bad_utr' => l10n.partnerUtrInvalid,
  'utr_used' => l10n.partnerUtrUsed,
  'too_many_pending' => l10n.partnerTooManyPending,
  'bad_amount' => l10n.partnerAmountInvalid,
  'review_closed' => l10n.reviewClosed,
  _ => l10n.panditActionFailed,
};

/// "$251", "₹2,100", or "Price on request" when the pandit quotes it.
String priceText(AppLocalizations l10n, int? cents, String currency) =>
    cents == null ? l10n.panditPriceOnRequest : formatMoney(cents, currency);

/// "5 mi away" in the US, "8 km away" in India.
String distanceText(
  AppLocalizations l10n,
  double miles,
  PanditCountry country,
) => country == PanditCountry.india
    ? l10n.panditKmAway(milesToKm(miles))
    : l10n.panditMilesAway(miles.round());

/// "ZIP code" or "PIN code".
String postalLabel(AppLocalizations l10n, PanditCountry country) =>
    country == PanditCountry.india ? l10n.panditPinLabel : l10n.panditZipLabel;

/// USA / India on the Pandit tab.
class PanditCountrySwitch extends StatelessWidget {
  final PanditCountry country;
  final ValueChanged<PanditCountry> onChanged;

  const PanditCountrySwitch({
    super.key,
    required this.country,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<PanditCountry>(
      key: const ValueKey('panditCountry'),
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        ButtonSegment(
          value: PanditCountry.us,
          label: Text(l10n.panditCountryUs),
        ),
        ButtonSegment(
          value: PanditCountry.india,
          label: Text(l10n.panditCountryIndia),
        ),
      ],
      selected: {country},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

/// "45 min", "2 hr", "1½ hr".
String durationLabel(AppLocalizations l10n, int minutes) {
  if (minutes < 60 || minutes % 30 != 0) {
    return l10n.panditDurationMinutes(minutes);
  }
  final whole = minutes ~/ 60;
  return l10n.panditDurationHours(minutes % 60 == 0 ? '$whole' : '$whole½');
}

/// "Pt. Ramesh Sharma" → "R": the first letter after a title.
String initialOf(String name) {
  const titles = {
    'pt',
    'pt.',
    'pandit',
    'panditji',
    'acharya',
    'shri',
    'sri',
    'dr',
    'dr.',
  };
  final words = name.trim().split(RegExp(r'\s+'));
  final word = words.firstWhere(
    (w) => !titles.contains(w.toLowerCase()),
    orElse: () => words.isEmpty ? '?' : words.first,
  );
  return word.isEmpty ? '?' : word.characters.first.toUpperCase();
}

/// A Home button for pages opened straight from a link (nothing to go
/// back to); null otherwise, so the normal back arrow shows.
Widget? homeLeading(BuildContext context) {
  if (GoRouter.maybeOf(context)?.canPop() ?? Navigator.canPop(context)) {
    return null;
  }
  return IconButton(
    key: const ValueKey('panditHome'),
    tooltip: context.l10n.home,
    onPressed: () => context.go('/home'),
    icon: const Icon(Icons.home_rounded),
  );
}

/// Find pandits for [pooja], at home near [zip] or online.
String findPanditPath({Pooja? pooja, String? zip, PanditMode? mode}) {
  final q = {
    'pooja': ?pooja?.name,
    if (zip != null && zip.isNotEmpty) 'zip': zip,
    'mode': ?mode?.name,
  };
  return Uri(
    path: '/pandit/find',
    queryParameters: q.isEmpty ? null : q,
  ).toString();
}

/// Book one pandit for [pooja].
String bookPanditPath(
  String panditId,
  Pooja pooja, {
  String? zip,
  PanditMode mode = PanditMode.home,
}) => Uri(
  path: '/pandit/book/$panditId',
  queryParameters: {
    'pooja': pooja.name,
    if (zip != null && zip.isNotEmpty) 'zip': zip,
    'mode': mode.name,
  },
).toString();

/// "At my home" / "Online (video)".
class PanditModeSwitch extends StatelessWidget {
  final PanditMode mode;
  final ValueChanged<PanditMode> onChanged;

  const PanditModeSwitch({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<PanditMode>(
      key: const ValueKey('panditMode'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: PanditMode.home,
          icon: const Icon(Icons.home_outlined),
          label: Text(l10n.panditAtHome),
        ),
        ButtonSegment(
          value: PanditMode.online,
          icon: const Icon(Icons.videocam_outlined),
          label: Text(l10n.panditOnline),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

/// India: a PIN code or a city / area to search by. Typing a name lists
/// matching places; picking one fills in its PIN.
class IndiaPlaceField extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onSubmitted;

  /// Called with the PIN of a picked place.
  final ValueChanged<String>? onPicked;
  final bool autofocus;

  const IndiaPlaceField({
    super.key,
    required this.controller,
    this.onSubmitted,
    this.onPicked,
    this.autofocus = false,
  });

  @override
  ConsumerState<IndiaPlaceField> createState() => _IndiaPlaceFieldState();
}

class _IndiaPlaceFieldState extends ConsumerState<IndiaPlaceField> {
  String _query = '';
  String? _pickedLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typing = _query.trim().length >= 2 && !isIndianPin(_query);
    final places = typing
        ? ref.watch(indiaPlacesProvider(_query.trim())).value ?? const []
        : const <IndiaPlace>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const ValueKey('panditPinField'),
          controller: widget.controller,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() {
            _query = v;
            _pickedLabel = null;
          }),
          onSubmitted: widget.onSubmitted,
          decoration: InputDecoration(
            labelText: l10n.panditPinOrCity,
            helperText: _pickedLabel,
            prefixIcon: const Icon(Icons.location_on_outlined),
          ),
        ),
        for (final (i, p) in places.take(6).indexed)
          ListTile(
            key: ValueKey('indiaPlace$i'),
            dense: true,
            leading: const Icon(Icons.place_outlined, size: 20),
            title: Text(p.label, overflow: TextOverflow.ellipsis),
            trailing: Text(p.pin),
            onTap: () {
              widget.controller.text = p.pin;
              setState(() {
                _query = p.pin;
                _pickedLabel = p.label;
              });
              widget.onPicked?.call(p.pin);
            },
          ),
      ],
    );
  }
}
