import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/svg_lite/svg_lite.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/angan.dart';
import 'angan_providers.dart';
import 'angan_sheets.dart';
import 'scene/angan_scene.dart';

/// First visit: choose a plant, a home, what matters, and a name.
class AnganSetup extends ConsumerStatefulWidget {
  /// Called with the plant's name once it is planted.
  final ValueChanged<String> onPlanted;

  const AnganSetup({super.key, required this.onPlanted});

  @override
  ConsumerState<AnganSetup> createState() => _AnganSetupState();
}

class _AnganSetupState extends ConsumerState<AnganSetup> {
  int _step = 0;
  String _plant = 'tulsi';
  String _home = 'house';
  final List<String> _focus = [];
  final _name = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    await ref
        .read(anganProvider.notifier)
        .plant(plant: _plant, home: _home, focus: _focus, name: name);
    if (!mounted) return;
    widget.onPlanted(name.isEmpty ? l10n.anganPlantName(_plant) : name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (title, subtitle) = switch (_step) {
      0 => (l10n.anganSetupPlant, l10n.anganSetupPlantSub),
      1 => (l10n.anganSetupHome, l10n.anganSetupHomeSub),
      2 => (l10n.anganSetupFocus, l10n.anganSetupFocusSub),
      _ => (l10n.anganSetupName, l10n.anganSetupNameSub),
    };

    final Widget body = switch (_step) {
      0 => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: .86,
        children: [
          for (final p in anganPlants)
            _ChoiceCard(
              key: ValueKey('anganPlant-$p'),
              selected: _plant == p,
              onTap: () => setState(() => _plant = p),
              title: l10n.anganPlantName(p),
              subtitle: l10n.anganPlantMeaning(p),
              child: SvgLiteView(svg: plantThumbSvg(p), animate: false),
            ),
        ],
      ),
      1 => AnganHomeGrid(
        plant: _plant,
        selected: _home,
        onSelect: (h) => setState(() => _home = h),
      ),
      2 => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final f in anganFocuses)
            FilterChip(
              key: ValueKey('anganFocus-$f'),
              label: Text(l10n.anganFocusName(f)),
              selected: _focus.contains(f),
              onSelected: (on) => setState(() {
                if (on && _focus.length < 3) {
                  _focus.add(f);
                } else {
                  _focus.remove(f);
                }
              }),
            ),
        ],
      ),
      _ => TextField(
        key: const ValueKey('anganName'),
        controller: _name,
        maxLength: 16,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: l10n.anganPlantName(_plant),
          border: const OutlineInputBorder(),
        ),
      ),
    };

    final canNext = _step != 2 || _focus.isNotEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i <= _step ? AppColors.primary : AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        body,
        const SizedBox(height: 18),
        FilledButton(
          key: const ValueKey('anganSetupNext'),
          onPressed: !canNext || _saving
              ? null
              : _step < 3
              ? () => setState(() => _step++)
              : _finish,
          child: Text(
            _step < 3
                ? l10n.anganNext
                : l10n.anganPlantIt(l10n.anganPlantName(_plant)),
          ),
        ),
        if (_step > 0)
          TextButton(
            onPressed: () => setState(() => _step--),
            child: Text(l10n.anganBack),
          ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final Widget child;

  const _ChoiceCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(child: child),
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
