// Draws the Tulsi Angan as an SVG string for [SvgLiteView]: the sky from
// today's Panchang, the chosen home, the kot (clay, brass at 21 days, gold
// at 108), the plant growing with each day of sadhana, the diya, rangoli
// in the day's lucky colour, collected decorations and any visitor.
//
// The geometry follows the approved prototype one to one.

import 'dart:math' as math;

import '../../domain/angan.dart';

String f1(num v) => v.toStringAsFixed(1);

/// Repeatable random numbers, so the stars stay put between frames.
double Function() seeded(int seed) {
  var x = seed == 0 ? 1 : seed;
  return () {
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >>> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    x &= 0xFFFFFFFF;
    return (x % 10000) / 10000;
  };
}

/// Blends two #rrggbb colours.
String mix(String a, String b, double t) {
  List<int> p(String h) => [
    for (final i in [1, 3, 5]) int.parse(h.substring(i, i + 2), radix: 16),
  ];
  final pa = p(a), pb = p(b);
  return '#${[for (var i = 0; i < 3; i++) (pa[i] + (pb[i] - pa[i]) * t).round().clamp(0, 255).toRadixString(16).padLeft(2, '0')].join()}';
}

class _PlantArt {
  final String leaf, leafLt, leaf2, stem, flower;
  const _PlantArt(this.leaf, this.leafLt, this.leaf2, this.stem, this.flower);
}

const _plantArt = {
  'tulsi': _PlantArt('#4f9a3f', '#9fd67a', '#2c6526', '#5b4636', '#9a62c4'),
  'bilva': _PlantArt('#5aa04a', '#a8dc84', '#2f6a2a', '#6b4a2e', '#efe8c8'),
  'shami': _PlantArt('#6aa84f', '#b4de86', '#3b6b2c', '#5d4530', '#f3d34a'),
  'peepal': _PlantArt('#4ea65a', '#9ee08e', '#24682f', '#7a5a3c', '#d9b25a'),
  'lotus': _PlantArt('#3f9a5a', '#8ed894', '#22663a', '#3f7a4a', '#f39ab8'),
};

_PlantArt _art(String plant) => _plantArt[plant] ?? _plantArt['tulsi']!;

String _oval(double s) =>
    'M0 0 C ${f1(s * .5)} ${f1(-s * .3)} ${f1(s * .38)} ${f1(-s * .85)} 0 ${f1(-s)} C ${f1(-s * .38)} ${f1(-s * .85)} ${f1(-s * .5)} ${f1(-s * .3)} 0 0Z';

String _serr(double s, double w, int teeth) {
  final n = teeth * 2;
  final r = <List<double>>[];
  for (var i = 1; i < n; i++) {
    final t = i / n;
    final ww =
        s * w * math.sin(math.pi * math.pow(t, .8)) + (i.isOdd ? s * .04 : 0);
    r.add([ww, -s * t]);
  }
  final d = StringBuffer('M0 0 ');
  for (final p in r) {
    d.write('L${f1(p[0])} ${f1(p[1])} ');
  }
  d.write('L0 ${f1(-s)} ');
  for (final p in r.reversed) {
    d.write('L${f1(-p[0])} ${f1(p[1])} ');
  }
  d.write('Z');
  return d.toString();
}

String _plantDefs(String plant, double droop) {
  final p = _art(plant);
  final lt = mix(p.leafLt, '#c9c07a', droop * .6);
  final md = mix(p.leaf, '#9a9450', droop * .6);
  final dk = mix(p.leaf2, '#5e5a30', droop * .6);
  final fl = p.flower;
  return '<linearGradient id="leaf" x1="0" y1="1" x2=".35" y2="0"><stop offset="0" stop-color="$dk"/><stop offset=".5" stop-color="$md"/><stop offset="1" stop-color="$lt"/></linearGradient>'
      '<linearGradient id="leafB" x1="0" y1="1" x2=".35" y2="0"><stop offset="0" stop-color="${mix(dk, '#000000', .4)}"/><stop offset="1" stop-color="${mix(md, '#000000', .22)}"/></linearGradient>'
      '<linearGradient id="stem" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="${mix(p.stem, '#000000', .35)}"/><stop offset=".45" stop-color="${mix(p.stem, '#ffffff', .2)}"/><stop offset="1" stop-color="${mix(p.stem, '#000000', .4)}"/></linearGradient>'
      '<radialGradient id="flw" cx=".45" cy=".35" r=".75"><stop offset="0" stop-color="${mix(fl, '#ffffff', .6)}"/><stop offset="1" stop-color="$fl"/></radialGradient>'
      '<radialGradient id="lotusP" cx=".5" cy="1" r="1.1"><stop offset="0" stop-color="#fff6f8"/><stop offset=".55" stop-color="#f6b0c6"/><stop offset="1" stop-color="#dc5a88"/></radialGradient>'
      '<radialGradient id="pad" cx=".42" cy=".38" r=".8"><stop offset="0" stop-color="$lt"/><stop offset=".6" stop-color="$md"/><stop offset="1" stop-color="$dk"/></radialGradient>'
      '<filter id="soft"><feGaussianBlur stdDeviation="2.5"/></filter>';
}

String _leaf(String type, double s, bool back) {
  final f = 'fill="url(#${back ? 'leafB' : 'leaf'})"';
  const st = 'stroke="#0a2a0a" stroke-opacity=".35" stroke-width=".5"';
  String vein(double len) => back
      ? ''
      : '<path d="M0 -1 L0 ${f1(-len)}" stroke="#ffffff" stroke-opacity=".38" stroke-width=".6" fill="none"/>';
  switch (type) {
    case 'tulsi':
      return '<path d="${_serr(s, .4, 6)}" $f $st/>${vein(s * .82)}';
    case 'bilva':
      return [-44, 0, 44]
          .map(
            (a) =>
                '<g transform="rotate($a)"><path d="${_serr(s * (a != 0 ? .74 : .92), .36, 5)}" $f $st/>${vein(s * (a != 0 ? .62 : .78))}</g>',
          )
          .join();
    case 'shami':
      final o = StringBuffer(
        '<path d="M0 0 L0 ${f1(-s * 1.1)}" stroke="#3b5a22" stroke-width=".9"/>',
      );
      for (var i = 1; i <= 5; i++) {
        final y = -s * i / 5.2, r = s * (.2 - .015 * i);
        o.write(
          '<path d="${_oval(r)}" transform="translate(0 ${f1(y)}) rotate(-75)" $f $st/><path d="${_oval(r)}" transform="translate(0 ${f1(y)}) rotate(75)" $f $st/>',
        );
      }
      return o.toString();
    case 'peepal':
      final o = StringBuffer(
        '<path d="M0 0 C ${f1(s * .78)} ${f1(-s * .12)} ${f1(s * .78)} ${f1(-s * .86)} ${f1(s * .06)} ${f1(-s * .96)} Q 0 ${f1(-s * 1.08)} 0 ${f1(-s * 1.38)} Q 0 ${f1(-s * 1.08)} ${f1(-s * .06)} ${f1(-s * .96)} C ${f1(-s * .78)} ${f1(-s * .86)} ${f1(-s * .78)} ${f1(-s * .12)} 0 0Z" $f $st/>',
      );
      if (!back) {
        o.write(vein(s * 1.05));
        for (final k in [.3, .55, .78]) {
          o.write(
            '<path d="M0 ${f1(-s * k)} q ${f1(s * .25)} ${f1(-s * .08)} ${f1(s * .42)} ${f1(-s * .22)} M0 ${f1(-s * k)} q ${f1(-s * .25)} ${f1(-s * .08)} ${f1(-s * .42)} ${f1(-s * .22)}" stroke="#fff" stroke-opacity=".25" stroke-width=".5" fill="none"/>',
          );
        }
      }
      return o.toString();
  }
  return '<path d="${_oval(s)}" $f $st/>${vein(s * .85)}';
}

class _Leaf {
  final double x, y, ang, size;
  final bool back;
  const _Leaf(this.x, this.y, this.ang, this.size, this.back);
}

/// The plant as SVG plus its height above [baseY].
({String svg, double h}) drawPlant(
  String type,
  int growth, {
  required double baseY,
  double droop = 0,
  bool dew = false,
  int blossoms = 0,
  bool flowering = false,
}) {
  final base = baseY;
  final g = math.min(growth, 40) / 40;
  if (type == 'lotus') {
    return _drawLotus(growth, base, dew, blossoms, flowering);
  }
  final double h =
      (30 + 112 * g + (growth > 40 ? 16 * math.min(1, (growth - 40) / 68) : 0))
          .toDouble();
  final nodes = 2 + (g * 8).floor();
  final sway = growth.isOdd ? 3.0 : -3.0;
  final d = droop * 45;
  final s = StringBuffer();
  final leaves = <_Leaf>[];
  final tips = <(double, double)>[];
  void addLeaf(double x, double y, double ang, double size, bool back) =>
      leaves.add(_Leaf(x, y, ang, size, back));

  s.write(
    '<ellipse cx="180" cy="${f1(base + 1)}" rx="${f1(12 + 22 * g)}" ry="3.5" fill="#000" opacity=".5" filter="url(#soft)"/>',
  );
  s.write(
    '<path d="M180 ${f1(base)} Q ${f1(180 + sway)} ${f1(base - h * .5)} 180 ${f1(base - h)}" stroke="url(#stem)" stroke-width="${f1(2.4 + 3.6 * g)}" fill="none" stroke-linecap="round"/>',
  );
  final branches = <List<double>>[];
  for (var i = 0; i < nodes; i++) {
    final t = (i + 1) / (nodes + 1), y = base - h * t;
    final x = 180 + sway * 2 * t * (1 - t);
    final size =
        ((7 + 7 * g) * (1 - .3 * t) + 2) * (type == 'peepal' ? .8 : 1.08);
    addLeaf(x, y, -(62 + d), size, i.isEven);
    addLeaf(x, y, 62 + d, size, i.isOdd);
    if (g > .12 && i < nodes - 1 && (i.isEven || g > .6)) {
      final dirRaw = (i.isOdd ? 1 : -1) * (i % 4 < 2 ? 1 : -1);
      final dir = dirRaw == 0 ? 1.0 : dirRaw.toDouble();
      final bl = (16 + 46 * g) * (1 - .55 * t);
      final a = (58 - 14 * t + droop * 20) * math.pi / 180;
      branches.add([
        x,
        y,
        x + dir * bl * math.sin(a),
        y - bl * math.cos(a),
        dir,
        bl,
        a,
        size,
      ]);
    }
  }
  for (final b in branches) {
    final bx0 = b[0], by0 = b[1], bx = b[2], by = b[3], dir = b[4];
    final bl = b[5], a = b[6], size = b[7];
    s.write(
      '<path d="M${f1(bx0)} ${f1(by0)} Q ${f1(bx0 + dir * bl * .45)} ${f1(by0 - bl * .15)} ${f1(bx)} ${f1(by)}" stroke="url(#stem)" stroke-width="${f1(1.2 + 2 * g)}" fill="none" stroke-linecap="round"/>',
    );
    final deg = dir * a * 180 / math.pi;
    for (final f in [.25, .5, .8]) {
      final px = bx0 + (bx - bx0) * f;
      final py = by0 + (by - by0) * f - (f * (1 - f)) * bl * .25;
      addLeaf(px, py, deg - 55 - d * dir, size * .78, true);
      addLeaf(px, py, deg + 55 + d * dir, size * .78, false);
    }
    addLeaf(bx, by, deg - 22, size * .62, false);
    addLeaf(bx, by, deg + 22, size * .62, true);
    addLeaf(bx, by, deg + droop * 60 * dir, size * .7, false);
    tips.add((bx, by));
  }
  final ts = 7 + 5 * g;
  addLeaf(180, base - h, -30 - 50 * droop, ts, false);
  addLeaf(180, base - h, 30 + 50 * droop, ts, false);
  addLeaf(180, base - h, droop * 40, ts * 1.1, false);
  tips.insert(0, (180, base - h));
  String drawLeaf(_Leaf l) =>
      '<g transform="translate(${f1(l.x)} ${f1(l.y)}) rotate(${f1(l.ang)})">${_leaf(type, l.size, l.back)}</g>';
  for (final l in leaves.where((l) => l.back)) {
    s.write(drawLeaf(l));
  }
  for (final l in leaves.where((l) => !l.back)) {
    s.write(drawLeaf(l));
  }
  final nb = flowering
      ? tips.length + 4
      : math.min(tips.length + 2, blossoms);
  final spots = [
    ...tips,
    for (var i = 0; i < leaves.length; i++)
      if (!leaves[i].back && i % 5 == 2) (leaves[i].x, leaves[i].y - 4),
  ];
  for (var i = 0; i < math.min(nb, spots.length); i++) {
    final (px, py) = spots[i];
    if (type == 'tulsi') {
      s.write(
        '<path d="M${f1(px)} ${f1(py)} v-24" stroke="#5a3a5e" stroke-width="1"/>',
      );
      for (var k = 0; k < 6; k++) {
        final rr = 3 - k * .38;
        s.write(
          '<ellipse cx="${f1(px)}" cy="${f1(py - 5 - k * 3.7)}" rx="${f1(rr)}" ry="${f1(rr * .75)}" fill="url(#flw)"/>',
        );
      }
    } else if (type == 'peepal') {
      s.write(
        '<g transform="translate(${f1(px)} ${f1(py - 3)}) rotate(${i.isOdd ? 15 : -15})"><path d="${_oval(7)}" fill="#c98a5a" opacity=".95"/><path d="${_oval(7)}" fill="#e8b08a" opacity=".5" transform="scale(.6)"/></g>',
      );
    } else {
      final fl = StringBuffer();
      for (var k = 0; k < 5; k++) {
        fl.write(
          '<ellipse cx="0" cy="-3.2" rx="2.4" ry="3.4" transform="rotate(${k * 72})" fill="url(#flw)"/>',
        );
      }
      s.write(
        '<g transform="translate(${f1(px)} ${f1(py - 5)})">$fl<circle r="1.7" fill="#d9881c"/></g>',
      );
    }
  }
  if (dew) {
    final r = seeded(growth + 7);
    for (var i = 0; i < leaves.length; i++) {
      final l = leaves[i];
      if (l.back || i % 3 != 0) continue;
      s.write(
        '<circle cx="${f1(l.x + (r() - .5) * 10)}" cy="${f1(l.y - 4 - r() * 6)}" r="1.7" fill="#e6f6ff" opacity=".95"/><circle cx="${f1(l.x + (r() - .5) * 10)}" cy="${f1(l.y - 3 - r() * 6)}" r=".6" fill="#fff"/>',
      );
    }
  }
  return (svg: '<g class="sway">$s</g>', h: h);
}

({String svg, double h}) _drawLotus(
  int growth,
  double base,
  bool dew,
  int blossoms,
  bool flowering,
) {
  final g = math.min(growth, 40) / 40;
  final s = StringBuffer();
  final pads = 1 + (g * 6).floor();
  final padPos = [
    [150.0, base + 6],
    [214.0, base + 3],
    [180.0, base + 14],
    [124.0, base + 14],
    [238.0, base + 14],
    [198.0, base - 5],
    [158.0, base - 7],
  ];
  for (var i = 0; i < pads; i++) {
    final x = padPos[i][0], y = padPos[i][1];
    final rx = 13 + 10 * g, ry = rx * .36;
    s.write(
      '<ellipse cx="${f1(x)}" cy="${f1(y + 2)}" rx="${f1(rx * 1.15)}" ry="${f1(ry * 1.3)}" fill="none" stroke="#cfe3ff" stroke-opacity=".18"/>',
    );
    s.write(
      '<path d="M${f1(x)} ${f1(y)} L ${f1(x + rx)} ${f1(y - ry * .25)} A ${f1(rx)} ${f1(ry)} 0 1 1 ${f1(x + rx)} ${f1(y + ry * .25)} Z" fill="url(#pad)" stroke="#123a1c" stroke-opacity=".5" stroke-width=".6"/>',
    );
    for (var k = 0; k < 7; k++) {
      final a = (k / 7) * math.pi * 2 + .4;
      s.write(
        '<path d="M${f1(x)} ${f1(y)} L ${f1(x + math.cos(a) * rx * .85)} ${f1(y + math.sin(a) * ry * .85)}" stroke="#d8f0b0" stroke-opacity=".28" stroke-width=".5"/>',
      );
    }
  }
  final stems = [
    [180.0, 48 + 52 * g],
    [156.0, 30 + 30 * g],
    [206.0, 34 + 38 * g],
  ];
  final nb = flowering ? 3 : math.min(3, 1 + blossoms ~/ 3);
  final h = 48 + 52 * g;
  for (var i = 0; i < nb; i++) {
    final x = stems[i][0], hh = stems[i][1], y = base - hh;
    s.write(
      '<path d="M${f1(x)} ${f1(base)} Q ${f1(x + 4)} ${f1(base - hh / 2)} ${f1(x)} ${f1(y)}" stroke="url(#stem)" stroke-width="2.4" fill="none"/>',
    );
    final open = flowering || blossoms > i * 4 + 3;
    if (open) {
      for (final a in [-75, -45, -15, 15, 45, 75]) {
        s.write(
          '<path d="M0 0 C 8 -6 6 -20 0 -25 C -6 -20 -8 -6 0 0Z" transform="translate(${f1(x)} ${f1(y + 4)}) rotate($a)" fill="url(#lotusP)" opacity=".85"/>',
        );
      }
      for (final a in [-50, -25, 0, 25, 50]) {
        s.write(
          '<path d="M0 0 C 7 -6 5 -19 0 -23 C -5 -19 -7 -6 0 0Z" transform="translate(${f1(x)} ${f1(y + 4)}) rotate($a)" fill="url(#lotusP)" stroke="#c94a7a" stroke-opacity=".5" stroke-width=".5"/>',
        );
      }
      s.write(
        '<ellipse cx="${f1(x)}" cy="${f1(y - 1)}" rx="4.5" ry="2.6" fill="#f2c230"/><circle cx="${f1(x - 1.5)}" cy="${f1(y - 1.5)}" r=".7" fill="#9a7a12"/><circle cx="${f1(x + 1.5)}" cy="${f1(y - 1)}" r=".7" fill="#9a7a12"/>',
      );
    } else {
      s.write(
        '<path d="M0 0 C 6 -6 4 -16 0 -21 C -4 -16 -6 -6 0 0Z" transform="translate(${f1(x)} ${f1(y)})" fill="url(#lotusP)" stroke="#c94a7a" stroke-opacity=".5" stroke-width=".5"/>',
      );
    }
  }
  if (dew) {
    for (var i = 0; i < pads; i++) {
      s.write(
        '<circle cx="${f1(padPos[i][0] + 4)}" cy="${f1(padPos[i][1] - 1)}" r="1.8" fill="#e6f6ff"/>',
      );
    }
  }
  return (svg: '<g class="sway">$s</g>', h: h);
}

String _moonPath(double cx, double cy, double r, double p) {
  final k = math.cos(2 * math.pi * p), rx = k.abs() * r;
  if (p < .5) {
    return 'M$cx ${cy - r} A $r $r 0 0 1 $cx ${cy + r} A ${f1(rx)} $r 0 0 ${k > 0 ? 0 : 1} $cx ${cy - r}Z';
  }
  return 'M$cx ${cy - r} A $r $r 0 0 0 $cx ${cy + r} A ${f1(rx)} $r 0 0 ${k > 0 ? 1 : 0} $cx ${cy - r}Z';
}

class _Mat {
  final List<String> front, side;
  final String top, trim, dark;
  final bool metal;
  const _Mat(this.front, this.side, this.top, this.trim, this.dark, this.metal);
}

const _clay = _Mat(
  ['#cf7552', '#8a3c26'],
  ['#7c3624', '#55220f'],
  '#e09a74',
  '#f6c39e',
  '#4a1c0c',
  false,
);
const _brassMat = _Mat(
  ['#f0c766', '#9a6a1c'],
  ['#8a5d17', '#5e3e0c'],
  '#f8dc92',
  '#fff2c4',
  '#5e3e0c',
  true,
);
const _gold = _Mat(
  ['#fff0b0', '#d2a034'],
  ['#bf8a26', '#8c6416'],
  '#fff6d6',
  '#ffffff',
  '#7a5410',
  true,
);

/// A clay diya. The [main] one, on the rangoli, sits on a dark brass plate
/// so it stands apart from the bright powder, and lit it throws a bigger,
/// warmer glow and a taller flame: lighting it must read at a glance.
String _diya(
  double x,
  double y,
  bool lit, [
  double sc = 1,
  bool main = false,
]) {
  final s = StringBuffer('<g transform="translate($x $y) scale($sc)">');
  if (main) {
    s.write(
      '<ellipse cx="2" cy="9" rx="33" ry="8.5" fill="#000" opacity=".5" filter="url(#b2)"/>'
      '<ellipse cx="2" cy="7" rx="31" ry="7.5" fill="#6b4a1c"/>'
      '<ellipse cx="2" cy="6.2" rx="27" ry="5.8" fill="#2b1a0b"/>',
    );
  } else {
    s.write(
      '<ellipse cx="0" cy="11" rx="22" ry="4" fill="#000" opacity=".45" filter="url(#b2)"/>',
    );
  }
  if (lit) {
    s.write(
      main
          ? '<circle cx="22" cy="-18" r="84" fill="url(#glow)"/><circle cx="22" cy="-18" r="40" fill="url(#glow)"/><circle cx="22" cy="-18" r="13" fill="#ffd98a" opacity=".85" filter="url(#b4)"/>'
          : '<circle cx="22" cy="-16" r="52" fill="url(#glow)"/><circle cx="22" cy="-16" r="10" fill="#ffd98a" opacity=".7" filter="url(#b4)"/>',
    );
  }
  s.write('<path d="M14 -4 Q 26 -9 28 -5 Q 24 0 15 0Z" fill="url(#clay)"/>');
  s.write('<path d="M-19 -4 Q -17 11 0 12 Q 17 11 19 -4Z" fill="url(#clay)"/>');
  s.write(
    '<path d="M-15 2 Q 0 9 15 2" stroke="#ffe2b8" stroke-opacity=".5" stroke-width="1" fill="none" stroke-dasharray="1 3"/>',
  );
  s.write(
    '<ellipse cx="0" cy="-4" rx="19" ry="4.6" fill="#e9925a"/><ellipse cx="0" cy="-3.6" rx="15.5" ry="3.2" fill="#2e1406"/>',
  );
  if (lit) {
    s.write(
      '<ellipse cx="5" cy="-4" rx="7" ry="1.2" fill="#ffcf6a" opacity=".7"/>',
    );
  }
  s.write(
    '<path d="M20 -5 Q 22 -8 22.5 -10" stroke="#2a1608" stroke-width="1.4" fill="none" stroke-linecap="round"/>',
  );
  if (lit) {
    s.write(
      '<g transform="translate(22.5 -10)${main ? ' scale(1.45)' : ''}"><ellipse cx="0" cy="0" rx="2.4" ry="1.6" fill="#6aa0ff" opacity=".6"/><path class="flame" d="M0 1 C 6 -4 4.5 -14 0 -23 C -4.5 -14 -6 -4 0 1Z" fill="url(#flame)"/><path class="flame" d="M0 0 C 2.6 -3 2 -8 0 -12 C -2 -8 -2.6 -3 0 0Z" fill="#fffbe8"/></g>',
    );
  }
  s.write('</g>');
  return s.toString();
}

/// Everything the scene needs to know about today.
class AnganSceneInput {
  final String plant;
  final String home;

  /// Days of sadhana (the plant's growth) and Purna days (its blossoms).
  final int growth;
  final int blossoms;
  final bool morning;
  final bool watered;
  final bool diyaLit;
  final bool purnaToday;
  final bool droop;

  /// Shows the watering drops falling once.
  final bool drops;

  /// Tithi, 1–30 (15 Purnima, 30 Amavasya), and the Moon's phase 0–1.
  final int tithi;
  final double phase;

  /// Nakshatra index 0–26 and its name in the user's language.
  final int nakshatra;
  final String nakshatraLabel;

  /// Lucky colour of the weekday, #rrggbb, and whether it is white.
  final String luckyColour;
  final bool luckyIsWhite;
  final AnganFestival? festival;
  final Set<String> decor;
  final String? visitor;

  const AnganSceneInput({
    required this.plant,
    required this.home,
    required this.growth,
    required this.blossoms,
    required this.morning,
    required this.watered,
    required this.diyaLit,
    required this.purnaToday,
    required this.droop,
    required this.tithi,
    required this.phase,
    required this.nakshatra,
    required this.nakshatraLabel,
    required this.luckyColour,
    required this.luckyIsWhite,
    this.festival,
    this.decor = const {},
    this.visitor,
    this.drops = false,
  });
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

const _homeColours = {
  'house': (
    wall: [['#f4d8b0', '#dca77a'], ['#4e4064', '#2a2040']],
    floor: [['#b4483a', '#6e2218'], ['#4a1c1c', '#1c0808']],
  ),
  'balcony': (
    wall: [['#cfc4d8', '#a898b4'], ['#3a3450', '#1e1a2e']],
    floor: [['#e8d6ba', '#b49a78'], ['#4c4252', '#221c28']],
  ),
  'village': (
    wall: [['#dcae6e', '#b07c44'], ['#5e4c50', '#2e2430']],
    floor: [['#a8875a', '#6a4e30'], ['#40342a', '#1a140e']],
  ),
  'porch': (
    wall: [['#e4eaf2', '#b9c5d4'], ['#3e4662', '#232a40']],
    floor: [['#b47c4a', '#7a4e2a'], ['#4c3222', '#21140c']],
  ),
};

/// The full scene, 360 × 440.
String anganSceneSvg(AnganSceneInput i) {
  final morning = i.morning;
  final growth = i.growth;
  final lvl = milestoneLevel(growth);
  final droop = i.droop ? .6 : 0.0;
  final lotus = i.plant == 'lotus';
  final baseY = lotus ? 334.0 : 291.0;
  final plant = drawPlant(
    i.plant,
    growth,
    baseY: baseY,
    droop: droop,
    dew: i.watered && morning,
    blossoms: i.blossoms,
    flowering: growth >= 40,
  );
  final col = i.luckyColour;
  final sec = i.luckyIsWhite ? '#f2a33a' : '#fff3dc';
  final dec = i.decor;
  final lit = i.diyaLit;
  final m = lvl >= 4
      ? _gold
      : lvl >= 2
      ? _brassMat
      : _clay;
  final home = _homeColours.containsKey(i.home) ? i.home : 'house';
  final wallC = _homeColours[home]!.wall[morning ? 0 : 1];
  final floorC = _homeColours[home]!.floor[morning ? 0 : 1];
  final wd0 = morning ? '#7a3e18' : '#4a220c';
  final wd1 = morning ? '#b06a34' : '#7a4220';
  final sky = morning
      ? ['#2a3a7a', '#8c6aa0', '#f4b183']
      : ['#040818', '#0d1640', '#25336e'];
  final s = StringBuffer(
    '<svg viewBox="0 0 360 440" xmlns="http://www.w3.org/2000/svg"><defs>',
  );
  s.write(_plantDefs(i.plant, droop));
  s.write('''
<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${sky[0]}"/><stop offset=".62" stop-color="${sky[1]}"/><stop offset="1" stop-color="${sky[2]}"/></linearGradient>
<linearGradient id="wall" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${wallC[0]}"/><stop offset="1" stop-color="${wallC[1]}"/></linearGradient>
<linearGradient id="floor" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${floorC[0]}"/><stop offset="1" stop-color="${floorC[1]}"/></linearGradient>
<linearGradient id="ao" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".45"/></linearGradient>
<linearGradient id="ao2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000" stop-opacity=".5"/><stop offset="1" stop-color="#000" stop-opacity="0"/></linearGradient>
<radialGradient id="glow"><stop offset="0" stop-color="#ffc760" stop-opacity=".7"/><stop offset=".4" stop-color="#ff9a3a" stop-opacity=".22"/><stop offset="1" stop-color="#ff9a3a" stop-opacity="0"/></radialGradient>
<radialGradient id="pool" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#ffb04a" stop-opacity=".55"/><stop offset="1" stop-color="#ffb04a" stop-opacity="0"/></radialGradient>
<radialGradient id="halo"><stop offset="0" stop-color="#fff6d8" stop-opacity=".55"/><stop offset=".35" stop-color="#cfd8ff" stop-opacity=".15"/><stop offset="1" stop-color="#cfd8ff" stop-opacity="0"/></radialGradient>
<radialGradient id="moon" cx=".4" cy=".35" r=".7"><stop offset="0" stop-color="#fffdf0"/><stop offset="1" stop-color="#e9dcae"/></radialGradient>
<radialGradient id="flame" cx=".5" cy=".8" r=".8"><stop offset="0" stop-color="#ffffff"/><stop offset=".35" stop-color="#ffe27a"/><stop offset=".75" stop-color="#ff9a1a"/><stop offset="1" stop-color="#ff5a00" stop-opacity=".2"/></radialGradient>
<linearGradient id="clay" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e8874a"/><stop offset="1" stop-color="#8e3e16"/></linearGradient>
<linearGradient id="brass" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8a5a12"/><stop offset=".3" stop-color="#ffe7a0"/><stop offset=".55" stop-color="#d9a43c"/><stop offset="1" stop-color="#6e450c"/></linearGradient>
<linearGradient id="front" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${m.front[0]}"/><stop offset="1" stop-color="${m.front[1]}"/></linearGradient>
<linearGradient id="side" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${m.side[0]}"/><stop offset="1" stop-color="${m.side[1]}"/></linearGradient>
<linearGradient id="niche" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1a0a04"/><stop offset="1" stop-color="#3e1c0e"/></linearGradient>
<linearGradient id="warm" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffb04a" stop-opacity="0"/><stop offset="1" stop-color="#ffb04a" stop-opacity=".32"/></linearGradient>
<linearGradient id="water" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${morning ? '#6a9ad0' : '#1e3a72'}"/><stop offset="1" stop-color="${morning ? '#2e5a94' : '#0c1a3c'}"/></linearGradient>
<linearGradient id="stone" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#cdb79a"/><stop offset="1" stop-color="#7a6650"/></linearGradient>
<radialGradient id="mariO" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#c2410c"/><stop offset=".55" stop-color="#f28a1a"/><stop offset="1" stop-color="#ffb347"/></radialGradient>
<radialGradient id="mariY" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#d98a0c"/><stop offset=".55" stop-color="#f7c52a"/><stop offset="1" stop-color="#ffe27a"/></radialGradient>
<linearGradient id="mleaf" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#2c6526"/><stop offset=".5" stop-color="#5fae4a"/><stop offset="1" stop-color="#2c6526"/></linearGradient>
<radialGradient id="coco" cx=".4" cy=".35" r=".7"><stop offset="0" stop-color="#a8743e"/><stop offset="1" stop-color="#5a3414"/></radialGradient>
<radialGradient id="vig" cx=".5" cy=".55" r=".75"><stop offset=".6" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".55"/></radialGradient>
<linearGradient id="door" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="$wd0"/><stop offset=".5" stop-color="$wd1"/><stop offset="1" stop-color="$wd0"/></linearGradient>
<linearGradient id="glass" x1="0" y1="0" x2="0" y2="1">${morning ? '<stop offset="0" stop-color="#c8d6f0"/><stop offset="1" stop-color="#7d8fbd"/>' : '<stop offset="0" stop-color="#ffe6a0"/><stop offset="1" stop-color="#f6a94a"/>'}</linearGradient>
<linearGradient id="steel" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f4f6fa"/><stop offset=".5" stop-color="#9aa2b0"/><stop offset="1" stop-color="#5a6270"/></linearGradient>
<filter id="b2"><feGaussianBlur stdDeviation="2"/></filter>
<filter id="b4"><feGaussianBlur stdDeviation="4"/></filter>
<filter id="b10"><feGaussianBlur stdDeviation="10"/></filter>
<filter id="ds"><feDropShadow dx="0" dy="2" stdDeviation="1.6" flood-opacity=".55"/></filter>
</defs>
<rect width="360" height="302" fill="url(#sky)"/>''');
  final r = seeded(42);
  if (morning) {
    s.write(
      '<ellipse cx="30" cy="300" rx="190" ry="90" fill="#ffd2a0" opacity=".45" filter="url(#b10)"/>',
    );
    for (final c in const [
      [70.0, 118.0, 1.0],
      [250.0, 150.0, 1.3],
      [175.0, 80.0, .8],
    ]) {
      final x = c[0], y = c[1], w = c[2];
      s.write(
        '<g filter="url(#b4)" opacity=".55"><ellipse cx="$x" cy="$y" rx="${46 * w}" ry="${11 * w}" fill="#ffe0d0"/><ellipse cx="${x + 18 * w}" cy="${y - 8 * w}" rx="${24 * w}" ry="${10 * w}" fill="#fff0e6"/></g>',
      );
    }
    for (var k = 0; k < 4; k++) {
      s.write(
        '<path d="M${-20 + k * 14} 0 L ${120 + k * 70} 300 L ${150 + k * 70} 300 L ${-6 + k * 14} 0Z" fill="#fff4d6" opacity=".07" filter="url(#b4)"/>',
      );
    }
    for (final c in const [
      [120.0, 60.0, 1.0],
      [138.0, 70.0, .8],
      [110.0, 74.0, .7],
    ]) {
      final x = c[0], y = c[1], sc = c[2];
      s.write(
        '<path class="bird" d="M$x $y q ${4 * sc} ${-4 * sc} ${8 * sc} 0 q ${4 * sc} ${-4 * sc} ${8 * sc} 0" stroke="#3a2a4a" stroke-width="1.3" fill="none"/>',
      );
    }
  } else {
    s.write(
      '<ellipse cx="150" cy="120" rx="230" ry="34" transform="rotate(-22 150 120)" fill="#9fb0ff" opacity=".12" filter="url(#b10)"/><ellipse cx="160" cy="112" rx="160" ry="12" transform="rotate(-22 150 120)" fill="#e8ecff" opacity=".08" filter="url(#b4)"/>',
    );
  }
  for (var k = 0; k < 64; k++) {
    final x = r() * 360, y = r() * 205, rr = r() * 1.2 + .3;
    s.write(
      '<circle cx="${f1(x)}" cy="${f1(y)}" r="${rr.toStringAsFixed(2)}" fill="#fff" opacity="${morning ? .22 : .9}"/>',
    );
    if (!morning && k % 11 == 0) {
      s.write(
        '<path d="M${f1(x - 5)} ${f1(y)} H${f1(x + 5)} M${f1(x)} ${f1(y - 5)} V${f1(y + 5)}" stroke="#fff" stroke-opacity=".5" stroke-width=".5"/>',
      );
    }
  }
  // Moon
  const mx = 292.0, my = 66.0;
  final mr = i.tithi == 15 ? 26.0 : 21.0;
  final mo = morning ? .55 : 1.0;
  if (i.tithi != 30) {
    s.write(
      '<circle cx="$mx" cy="$my" r="${mr * 3.4}" fill="url(#halo)" opacity="${f1(morning ? .35 : .4 + .6 * math.sin(i.phase * math.pi))}"/>',
    );
  }
  s.write(
    '<circle cx="$mx" cy="$my" r="$mr" fill="#1c2452" opacity="${morning ? .3 : .85}" stroke="#8a95c8" stroke-opacity=".25"/>',
  );
  if (i.tithi != 30) {
    final mp = _moonPath(mx, my, mr, i.phase);
    s.write(
      '<clipPath id="mclip"><path d="$mp"/></clipPath><path d="$mp" fill="url(#moon)" opacity="$mo"/><g clip-path="url(#mclip)" opacity="${mo * .5}">',
    );
    for (final c in const [
      [-7.0, -6.0, 5.0],
      [6.0, 4.0, 4.0],
      [-2.0, 9.0, 3.0],
      [9.0, -9.0, 2.5],
      [-11.0, 5.0, 2.2],
      [2.0, -12.0, 2.0],
    ]) {
      s.write(
        '<circle cx="${mx + c[0]}" cy="${my + c[1]}" r="${c[2]}" fill="#c9b98a" opacity=".55"/>',
      );
    }
    s.write('</g>');
  }
  // Today's nakshatra
  final nx = 34.0 + (i.nakshatra % 9) * 24, ny = 34.0 + (i.nakshatra ~/ 9) * 30;
  s.write(
    '<g class="twinkle2"><circle cx="$nx" cy="$ny" r="16" fill="url(#glow)"/><path d="M$nx ${ny - 13} L${nx + 1.6} ${ny - 1.6} L${nx + 13} $ny L${nx + 1.6} ${ny + 1.6} L$nx ${ny + 13} L${nx - 1.6} ${ny + 1.6} L${nx - 13} $ny L${nx - 1.6} ${ny - 1.6}Z" fill="#fff3c4"/><circle cx="$nx" cy="$ny" r="2.2" fill="#fff"/></g><text x="$nx" y="${ny + 24}" fill="#ffe7a8" font-size="9.5" text-anchor="middle" opacity=".9">${_esc(i.nakshatraLabel)}</text>',
  );

  final ctx = _Ctx(morning: morning, dec: dec, lit: lit, lotus: lotus);
  s.write(home == 'house' ? _house(ctx) : _otherHome(home, ctx));

  // Rangoli
  final lr = dec.contains('lotusRangoli');
  // At night the rangoli rests in shadow until the diya lights it, so the
  // diya's light is what you notice; by day it shows a little softer than
  // full so the diya still stands out.
  final rangoliOpacity = lit ? 1.0 : (morning ? .8 : .45);
  s.write(
    '<g opacity="$rangoliOpacity"><g transform="translate(180 410) scale(1 .4)">',
  );
  for (var k = 0; k < 40; k++) {
    final a = k / 40 * math.pi * 2;
    s.write(
      '<circle cx="${f1(math.cos(a) * 96)}" cy="${f1(math.sin(a) * 96)}" r="2.8" fill="#fff8ea"/>',
    );
  }
  s.write(
    '<circle r="86" fill="none" stroke="$col" stroke-width="5"/><circle r="80" fill="none" stroke="#fff8ea" stroke-width="1.5"/>',
  );
  final pa = lr ? 8 : 16;
  for (var k = 0; k < pa; k++) {
    s.write(
      '<path d="M0 -44 C ${lr ? 22 : 12} -54 ${lr ? 18 : 10} -72 0 -80 C ${lr ? -18 : -10} -72 ${lr ? -22 : -12} -54 0 -44Z" transform="rotate(${k * 360 / pa})" fill="${lr ? '#f39ab8' : col}"/>',
    );
  }
  for (var k = 0; k < 16; k++) {
    s.write(
      '<path d="M0 -38 C 8 -46 7 -58 0 -64 C -7 -58 -8 -46 0 -38Z" transform="rotate(${k * 22.5 + 11.25})" fill="$sec"/>',
    );
  }
  s.write('<circle r="38" fill="${mix(col, '#000000', .35)}"/>');
  for (var k = 0; k < 8; k++) {
    s.write(
      '<path d="M0 -9 C 6 -15 5 -24 0 -30 C -5 -24 -6 -15 0 -9Z" transform="rotate(${k * 45})" fill="#fff8ea"/>',
    );
  }
  s.write('<circle r="8" fill="#f7c52a"/><circle r="3.5" fill="$col"/></g></g>');
  if (lit) {
    // The diya's light spilling over the floor and rangoli.
    s.write(
      '<ellipse cx="186" cy="402" rx="128" ry="42" fill="url(#glow)" opacity=".85"/>',
    );
  }

  // Purna and golden halos (behind the plant)
  final done = i.purnaToday;
  final cy = baseY - plant.h / 2 - 8;
  if (lvl >= 4) {
    s.write(
      '<circle cx="180" cy="${f1(cy)}" r="${f1(plant.h / 2 + 56)}" fill="url(#glow)" opacity=".75"/>',
    );
  }
  if (done) {
    s.write(
      '<circle cx="180" cy="${f1(cy)}" r="${f1(plant.h / 2 + 34)}" fill="url(#glow)" opacity=".5"/><circle cx="180" cy="${f1(cy)}" r="${f1(plant.h / 2 + 40)}" fill="none" stroke="#ffe08a" stroke-width="1.6" stroke-dasharray="2 8" opacity=".9"/>',
    );
  }
  // Kot or pond
  if (lotus) {
    final rim = lvl >= 2 ? 'url(#brass)' : 'url(#stone)';
    s.write(
      '<ellipse cx="182" cy="${baseY + 14}" rx="100" ry="30" fill="#000" opacity=".45" filter="url(#b4)"/><ellipse cx="180" cy="${baseY + 9}" rx="94" ry="28" fill="${lvl >= 2 ? '#7a5410' : '#5e4c3a'}"/><ellipse cx="180" cy="${baseY + 4}" rx="94" ry="27" fill="$rim"/><ellipse cx="180" cy="${baseY + 5}" rx="82" ry="21" fill="url(#water)"/>',
    );
    s.write(
      '<ellipse cx="180" cy="${baseY + 5}" rx="82" ry="21" fill="none" stroke="#000" stroke-opacity=".35" stroke-width="3"/>',
    );
    for (final c in const [
      [-30.0, 30.0],
      [25.0, 22.0],
      [-5.0, 40.0],
    ]) {
      final dx = c[0], w = c[1];
      s.write(
        '<path d="M${180 + dx - w / 2} ${baseY + 12} q ${w / 2} -3 $w 0" stroke="#fff" stroke-opacity=".25" fill="none"/>',
      );
    }
    if (!morning && i.tithi != 30) {
      s.write(
        '<ellipse cx="225" cy="${baseY + 12}" rx="9" ry="3" fill="#fff6d8" opacity=".55" filter="url(#b2)"/>',
      );
    }
    s.write(plant.svg);
  } else {
    s.write(
      '<ellipse cx="184" cy="372" rx="64" ry="10" fill="#000" opacity=".55" filter="url(#b4)"/>',
    );
    String box(num x1, num x2, num yT, num yB, num dx, num dy) =>
        '<path d="M$x2 $yT L${x2 + dx} ${yT - dy} L${x2 + dx} ${yB - dy} L$x2 ${yB}Z" fill="url(#side)"/><path d="M$x1 $yT L$x2 $yT L${x2 + dx} ${yT - dy} L${x1 + dx} ${yT - dy}Z" fill="${m.top}"/><rect x="$x1" y="$yT" width="${x2 - x1}" height="${yB - yT}" fill="url(#front)"/><path d="M$x1 $yT H$x2" stroke="${m.trim}" stroke-opacity=".7"/>';
    s.write(box(126, 222, 360, 370, 12, 10));
    s.write(box(134, 214, 302, 362, 12, 10));
    s.write(
      '<rect x="141" y="309" width="66" height="47" fill="none" stroke="${m.trim}" stroke-opacity=".55" stroke-width="1.2"/><rect x="145" y="313" width="58" height="39" fill="none" stroke="${m.dark}" stroke-opacity=".35"/>',
    );
    s.write(
      '<path d="M163 352 V340 Q 163 330 174 326 Q 185 330 185 340 V352Z" fill="url(#niche)" stroke="${m.trim}" stroke-opacity=".6"/>',
    );
    if (lit) {
      s.write(
        '<circle cx="174" cy="344" r="12" fill="url(#glow)"/><path class="flame" d="M174 349 C 176 346 175.5 342 174 339 C 172.5 342 172 346 174 349Z" fill="url(#flame)"/>',
      );
    }
    s.write('<ellipse cx="174" cy="350" rx="4.5" ry="1.5" fill="#c8682f"/>');
    s.write(
      '<text x="174" y="323" text-anchor="middle" font-size="10" fill="${m.metal ? '#8a1c10' : '#ffd98a'}">ॐ</text>',
    );
    for (final lx in const [153, 195]) {
      final lo = StringBuffer();
      for (final a in const [-60, -30, 0, 30, 60]) {
        lo.write(
          '<path d="M0 0 C 2.5 -3 2 -7 0 -9 C -2 -7 -2.5 -3 0 0Z" transform="rotate($a)" fill="${m.trim}" opacity=".7"/>',
        );
      }
      s.write('<g transform="translate($lx 340)">$lo</g>');
    }
    for (var x = 138; x < 212; x += 6) {
      s.write('<path d="M$x 362 q 3 -5 6 0" fill="${m.trim}" opacity=".35"/>');
    }
    if (m.metal) {
      s.write(
        '<rect x="146" y="304" width="7" height="58" fill="#fff" opacity=".22"/><rect x="156" y="304" width="2" height="58" fill="#fff" opacity=".15"/>',
      );
    }
    s.write('<path d="M134 302 V362" stroke="#fff" stroke-opacity=".2"/>');
    if (lit && !morning) {
      s.write(
        '<rect x="134" y="302" width="80" height="60" fill="url(#warm)"/>',
      );
    }
    s.write(box(130, 218, 296, 304, 12, 10));
    s.write(
      '<ellipse cx="180" cy="$baseY" rx="38" ry="4.8" fill="#2e1a10"/><ellipse cx="180" cy="${baseY - .6}" rx="34" ry="3.4" fill="#4a2c1a"/>',
    );
    for (final c in const [
      [142, 286],
      [230, 286],
    ]) {
      s.write(
        '<g transform="translate(${c[0]} ${c[1]})"><path d="M-4 0 Q -4.5 -6 0 -10 Q 4.5 -6 4 0Z" fill="url(#brass)"/><circle cy="-11" r="1.4" fill="#f8dc92"/></g>',
      );
    }
    s.write(plant.svg);
    for (final c in const [
      [130, 296],
      [218, 296],
    ]) {
      s.write(
        '<g transform="translate(${c[0]} ${c[1]})"><path d="M-4.5 0 Q -5 -7 0 -11 Q 5 -7 4.5 0Z" fill="url(#brass)"/><circle cy="-12" r="1.6" fill="#f8dc92"/></g>',
      );
    }
  }
  if (dec.contains('kalash')) {
    s.write(
      '<g transform="translate(${lotus ? 322 : 266} ${lotus ? 384 : 362})"><ellipse cx="2" cy="20" rx="20" ry="5" fill="#000" opacity=".5" filter="url(#b2)"/>',
    );
    for (final a in const [-60, -30, 0, 30, 60]) {
      s.write(
        '<path d="M0 -14 C 5 -20 5 -32 0 -40 C -5 -32 -5 -20 0 -14Z" transform="rotate($a 0 -14)" fill="url(#mleaf)"/>',
      );
    }
    s.write(
      '<ellipse cx="0" cy="-22" rx="7.5" ry="9" fill="url(#coco)"/><path d="M-4 -28 q 4 -3 8 0 M-5 -24 q 5 -3 10 0" stroke="#3a1f0a" stroke-width=".6" fill="none"/>'
      '<path d="M-17 4 C -20 -8 -12 -13 -7 -13 L7 -13 C 12 -13 20 -8 17 4 C 15 18 -15 18 -17 4Z" fill="url(#brass)"/><rect x="-8" y="-17" width="16" height="5" rx="1.5" fill="url(#brass)"/>'
      '<path d="M-17 -1 Q 0 5 17 -1" stroke="#c8202a" stroke-width="2.2" fill="none"/><path d="M-10 -6 Q -12 4 -8 12" stroke="#fff" stroke-opacity=".5" stroke-width="2" fill="none"/>'
      '<circle cx="0" cy="6" r="3" fill="#c8202a" opacity=".85"/></g>',
    );
  }
  // Diyas
  final extra =
      dec.contains('diyas') ||
      i.festival == AnganFestival.amavasya ||
      i.festival == AnganFestival.ekadashi;
  if (extra) {
    for (final x in const [56.0, 100.0, 244.0, 288.0]) {
      s.write(_diya(x, 424, lit || !morning, .62));
    }
  }
  s.write(_diya(168, 398, lit, 1, true));
  // Visitor
  final v = i.visitor;
  if (v != null) {
    final pos = switch (v) {
      'peacock' => (72.0, 360.0, 40.0, '🦚'),
      'parrot' => (316.0, 164.0, 24.0, '🦜'),
      'cow' => (300.0, 368.0, 44.0, '🐄'),
      'butterfly' => (216.0, baseY - plant.h * .7, 22.0, '🦋'),
      'squirrel' => (96.0, 378.0, 26.0, '🐿️'),
      _ => (120.0, 140.0, 20.0, '🐦'),
    };
    s.write(
      '<text class="visitor" x="${pos.$1}" y="${f1(pos.$2)}" font-size="${pos.$3}" text-anchor="middle" filter="url(#ds)">${pos.$4}</text>',
    );
  }
  // Fireflies and Purna sparkles
  if (!morning) {
    final fr = seeded(i.nakshatra + 3);
    for (var k = 0; k < 7; k++) {
      final x = 40 + fr() * 280, y = 250 + fr() * 120;
      s.write(
        '<g class="ff" style="animation-delay:${(k * .7).toStringAsFixed(1)}s"><circle cx="${f1(x)}" cy="${f1(y)}" r="4" fill="#fff2a0" opacity=".35" filter="url(#b2)"/><circle cx="${f1(x)}" cy="${f1(y)}" r="1.2" fill="#fffbd0"/></g>',
      );
    }
  }
  if (done) {
    final sr = seeded(7);
    for (var k = 0; k < 7; k++) {
      final a = sr() * math.pi * 2, rr = plant.h / 2 + 20 + sr() * 24;
      final x = 180 + math.cos(a) * rr, y = cy + math.sin(a) * rr * .9;
      final z = 2 + sr() * 2.5;
      s.write(
        '<path class="twinkle" style="animation-delay:${(k * .4).toStringAsFixed(1)}s" d="M${f1(x)} ${f1(y - z * 2)} L${f1(x + z * .4)} ${f1(y - z * .4)} L${f1(x + z * 2)} ${f1(y)} L${f1(x + z * .4)} ${f1(y + z * .4)} L${f1(x)} ${f1(y + z * 2)} L${f1(x - z * .4)} ${f1(y + z * .4)} L${f1(x - z * 2)} ${f1(y)} L${f1(x - z * .4)} ${f1(y - z * .4)}Z" fill="#fff3c4"/>',
      );
    }
  }
  if (i.drops) s.write(_watering(baseY, plant.h));
  s.write('<rect width="360" height="440" fill="url(#vig)"/></svg>');
  return s.toString();
}

/// Offering today's line as water: a brass lota above the plant tips and
/// pours a stream onto it; drops splash down the leaves, ripples spread on
/// the soil and the leaves glisten after. Big and bright enough to read on
/// a phone at a glance. Timed by the scene view (see svg_lite.dart).
String _watering(double baseY, double plantH) {
  final top = baseY - plantH;
  final lx = 214.0, ly = math.max(70.0, top - 26);
  // Where the lip ends up once tipped (42 degrees about the lota's middle).
  final sx = lx - 21, sy = ly + 6;
  final ex = 184.0, ey = baseY - 4;
  final s = StringBuffer();
  // Stream: a soft outer band with a bright core, tapering as it falls.
  s.write(
    '<g class="stream">'
    '<path d="M${f1(sx - 3)} ${f1(sy)} Q ${f1(sx - 10)} ${f1((sy + ey) / 2)} ${f1(ex - 3)} ${f1(ey)} L${f1(ex + 3)} ${f1(ey)} Q ${f1(sx - 2)} ${f1((sy + ey) / 2)} ${f1(sx + 3)} ${f1(sy)}Z" fill="#8fd3ff" opacity=".75"/>'
    '<path d="M${f1(sx - .8)} ${f1(sy)} Q ${f1(sx - 7)} ${f1((sy + ey) / 2)} ${f1(ex - .8)} ${f1(ey)} L${f1(ex + .8)} ${f1(ey)} Q ${f1(sx - 4)} ${f1((sy + ey) / 2)} ${f1(sx + .8)} ${f1(sy)}Z" fill="#f2fbff"/>'
    '</g>',
  );
  // The lota, upright; the view tips it.
  s.write(
    '<g class="lota">'
    '<ellipse cx="$lx" cy="${f1(ly + 15)}" rx="17" ry="15" fill="#c98f2c"/>'
    '<ellipse cx="${f1(lx - 5)}" cy="${f1(ly + 10)}" rx="6" ry="8" fill="#ffe39a" opacity=".55"/>'
    '<rect x="${f1(lx - 8)}" y="${f1(ly - 6)}" width="16" height="9" fill="#a8741f"/>'
    '<ellipse cx="$lx" cy="${f1(ly - 7)}" rx="14" ry="4" fill="#f2c66a"/>'
    '<ellipse cx="$lx" cy="${f1(ly - 7)}" rx="10.5" ry="2.6" fill="#5fb6ea"/>'
    '<path d="M${f1(lx - 14)} ${f1(ly - 8)} q -4 -1 -5 2 q 3 1 6 0z" fill="#f2c66a"/>'
    '<path d="M${f1(lx - 14)} ${f1(ly + 22)} q 14 6 28 0" stroke="#7a5410" stroke-width="1.4" fill="none" opacity=".6"/>'
    '</g>',
  );
  // Drops running off the leaves.
  for (var k = 0; k < 10; k++) {
    final x = 164 + (k * 37 % 34);
    final y = top + plantH * (.25 + (k * 13 % 50) / 100);
    s.write(
      '<path class="drop" style="animation-delay:${(k * .09).toStringAsFixed(2)}s" d="M$x ${f1(y - 6)} c 2.6 3.6 4 5.6 4 7 a 4 4 0 0 1 -8 0 c 0 -1.4 1.4 -3.4 4 -7z" fill="#bfe9ff" stroke="#ffffff" stroke-width=".6"/>',
    );
  }
  // Ripples where the water lands.
  for (var k = 0; k < 3; k++) {
    s.write(
      '<ellipse class="ripple" style="animation-delay:${(k * .33).toStringAsFixed(2)}s" cx="$ex" cy="${f1(ey + 1)}" rx="18" ry="4" fill="none" stroke="#cdeeff" stroke-width="1.6"/>',
    );
  }
  // Leaves glisten after.
  for (var k = 0; k < 6; k++) {
    final x = 162 + (k * 29 % 38);
    final y = top + plantH * (.15 + (k * 17 % 60) / 100);
    s.write(
      '<path class="glint" style="animation-delay:${(k * .2).toStringAsFixed(1)}s" d="M$x ${f1(y - 5)} L${f1(x + 1.2)} ${f1(y - 1.2)} L${f1(x + 5)} ${f1(y)} L${f1(x + 1.2)} ${f1(y + 1.2)} L$x ${f1(y + 5)} L${f1(x - 1.2)} ${f1(y + 1.2)} L${f1(x - 5)} ${f1(y)} L${f1(x - 1.2)} ${f1(y - 1.2)}Z" fill="#ffffff"/>',
    );
  }
  return s.toString();
}

class _Ctx {
  final bool morning;
  final Set<String> dec;
  final bool lit;
  final bool lotus;
  const _Ctx({
    required this.morning,
    required this.dec,
    required this.lit,
    required this.lotus,
  });
}

String _floorLight(_Ctx c) {
  if (c.lit && !c.morning) {
    return '<ellipse cx="190" cy="396" rx="190" ry="70" fill="url(#pool)"/>';
  }
  if (c.lit) {
    return '<ellipse cx="190" cy="396" rx="120" ry="40" fill="url(#pool)" opacity=".5"/>';
  }
  return '';
}

String _toran(num x1, num x2, num y, Set<String> dec, [num sag = 14]) {
  if (!(dec.contains('toran') || dec.contains('mango'))) return '';
  final w = x2 - x1;
  double ty(double t) =>
      (1 - t) * (1 - t) * y + 2 * (1 - t) * t * (y + sag) + t * t * y;
  final s = StringBuffer(
    '<path d="M$x1 $y Q ${x1 + w / 2} ${y + sag * 2} $x2 $y" stroke="#6a3a1a" stroke-width="1" fill="none"/>',
  );
  var k = 0;
  for (var x = x1 + 3; x < x2; x += 8, k++) {
    final yy = ty((x - x1) / w);
    if (dec.contains('mango') && k.isOdd) {
      s.write(
        '<path d="M$x ${f1(yy)} C ${x + 4} ${f1(yy + 5)} ${x + 3} ${f1(yy + 12)} $x ${f1(yy + 16)} C ${x - 3} ${f1(yy + 12)} ${x - 4} ${f1(yy + 5)} $x ${f1(yy)}Z" fill="url(#mleaf)" filter="url(#ds)"/>',
      );
    }
    if (dec.contains('toran')) {
      s.write(
        '<circle cx="$x" cy="${f1(yy + 2)}" r="4.4" fill="url(#${k.isOdd ? 'mariY' : 'mariO'})" stroke="${k.isOdd ? '#e0a010' : '#d8600a'}" stroke-width="1.2" stroke-dasharray="1.1 .9" filter="url(#ds)"/>',
      );
    }
  }
  if (dec.contains('toran')) {
    for (final x in [x1, x2]) {
      for (var j = 0; j < 6; j++) {
        s.write(
          '<circle cx="$x" cy="${y + 2 + j * 8}" r="3.6" fill="url(#${j.isOdd ? 'mariY' : 'mariO'})" stroke="#d8600a" stroke-width="1" stroke-dasharray="1 .9"/>',
        );
      }
    }
  }
  return s.toString();
}

String _bell(num x, num y0, Set<String> dec) {
  if (!dec.contains('bell')) return '';
  final s = StringBuffer('<g transform="translate($x $y0)" filter="url(#ds)">');
  for (var j = 0; j < 5; j++) {
    s.write(
      '<ellipse cx="0" cy="${j * 4.2}" rx="1.4" ry="2.2" fill="none" stroke="#c9962f" stroke-width="1"/>',
    );
  }
  s.write(
    '<path d="M-8 34 Q -9 20 0 18 Q 9 20 8 34 L10 37 H-10Z" fill="url(#brass)"/><circle cy="40" r="2.2" fill="#b07f20"/><path d="M-4 23 Q -5 28 -5 32" stroke="#fff" stroke-opacity=".5" stroke-width="1.1" fill="none"/></g>',
  );
  return s.toString();
}

String _chappal(num x, num y, String c, num rot) =>
    '<g transform="translate($x $y) rotate($rot)" filter="url(#ds)"><ellipse rx="3.4" ry="7" fill="$c"/><path d="M-2.6 -1 L0 -4.5 L2.6 -1" stroke="#f0e0c0" stroke-width="1.3" fill="none" stroke-linecap="round"/></g>';

String _pot(num x, num y, num sc, String kind) {
  final o = StringBuffer(
    '<g transform="translate($x $y) scale($sc)"><ellipse cx="0" cy="2" rx="13" ry="3" fill="#000" opacity=".45" filter="url(#b2)"/>',
  );
  if (kind == 'mari') {
    for (final a in const [-50, -20, 10, 40]) {
      o.write(
        '<path d="${_oval(9)}" transform="translate(0 -18) rotate($a)" fill="url(#mleaf)"/>',
      );
    }
    for (final c in const [
      [-6, -30],
      [5, -33],
      [0, -26],
    ]) {
      o.write(
        '<circle cx="${c[0]}" cy="${c[1]}" r="4.2" fill="url(#mariO)" stroke="#d8600a" stroke-width="1" stroke-dasharray="1 .8"/>',
      );
    }
  } else {
    for (var j = 0; j < 9; j++) {
      final a = (-160 + j * 18) * math.pi / 180;
      o.write(
        '<path d="M0 -20 q ${f1(math.cos(a) * 8)} ${f1(math.sin(a) * 6)} ${f1(math.cos(a) * 16)} ${f1(math.sin(a) * 10 + 6)}" stroke="#3b6b2c" stroke-width="1" fill="none"/><g transform="translate(${f1(math.cos(a) * 16)} ${f1(math.sin(a) * 10 - 14)}) rotate(${f1(a * 180 / math.pi + 90)})"><path d="M0 0 C 5 -2 5 -8 0 -10 C -5 -8 -5 -2 0 0Z" fill="url(#mleaf)"/></g>',
      );
    }
  }
  o.write(
    '<path d="M-11 -18 H11 L8 2 H-8Z" fill="url(#clay)"/><rect x="-12.5" y="-20" width="25" height="4" rx="1" fill="#e08a5a"/></g>',
  );
  return o.toString();
}

String _tiles(int step, int rows, double op) {
  final t = StringBuffer();
  for (var x0 = -405; x0 <= 765; x0 += step) {
    final xt = 180 + (x0 - 180) * .4615;
    t.write('M${f1(xt)} 300 L$x0 440 ');
  }
  for (var k = 1; k <= rows; k++) {
    final y = 300 + 140 * math.pow(k / rows, 1.6);
    t.write('M0 ${f1(y)} H360 ');
  }
  return '<path d="$t" stroke="#000" stroke-opacity="$op" stroke-width=".9"/><path d="$t" stroke="#fff" stroke-opacity=".07" stroke-width=".8" transform="translate(0 1)"/>';
}

String _house(_Ctx c) {
  final morning = c.morning, dec = c.dec;
  final s = StringBuffer();
  final sk = morning ? '#7c5a82' : '#0b1232', sk2 = morning ? '#946f92' : '#111a42';
  s.write(
    '<g fill="$sk2"><rect x="-2" y="138" width="78" height="40"/><rect x="230" y="128" width="78" height="50"/><rect x="304" y="148" width="60" height="30"/><rect x="120" y="150" width="60" height="28"/></g>',
  );
  s.write('<g fill="$sk">');
  for (final p in const [
    [12, 122],
    [256, 112],
    [322, 134],
    [134, 136],
  ]) {
    final x = p[0], y = p[1];
    s.write(
      '<rect x="$x" y="$y" width="20" height="17" rx="3"/><ellipse cx="${x + 10}" cy="$y" rx="10" ry="2.8"/><rect x="${x + 2}" y="${y + 17}" width="2" height="4"/><rect x="${x + 16}" y="${y + 17}" width="2" height="4"/>',
    );
  }
  s.write(
    '<path d="M196 178 V160 H200 V154 C 202 142 208 132 212 122 C 216 132 222 142 224 154 V160 H228 V178Z"/><path d="M212 122 V112" stroke="$sk" stroke-width="1"/><path d="M212 112 L221 115 L212 118Z" fill="${morning ? '#c8553d' : '#3a1f2a'}"/>'
    '<path d="M344 178 C 342 150 338 128 332 110" stroke="$sk" stroke-width="4" fill="none"/>',
  );
  for (final a in const [-150, -110, -70, -30, 10]) {
    final rad = a * math.pi / 180;
    s.write(
      '<path d="M332 110 q ${f1(math.cos(rad) * 14)} ${f1(math.sin(rad) * 14 - 6)} ${f1(math.cos(rad) * 30)} ${f1(math.sin(rad) * 30 + 6)}" stroke="$sk" stroke-width="3" fill="none" stroke-linecap="round"/>',
    );
  }
  s.write('</g>');
  s.write(
    '<path d="M0 118 Q 180 152 360 108" stroke="${morning ? '#4a3450' : '#1a2246'}" stroke-width=".9" fill="none"/>',
  );
  if (morning) {
    for (final x in const [148, 160]) {
      s.write(
        '<g transform="translate($x ${f1(118 + 34 * (x / 360) * (1 - x / 360) * 4 * .5 - 3)})"><ellipse rx="3.2" ry="2.6" fill="#3a2a4a"/><circle cx="2.6" cy="-2" r="1.6" fill="#3a2a4a"/><path d="M-3 0 l-3 2" stroke="#3a2a4a" stroke-width="1.2"/></g>',
      );
    }
  }
  s.write('<rect y="176" width="360" height="126" fill="url(#wall)"/>');
  final par = morning ? '#fbe7c8' : '#5c4c74';
  s.write(
    '<rect y="165" width="360" height="13" fill="$par"/><rect y="165" width="360" height="2" fill="#fff" opacity=".35"/><rect y="178" width="360" height="5" fill="#000" opacity=".16"/>',
  );
  for (var x = 6; x < 360; x += 22) {
    s.write(
      '<rect x="$x" y="168" width="10" height="7" rx="1" fill="#000" opacity=".1"/>',
    );
  }
  s.write(
    '<rect y="286" width="360" height="16" fill="${morning ? '#9a4a3c' : '#2e1626'}"/><rect y="286" width="360" height="1.5" fill="#fff" opacity=".2"/>',
  );
  if (!morning) {
    s.write(
      '<circle cx="114" cy="210" r="46" fill="url(#glow)" opacity=".8"/>',
    );
  }
  s.write(
    '<rect x="28" y="190" width="76" height="112" fill="${morning ? '#5a2c12' : '#3a1a0a'}"/><rect x="31" y="193" width="70" height="109" fill="none" stroke="#d9a050" stroke-opacity=".45" stroke-width="1"/>',
  );
  for (var y = 198; y < 300; y += 9) {
    s.write(
      '<circle cx="29.5" cy="$y" r=".9" fill="#d9a050" opacity=".5"/><circle cx="102.5" cy="$y" r=".9" fill="#d9a050" opacity=".5"/>',
    );
  }
  if (!morning) {
    s.write(
      '<rect x="35" y="197" width="62" height="105" fill="#ffd27a"/><path d="M66 302 L50 302 L30 330 L80 330Z" fill="#ffcf7a" opacity=".22" filter="url(#b4)"/>',
    );
  }
  String doorLeaf(num x, num w) {
    final o = StringBuffer(
      '<rect x="$x" y="197" width="$w" height="105" fill="url(#door)"/>',
    );
    for (final p in const [
      [203, 26],
      [235, 30],
      [271, 26],
    ]) {
      o.write(
        '<rect x="${x + 4}" y="${p[0]}" width="${w - 8}" height="${p[1]}" fill="none" stroke="#2a1006" stroke-opacity=".6" stroke-width="1.2"/><rect x="${x + 5}" y="${p[0] + 1}" width="${w - 10}" height="${p[1] - 2}" fill="none" stroke="#ffd9a0" stroke-opacity=".18"/>',
      );
    }
    for (final y in const [219, 251, 287]) {
      o.write('<circle cx="${x + w / 2}" cy="$y" r="1.6" fill="#e6b45a"/>');
    }
    return o.toString();
  }

  s.write(doorLeaf(35, 31));
  s.write(morning ? doorLeaf(66, 31) : doorLeaf(70, 27));
  s.write(
    '<circle cx="${morning ? 63 : 62}" cy="250" r="2.2" fill="#f0c766" stroke="#7a5210" stroke-width=".6"/><circle cx="${morning ? 69 : 74}" cy="250" r="2.2" fill="#f0c766" stroke="#7a5210" stroke-width=".6"/>',
  );
  s.write(
    '<path d="M26 300 H106 L112 308 H20Z" fill="${morning ? '#d6c4a8' : '#6a5a58'}"/><path d="M20 308 H112 V311 H20Z" fill="#000" opacity=".25"/>',
  );
  s.write(
    '<text x="66" y="188" text-anchor="middle" font-size="11" fill="#b8241c">ॐ</text>',
  );
  s.write(
    '<text x="15" y="238" text-anchor="middle" font-size="9" fill="#b8241c" font-weight="700">शुभ</text><text x="117" y="238" text-anchor="middle" font-size="9" fill="#b8241c" font-weight="700">लाभ</text>',
  );
  s.write(
    '<path d="M114 196 v6 h-6" stroke="#2a2a2a" stroke-width="1.4" fill="none"/><path d="M107 202 h14 l-2 10 h-10z" fill="${morning ? '#e8e2d0' : '#fff2c4'}" opacity=".95"/><circle cx="114" cy="214" r="${morning ? 2.5 : 4}" fill="${morning ? '#f6f0de' : '#fff8d8'}"/>',
  );
  s.write(
    '<rect x="244" y="200" width="96" height="70" fill="${morning ? '#6a3416' : '#3a1a0a'}"/><rect x="249" y="205" width="86" height="60" fill="url(#glass)"/>',
  );
  final curtain = morning ? '#b5404e' : '#e0605a';
  s.write(
    '<path d="M249 205 h22 q -6 20 2 60 h-24z" fill="$curtain" opacity="${morning ? .85 : .75}"/><path d="M335 205 h-22 q 6 20 -2 60 h24z" fill="$curtain" opacity="${morning ? .85 : .75}"/>',
  );
  s.write('<path d="M249 205 h86" stroke="#7a2a2a" stroke-width="3"/>');
  final gr = StringBuffer();
  for (var x = 257; x < 335; x += 9) {
    gr.write('M$x 205 V265 ');
  }
  s.write(
    '<path d="$gr M249 235 H335" stroke="#1e1410" stroke-width="1.6"/>',
  );
  for (var x = 257; x < 326; x += 18) {
    s.write(
      '<path d="M$x 222 q 9 -10 18 0 M$x 248 q 9 10 18 0" stroke="#1e1410" stroke-width="1.2" fill="none"/>',
    );
  }
  s.write(
    '<rect x="238" y="268" width="108" height="6" fill="${morning ? '#e0cdb0' : '#6a5a62'}"/><rect x="238" y="274" width="108" height="3" fill="#000" opacity=".25"/>',
  );
  s.write('<path d="M252 268 h12 l-2 -9 h-8z" fill="#b5563a"/>');
  for (final a in const [-40, -10, 20]) {
    s.write(
      '<path d="${_oval(7)}" transform="translate(258 259) rotate($a)" fill="#4f9a3f"/>',
    );
  }
  if (!morning) {
    s.write(
      '<ellipse cx="292" cy="250" rx="70" ry="40" fill="url(#glow)" opacity=".6"/>',
    );
  }
  s.write(_toran(28, 104, 192, dec, 14));
  s.write(_bell(124, 186, dec));
  // Polished red-oxide floor
  s.write('<rect y="300" width="360" height="140" fill="url(#floor)"/>');
  s.write(
    '<path d="M0 314 H360 M0 318.5 H360" stroke="#120604" stroke-opacity=".55" stroke-width="1.4"/><path d="M0 316.2 H360" stroke="#e8b04a" stroke-opacity=".35" stroke-width="1"/>',
  );
  s.write('<rect y="300" width="360" height="14" fill="url(#ao2)"/>');
  if (morning) {
    s.write(
      '<ellipse cx="292" cy="340" rx="70" ry="12" fill="#ffe8cc" opacity=".22" filter="url(#b4)"/><ellipse cx="80" cy="360" rx="120" ry="20" fill="#ffe8cc" opacity=".1" filter="url(#b10)"/>',
    );
  } else {
    s.write(
      '<ellipse cx="292" cy="338" rx="44" ry="10" fill="#ffcf7a" opacity=".3" filter="url(#b4)"/><ellipse cx="66" cy="326" rx="30" ry="7" fill="#ffcf7a" opacity=".35" filter="url(#b4)"/>',
    );
  }
  s.write(_floorLight(c));
  s.write(
    _chappal(44, 322, '#7a4a2a', -8) +
        _chappal(53, 323, '#7a4a2a', 6) +
        _chappal(78, 325, '#3a5a9a', -14) +
        _chappal(87, 327, '#3a5a9a', 2),
  );
  if (!c.lotus) s.write(_pot(300, 306, 1, 'money') + _pot(334, 306, .8, 'mari'));
  return s.toString();
}

String _otherHome(String h, _Ctx c) {
  final morning = c.morning, dec = c.dec, lotus = c.lotus;
  final s = StringBuffer();
  final r = seeded(h.length * 13 + 5);
  if (h == 'balcony') {
    final bc = morning ? ['#9a88ac', '#7e6c94'] : ['#141c42', '#0c1232'];
    const blds = [
      [-4, 52, 120],
      [44, 40, 150],
      [80, 58, 104],
      [134, 46, 140],
      [176, 54, 96],
      [226, 44, 128],
      [266, 60, 112],
      [322, 44, 146],
    ];
    for (var k = 0; k < blds.length; k++) {
      final x = blds[k][0], w = blds[k][1], top = blds[k][2];
      s.write(
        '<rect x="$x" y="$top" width="$w" height="${300 - top}" fill="${bc[k % 2]}"/>',
      );
      for (var y = top + 8; y < 250; y += 11) {
        for (var xx = x + 5; xx < x + w - 5; xx += 9) {
          final on = r() < (morning ? 0 : .32);
          final warm = r() < .5;
          s.write(
            '<rect x="$xx" y="$y" width="4.5" height="6" fill="${on ? (warm ? '#ffd98a' : '#ffe9b8') : (morning ? '#c8d2ea' : '#0a1028')}" opacity="${on ? .95 : morning ? .45 : .8}"/>',
          );
        }
      }
    }
    s.write(
      '<path d="M196 96 L202 34 L208 96 M198 78 H206 M199 58 H205" stroke="${morning ? '#6a587e' : '#2a3260'}" stroke-width="1.4" fill="none"/><circle cx="202" cy="34" r="2" fill="#ff4a3a" class="twinkle"/>',
    );
    s.write(
      '<rect x="0" y="146" width="74" height="156" fill="#8e98a6"/><rect x="4" y="150" width="32" height="150" fill="url(#glass)"/><rect x="38" y="150" width="32" height="150" fill="url(#glass)"/>',
    );
    s.write(
      '<path d="M4 150 h12 q -4 50 2 150 h-14z M70 150 h-10 q 4 50 -2 150 h12z" fill="${morning ? '#c9a06a' : '#e8b46a'}" opacity=".8"/><rect x="35" y="150" width="4" height="150" fill="#6e7886"/><rect x="40" y="220" width="2" height="18" rx="1" fill="#d0d6de"/>',
    );
    s.write(_toran(2, 72, 148, dec, 12));
    s.write(
      '<rect x="74" y="262" width="286" height="40" fill="url(#wall)"/><rect x="74" y="256" width="286" height="8" fill="${morning ? '#e8e0ec' : '#5a5470'}"/><rect x="74" y="264" width="286" height="3" fill="#000" opacity=".2"/>',
    );
    for (final y in const [214, 228, 242]) {
      s.write(
        '<rect x="74" y="$y" width="286" height="2.6" rx="1" fill="url(#steel)"/>',
      );
    }
    for (var x = 80; x < 360; x += 40) {
      s.write(
        '<rect x="$x" y="210" width="3.2" height="48" fill="url(#steel)"/>',
      );
    }
    s.write(
      '<rect x="74" y="208" width="286" height="5" rx="2" fill="url(#steel)"/>',
    );
    s.write(
      '<rect x="282" y="240" width="70" height="16" fill="url(#clay)"/><rect x="280" y="238" width="74" height="4" fill="#e08a5a"/>',
    );
    for (var k = 0; k < 8; k++) {
      s.write(
        '<path d="${_oval(9)}" transform="translate(${286 + k * 8.5} 240) rotate(${(k % 3 - 1) * 25})" fill="url(#mleaf)"/>',
      );
    }
    for (var k = 0; k < 4; k++) {
      s.write(
        '<path d="M${292 + k * 16} 254 q 3 14 -2 26" stroke="#3b6b2c" fill="none"/><path d="M0 0 C 4 -2 4 -7 0 -9 C -4 -7 -4 -2 0 0Z" transform="translate(${290 + k * 16} 282) rotate(170)" fill="url(#mleaf)"/>',
      );
    }
    s.write(
      '<rect x="0" y="0" width="360" height="14" fill="${morning ? '#cbbcb0' : '#221c30'}"/><rect y="14" width="360" height="4" fill="#000" opacity=".25"/>',
    );
    s.write(
      '<g><path d="M18 18 V34" stroke="#888" stroke-width=".8"/><circle cx="18" cy="35" r="5" fill="url(#brass)"/>',
    );
    const chime = [-4.0, -1.3, 1.3, 4.0];
    for (var k = 0; k < chime.length; k++) {
      final dx = chime[k];
      s.write(
        '<path d="M${18 + dx} 38 V${44 + (k % 2) * 5}" stroke="#999" stroke-width=".5"/><rect x="${17 + dx}" y="${44 + (k % 2) * 5}" width="2" height="${14 - (k % 2) * 3}" rx="1" fill="url(#brass)"/>',
      );
    }
    s.write('</g>');
    s.write(
      '<path d="M340 18 L330 64 M340 18 L350 64" stroke="#8a6a4a" stroke-width=".8"/><path d="M330 64 H350 L347 76 H333Z" fill="url(#clay)"/>',
    );
    for (var k = 0; k < 5; k++) {
      final side = k.isOdd ? 1 : -1;
      s.write(
        '<path d="M${332 + k * 4} 74 q ${side * 4} 12 $side 24" stroke="#3b6b2c" fill="none"/><path d="M0 0 C 3 -2 3 -6 0 -7 C -3 -6 -3 -2 0 0Z" transform="translate(${332 + k * 4 + side} 98) rotate(180)" fill="url(#mleaf)"/>',
      );
    }
    s.write(_bell(100, 18, dec));
    s.write(
      '<rect y="300" width="360" height="140" fill="url(#floor)"/>${_tiles(52, 5, .18)}<rect y="300" width="360" height="14" fill="url(#ao2)"/>',
    );
    s.write(
      '<ellipse cx="38" cy="330" rx="40" ry="10" fill="${morning ? '#fff' : '#ffcf7a'}" opacity="${morning ? .15 : .3}" filter="url(#b4)"/>',
    );
    s.write(_floorLight(c));
    s.write(
      _chappal(16, 322, '#c8402a', -10) +
          _chappal(25, 324, '#c8402a', 8) +
          _chappal(46, 328, '#2a2a2a', -4) +
          _chappal(55, 329, '#2a2a2a', 10),
    );
    if (!lotus) {
      final unit = morning ? '#eef0f2' : '#9aa0ac';
      final fan = morning ? '#c8ccd2' : '#6a707c';
      final blade = morning ? '#9aa0a8' : '#4a505a';
      s.write(
        '<g filter="url(#ds)"><rect x="296" y="270" width="58" height="40" rx="2" fill="$unit"/><circle cx="318" cy="290" r="15" fill="$fan"/>',
      );
      for (final a in const [0, 45, 90, 135]) {
        s.write(
          '<path d="M303 290 H333" transform="rotate($a 318 290)" stroke="$blade" stroke-width="1"/>',
        );
      }
      s.write(
        '<rect x="338" y="276" width="12" height="28" fill="none" stroke="${morning ? '#b8bcc4' : '#6a707c'}"/></g>',
      );
    }
  } else if (h == 'village') {
    final far = morning ? '#8a6e86' : '#0e1636';
    final near = morning ? '#6e5a72' : '#0b1230';
    s.write(
      '<path d="M0 200 Q 60 160 120 186 T 240 176 T 360 182 V300 H0Z" fill="$far" opacity=".8"/>',
    );
    s.write('<g fill="$near">');
    for (final t in const [
      [160, 178, 26],
      [188, 168, 30],
      [222, 180, 22],
      [330, 160, 34],
      [300, 176, 24],
    ]) {
      s.write('<circle cx="${t[0]}" cy="${t[1]}" r="${t[2]}"/>');
    }
    s.write(
      '<rect x="185" y="190" width="6" height="30"/><rect x="326" y="186" width="7" height="30"/></g>',
    );
    s.write(
      '<rect x="0" y="168" width="128" height="134" fill="url(#wall)"/><path d="M-8 172 L60 128 L136 172Z" fill="${morning ? '#9a4a2a' : '#3a1a14'}"/>',
    );
    for (var k = 0; k < 5; k++) {
      final y = 136 + k * 8.5;
      s.write(
        '<path d="M${f1(48 - k * 13)} ${f1(y)} H${f1(72 + k * 14)}" stroke="#000" stroke-opacity=".3" stroke-width="1.2"/>',
      );
      for (var x = 50 - k * 13; x < 72 + k * 14; x += 7) {
        s.write(
          '<path d="M$x ${f1(y)} q 3.5 4 7 0" stroke="#f0a070" stroke-opacity=".25" fill="none"/>',
        );
      }
    }
    s.write('<path d="M-8 172 L136 172" stroke="#2a120a" stroke-width="2.5"/>');
    s.write(
      '<rect x="34" y="208" width="52" height="94" fill="#fff6e6" opacity=".85"/><rect x="38" y="212" width="44" height="90" fill="${morning ? '#6e4422' : '#3a2010'}"/>',
    );
    for (var x = 46; x < 82; x += 8) {
      s.write('<path d="M$x 212 V302" stroke="#000" stroke-opacity=".3"/>');
    }
    s.write(
      '<path d="M38 236 H82 M38 280 H82" stroke="#2a1608" stroke-width="2.4"/><circle cx="76" cy="258" r="2.4" fill="none" stroke="#c9962f" stroke-width="1.4"/>',
    );
    if (!morning) {
      s.write(
        '<path d="M60 212 V302" stroke="#ffcf7a" stroke-width="2.5" opacity=".9"/>',
      );
    }
    for (var y = 210; y < 300; y += 6) {
      s.write(
        '<circle cx="31" cy="$y" r="1.1" fill="#fff6e6"/><circle cx="89" cy="$y" r="1.1" fill="#fff6e6"/>',
      );
    }
    s.write(_toran(34, 86, 206, dec, 10) + _bell(100, 174, dec));
    const wallPath =
        'M128 214 Q 140 206 160 210 Q 220 204 280 209 Q 330 203 360 208 V302 H128Z';
    s.write('<path d="$wallPath" fill="url(#wall)"/>');
    s.write(
      '<path d="M128 216 Q 140 208 160 212 Q 220 206 280 211 Q 330 205 360 210" stroke="#fff6e6" stroke-width="2" fill="none" stroke-dasharray="1 4" stroke-linecap="round"/>',
    );
    s.write(
      '<path d="M0 290 H360" stroke="#fff6e6" stroke-width="1.6" stroke-dasharray="6 3 1 3"/>',
    );
    for (var k = 0; k < 5; k++) {
      final x = 236 + k * 22;
      const y = 236;
      s.write(
        '<g stroke="#fff6e6" stroke-width="1.2" fill="#fff6e6" opacity=".9"><circle cx="$x" cy="${y - 12}" r="2.4"/><path d="M${x - 5} ${y - 8} L${x + 5} ${y - 8} L$x ${y - 1}Z M${x - 5} ${y + 6} L${x + 5} ${y + 6} L$x ${y - 1}Z"/><path d="M${x - 5} ${y - 6} L${x - 10} ${y - 2} M${x + 5} ${y - 6} L${x + 10} ${y - 2} M${x - 3} ${y + 6} L${x - 5} ${y + 12} M${x + 3} ${y + 6} L${x + 5} ${y + 12}" fill="none"/></g>',
      );
    }
    const niche =
        'M146 270 V252 Q 146 242 156 240 Q 166 242 166 252 V270Z';
    s.write(
      '<path d="$niche" fill="#2a160a"/><path d="$niche" fill="none" stroke="#fff6e6" stroke-width="1.2"/>',
    );
    s.write('<g transform="translate(156 268) scale(.42)">');
    if (c.lit || !morning) {
      s.write(
        '<circle cy="-14" r="24" fill="url(#glow)"/><path class="flame" d="M10 -8 C 15 -13 13 -22 10 -30 C 7 -22 5 -13 10 -8Z" fill="url(#flame)"/>',
      );
    }
    s.write('<path d="M-16 -4 Q 0 10 16 -4Z" fill="url(#clay)"/></g>');
    if (!lotus) {
      s.write(
        '<g filter="url(#ds)"><ellipse cx="300" cy="300" rx="16" ry="4" fill="#5a3a1a"/><path d="M286 296 C 280 280 288 268 300 268 C 312 268 320 280 314 296Z" fill="url(#clay)"/><rect x="294" y="262" width="12" height="7" rx="2" fill="#b0562a"/><path d="M290 286 Q 300 290 310 286" stroke="#fff" stroke-opacity=".5" stroke-dasharray="1 2" fill="none"/>'
        '<path d="M322 300 C 318 292 320 286 326 285 L332 285 C 338 286 340 292 336 300Z" fill="url(#brass)"/><rect x="325" y="279" width="8" height="6" fill="url(#brass)"/></g>',
      );
    }
    s.write('<rect y="300" width="360" height="140" fill="url(#floor)"/>');
    for (var k = 0; k < 9; k++) {
      s.write(
        '<path d="M${-40 + k * 50} 440 Q ${-10 + k * 50} 330 ${60 + k * 42} 302" stroke="${k.isOdd ? '#000' : '#fff'}" stroke-opacity="${k.isOdd ? .1 : .06}" stroke-width="10" fill="none"/>',
      );
    }
    s.write('<rect y="300" width="360" height="14" fill="url(#ao2)"/>');
    if (!morning) {
      s.write(
        '<ellipse cx="60" cy="322" rx="30" ry="7" fill="#ffcf7a" opacity=".3" filter="url(#b4)"/>',
      );
    }
    s.write(_floorLight(c));
    if (!lotus) {
      s.write(
        '<g filter="url(#ds)"><path d="M262 312 L350 310 L360 334 L254 338Z" fill="#c9a26a"/>',
      );
      for (var k = 1; k < 12; k++) {
        s.write(
          '<path d="M${262 + k * 8} 312 L${f1(254 + k * 9.6)} 338" stroke="#8a6a3a" stroke-width=".8"/>',
        );
      }
      for (var k = 1; k < 5; k++) {
        final t = k / 5;
        s.write(
          '<path d="M${f1(262 - 8 * t)} ${f1(312 + 26 * t)} L${f1(350 + 10 * t)} ${f1(310 + 24 * t)}" stroke="#8a6a3a" stroke-width=".8"/>',
        );
      }
      s.write(
        '<path d="M262 312 L350 310 L360 334 L254 338Z" fill="none" stroke="#5a3414" stroke-width="3"/><path d="M256 338 V350 M358 334 V346 M264 312 V318 M348 310 V316" stroke="#5a3414" stroke-width="3.4"/></g>',
      );
    }
    s.write(
      _chappal(52, 320, '#6a4a2a', -6) + _chappal(61, 321, '#6a4a2a', 8),
    );
  } else {
    // Front porch abroad
    final tr = morning ? '#7a6a8a' : '#0d1434';
    s.write(
      '<g fill="$tr"><path d="M150 176 L196 130 L242 176Z"/><rect x="220" y="134" width="10" height="24"/>',
    );
    for (final t in const [
      [30, 160, 30],
      [66, 150, 26],
      [290, 150, 32],
      [336, 164, 26],
      [120, 166, 22],
    ]) {
      s.write('<circle cx="${t[0]}" cy="${t[1]}" r="${t[2]}"/>');
    }
    s.write('</g>');
    s.write('<rect y="152" width="360" height="150" fill="url(#wall)"/>');
    for (var y = 158; y < 300; y += 7) {
      s.write(
        '<path d="M0 $y H360" stroke="#000" stroke-opacity=".12"/><path d="M0 ${y + 1} H360" stroke="#fff" stroke-opacity=".12"/>',
      );
    }
    final trim = morning ? '#ffffff' : '#9aa0b4';
    s.write(
      '<rect y="140" width="360" height="14" fill="${morning ? '#ffffff' : '#8a90a6'}"/><rect y="154" width="360" height="4" fill="#000" opacity=".2"/>',
    );
    s.write(
      '<rect x="34" y="190" width="74" height="112" fill="$trim"/><rect x="40" y="198" width="50" height="104" fill="${morning ? '#8a1f2a' : '#4a1018'}"/><path d="M40 198 h50 v12 h-50z" fill="url(#glass)"/><rect x="94" y="198" width="10" height="104" fill="url(#glass)"/>',
    );
    for (final p in const [
      [216, 34],
      [256, 40],
    ]) {
      for (final x in const [45, 66]) {
        s.write(
          '<rect x="$x" y="${p[0]}" width="19" height="${p[1]}" fill="none" stroke="#000" stroke-opacity=".35"/><rect x="${x + 1}" y="${p[0] + 1}" width="17" height="${p[1] - 2}" fill="none" stroke="#fff" stroke-opacity=".12"/>',
        );
      }
    }
    s.write(
      '<circle cx="84" cy="254" r="2.6" fill="#e6c26a"/><rect x="82" y="258" width="4" height="8" rx="1" fill="#e6c26a"/>',
    );
    s.write(
      '<text x="65" y="186" text-anchor="middle" font-size="10" fill="#b8241c">ॐ</text>',
    );
    s.write(_toran(36, 106, 192, dec, 10));
    s.write(
      '<g><rect x="114" y="206" width="12" height="18" rx="2" fill="#2a2a2a"/><rect x="116" y="209" width="8" height="12" fill="${morning ? '#e8e4d6' : '#ffe7a0'}"/><path d="M112 206 h16 l-3 -5 h-10z" fill="#2a2a2a"/></g>',
    );
    if (!morning) {
      s.write(
        '<circle cx="120" cy="214" r="44" fill="url(#glow)" opacity=".85"/>',
      );
    }
    final shutter = morning ? '#33465e' : '#1a2234';
    s.write(
      '<rect x="226" y="196" width="18" height="70" fill="$shutter"/><rect x="336" y="196" width="18" height="70" fill="$shutter"/>',
    );
    for (var y = 200; y < 264; y += 5) {
      s.write(
        '<path d="M228 $y h14 M338 $y h14" stroke="#000" stroke-opacity=".3"/>',
      );
    }
    s.write(
      '<rect x="244" y="194" width="92" height="74" fill="$trim"/><rect x="250" y="200" width="80" height="62" fill="url(#glass)"/>',
    );
    s.write(
      '<path d="M250 200 h18 q -4 30 2 62 h-20z M330 200 h-18 q 4 30 -2 62 h20z" fill="${morning ? '#e6dcc4' : '#f6d8a0'}" opacity=".85"/><path d="M290 200 V262 M250 231 H330" stroke="$trim" stroke-width="3"/>',
    );
    s.write('<rect x="240" y="266" width="100" height="5" fill="$trim"/>');
    if (!morning) {
      s.write(
        '<ellipse cx="290" cy="240" rx="66" ry="40" fill="url(#glow)" opacity=".55"/>',
      );
    }
    final column = morning ? '#ffffff' : '#a0a6ba';
    final cap = morning ? '#f2f2f2' : '#8a90a6';
    for (final x in const [6, 342]) {
      s.write(
        '<rect x="$x" y="140" width="12" height="166" fill="$column"/><rect x="${x + 8}" y="140" width="4" height="166" fill="#000" opacity=".12"/><rect x="${x - 2}" y="140" width="16" height="5" fill="$cap"/><rect x="${x - 2}" y="298" width="16" height="8" fill="$cap"/>',
      );
    }
    s.write(
      '<g filter="url(#ds)"><rect x="112" y="276" width="34" height="26" fill="#6a4a30"/><path d="M112 289 H146" stroke="#3a2414" stroke-width="1.5"/>',
    );
    for (final p in const [
      (115, 286, '#2a2a2a'),
      (124, 286, '#2a2a2a'),
      (133, 286, '#e8e8e8'),
      (115, 299, '#9a3a2a'),
      (124, 299, '#9a3a2a'),
      (134, 299, '#3a5a9a'),
    ]) {
      s.write(
        '<path d="M${p.$1} ${p.$2} h8 q 2 0 2 -2 l-3 -3 h-5 z" fill="${p.$3}"/>',
      );
    }
    s.write('</g>');
    s.write('<rect y="300" width="360" height="140" fill="url(#floor)"/>');
    final pl = StringBuffer();
    for (var x0 = -420; x0 <= 780; x0 += 26) {
      final xt = 180 + (x0 - 180) * .4615;
      pl.write('M${f1(xt)} 300 L$x0 440 ');
    }
    s.write(
      '<path d="$pl" stroke="#2a1608" stroke-opacity=".45" stroke-width=".9"/><rect y="300" width="360" height="14" fill="url(#ao2)"/>',
    );
    s.write(
      '<path d="M40 306 H104 L112 324 H32Z" fill="#6a3a2a"/><path d="M42 308 H102 L108 322 H36Z" fill="none" stroke="#c89a5a" stroke-width="1"/><text x="72" y="319" text-anchor="middle" font-size="7.5" fill="#e8c88a" letter-spacing="1">WELCOME</text>',
    );
    if (!morning) {
      s.write(
        '<ellipse cx="72" cy="326" rx="40" ry="8" fill="#ffcf7a" opacity=".25" filter="url(#b4)"/>',
      );
    }
    s.write(_floorLight(c));
    if (!lotus) s.write(_pot(300, 312, 1, 'mari') + _pot(330, 312, .9, 'mari'));
  }
  return s.toString();
}

/// A small picture of a plant in a pot (or pond), for the setup cards.
String plantThumbSvg(String plant) {
  final lotus = plant == 'lotus';
  final s = StringBuffer(
    '<svg viewBox="100 ${lotus ? 200 : 150} 160 ${lotus ? 170 : 200}"><defs>${_plantDefs(plant, 0)}'
    '<linearGradient id="tp" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8a3c26"/><stop offset=".35" stop-color="#e0906a"/><stop offset="1" stop-color="#6a2a18"/></linearGradient>'
    '<linearGradient id="tw" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3a6fb0"/><stop offset="1" stop-color="#1d3a70"/></linearGradient></defs>',
  );
  if (lotus) {
    s.write(
      '<ellipse cx="180" cy="340" rx="78" ry="22" fill="#7a6650"/><ellipse cx="180" cy="337" rx="72" ry="18" fill="url(#tw)"/>',
    );
  }
  final p = drawPlant(plant, 24, baseY: lotus ? 334 : 300, blossoms: 3);
  s.write(p.svg.replaceFirst('class="sway"', ''));
  if (!lotus) {
    s.write(
      '<path d="M150 302 C 140 330 158 350 180 350 C 202 350 220 330 210 302Z" fill="url(#tp)"/><ellipse cx="180" cy="301" rx="32" ry="5" fill="#d9865e"/><ellipse cx="180" cy="301" rx="27" ry="3.5" fill="#3a2214"/>',
    );
  }
  s.write('</svg>');
  return s.toString();
}

/// Crops a full scene to a frame, e.g. for the home cards and widget.
String cropScene(String svg, String viewBox) => svg.replaceFirst(
  'viewBox="0 0 360 440"',
  'viewBox="$viewBox" preserveAspectRatio="xMidYMid slice"',
);
