import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../pooja_text.dart';
import 'sadhana_providers.dart';

/// Mantras for the japa counter, in Devanagari with a Latin reading.
const _mantras = [
  ('ॐ नमः शिवाय', 'Om Namah Shivaya'),
  ('ॐ नमो भगवते वासुदेवाय', 'Om Namo Bhagavate Vasudevaya'),
  ('ॐ गं गणपतये नमः', 'Om Gam Ganapataye Namah'),
  ('श्री राम जय राम जय जय राम', 'Shri Ram Jai Ram Jai Jai Ram'),
  ('हरे कृष्ण हरे कृष्ण', 'Hare Krishna Hare Krishna'),
];

/// A mala counter: tap anywhere to count, a soft tick each bead and a
/// stronger one at 108. The first full mala of the day marks japa done.
class JapaPage extends ConsumerStatefulWidget {
  const JapaPage({super.key});

  @override
  ConsumerState<JapaPage> createState() => _JapaPageState();
}

class _JapaPageState extends ConsumerState<JapaPage> {
  static const _mantraKey = 'japa_mantra';
  static const beads = 108;

  int _count = 0;
  int _malas = 0;
  int _mantra = 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt(_mantraKey) ?? 0;
      if (mounted && saved >= 0 && saved < _mantras.length) {
        setState(() => _mantra = saved);
      }
    });
  }

  void _tap() {
    setState(() {
      _count++;
      if (_count == beads) {
        _count = 0;
        _malas++;
      }
    });
    if (_count == 0) {
      HapticFeedback.heavyImpact();
      if (_malas == 1) {
        ref.read(sadhanaProvider.notifier).set(SadhanaItem.japa, true);
      }
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _pickMantra(int i) async {
    setState(() => _mantra = i);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_mantraKey, i);
  }

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final (devanagari, latin) = _mantras[_mantra];

    return Scaffold(
      appBar: AppBar(
        title: Text(t.japaPage),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              _count = 0;
              _malas = 0;
            }),
            child: Text(t.reset),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _mantras.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => ChoiceChip(
                label: Text(_mantras[i].$2),
                selected: i == _mantra,
                onSelected: (_) => _pickMantra(i),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: '${t.tapToCount}: $_count / $beads',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _tap,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 240,
                        child: CustomPaint(
                          painter: _MalaPainter(_count / beads),
                          child: Center(
                            child: Text(
                              '$_count',
                              style: theme.textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        devanagari,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        latin,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _malas == 0 ? t.tapToCount : t.malaDone(_malas),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MalaPainter extends CustomPainter {
  final double progress;

  _MalaPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    final track = Paint()
      ..color = AppColors.surfaceLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    final done = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      done,
    );
  }

  @override
  bool shouldRepaint(_MalaPainter old) => old.progress != progress;
}
