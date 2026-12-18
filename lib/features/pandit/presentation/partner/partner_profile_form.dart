import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/auth_service.dart';
import '../../data/pandit_repository.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';

/// US time zones a pandit can work in.
const usTimeZones = <String, String>{
  'America/New_York': 'Eastern',
  'America/Chicago': 'Central',
  'America/Denver': 'Mountain',
  'America/Phoenix': 'Arizona',
  'America/Los_Angeles': 'Pacific',
  'America/Anchorage': 'Alaska',
  'Pacific/Honolulu': 'Hawaii',
};

/// Sign-up (no [existing]) or profile edit for a pandit.
class PartnerProfileForm extends ConsumerStatefulWidget {
  final PanditProfile? existing;
  final VoidCallback onSaved;

  const PartnerProfileForm({super.key, this.existing, required this.onSaved});

  @override
  ConsumerState<PartnerProfileForm> createState() => _PartnerProfileFormState();
}

class _PartnerProfileFormState extends ConsumerState<PartnerProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _phone = TextEditingController(text: widget.existing?.phone);
  late final _email = TextEditingController(
    text: widget.existing?.email ?? AuthService().email,
  );
  late final _bio = TextEditingController(text: widget.existing?.bio);
  late final _years = TextEditingController(
    text: widget.existing?.yearsExperience?.toString(),
  );
  late PanditCountry _country =
      widget.existing?.country ??
      ref.read(panditCountryProvider).value ??
      PanditCountry.us;
  late final _zip = TextEditingController(text: widget.existing?.postalCode);
  late double _radius = (widget.existing?.radiusMiles ?? 25).toDouble();
  late String _zone =
      widget.existing?.timeZone ??
      (_country == PanditCountry.india ? 'Asia/Kolkata' : 'America/Chicago');

  bool get _india => _country == PanditCountry.india;

  /// The country can change until the application is sent.
  bool get _countryOpen => !(widget.existing?.isSubmitted ?? false);
  late final Set<String> _languages = {...?widget.existing?.languages};
  late final Set<ContactChannel> _contact = {
    ...(widget.existing?.contact ?? ContactChannel.values),
  };
  bool _agree = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _bio, _years, _zip]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    if (_languages.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.partnerPickLanguage)));
      return;
    }
    if (widget.existing == null && !_agree) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.partnerAgreeRequired)),
      );
      return;
    }
    final profile = PanditProfile(
      id: widget.existing?.id,
      name: _name.text,
      bio: _bio.text,
      phone: _phone.text,
      email: _email.text,
      contact: [
        for (final c in ContactChannel.values)
          if (_contact.contains(c)) c,
      ],
      languages: [
        for (final l in panditLanguages.keys)
          if (_languages.contains(l)) l,
      ],
      yearsExperience: int.tryParse(_years.text.trim()),
      country: _country,
      zip: _india ? '' : _zip.text,
      pin: _india ? _zip.text.trim() : null,
      radiusMiles: _radius.round(),
      timeZone: _india ? 'Asia/Kolkata' : _zone,
    );
    setState(() => _saving = true);
    final repo = ref.read(panditRepositoryProvider);
    try {
      if (widget.existing == null) {
        await repo.register(profile);
      } else {
        await repo.updateProfile(profile);
      }
      widget.onSaved();
    } on PanditNeedsSignIn {
      messenger.showSnackBar(SnackBar(content: Text(l10n.partnerSignInNeeded)));
    } catch (error) {
      debugPrint('[PARTNER] save failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const ValueKey('partnerName'),
            controller: _name,
            decoration: InputDecoration(
              labelText: l10n.partnerDisplayName,
              hintText: 'Pt. Ramesh Sharma',
            ),
            validator: (v) =>
                (v ?? '').trim().length < 2 ? l10n.panditRequired : null,
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('partnerPhone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l10n.panditPhone),
            validator: (v) =>
                (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
                ? l10n.panditPhoneInvalid
                : null,
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('partnerEmail'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: l10n.panditEmail),
            validator: (v) =>
                (v ?? '').contains('@') ? null : l10n.panditEmailInvalid,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _bio,
            maxLines: 4,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: l10n.partnerBio,
              hintText: l10n.partnerBioHint,
            ),
          ),
          TextFormField(
            controller: _years,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.partnerYears),
          ),
          const SizedBox(height: 8),
          if (_countryOpen) ...[
            Text(l10n.partnerCountry, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            PanditCountrySwitch(
              country: _country,
              onChanged: (c) => setState(() {
                _country = c;
                _zip.clear();
                _zone = c == PanditCountry.india
                    ? 'Asia/Kolkata'
                    : 'America/Chicago';
              }),
            ),
            if (_india)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.partnerIndiaNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.accent,
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
          TextFormField(
            key: const ValueKey('partnerZip'),
            controller: _zip,
            keyboardType: TextInputType.number,
            maxLength: _india ? 6 : 5,
            decoration: InputDecoration(
              labelText: _india ? l10n.partnerBasePin : l10n.partnerBaseZip,
              counterText: '',
            ),
            validator: (v) => _country.isPostalCode(v ?? '')
                ? null
                : (_india ? l10n.panditPinInvalid : l10n.panditZipInvalid),
          ),
          const SizedBox(height: 8),
          Text(
            _india
                ? l10n.partnerRadiusKm(milesToKm(_radius))
                : l10n.partnerRadius(_radius.round()),
            style: theme.textTheme.bodyMedium,
          ),
          Slider(
            value: _radius,
            min: 5,
            max: 150,
            divisions: 29,
            label: _india ? '${milesToKm(_radius)} km' : '${_radius.round()}',
            onChanged: (v) => setState(() => _radius = v),
          ),
          // India has one time zone (IST).
          if (!_india)
            DropdownButtonFormField<String>(
              initialValue: usTimeZones.containsKey(_zone)
                  ? _zone
                  : 'America/Chicago',
              decoration: InputDecoration(labelText: l10n.partnerTimeZone),
              items: [
                for (final MapEntry(:key, :value) in usTimeZones.entries)
                  DropdownMenuItem(value: key, child: Text(value)),
              ],
              onChanged: (v) => setState(() => _zone = v ?? _zone),
            ),
          const SizedBox(height: 12),
          Text(l10n.partnerLanguages, style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final MapEntry(:key, :value) in panditLanguages.entries)
                FilterChip(
                  key: ValueKey('partnerLang_$key'),
                  label: Text(value),
                  selected: _languages.contains(key),
                  onSelected: (on) => setState(
                    () => on ? _languages.add(key) : _languages.remove(key),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.partnerNotifyBy, style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 6,
            children: [
              for (final c in ContactChannel.values)
                FilterChip(
                  label: Text(switch (c) {
                    ContactChannel.email => l10n.panditByEmail,
                    ContactChannel.sms => l10n.panditByText,
                    ContactChannel.whatsapp => l10n.panditByWhatsApp,
                  }),
                  selected: _contact.contains(c),
                  onSelected: (on) =>
                      setState(() => on ? _contact.add(c) : _contact.remove(c)),
                ),
            ],
          ),
          if (widget.existing == null) ...[
            const SizedBox(height: 12),
            CheckboxListTile(
              key: const ValueKey('partnerAgree'),
              contentPadding: EdgeInsets.zero,
              value: _agree,
              onChanged: (v) => setState(() => _agree = v ?? false),
              title: Text(l10n.partnerAgree, style: theme.textTheme.bodySmall),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('partnerSave'),
            onPressed: _saving ? null : _save,
            child: Text(
              widget.existing == null
                  ? l10n.partnerApply
                  : l10n.partnerSaveProfile,
            ),
          ),
          if (widget.existing == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.partnerReviewNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
