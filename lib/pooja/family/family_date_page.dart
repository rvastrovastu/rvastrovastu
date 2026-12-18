import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../features/birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../features/festivals/domain/usecases/build_festival_calendar.dart'
    show LunarMonth;
import '../../features/festivals/month/hindu_month.dart';
import '../../features/panchang/presentation/utils/panchang_localization.dart';
import '../pooja_text.dart';
import 'family_date.dart';
import 'family_dates_providers.dart';

/// Add a family date: who, what, and either a tithi in a lunar month (it
/// moves every year) or an ordinary date.
class FamilyDatePage extends ConsumerStatefulWidget {
  const FamilyDatePage({super.key});

  @override
  ConsumerState<FamilyDatePage> createState() => _FamilyDatePageState();
}

class _FamilyDatePageState extends ConsumerState<FamilyDatePage> {
  final _form = GlobalKey<FormState>();
  final _person = TextEditingController();
  final _note = TextEditingController();
  FamilyDateKind _kind = FamilyDateKind.shraddh;
  bool _byTithi = true;
  LunarMonth _month = LunarMonth.ashvin;
  bool _shukla = false;

  /// 1–15 within the paksha (15 = Purnima or Amavasya).
  int _tithi = 1;
  DateTime? _date;
  bool _saving = false;

  @override
  void dispose() {
    _person.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _tithiIndex => (_shukla ? 0 : 15) + _tithi - 1;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (!_byTithi && _date == null) return _pickDate();
    setState(() => _saving = true);
    final now = DateTime.now();
    await ref
        .read(familyDatesProvider.notifier)
        .save(
          FamilyDate(
            id: 'fd_${now.microsecondsSinceEpoch}',
            person: _person.text.trim(),
            kind: _kind,
            month: _byTithi ? _month : null,
            tithi: _byTithi ? _tithiIndex : null,
            date: _byTithi ? null : _date,
            note: _note.text.trim(),
            updatedAt: now,
          ),
        );
    if (!mounted) return;
    // Opened from a link there is nothing to go back to: show the family.
    context.canPop() ? context.pop() : context.go('/family');
  }

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final members = ref.watch(birthProfilesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.dateTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _person,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: t.forWhom),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? t.nameRequired : null,
            ),
            if (members.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final m in members)
                    ActionChip(
                      label: Text(m.name),
                      onPressed: () => setState(() => _person.text = m.name),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<FamilyDateKind>(
              initialValue: _kind,
              decoration: InputDecoration(
                labelText: t.kind,
                helperText: t.kindHelp,
              ),
              items: [
                for (final k in FamilyDateKind.values)
                  DropdownMenuItem(value: k, child: Text(t.kindName(k.name))),
              ],
              onChanged: (v) => setState(() {
                _kind = v ?? FamilyDateKind.other;
                if (_kind == FamilyDateKind.samskara) _byTithi = false;
              }),
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: true, label: Text(t.byTithi)),
                ButtonSegment(value: false, label: Text(t.byDate)),
              ],
              selected: {_byTithi},
              onSelectionChanged: (s) => setState(() => _byTithi = s.first),
            ),
            const SizedBox(height: 16),
            if (_byTithi) ...[
              DropdownButtonFormField<LunarMonth>(
                initialValue: _month,
                decoration: InputDecoration(labelText: t.month),
                items: [
                  for (final m in LunarMonth.values)
                    DropdownMenuItem(
                      value: m,
                      child: Text(l10n.hinduMonthName(m.name)),
                    ),
                ],
                onChanged: (v) => setState(() => _month = v ?? _month),
              ),
              const SizedBox(height: 16),
              Text(t.paksha, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(t.shukla)),
                  ButtonSegment(value: false, label: Text(t.krishna)),
                ],
                selected: {_shukla},
                onSelectionChanged: (s) => setState(() => _shukla = s.first),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _tithi,
                decoration: InputDecoration(labelText: t.tithi),
                items: [
                  for (var i = 1; i <= 15; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(
                        localizedTithi(
                          l10n,
                          tithiCanonicalName((_shukla ? 0 : 15) + i - 1),
                        ),
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _tithi = v ?? 1),
              ),
              const SizedBox(height: 8),
              Text(t.tithiHelp, style: theme.textTheme.bodySmall),
            ] else
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(t.date),
                subtitle: Text(
                  _date == null
                      ? t.pickDate
                      : DateFormat.yMMMd(l10n.localeName).format(_date!),
                ),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: Text(t.pickDate),
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _note,
              decoration: InputDecoration(labelText: t.note),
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
