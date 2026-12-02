import 'dart:async';
import '../../../membership/domain/membership.dart';
import '../../../membership/presentation/providers/membership_provider.dart';
import '../../../membership/presentation/widgets/premium_gate.dart';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/location/location_search_service.dart';
import '../../../../core/location/place_search_service.dart';
import '../../domain/entities/birth_location.dart';
import '../../data/models/birth_profile_model.dart';
import '../providers/birth_profile_provider.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:rv_astro_vastu/core/telemetry/telemetry.dart';
import '../../domain/rough_birth_time.dart';

class BirthProfilePage extends ConsumerStatefulWidget {
  const BirthProfilePage({super.key, this.isEditing = false, this.profileId});

  final bool isEditing;
  final String? profileId;

  @override
  ConsumerState<BirthProfilePage> createState() => _BirthProfilePageState();
}

class _BirthProfilePageState extends ConsumerState<BirthProfilePage> {
  AppLocalizations get l10n => AppLocalizations.of(context);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _placeController = TextEditingController();
  final _gotraController = TextEditingController();

  final LocationSearchService _locationService = PlaceSearchService()..warmUp();

  Timer? _searchTimer;

  String? _selectedGender;
  DateTime? _dateOfBirth;
  TimeOfDay? _birthTime;
  bool _timeUnknown = false;
  RoughBirthTime _roughTime = RoughBirthTime.noIdea;
  BirthLocation? _selectedLocation;

  List<BirthLocation> _suggestions = [];
  bool _searching = false;

  /// Bumped on every keystroke so slow, stale results are dropped.
  int _searchToken = 0;

  /// The wider map search already ran for the current text.
  bool _searchedEverywhere = false;

  /// Nothing matched, even in the wider search.
  bool _noPlaceFound = false;
  bool _saving = false;
  BirthProfileModel? _editingProfile;

  @override
  void initState() {
    super.initState();

    if (widget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadProfileForEditing();
      });
    }
  }

  Future<void> _loadProfileForEditing() async {
    final repository = ref.read(birthProfileRepositoryProvider);

    BirthProfileModel? profile;

    if (widget.profileId != null && widget.profileId!.trim().isNotEmpty) {
      profile = await repository.getProfile(widget.profileId!);
    } else {
      profile = await repository.getActiveProfile();
    }

    if (!mounted || profile == null) return;

    final parts = profile.birthTime.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;

    setState(() {
      _editingProfile = profile;
      _nameController.text = profile!.name;
      _gotraController.text = profile.gotra ?? '';
      _placeController.text = profile.location.displayName;
      _selectedGender = profile.gender;
      _dateOfBirth = profile.dateOfBirth;
      _birthTime = TimeOfDay(hour: hour, minute: minute);
      _timeUnknown = !profile.birthTimeKnown;
      _roughTime = RoughBirthTime.fromClock(profile.birthTime);
      _selectedLocation = profile.location;
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _nameController.dispose();
    _placeController.dispose();
    _gotraController.dispose();
    super.dispose();
  }

  void _onPlaceChanged(String value) {
    _searchTimer?.cancel();
    final token = ++_searchToken;

    setState(() {
      _selectedLocation = null;
      _searchedEverywhere = false;
      _noPlaceFound = false;
    });

    if (value.trim().length < 2) {
      setState(() {
        _suggestions = [];
        _searching = false;
      });
      return;
    }

    _searchTimer = Timer(const Duration(milliseconds: 250), () async {
      setState(() {
        _searching = true;
      });

      List<BirthLocation> results;
      try {
        results = await _locationService.search(value);
      } catch (error) {
        debugPrint('[PLACES] search failed: $error');
        results = const [];
      }

      if (!mounted || token != _searchToken) return;

      setState(() {
        _suggestions = results;
        _searching = false;
      });

      // Small towns and villages aren't in the built-in list; look them
      // up on the map straight away.
      if (results.isEmpty && value.trim().length >= 3) {
        await _searchEverywhere();
      }
    });
  }

  Future<void> _searchEverywhere() async {
    final query = _placeController.text;
    final token = _searchToken;
    setState(() {
      _searching = true;
      _searchedEverywhere = true;
    });

    final found = await _locationService.searchEverywhere(query);

    if (!mounted || token != _searchToken) return;

    setState(() {
      final known = {for (final place in _suggestions) place.displayName};
      _suggestions = [
        ..._suggestions,
        for (final place in found)
          if (!known.contains(place.displayName)) place,
      ];
      _noPlaceFound = _suggestions.isEmpty;
      _searching = false;
    });
  }

  void _selectLocation(BirthLocation location) {
    FocusManager.instance.primaryFocus?.unfocus();
    _searchTimer?.cancel();
    _searchToken++;

    setState(() {
      _searching = false;
      _noPlaceFound = false;
      _selectedLocation = location;
      _placeController.text = location.displayName;
      _suggestions = [];
    });
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (!mounted) return;

    if (selected != null) {
      setState(() {
        _dateOfBirth = selected;
      });
    }
  }

  String _roughLabel(RoughBirthTime period) {
    return switch (period) {
      RoughBirthTime.earlyMorning => l10n.roughEarlyMorning,
      RoughBirthTime.morning => l10n.roughMorning,
      RoughBirthTime.afternoon => l10n.roughAfternoon,
      RoughBirthTime.evening => l10n.roughEvening,
      RoughBirthTime.night => l10n.roughNight,
      RoughBirthTime.noIdea => l10n.roughNoIdea,
    };
  }

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (!mounted) return;

    if (selected != null) {
      setState(() {
        _birthTime = selected;
      });
    }
  }

  Future<void> _continue() async {
    if (_saving) return;

    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedGender == null) {
      _showMessage(l10n.pleaseSelectGender);
      return;
    }

    if (_dateOfBirth == null) {
      _showMessage(l10n.pleaseSelectDateOfBirth);
      return;
    }

    if (!_timeUnknown && _birthTime == null) {
      _showMessage(l10n.pleaseSelectBirthTime);
      return;
    }

    if (_selectedLocation == null) {
      _showMessage(l10n.pleaseSelectBirthLocation);
      return;
    }

    debugPrint('========== BIRTH PROFILE ==========');
    debugPrint('Name: ${_nameController.text}');
    debugPrint('Gender: $_selectedGender');
    debugPrint('DOB: $_dateOfBirth');
    debugPrint('Time: $_birthTime');
    debugPrint('Location: ${_selectedLocation!.displayName}');
    debugPrint('Latitude: ${_selectedLocation!.latitude}');
    debugPrint('Longitude: ${_selectedLocation!.longitude}');
    debugPrint('Timezone: ${_selectedLocation!.timezone}');
    debugPrint('===================================');

    setState(() {
      _saving = true;
    });

    try {
      final birthTime = _timeUnknown
          ? _roughTime.clock
          : '${_birthTime!.hour.toString().padLeft(2, '0')}:'
                '${_birthTime!.minute.toString().padLeft(2, '0')}';

      if (widget.isEditing && _editingProfile != null) {
        final updatedProfile = _editingProfile!.copyWith(
          name: _nameController.text.trim(),
          gender: _selectedGender!,
          dateOfBirth: _dateOfBirth!,
          birthTime: birthTime,
          birthTimeKnown: !_timeUnknown,
          location: _selectedLocation!,
          gotra: _gotraController.text.trim(),
          updatedAt: DateTime.now(),
        );

        await ref
            .read(birthProfilesProvider.notifier)
            .updateProfile(updatedProfile);
      } else {
        // Free accounts keep a limited number of profiles.
        final saved = await ref
            .read(birthProfileRepositoryProvider)
            .getProfiles();
        final membership = ref.read(membershipProvider).value;
        if (!canAddProfile(membership, saved.length)) {
          if (!mounted) return;
          setState(() => _saving = false);
          await openPaywall(context, PremiumFeature.unlimitedProfiles);
          return;
        }

        final newProfile = BirthProfileModel.create(
          name: _nameController.text.trim(),
          gender: _selectedGender!,
          relationship: 'Self',
          dateOfBirth: _dateOfBirth!,
          birthTime: birthTime,
          birthTimeKnown: !_timeUnknown,
          location: _selectedLocation!,
          gotra: _gotraController.text.trim().isEmpty
              ? null
              : _gotraController.text.trim(),
        );

        await ref
            .read(birthProfilesProvider.notifier)
            .saveProfile(newProfile, makeActive: true);
        Telemetry.event('profile_created', {'count': saved.length + 1});
      }

      if (!mounted) return;

      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    } catch (error, stack) {
      debugPrint('[BIRTH PROFILE] SAVE ERROR: $error');
      Telemetry.recordError(error, stack, reason: 'profile_save');

      if (!mounted) return;

      setState(() {
        _saving = false;
      });

      _showMessage('Unable to save profile. Please try again.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.editBirthProfile : l10n.birthProfileTitle,
        ),
        centerTitle: true,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.birthProfileTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.birthProfileSubtitle,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),

                _sectionTitle(context, l10n.basicInformation),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _nameController,
                  enabled: true,
                  readOnly: false,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.fullName,
                    hintText: l10n.enterYourName,
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.pleaseEnterName;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _selectedGender,
                  decoration: InputDecoration(
                    labelText: l10n.gender,
                    prefixIcon: Icon(Icons.person_2_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'Male', child: Text(l10n.male)),
                    DropdownMenuItem(value: 'Female', child: Text(l10n.female)),
                    DropdownMenuItem(value: 'Other', child: Text(l10n.other)),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  key: const ValueKey('profileGotra'),
                  controller: _gotraController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: l10n.profileGotra,
                    hintText: l10n.profileGotraHint,
                    helperText: l10n.profileGotraHelp,
                    prefixIcon: const Icon(Icons.family_restroom_outlined),
                    border: const OutlineInputBorder(),
                    counterText: '',
                  ),
                ),

                const SizedBox(height: 28),

                _sectionTitle(context, l10n.birthProfileTitle),
                const SizedBox(height: 12),

                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.dateOfBirth,
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      _dateOfBirth == null
                          ? l10n.selectDate
                          : '${_dateOfBirth!.month.toString().padLeft(2, '0')}/'
                                '${_dateOfBirth!.day.toString().padLeft(2, '0')}/'
                                '${_dateOfBirth!.year}',
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                InkWell(
                  onTap: _timeUnknown ? null : _selectTime,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.exactBirthTime,
                      prefixIcon: Icon(Icons.access_time_outlined),
                      border: OutlineInputBorder(),
                      enabled: !_timeUnknown,
                    ),
                    child: Text(
                      _timeUnknown || _birthTime == null
                          ? l10n.selectTime
                          : _birthTime!.format(context),
                    ),
                  ),
                ),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _timeUnknown,
                  onChanged: (value) =>
                      setState(() => _timeUnknown = value ?? false),
                  title: Text(l10n.birthTimeUnknown),
                ),

                if (_timeUnknown) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final period in RoughBirthTime.values)
                        ChoiceChip(
                          label: Text(_roughLabel(period)),
                          selected: _roughTime == period,
                          onSelected: (_) =>
                              setState(() => _roughTime = period),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.birthTimeUnknownNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],

                const SizedBox(height: 28),

                _sectionTitle(context, l10n.placeOfBirth),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _placeController,
                  enabled: true,
                  readOnly: false,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.search,
                  onChanged: _onPlaceChanged,
                  decoration: InputDecoration(
                    labelText: l10n.placeOfBirth,
                    hintText: l10n.searchCity,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    suffixIcon: _searching
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.pleaseEnterBirthLocation;
                    }

                    if (_selectedLocation == null) {
                      return 'Please select a location from the suggestions';
                    }

                    return null;
                  },
                ),

                if (_suggestions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: _suggestions.map((location) {
                        return ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(location.city),
                          subtitle: Text(
                            [
                              location.state,
                              location.country,
                            ].whereType<String>().join(', '),
                          ),
                          onTap: () {
                            _selectLocation(location);
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],

                if (_selectedLocation == null &&
                    !_searching &&
                    !_searchedEverywhere &&
                    _placeController.text.trim().length >= 3)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _searchEverywhere,
                      icon: const Icon(Icons.travel_explore_rounded),
                      label: Text(
                        l10n.placeSearchMore(_placeController.text.trim()),
                      ),
                    ),
                  ),

                if (_noPlaceFound)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l10n.placeSearchNone,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),

                if (_selectedLocation != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selected Location',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          Text(_selectedLocation!.displayName),
                          const SizedBox(height: 8),
                          Text(
                            'Lat: ${_selectedLocation!.latitude.toStringAsFixed(4)}',
                          ),
                          Text(
                            'Lng: ${_selectedLocation!.longitude.toStringAsFixed(4)}',
                          ),
                          Text(
                            '${l10n.timezone}: ${_selectedLocation!.timezone}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _continue,
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
