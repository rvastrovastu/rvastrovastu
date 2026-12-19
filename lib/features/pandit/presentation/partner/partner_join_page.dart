import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/auth_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/pandit_repository.dart';
import '../../data/partner_signup_flag.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';
import 'partner_india.dart';
import 'partner_profile_form.dart';
import 'partner_setup_tab.dart';
import 'partner_widgets.dart';

const usStates = [
  'AL', 'AK', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'DC', 'FL', 'GA', 'HI', //
  'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME', 'MD', 'MA', 'MI', 'MN',
  'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ', 'NM', 'NY', 'NC', 'ND', 'OH',
  'OK', 'OR', 'PA', 'RI', 'SC', 'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'WA',
  'WV', 'WI', 'WY', 'PR',
];

/// Indian states and union territories, by vehicle-registration code (as
/// the PIN code table stores them).
const indiaStates = <String, String>{
  'AN': 'Andaman & Nicobar', 'AP': 'Andhra Pradesh', //
  'AR': 'Arunachal Pradesh', 'AS': 'Assam', 'BR': 'Bihar', 'CH': 'Chandigarh',
  'CG': 'Chhattisgarh', 'DH': 'Dadra & Nagar Haveli, Daman & Diu',
  'DL': 'Delhi', 'GA': 'Goa', 'GJ': 'Gujarat', 'HR': 'Haryana',
  'HP': 'Himachal Pradesh', 'JK': 'Jammu & Kashmir', 'JH': 'Jharkhand',
  'KA': 'Karnataka', 'KL': 'Kerala', 'LA': 'Ladakh', 'LD': 'Lakshadweep',
  'MP': 'Madhya Pradesh', 'MH': 'Maharashtra', 'MN': 'Manipur',
  'ML': 'Meghalaya', 'MZ': 'Mizoram', 'NL': 'Nagaland', 'OD': 'Odisha',
  'PY': 'Puducherry', 'PB': 'Punjab', 'RJ': 'Rajasthan', 'SK': 'Sikkim',
  'TN': 'Tamil Nadu', 'TS': 'Telangana', 'TR': 'Tripura',
  'UP': 'Uttar Pradesh', 'UK': 'Uttarakhand', 'WB': 'West Bengal',
};

/// Registration for pandits, in 8 steps. Progress is saved after each
/// step, so a pandit can leave and come back where they stopped.
class PartnerJoinPage extends ConsumerWidget {
  /// Back from Stripe Identity.
  final bool identityReturn;

  const PartnerJoinPage({super.key, this.identityReturn = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final account = ref.watch(authServiceProvider);
    if (account.isAvailable && !account.isSignedInAccount) {
      return Scaffold(
        appBar: AppBar(leading: homeLeading(context)),
        body: const PartnerSignIn(next: '/partner/join', create: true),
      );
    }
    PartnerSignupFlag.clear();
    final async = ref.watch(myPanditProfileProvider);
    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.partnerJoinTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(
          leading: homeLeading(context),
          title: Text(l10n.partnerJoinTitle),
        ),
        body: error is PanditNeedsSignIn
            ? const PartnerSignIn(next: '/partner/join', create: true)
            : PanditMessage(
                icon: Icons.cloud_off_rounded,
                text: error is PanditNotSetUp
                    ? l10n.panditNotSetUp
                    : l10n.panditLoadFailed,
                action: OutlinedButton(
                  onPressed: () => ref.invalidate(myPanditProfileProvider),
                  child: Text(l10n.panditRetry),
                ),
              ),
      ),
      data: (profile) =>
          _Wizard(profile: profile, identityReturn: identityReturn),
    );
  }
}

class _Wizard extends ConsumerStatefulWidget {
  final PanditProfile? profile;
  final bool identityReturn;

  const _Wizard({required this.profile, required this.identityReturn});

  @override
  ConsumerState<_Wizard> createState() => _WizardState();
}

class _WizardState extends ConsumerState<_Wizard> {
  late int _step = widget.profile == null
      ? 1
      : widget.profile!.nextStep.clamp(1, 8);
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  late final AppLifecycleListener _lifecycle;

  PanditProfile? get p => widget.profile;
  PanditRepository get repo => ref.read(panditRepositoryProvider);

  // Step 1–2
  late final _phone = TextEditingController(text: p?.phone);
  late final _altPhone = TextEditingController(text: p?.altPhone);
  late final _altEmail = TextEditingController(text: p?.altEmail);
  late bool _atHome = p?.offersHome ?? true;
  late bool _online = p?.offersOnline ?? false;
  late final _legal = TextEditingController(text: p?.legalName);

  /// Name and date of birth are fixed once the ID check has passed.
  bool get _idLocked =>
      p?.idStatus == IdStatus.verified || p?.idStatus == IdStatus.review;

  /// The home address has been checked; changing it means a new proof.
  bool get _addressChecked =>
      p?.addressStatus == AddressStatus.idMatch ||
      p?.addressStatus == AddressStatus.submitted ||
      p?.addressStatus == AddressStatus.verified;
  late final _display = TextEditingController(text: p?.name);
  late DateTime? _dob = p?.dateOfBirth;
  late final _street = TextEditingController(text: p?.street);
  late final _city = TextEditingController(text: p?.city);
  late String? _state = p?.state;
  late PanditCountry _country =
      p?.country ?? ref.read(panditCountryProvider).value ?? PanditCountry.us;
  late final _zip = TextEditingController(text: p?.postalCode);
  late double _radius = (p?.radiusMiles ?? 25).toDouble();
  late String _zone = p?.timeZone ?? 'America/Chicago';

  /// India: families pay directly, an admin checks an uploaded ID.
  bool get _india => _country == PanditCountry.india;
  late final Set<String> _languages = {...?p?.languages};
  late String? _photoPath = p?.photoPath;
  // Step 3
  late final _years = TextEditingController(
    text: p?.yearsExperience?.toString(),
  );
  late String? _training = p?.training;
  late final _institution = TextEditingController(text: p?.institution);
  late String? _qualification = p?.qualification;
  late final Set<String> _specialities = {...?p?.specialities};
  late final List<String> _certificates = [...?p?.certificatePaths];
  late final _bio = TextEditingController(text: p?.bio);
  // Step 4
  late String? _work = p?.currentWork;
  late final _temple = TextEditingController(text: p?.templeName);
  late final _role = TextEditingController(text: p?.templeRole);
  late final _since = TextEditingController(text: p?.templeSince?.toString());
  late String? _freeDays = p?.freeDays;
  late final _refs = [
    for (var i = 0; i < 2; i++)
      (
        TextEditingController(
          text: i < (p?.referees.length ?? 0) ? p!.referees[i].name : '',
        ),
        TextEditingController(
          text: i < (p?.referees.length ?? 0) ? p!.referees[i].phone : '',
        ),
        TextEditingController(
          text: i < (p?.referees.length ?? 0) ? p!.referees[i].relation : '',
        ),
      ),
  ];
  // Step 5 (India)
  String _idType = 'aadhaar';
  bool _idShowsAddress = true;
  // Step 6
  String _docType = 'utility';
  // Step 8
  final _agreed = <int>{};

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshIdentity);
    if (widget.identityReturn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshIdentity());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    for (final c in [
      _phone,
      _altPhone,
      _altEmail,
      _legal,
      _display,
      _street,
      _city,
      _zip,
      _years,
      _institution,
      _bio,
      _temple,
      _role,
      _since,
    ]) {
      c.dispose();
    }
    for (final (a, b, c) in _refs) {
      a.dispose();
      b.dispose();
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _refreshIdentity() async {
    if (p == null || p!.idStatus == IdStatus.notStarted) return;
    try {
      await repo.identity('status');
    } catch (_) {}
    ref.invalidate(myPanditProfileProvider);
  }

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _guard(Future<bool> Function() body) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      if (await body() && mounted) setState(() => _step++);
    } on PanditRefused catch (e) {
      _toast(_incompleteText(l10n, e.code));
    } on PanditNeedsSignIn {
      _toast(l10n.partnerSignInNeeded);
    } catch (error) {
      debugPrint('[JOIN] $error');
      _toast(l10n.panditActionFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<(String, Uint8List, String)?> _pickImage({
    ImageSource source = ImageSource.gallery,
  }) async {
    final file = await ImagePicker().pickImage(
      source: source,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1800,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final name = file.name.toLowerCase();
    final type = name.endsWith('.png')
        ? 'image/png'
        : name.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    final ext = type.split('/').last.replaceAll('jpeg', 'jpg');
    return (ext, bytes, type);
  }

  Future<void> _pickPhoto() async {
    final picked = await _pickImage();
    if (picked == null) return;
    final (ext, bytes, type) = picked;
    await _guard(() async {
      final path = await repo.uploadFile(
        bucket: PanditRepository.photoBucket,
        name: 'photo.$ext',
        bytes: bytes,
        contentType: type,
      );
      setState(() => _photoPath = path);
      return false;
    });
  }

  Future<void> _addCertificate() async {
    final picked = await _pickImage();
    if (picked == null) return;
    final (ext, bytes, type) = picked;
    await _guard(() async {
      final path = await repo.uploadFile(
        bucket: PanditRepository.docsBucket,
        name: 'cert-${DateTime.now().millisecondsSinceEpoch}.$ext',
        bytes: bytes,
        contentType: type,
      );
      setState(() => _certificates.add(path));
      return false;
    });
  }

  Future<void> _uploadAddressDoc() async {
    final picked = await _pickImage();
    if (picked == null) return;
    final (ext, bytes, type) = picked;
    await _guard(() async {
      final path = await repo.uploadFile(
        bucket: PanditRepository.docsBucket,
        name: 'address-${DateTime.now().millisecondsSinceEpoch}.$ext',
        bytes: bytes,
        contentType: type,
      );
      await repo.submitAddressDocument(path, _docType);
      ref.invalidate(myPanditProfileProvider);
      return false;
    });
  }

  /// India: an admin checks a photo of the pandit's ID.
  Future<void> _uploadIdDoc() async {
    final picked = await _pickImage();
    if (picked == null) return;
    final (ext, bytes, type) = picked;
    await _guard(() async {
      final path = await repo.uploadFile(
        bucket: PanditRepository.docsBucket,
        name: 'id-$_idType-${DateTime.now().millisecondsSinceEpoch}.$ext',
        bytes: bytes,
        contentType: type,
      );
      await repo.submitIdDocument(path, _idType, showsAddress: _idShowsAddress);
      ref.invalidate(myPanditProfileProvider);
      return false;
    });
  }

  /// India: a selfie (front camera where there is one) for the admin to
  /// match with the ID photo.
  Future<void> _uploadSelfie() async {
    final picked = await _pickImage(
      source: kIsWeb ? ImageSource.gallery : ImageSource.camera,
    );
    if (picked == null) return;
    final (ext, bytes, type) = picked;
    await _guard(() async {
      final path = await repo.uploadFile(
        bucket: PanditRepository.docsBucket,
        name: 'selfie-${DateTime.now().millisecondsSinceEpoch}.$ext',
        bytes: bytes,
        contentType: type,
      );
      await repo.submitIdSelfie(path);
      ref.invalidate(myPanditProfileProvider);
      return false;
    });
  }

  Future<void> _startIdentity() => _guard(() async {
    final url = await repo.identity('start');
    ref.invalidate(myPanditProfileProvider);
    if (url != null) await launchUrl(url, mode: LaunchMode.externalApplication);
    return false;
  });

  /// Saves the current step; true moves on.
  Future<void> _continue() async {
    final l10n = context.l10n;
    if (!(_form.currentState?.validate() ?? true)) return;
    switch (_step) {
      case 1:
        setState(() => _step = 2);
      case 2:
        if (_dob == null) return _toast(l10n.joinDobRequired);
        if (_languages.isEmpty) return _toast(l10n.partnerPickLanguage);
        if (!_atHome && !_online) return _toast(l10n.joinWhereRequired);
        await _guard(() async {
          final fields = {
            'legal_name': _legal.text.trim(),
            'date_of_birth': DateFormat('yyyy-MM-dd').format(_dob!),
            'street': _street.text.trim(),
            'city': _city.text.trim(),
            'state': _state,
            'photo_path': _photoPath,
            'alt_phone': _altPhone.text.trim().isEmpty
                ? null
                : _altPhone.text.trim(),
            'alt_email': _altEmail.text.trim().isEmpty
                ? null
                : _altEmail.text.trim(),
            'offers_home': _atHome,
            'offers_online': _online,
          };
          final basic = PanditProfile(
            id: p?.id,
            name: _display.text,
            bio: p?.bio,
            phone: _phone.text,
            email: p?.email ?? AuthService().email,
            contact: p?.contact ?? ContactChannel.values,
            languages: [
              for (final l in panditLanguages.keys)
                if (_languages.contains(l)) l,
            ],
            yearsExperience: p?.yearsExperience,
            country: _country,
            zip: _india ? '' : _zip.text,
            pin: _india ? _zip.text.trim() : null,
            radiusMiles: _radius.round(),
            timeZone: _india ? 'Asia/Kolkata' : _zone,
          );
          if (p == null) {
            await repo.register(basic);
            final created = await repo.myProfile();
            await repo.updateFields(created!.id!, fields);
          } else {
            await repo.updateProfile(basic);
            await repo.updateFields(p!.id!, fields);
          }
          ref.invalidate(myPanditProfileProvider);
          return true;
        });
      case 3:
        if (_training == null) return _toast(l10n.joinTrainingRequired);
        await _guard(() async {
          await repo.updateFields(p!.id!, {
            'years_experience': int.tryParse(_years.text.trim()),
            'training': _training,
            'institution': _institution.text.trim().isEmpty
                ? null
                : _institution.text.trim(),
            'qualification': _qualification,
            'specialities': _specialities.toList(),
            'certificate_paths': _certificates,
            'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
          });
          ref.invalidate(myPanditProfileProvider);
          return true;
        });
      case 4:
        if (_work == null) return _toast(l10n.joinWorkRequired);
        await _guard(() async {
          await repo.updateFields(p!.id!, {
            'current_work': _work,
            'temple_name': _temple.text.trim().isEmpty
                ? null
                : _temple.text.trim(),
            'temple_role': _role.text.trim().isEmpty ? null : _role.text.trim(),
            'temple_since': int.tryParse(_since.text.trim()),
            'free_days': _freeDays,
            'referees': [
              for (final (n, ph, r) in _refs)
                Referee(
                  name: n.text,
                  phone: ph.text,
                  relation: r.text,
                ).toJson(),
            ],
          });
          ref.invalidate(myPanditProfileProvider);
          return true;
        });
      case 5:
        final s = p?.idStatus ?? IdStatus.notStarted;
        if (s == IdStatus.notStarted || s == IdStatus.requiresInput) {
          return _toast(l10n.joinIdRequired);
        }
        if ((p?.needsSelfie ?? false) && p?.idSelfiePath == null) {
          return _toast(l10n.joinSelfieRequired);
        }
        setState(() => _step = 6);
      case 6:
        final s = p?.addressStatus ?? AddressStatus.notStarted;
        if (s == AddressStatus.notStarted || s == AddressStatus.rejected) {
          return _toast(l10n.joinAddressRequired);
        }
        setState(() => _step = 7);
      case 7:
        final services =
            ref.read(myPanditServicesProvider(p!.id!)).value ?? const [];
        final hours =
            ref.read(myPanditHoursProvider(p!.id!)).value?.$1 ?? const [];
        if (services.isEmpty || hours.isEmpty) {
          return _toast(l10n.joinServicesRequired);
        }
        setState(() => _step = 8);
      case 8:
        if (_agreed.length < 3) return _toast(l10n.partnerAgreeRequired);
        await _guard(() async {
          await repo.submitApplication();
          ref.invalidate(myPanditProfileProvider);
          if (mounted) context.go('/partner');
          return false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titles = [
      l10n.joinStepAccount,
      l10n.joinStepAbout,
      l10n.joinStepTraining,
      l10n.joinStepWork,
      l10n.joinStepIdentity,
      l10n.joinStepAddress,
      l10n.joinStepServices,
      _india ? l10n.joinStepUpi : l10n.joinStepPayouts,
    ];
    return Scaffold(
      appBar: AppBar(
        leading: _step > 1
            ? IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => setState(() => _step--),
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : homeLeading(context),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.joinStepOf(_step, 8),
              style: Theme.of(context).textTheme.labelSmall,
            ),
            Text(titles[_step - 1]),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
            child: Row(
              children: [
                for (var i = 1; i <= 8; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i <= _step
                            ? AppColors.primary
                            : AppColors.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            key: const ValueKey('joinContinue'),
            onPressed: _busy ? null : _continue,
            child: Text(_step == 8 ? l10n.joinSubmit : l10n.joinContinue),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: switch (_step) {
            1 => _account(l10n),
            2 => _about(l10n),
            3 => _trainingStep(l10n),
            4 => _workStep(l10n),
            5 => _identity(l10n),
            6 => _address(l10n),
            7 => _services(l10n),
            _ => _payouts(l10n),
          },
        ),
      ),
    );
  }

  static const _gap = SizedBox(height: 12);

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
    ),
  );

  Widget _card(String text, {required bool ok}) => Container(
    padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: (ok ? AppColors.success : AppColors.primary).withValues(
        alpha: 0.12,
      ),
      border: Border.all(color: ok ? AppColors.success : AppColors.primary),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ok ? Icons.verified_rounded : Icons.hourglass_top_rounded,
          color: ok ? AppColors.success : AppColors.primary,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
      ],
    ),
  );

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? context.l10n.panditRequired : null;

  Widget _dropdown(
    String label,
    String? value,
    Map<String, String> options,
    ValueChanged<String?> onChanged, {
    Key? key,
  }) => DropdownButtonFormField<String>(
    key: key,
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final MapEntry(:key, :value) in options.entries)
        DropdownMenuItem(value: key, child: Text(value)),
    ],
    onChanged: onChanged,
  );

  List<Widget> _account(AppLocalizations l10n) => [
    _note(l10n.joinAccountNote),
    InputDecorator(
      decoration: InputDecoration(labelText: l10n.panditEmail),
      child: Text(AuthService().email ?? '—'),
    ),
    _gap,
    TextFormField(
      key: const ValueKey('joinPhone'),
      controller: _phone,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(labelText: l10n.joinMobile),
      validator: (v) => (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
          ? l10n.panditPhoneInvalid
          : null,
    ),
    _gap,
    TextFormField(
      key: const ValueKey('joinAltPhone'),
      controller: _altPhone,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(labelText: l10n.joinAltPhone),
      validator: (v) {
        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
        return digits.isNotEmpty && digits.length < 10
            ? l10n.panditPhoneInvalid
            : null;
      },
    ),
    _gap,
    TextFormField(
      key: const ValueKey('joinAltEmail'),
      controller: _altEmail,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(labelText: l10n.joinAltEmail),
      validator: (v) {
        final t = (v ?? '').trim();
        return t.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)
            ? l10n.joinAltEmailInvalid
            : null;
      },
    ),
  ];

  List<Widget> _about(AppLocalizations l10n) {
    final photo = repo.photoUrl(_photoPath);
    return [
      Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.surfaceLight,
            backgroundImage: photo == null ? null : NetworkImage(photo),
            child: photo == null
                ? const Icon(Icons.person_outline_rounded, size: 32)
                : null,
          ),
          const SizedBox(width: 14),
          OutlinedButton(
            onPressed: _busy ? null : _pickPhoto,
            child: Text(l10n.joinAddPhoto),
          ),
        ],
      ),
      _gap,
      TextFormField(
        key: const ValueKey('joinLegal'),
        controller: _legal,
        // Checked against the ID: fixed once verified.
        readOnly: _idLocked,
        decoration: InputDecoration(
          labelText: l10n.joinLegalName,
          helperText: _idLocked ? l10n.joinIdLocked : null,
          suffixIcon: _idLocked ? const Icon(Icons.lock_outline) : null,
        ),
        validator: _required,
      ),
      _gap,
      TextFormField(
        key: const ValueKey('joinDisplay'),
        controller: _display,
        decoration: InputDecoration(
          labelText: l10n.partnerDisplayName,
          hintText: 'Pt. Ramesh Sharma',
        ),
        validator: _required,
      ),
      _gap,
      OutlinedButton.icon(
        key: const ValueKey('joinDob'),
        onPressed: _idLocked
            ? null
            : () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dob ?? DateTime(now.year - 35),
                  firstDate: DateTime(1930),
                  lastDate: DateTime(now.year - 18, now.month, now.day),
                );
                if (picked != null) setState(() => _dob = picked);
              },
        icon: Icon(_idLocked ? Icons.lock_outline : Icons.cake_outlined),
        label: Text(
          _dob == null
              ? l10n.joinDob
              : '${l10n.joinDob}: ${DateFormat.yMMMd(l10n.localeName).format(_dob!)}',
        ),
      ),
      if (!_idLocked) ...[
        const SizedBox(height: 20),
        Text(
          l10n.partnerCountry,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        PanditCountrySwitch(
          country: _country,
          onChanged: (c) => setState(() {
            if (c == _country) return;
            _country = c;
            _zip.clear();
            _state = null;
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
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.accent),
            ),
          ),
      ],
      const SizedBox(height: 20),
      Text(l10n.joinHomeAddress, style: Theme.of(context).textTheme.titleSmall),
      if (_addressChecked)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            l10n.joinAddressRecheck,
            key: const ValueKey('joinAddressRecheck'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      _gap,
      TextFormField(
        key: const ValueKey('joinStreet'),
        controller: _street,
        decoration: InputDecoration(labelText: l10n.joinStreet),
        validator: _required,
      ),
      _gap,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              key: const ValueKey('joinCity'),
              controller: _city,
              decoration: InputDecoration(labelText: l10n.joinCity),
              validator: _required,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              key: _india
                  ? const ValueKey('joinState_IN')
                  : const ValueKey('joinState'),
              initialValue:
                  (_india
                      ? indiaStates.containsKey(_state)
                      : usStates.contains(_state))
                  ? _state
                  : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.joinState),
              items: [
                if (_india)
                  for (final MapEntry(:key, :value) in indiaStates.entries)
                    DropdownMenuItem(
                      value: key,
                      child: Text(value, overflow: TextOverflow.ellipsis),
                    )
                else
                  for (final s in usStates)
                    DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) => setState(() => _state = v),
              validator: (v) => v == null ? l10n.panditRequired : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              key: const ValueKey('joinZip'),
              controller: _zip,
              keyboardType: TextInputType.number,
              maxLength: _india ? 6 : 5,
              decoration: InputDecoration(
                labelText: _india ? 'PIN' : 'ZIP',
                counterText: '',
              ),
              validator: (v) => _country.isPostalCode(v ?? '')
                  ? null
                  : (_india ? l10n.panditPinInvalid : l10n.panditZipInvalid),
            ),
          ),
        ],
      ),
      _note(l10n.joinAddressPrivate),
      _gap,
      Text(l10n.joinWhere, style: Theme.of(context).textTheme.titleSmall),
      Wrap(
        spacing: 6,
        children: [
          FilterChip(
            key: const ValueKey('joinAtHome'),
            avatar: const Icon(Icons.home_outlined, size: 18),
            label: Text(l10n.joinWhereHome),
            selected: _atHome,
            onSelected: (on) => setState(() => _atHome = on),
          ),
          FilterChip(
            key: const ValueKey('joinOnline'),
            avatar: const Icon(Icons.videocam_outlined, size: 18),
            label: Text(l10n.joinWhereOnline),
            selected: _online,
            onSelected: (on) => setState(() => _online = on),
          ),
          // Picks (or clears) every option at once.
          FilterChip(
            key: const ValueKey('joinWhereAll'),
            avatar: const Icon(Icons.done_all_rounded, size: 18),
            label: Text(l10n.joinWhereAll),
            selected: _atHome && _online,
            onSelected: (on) => setState(() => _atHome = _online = on),
          ),
        ],
      ),
      // How far they travel only matters for poojas at home.
      if (_atHome) ...[
        Text(
          _india
              ? l10n.partnerRadiusKm(milesToKm(_radius))
              : l10n.partnerRadius(_radius.round()),
        ),
        Slider(
          value: _radius,
          min: 5,
          max: 150,
          divisions: 29,
          label: _india ? '${milesToKm(_radius)} km' : '${_radius.round()}',
          onChanged: (v) => setState(() => _radius = v),
        ),
      ],
      // India has one time zone (IST).
      if (!_india)
        _dropdown(
          l10n.partnerTimeZone,
          usTimeZones.containsKey(_zone) ? _zone : 'America/Chicago',
          usTimeZones,
          (v) => setState(() => _zone = v ?? _zone),
        ),
      _gap,
      Text(
        l10n.partnerLanguages,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      Wrap(
        spacing: 6,
        children: [
          for (final MapEntry(:key, :value) in panditLanguages.entries)
            FilterChip(
              key: ValueKey('joinLang_$key'),
              label: Text(value),
              selected: _languages.contains(key),
              onSelected: (on) => setState(
                () => on ? _languages.add(key) : _languages.remove(key),
              ),
            ),
        ],
      ),
    ];
  }

  List<Widget> _trainingStep(AppLocalizations l10n) => [
    TextFormField(
      controller: _years,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: l10n.partnerYears),
    ),
    _gap,
    _dropdown(
      l10n.joinTraining,
      _training,
      {
        'gurukul': l10n.joinTrainingGurukul,
        'university': l10n.joinTrainingUniversity,
        'family': l10n.joinTrainingFamily,
        'temple': l10n.joinTrainingTemple,
        'other': l10n.joinOther,
      },
      (v) => setState(() => _training = v),
      key: const ValueKey('joinTraining'),
    ),
    _gap,
    TextFormField(
      controller: _institution,
      decoration: InputDecoration(labelText: l10n.joinInstitution),
    ),
    _gap,
    _dropdown(
      l10n.joinQualification,
      _qualification,
      {
        'acharya': 'Acharya',
        'shastri': 'Shastri',
        'vedacharya': 'Vedacharya',
        'other': l10n.joinOther,
        'none': l10n.joinNone,
      },
      (v) => setState(() => _qualification = v),
    ),
    const SizedBox(height: 16),
    Text(l10n.joinSpecialities, style: Theme.of(context).textTheme.titleSmall),
    Wrap(
      spacing: 6,
      children: [
        for (final pooja in Pooja.values)
          if (pooja != Pooja.consultation)
            FilterChip(
              label: Text(poojaLabel(l10n, pooja)),
              selected: _specialities.contains(pooja.name),
              onSelected: (on) => setState(
                () => on
                    ? _specialities.add(pooja.name)
                    : _specialities.remove(pooja.name),
              ),
            ),
      ],
    ),
    _gap,
    OutlinedButton.icon(
      onPressed: _busy || _certificates.length >= 6 ? null : _addCertificate,
      icon: const Icon(Icons.upload_file_rounded),
      label: Text(l10n.joinCertificates(_certificates.length)),
    ),
    _gap,
    TextFormField(
      controller: _bio,
      maxLines: 4,
      maxLength: 1000,
      decoration: InputDecoration(
        labelText: l10n.partnerBio,
        hintText: l10n.partnerBioHint,
      ),
    ),
  ];

  List<Widget> _workStep(AppLocalizations l10n) => [
    _note(l10n.joinWorkNote),
    _dropdown(
      l10n.joinCurrentWork,
      _work,
      {
        'temple': l10n.joinWorkTemple,
        'independent': l10n.joinWorkIndependent,
        'other_job': l10n.joinWorkOtherJob,
      },
      (v) => setState(() => _work = v),
      key: const ValueKey('joinWork'),
    ),
    _gap,
    TextFormField(
      controller: _temple,
      decoration: InputDecoration(labelText: l10n.joinTemple),
    ),
    _gap,
    Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _role,
            decoration: InputDecoration(labelText: l10n.joinRole),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: _since,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.joinSince),
          ),
        ),
      ],
    ),
    _gap,
    _dropdown(l10n.joinFreeDays, _freeDays, {
      'weekends': l10n.joinFreeWeekends,
      'any': l10n.joinFreeAny,
      'weekdays': l10n.joinFreeWeekdays,
    }, (v) => setState(() => _freeDays = v)),
    const SizedBox(height: 20),
    Text(l10n.joinReferences, style: Theme.of(context).textTheme.titleSmall),
    _note(l10n.joinReferencesNote),
    for (final (i, (name, phone, relation)) in _refs.indexed) ...[
      Row(
        children: [
          Expanded(
            child: TextFormField(
              key: ValueKey('joinRefName$i'),
              controller: name,
              decoration: InputDecoration(labelText: l10n.joinRefName(i + 1)),
              validator: _required,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              key: ValueKey('joinRefPhone$i'),
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.panditPhone),
              validator: (v) =>
                  (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
                  ? l10n.panditPhoneInvalid
                  : null,
            ),
          ),
        ],
      ),
      TextFormField(
        controller: relation,
        decoration: InputDecoration(
          labelText: l10n.joinRefRelation,
          hintText: l10n.joinRefRelationHint,
        ),
      ),
      _gap,
    ],
  ];

  /// India: a photo of an ID, checked by hand by an admin.
  List<Widget> _identityIndia(AppLocalizations l10n) {
    final s = p?.idStatus ?? IdStatus.notStarted;
    return [
      _note(l10n.joinIdUploadNote),
      switch (s) {
        IdStatus.verified => _card(l10n.joinIdVerifiedManual, ok: true),
        IdStatus.review => _card(l10n.joinIdUploaded, ok: false),
        IdStatus.requiresInput => _card(
          p?.idNote == null
              ? l10n.joinIdRetry
              : l10n.joinAddressRejected(p!.idNote!),
          ok: false,
        ),
        _ => const SizedBox.shrink(),
      },
      if (s != IdStatus.verified) ...[
        _dropdown(
          l10n.joinIdTypeLabel,
          _idType,
          {
            for (final t in const [
              'aadhaar',
              'pan',
              'voter',
              'passport',
              'driving',
            ])
              t: l10n.joinIdType(t),
          },
          (v) => setState(() => _idType = v ?? _idType),
          key: const ValueKey('joinIdType'),
        ),
        CheckboxListTile(
          key: const ValueKey('joinIdShowsAddress'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _idShowsAddress && _idType != 'pan',
          onChanged: _idType == 'pan'
              ? null
              : (v) => setState(() => _idShowsAddress = v ?? false),
          title: Text(l10n.joinIdShowsAddress),
        ),
        FilledButton.icon(
          key: const ValueKey('joinUploadId'),
          onPressed: _busy ? null : _uploadIdDoc,
          icon: const Icon(Icons.upload_file_rounded),
          label: Text(
            s == IdStatus.review ? l10n.joinIdUploadAgain : l10n.joinIdUpload,
          ),
        ),
        // Then a selfie, once the ID photo is in.
        if (p?.idDocPath != null) ...[
          _gap,
          _note(l10n.joinSelfieNote),
          if (p?.idSelfiePath != null) _card(l10n.joinSelfieUploaded, ok: true),
          OutlinedButton.icon(
            key: const ValueKey('joinUploadSelfie'),
            onPressed: _busy ? null : _uploadSelfie,
            icon: const Icon(Icons.face_retouching_natural_outlined),
            label: Text(
              p?.idSelfiePath == null
                  ? l10n.joinSelfieTake
                  : l10n.joinSelfieAgain,
            ),
          ),
        ],
        _note(l10n.joinIdPrivate),
      ],
    ];
  }

  List<Widget> _identity(AppLocalizations l10n) {
    if (_india) return _identityIndia(l10n);
    final s = p?.idStatus ?? IdStatus.notStarted;
    return [
      _note(l10n.joinIdNote),
      ListTile(
        leading: const Icon(Icons.badge_outlined, color: AppColors.primary),
        title: Text(l10n.joinIdStep1),
        subtitle: Text(l10n.joinIdStep1Detail),
      ),
      ListTile(
        leading: const Icon(
          Icons.face_retouching_natural_outlined,
          color: AppColors.primary,
        ),
        title: Text(l10n.joinIdStep2),
        subtitle: Text(l10n.joinIdStep2Detail),
      ),
      _gap,
      switch (s) {
        IdStatus.verified => _card(
          l10n.joinIdVerified(p?.idVerifiedName ?? ''),
          ok: true,
        ),
        IdStatus.pending ||
        IdStatus.processing => _card(l10n.joinIdChecking, ok: false),
        IdStatus.review => _card(l10n.joinIdReview, ok: false),
        IdStatus.requiresInput => _card(l10n.joinIdRetry, ok: false),
        IdStatus.notStarted => const SizedBox.shrink(),
      },
      if (s != IdStatus.verified && s != IdStatus.review)
        FilledButton.icon(
          key: const ValueKey('joinVerifyId'),
          onPressed: _busy ? null : _startIdentity,
          icon: const Icon(Icons.verified_user_outlined),
          label: Text(
            s == IdStatus.notStarted
                ? l10n.joinVerifyId
                : l10n.joinVerifyIdAgain,
          ),
        ),
      if (s == IdStatus.pending || s == IdStatus.processing)
        TextButton(
          onPressed: _refreshIdentity,
          child: Text(l10n.joinCheckAgain),
        ),
    ];
  }

  List<Widget> _address(AppLocalizations l10n) {
    final s = p?.addressStatus ?? AddressStatus.notStarted;
    final home = [
      p?.street,
      p?.city,
      '${p?.state ?? ''} ${p?.postalCode ?? ''}',
    ].whereType<String>().join(', ');
    return [
      if (s.isVerified)
        _card(l10n.joinAddressMatched(home), ok: true)
      else if (s == AddressStatus.submitted)
        _card(l10n.joinAddressInReview, ok: false)
      else ...[
        _note(
          _india
              ? l10n.joinAddressIndia
              : p?.idStatus == IdStatus.verified
              ? l10n.joinAddressDifferent
              : l10n.joinAddressPending,
        ),
        if (s == AddressStatus.rejected && p?.addressNote != null)
          _card(l10n.joinAddressRejected(p!.addressNote!), ok: false),
        _dropdown(l10n.joinDocType, _docType, {
          'utility': l10n.joinDocUtility,
          'lease': l10n.joinDocLease,
          'bank': l10n.joinDocBank,
          'government': l10n.joinDocGovernment,
        }, (v) => setState(() => _docType = v ?? _docType)),
        _gap,
        FilledButton.icon(
          key: const ValueKey('joinUploadDoc'),
          onPressed: _busy ? null : _uploadAddressDoc,
          icon: const Icon(Icons.upload_file_rounded),
          label: Text(l10n.joinUploadDoc),
        ),
        _note(l10n.joinDocPrivate(home)),
        if (p?.idStatus == IdStatus.pending ||
            p?.idStatus == IdStatus.processing)
          TextButton(
            onPressed: _refreshIdentity,
            child: Text(l10n.joinCheckAgain),
          ),
      ],
    ];
  }

  List<Widget> _services(AppLocalizations l10n) {
    final id = p!.id!;
    final services = ref.watch(myPanditServicesProvider(id)).value ?? const [];
    final hours = ref.watch(myPanditHoursProvider(id)).value;
    return [
      PartnerServicesCard(
        panditId: id,
        services: services,
        country: p!.country,
      ),
      _gap,
      if (hours != null)
        PartnerHoursCard(panditId: id, hours: hours.$1, daysOff: hours.$2),
    ];
  }

  List<Widget> _payouts(AppLocalizations l10n) {
    final labels = [
      l10n.joinAgreeTerms,
      l10n.joinAgreeConduct,
      l10n.joinAgreeCancel,
    ];
    return [
      if (_india) ...[
        PartnerUpiCard(profile: p!),
        _note(l10n.joinUpiNote),
      ] else ...[
        PartnerPayoutsCard(profile: p!),
        _note(l10n.joinPayoutsLater),
      ],
      Text(l10n.joinAgreements, style: Theme.of(context).textTheme.titleSmall),
      for (final (i, label) in labels.indexed)
        CheckboxListTile(
          key: ValueKey('joinAgree$i'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _agreed.contains(i),
          onChanged: (v) =>
              setState(() => v == true ? _agreed.add(i) : _agreed.remove(i)),
          title: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
    ];
  }
}

String _incompleteText(AppLocalizations l10n, String code) => switch (code) {
  'incomplete:about' || 'incomplete:profile' => l10n.joinMissingAbout,
  'incomplete:age' => l10n.joinMissingAge,
  'incomplete:training' => l10n.joinTrainingRequired,
  'incomplete:work' => l10n.joinWorkRequired,
  'incomplete:identity' => l10n.joinIdRequired,
  'incomplete:address' => l10n.joinAddressRequired,
  'incomplete:services' => l10n.joinServicesRequired,
  'incomplete:upi' => l10n.joinMissingUpi,
  _ => refusalText(l10n, code),
};
