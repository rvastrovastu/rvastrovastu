import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show EagerGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../daily_loop/presentation/widgets/family_day_card.dart';
import '../../panchang/presentation/utils/panchang_localization.dart';
import '../domain/tara_path.dart';
import '../../../core/widgets/feature_intro.dart';
import '../../help/feature_intros.dart';
import '../../../core/widgets/home_leading.dart';
import 'tara_path_providers.dart';

/// Where "Play today's" in a shared result leads.
const taraShareLink = 'https://www.rvastrovastu.com/app/#/tara-path';

/// Tara Path: today's star puzzle, then practice puzzles once it's solved.
class TaraPathPage extends ConsumerStatefulWidget {
  const TaraPathPage({super.key});

  @override
  ConsumerState<TaraPathPage> createState() => _TaraPathPageState();
}

class _TaraPathPageState extends ConsumerState<TaraPathPage> {
  late TaraLine _line;
  bool _practice = false;
  bool _solved = false;
  int _seconds = 0;
  int _hints = 0;
  String? _message;
  Timer? _timer;
  DateTime? _startedAt;
  int _base = 0;

  @override
  void initState() {
    super.initState();
    _line = TaraLine(ref.read(taraTodayPuzzleProvider));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_timer != null || _solved) return;
    _startedAt = DateTime.now();
    _base = _seconds;
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final started = _startedAt;
      if (started == null || !mounted) return;
      final s = _base + DateTime.now().difference(started).inSeconds;
      if (s != _seconds) setState(() => _seconds = s);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _reach(int cell) {
    if (_solved) return;
    final l10n = AppLocalizations.of(context);
    final before = _line.cells.length;
    final move = _line.reach(cell);
    String? message;
    switch (move) {
      case TaraMove.moved:
        _startTimer();
        if (_line.cells.length > before) HapticFeedback.selectionClick();
      case TaraMove.ignored:
        return;
      case TaraMove.startAtOne:
        message = l10n.taraStartAtOne;
      case TaraMove.wrongOrder:
        final next = _line.expected;
        message = l10n.taraReachFirst(
          next,
          localizedNakshatra(l10n, _line.puzzle.names[next - 1]),
        );
      case TaraMove.fillFirst:
        message = l10n.taraFillFirst;
    }
    setState(() => _message = message);
    if (_line.solved) _finish();
  }

  void _finish() {
    _stopTimer();
    HapticFeedback.mediumImpact();
    setState(() {
      _solved = true;
      _message = null;
    });
    if (!_practice) {
      ref
          .read(taraPlaysProvider.notifier)
          .record(math.max(1, _seconds), _hints);
    }
  }

  void _hint() {
    if (_solved) return;
    setState(() {
      _line.hint();
      _hints++;
      _seconds += 10;
      _base += 10;
      _message = AppLocalizations.of(context).taraHintNote;
    });
    _startTimer();
    if (_line.solved) _finish();
  }

  void _newPractice() {
    _stopTimer();
    setState(() {
      _practice = true;
      _solved = false;
      _seconds = 0;
      _hints = 0;
      _message = null;
      _line = TaraLine(
        TaraPuzzle.fromSeed(DateTime.now().microsecondsSinceEpoch & 0x7FFFFFFF),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final todayPlay = ref.watch(taraTodayPlayProvider);
    final streak = ref.watch(taraStreakProvider);
    // Already solved today on an earlier visit: show that result.
    final doneEarlier = !_practice && !_solved && todayPlay != null;
    final puzzle = _line.puzzle;
    final cells = doneEarlier ? puzzle.solution : _line.cells;
    final solved = _solved || doneEarlier;
    final seconds = doneEarlier ? todayPlay.seconds : _seconds;
    final names = [
      for (final n in puzzle.names) localizedNakshatra(l10n, n),
    ];
    final reached = doneEarlier ? puzzle.count : _line.expected - 1;

    return FeatureIntroOnce(
      id: 'tara',
      intro: taraIntro,
      child: Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(l10n.taraTitle),
        actions: [
          FeatureIntroButton(intro: taraIntro(context)),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${taraTime(seconds)}  ·  ${l10n.taraStreakShort(streak)}',
                key: const ValueKey('taraClock'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            _practice ? l10n.taraPractice : l10n.taraRules(puzzle.count),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var k = 0; k < names.length; k++)
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: k < reached
                      ? AppColors.primary
                      : AppColors.surface,
                  side: const BorderSide(color: AppColors.outline),
                  label: Text(
                    '${k + 1} ${names[k]}',
                    style: TextStyle(
                      fontSize: 12,
                      color: k < reached
                          ? AppColors.onPrimary
                          : AppColors.textSecondary,
                      fontWeight: k < reached ? FontWeight.w700 : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AspectRatio(
                aspectRatio: 1,
                child: _Board(
                  puzzle: puzzle,
                  cells: cells,
                  reached: reached,
                  onReach: _reach,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: Center(
              child: Text(
                _message ?? '',
                key: const ValueKey('taraMessage'),
                textAlign: TextAlign.center,
                // A hint's note is information; anything else is a mistake.
                style: TextStyle(
                  color: _message == l10n.taraHintNote
                      ? AppColors.textSecondary
                      : AppColors.error,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          if (!solved)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _line.undo();
                    _message = null;
                  }),
                  icon: const Icon(Icons.undo_rounded, size: 18),
                  label: Text(l10n.taraUndo),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _line.clear();
                    _message = null;
                  }),
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: Text(l10n.taraClear),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('taraHint'),
                  onPressed: _hint,
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                  label: Text(l10n.taraHint),
                ),
              ],
            )
          else
            _Result(
              practice: _practice,
              seconds: seconds,
              streak: streak,
              names: names,
              onPractice: _newPractice,
            ),
        ],
      ),
    ),
    );
  }
}

class _Result extends StatelessWidget {
  final bool practice;
  final int seconds;
  final int streak;
  final List<String> names;
  final VoidCallback onPractice;

  const _Result({
    required this.practice,
    required this.seconds,
    required this.streak,
    required this.names,
    required this.onPractice,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final date = DateFormat.MMMd(l10n.localeName).format(DateTime.now());
    return Container(
      key: const ValueKey('taraResult'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.taraSolved,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Stat(label: l10n.taraTimeLabel, value: taraTime(seconds)),
              if (!practice)
                _Stat(label: l10n.taraStreakLabel, value: '$streak'),
            ],
          ),
          if (!practice) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const ValueKey('taraShare'),
              onPressed: () => FamilyDayCard.shareFamilyDay(
                context,
                l10n.taraShareText(date, taraTime(seconds), streak, taraShareLink),
              ),
              icon: const Icon(Icons.share_rounded, size: 18),
              label: Text(l10n.taraShare),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('taraCircle'),
              onPressed: () => context.push('/circles'),
              icon: const Icon(Icons.leaderboard_rounded, size: 18),
              label: Text(l10n.circSeeCircle),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.taraLearn(names.take(4).join(' → ')),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('taraPractice'),
            onPressed: onPractice,
            child: Text(l10n.taraPracticeAnother),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );
}

/// The grid: tap or drag across cells to draw.
class _Board extends StatelessWidget {
  final TaraPuzzle puzzle;
  final List<int> cells;
  final int reached;
  final ValueChanged<int> onReach;

  const _Board({
    required this.puzzle,
    required this.cells,
    required this.reached,
    required this.onReach,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final side = box.maxWidth;
        int? cellAt(Offset p) {
          if (p.dx < 0 || p.dy < 0 || p.dx >= side || p.dy >= side) {
            return null;
          }
          final step = side / puzzle.size;
          final c = (p.dx / step).floor(), r = (p.dy / step).floor();
          // Only the inner part of a cell counts while dragging, so a
          // diagonal swipe doesn't clip a neighbour by accident.
          final cx = (c + 0.5) * step, cy = (r + 0.5) * step;
          if ((p.dx - cx).abs() > step * 0.42 ||
              (p.dy - cy).abs() > step * 0.42) {
            return null;
          }
          return r * puzzle.size + c;
        }

        void hit(Offset p) {
          final cell = cellAt(p);
          if (cell != null) onReach(cell);
        }

        return Semantics(
          label: l10n.taraBoardLabel(puzzle.size),
          // A finger on the board belongs to the board: the eager
          // recogniser wins the gesture at once, so the page never starts
          // scrolling under a drawn line (on touch screens and the web
          // the scroll used to win and the screen jumped up and down).
          // The Listener reads every point of the drag directly.
          child: RawGestureDetector(
            key: const ValueKey('taraBoard'),
            behavior: HitTestBehavior.opaque,
            gestures: {
              EagerGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                    EagerGestureRecognizer.new,
                    (_) {},
                  ),
            },
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => hit(e.localPosition),
              onPointerMove: (e) => hit(e.localPosition),
              child: CustomPaint(
                size: Size.square(side),
                painter: _BoardPainter(puzzle, cells, reached),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BoardPainter extends CustomPainter {
  final TaraPuzzle puzzle;
  final List<int> cells;
  final int reached;

  _BoardPainter(this.puzzle, List<int> cells, this.reached)
    : cells = List.of(cells);

  @override
  void paint(Canvas canvas, Size size) {
    final n = puzzle.size;
    final step = size.width / n;
    const gap = 4.0;
    final on = cells.toSet();
    Offset center(int i) =>
        Offset((i % n + 0.5) * step, (i ~/ n + 0.5) * step);

    for (var i = 0; i < n * n; i++) {
      final rect = Rect.fromLTWH(
        (i % n) * step + gap / 2,
        (i ~/ n) * step + gap / 2,
        step - gap,
        step - gap,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()
          ..color = on.contains(i)
              ? AppColors.surfaceLight
              : AppColors.surface,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = AppColors.outline,
      );
    }

    if (cells.isNotEmpty) {
      final path = Path()..moveTo(center(cells.first).dx, center(cells.first).dy);
      for (final c in cells.skip(1)) {
        path.lineTo(center(c).dx, center(c).dy);
      }
      final width = math.max(8.0, step * 0.34);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 1.7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.primary.withValues(alpha: 0.28),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.primaryLight,
      );
    }

    for (final entry in puzzle.checkpoints.entries) {
      final c = center(entry.key);
      final r = step * 0.3;
      if (entry.value <= reached) {
        canvas.drawCircle(
          c,
          r + 5,
          Paint()..color = AppColors.primaryLight.withValues(alpha: 0.5),
        );
      }
      canvas.drawCircle(c, r + 2, Paint()..color = AppColors.background);
      canvas.drawCircle(c, r, Paint()..color = AppColors.primary);
      final tp = TextPainter(
        text: TextSpan(
          text: '${entry.value}',
          style: TextStyle(
            color: AppColors.onPrimary,
            fontWeight: FontWeight.w800,
            fontSize: r * 0.95,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.puzzle != puzzle ||
      old.reached != reached ||
      old.cells.length != cells.length ||
      !_same(old.cells, cells);

  static bool _same(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
