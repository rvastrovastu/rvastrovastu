/// Tara Path, the daily star puzzle: draw one line through a square grid
/// of cells that starts on nakshatra 1, passes the numbered nakshatras in
/// order and fills every cell, ending on the last one.
///
/// Everyone gets the same puzzle on the same date (the seed is the date),
/// on phones and on the web alike: the random numbers use only shifts and
/// xors on 32 bits, which give the same results in Dart on both.
library;

/// The 27 nakshatras in order, as the English names `localizedNakshatra`
/// understands. Ashwini = 0.
const taraNakshatras = <String>[
  'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra',
  'Punarvasu', 'Pushya', 'Ashlesha', 'Magha', 'Purva Phalguni',
  'Uttara Phalguni', 'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha',
  'Jyeshtha', 'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana',
  'Dhanishta', 'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada',
  'Revati',
];

/// A small random number source that gives the same numbers everywhere.
class TaraRandom {
  int _state;

  TaraRandom(int seed) : _state = (seed & 0xFFFFFFFF) == 0 ? 0x9E3779B9 : seed & 0xFFFFFFFF;

  /// The next number in [0, 1).
  double next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x & 0xFFFFFFFF;
    return _state / 4294967296.0;
  }
}

class TaraPuzzle {
  /// Cells per side.
  final int size;

  /// One full path (cell indexes, row by row from the top left).
  final List<int> solution;

  /// Cell index to its nakshatra number, 1 to [count].
  final Map<int, int> checkpoints;

  /// The nakshatra (0 to 26) that number 1 stands for.
  final int firstNakshatra;

  final int seed;

  const TaraPuzzle._(
    this.size,
    this.solution,
    this.checkpoints,
    this.firstNakshatra,
    this.seed,
  );

  /// How many numbered nakshatras the line must pass.
  int get count => checkpoints.length;

  int get cells => size * size;

  /// The English nakshatra names for numbers 1 to [count].
  List<String> get names => [
    for (var k = 0; k < count; k++)
      taraNakshatras[(firstNakshatra + k) % taraNakshatras.length],
  ];

  /// The seed for a calendar day: the same everywhere for that date.
  static int seedFor(DateTime day) =>
      day.year * 10000 + day.month * 100 + day.day;

  /// Today's puzzle for [day]: easier early in the week, harder at the end
  /// (more cells on Friday to Sunday).
  factory TaraPuzzle.forDay(DateTime day) => TaraPuzzle.fromSeed(
    seedFor(day),
    size: day.weekday >= DateTime.friday ? 7 : 6,
  );

  factory TaraPuzzle.fromSeed(int seed, {int size = 6, int count = 8}) {
    final random = TaraRandom(seed);
    final solution = _pathThroughAll(size, random);
    final last = size * size - 1;
    final steps = <int>[0];
    for (var k = 1; k < count - 1; k++) {
      final at = (k * last / (count - 1) + (random.next() - 0.5) * 3).round();
      steps.add(at.clamp(steps.last + 1, last - (count - 1 - k)));
    }
    steps.add(last);
    return TaraPuzzle._(
      size,
      solution,
      {for (var k = 0; k < steps.length; k++) solution[steps[k]]: k + 1},
      seed % taraNakshatras.length,
      seed,
    );
  }

  /// The cells next to [cell] (up, down, left, right).
  List<int> neighbours(int cell) => _neighbours(size, cell);
}

List<int> _neighbours(int size, int cell) {
  final r = cell ~/ size, c = cell % size;
  return [
    if (r > 0) cell - size,
    if (r < size - 1) cell + size,
    if (c > 0) cell - 1,
    if (c < size - 1) cell + 1,
  ];
}

/// A random path that visits every cell once. Goes to the neighbour with
/// the fewest free neighbours first (with a little randomness), which
/// almost always succeeds; retried a few times, then a plain snake.
List<int> _pathThroughAll(int size, TaraRandom random) {
  final total = size * size;
  for (var attempt = 0; attempt < 200; attempt++) {
    final seen = List<bool>.filled(total, false);
    final path = [(random.next() * total).floor()];
    seen[path.first] = true;
    var stuck = false;
    while (path.length < total) {
      final options = [
        for (final n in _neighbours(size, path.last))
          if (!seen[n]) n,
      ];
      if (options.isEmpty) {
        stuck = true;
        break;
      }
      final keys = {
        for (final n in options)
          n:
              _neighbours(size, n).where((m) => !seen[m]).length +
              random.next() * 0.6,
      };
      options.sort((a, b) => keys[a]!.compareTo(keys[b]!));
      path.add(options.first);
      seen[options.first] = true;
    }
    if (!stuck) return path;
  }
  return [
    for (var r = 0; r < size; r++)
      for (var c = 0; c < size; c++) r * size + (r.isOdd ? size - 1 - c : c),
  ];
}

/// What happened when the player reached a cell.
enum TaraMove {
  /// The line grew or shrank.
  moved,

  /// Nothing to do (not next to the line, or the same cell).
  ignored,

  /// The first cell must be nakshatra 1.
  startAtOne,

  /// A numbered cell out of order.
  wrongOrder,

  /// The last nakshatra before every cell is filled.
  fillFirst,
}

/// The line being drawn on a puzzle.
class TaraLine {
  final TaraPuzzle puzzle;
  final List<int> cells;

  TaraLine(this.puzzle, [List<int>? cells]) : cells = cells ?? [];

  /// The next nakshatra number the line must reach.
  int get expected {
    var next = 1;
    for (final cell in cells) {
      if (puzzle.checkpoints[cell] == next) next++;
    }
    return next;
  }

  bool get solved =>
      cells.length == puzzle.cells &&
      puzzle.checkpoints[cells.last] == puzzle.count &&
      expected == puzzle.count + 1;

  /// Reach [cell] while drawing: extends the line, or goes back along it.
  TaraMove reach(int cell) {
    final number = puzzle.checkpoints[cell];
    if (cells.isEmpty) {
      if (number != 1) return TaraMove.startAtOne;
      cells.add(cell);
      return TaraMove.moved;
    }
    if (cell == cells.last) return TaraMove.ignored;
    final at = cells.indexOf(cell);
    if (at >= 0) {
      cells.removeRange(at + 1, cells.length);
      return TaraMove.moved;
    }
    if (!puzzle.neighbours(cells.last).contains(cell)) return TaraMove.ignored;
    if (number != null && number != expected) return TaraMove.wrongOrder;
    if (number == puzzle.count && cells.length + 1 < puzzle.cells) {
      return TaraMove.fillFirst;
    }
    cells.add(cell);
    return TaraMove.moved;
  }

  void undo() {
    if (cells.isNotEmpty) cells.removeLast();
  }

  void clear() => cells.clear();

  /// Keeps the part of the line that matches the solution and adds the
  /// next right cell.
  void hint() {
    final solution = puzzle.solution;
    var k = 0;
    while (k < cells.length && cells[k] == solution[k]) {
      k++;
    }
    cells
      ..clear()
      ..addAll(solution.take((k + 1).clamp(1, solution.length)));
  }
}

/// Days in a row ending today (or yesterday, if today isn't played yet).
int taraStreak(Set<DateTime> days, DateTime today) {
  DateTime d(DateTime x) => DateTime(x.year, x.month, x.day);
  final played = {for (final x in days) d(x)};
  var day = d(today);
  if (!played.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
  var streak = 0;
  while (played.contains(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

/// 0:42, 1:05.
String taraTime(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
