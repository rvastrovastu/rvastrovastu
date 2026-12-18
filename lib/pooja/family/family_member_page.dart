import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../features/birth_profile/data/models/birth_profile_model.dart';
import '../../features/birth_profile/domain/entities/birth_location.dart';
import '../../features/birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../features/panchang/presentation/providers/panchang_location_provider.dart';
import '../pooja_text.dart';

/// Add or edit a family member: name, relation, gender, date of birth
/// (for samskaras) and gotra (for the sankalp). The place is where the
/// family lives now; no birth time is asked.
class FamilyMemberPage extends ConsumerStatefulWidget {
  final String? id;

  const FamilyMemberPage({super.key, this.id});

  @override
  ConsumerState<FamilyMemberPage> createState() => _FamilyMemberPageState();
}

class _FamilyMemberPageState extends ConsumerState<FamilyMemberPage> {
  static const relations = [
    'Self',
    'Spouse',
    'Child',
    'Parent',
    'Grandparent',
    'Sibling',
    'Other',
  ];

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _gotra = TextEditingController();
  String _relation = 'Self';
  String _gender = 'Male';
  DateTime? _birth;
  BirthProfileModel? _existing;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final all = ref.read(birthProfilesProvider);
    _existing = all.where((p) => p.id == widget.id).firstOrNull;
    final e = _existing;
    if (e != null) {
      _name.text = e.name;
      _gotra.text = e.gotraOrNull ?? '';
      _relation = relations.contains(e.relationship) ? e.relationship : 'Other';
      _gender = e.gender == 'Female' ? 'Female' : 'Male';
      _birth = e.dateOfBirth;
    } else {
      // The first member is usually the person using the app; after that,
      // the family's gotra is usually the same.
      _relation = all.isEmpty ? 'Self' : 'Child';
      _gotra.text = all.map((p) => p.gotraOrNull).nonNulls.firstOrNull ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _gotra.dispose();
    super.dispose();
  }

  Future<void> _pickBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final place = ref.read(panchangPlaceProvider).value?.location;
    final location =
        _existing?.location ??
        BirthLocation(
          city: place?.city ?? '',
          state: place?.state,
          country: place?.country,
          latitude: place?.latitude ?? 0,
          longitude: place?.longitude ?? 0,
          timezone: place?.timezone ?? 'UTC',
        );
    final birth = _birth ?? DateTime(1970);
    final gotra = _gotra.text.trim();
    final notifier = ref.read(birthProfilesProvider.notifier);
    final e = _existing;
    if (e == null) {
      await notifier.saveProfile(
        BirthProfileModel.create(
          name: _name.text.trim(),
          gender: _gender,
          relationship: _relation,
          dateOfBirth: birth,
          birthTime: '12:00',
          birthTimeKnown: false,
          location: location,
          gotra: gotra.isEmpty ? null : gotra,
        ),
        makeActive: ref.read(birthProfilesProvider).isEmpty,
      );
    } else {
      await notifier.updateProfile(
        e.copyWith(
          name: _name.text.trim(),
          gender: _gender,
          relationship: _relation,
          dateOfBirth: birth,
          gotra: gotra,
          updatedAt: DateTime.now(),
        ),
      );
    }
    if (!mounted) return;
    // Opened from a link there is nothing to go back to: show the family.
    context.canPop() ? context.pop() : context.go('/family');
  }

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      appBar: AppBar(title: Text(t.memberTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: t.name),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? t.nameRequired : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _relation,
              decoration: InputDecoration(labelText: t.relation),
              items: [
                for (final r in relations)
                  DropdownMenuItem(value: r, child: Text(t.relationName(r))),
              ],
              onChanged: (v) => setState(() => _relation = v ?? 'Other'),
            ),
            const SizedBox(height: 16),
            Text(t.gender, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'Male', label: Text(t.male)),
                ButtonSegment(value: 'Female', label: Text(t.female)),
              ],
              selected: {_gender},
              onSelectionChanged: (s) => setState(() => _gender = s.first),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cake_outlined),
              title: Text(t.dateOfBirth),
              subtitle: Text(
                _birth == null
                    ? t.dateOfBirthHelp
                    : DateFormat.yMMMd(locale).format(_birth!),
              ),
              trailing: TextButton(
                onPressed: _pickBirth,
                child: Text(t.pickDate),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _gotra,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: t.gotra,
                helperText: t.gotraHelp,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(t.save),
            ),
          ],
        ),
      ),
    );
  }
}
