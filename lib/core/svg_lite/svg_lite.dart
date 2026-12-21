/// A small SVG renderer for the app's own illustrations (Tulsi Angan).
///
/// It draws the subset those scenes are written in: `g`, `rect`, `circle`,
/// `ellipse`, `line`, `path` and `text`; linear and radial gradients in
/// object-bounding-box units; clip paths; blur and drop-shadow filters.
/// A few classes animate gently: `sway` (the plant, kept in its place
/// between the layers), and `flame`, `twinkle`, `twinkle2`, `ff`, `bird`,
/// `visitor` and `drop`, which are drawn on top of the scene. Watering is a
/// one-shot set (`lota`, `stream`, `drop`, `ripple`, `glint`), timed from
/// the moment the scene that holds them first shows.
///
/// The scene is compiled once into pictures, rasterized once per size, and
/// each animation frame only moves small pieces, so it stays cheap.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// ---------------------------------------------------------------- parsing

class SvgNode {
  final String tag;
  final Map<String, String> attrs;
  final List<SvgNode> children = [];
  String text = '';

  SvgNode(this.tag, this.attrs);

  String? operator [](String key) => attrs[key];
}

final _tagRe = RegExp(
  r'<(/?)([A-Za-z][\w:-]*)((?:\s+[\w:-]+\s*=\s*"[^"]*")*)\s*(/?)>',
);
final _attrRe = RegExp(r'([\w:-]+)\s*=\s*"([^"]*)"');

String _unescape(String s) => s
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

/// Parses the markup into a tree; returns the `svg` element.
SvgNode parseSvg(String source) {
  final root = SvgNode('#root', const {});
  final stack = <SvgNode>[root];
  var pos = 0;
  for (final m in _tagRe.allMatches(source)) {
    if (m.start > pos) {
      final text = source.substring(pos, m.start).trim();
      if (text.isNotEmpty) stack.last.text += _unescape(text);
    }
    pos = m.end;
    if (m.group(1) == '/') {
      if (stack.length > 1) stack.removeLast();
      continue;
    }
    final attrs = <String, String>{
      for (final a in _attrRe.allMatches(m.group(3) ?? ''))
        a.group(1)!: _unescape(a.group(2)!),
    };
    final node = SvgNode(m.group(2)!, attrs);
    stack.last.children.add(node);
    if (m.group(4) != '/') stack.add(node);
  }
  for (final n in root.children) {
    if (n.tag == 'svg') return n;
  }
  return root;
}

// ---------------------------------------------------------------- geometry

/// A 2-D affine transform [a c e; b d f].
@immutable
class Aff {
  final double a, b, c, d, e, f;

  const Aff(this.a, this.b, this.c, this.d, this.e, this.f);

  static const identity = Aff(1, 0, 0, 1, 0, 0);

  factory Aff.translate(double x, double y) => Aff(1, 0, 0, 1, x, y);

  factory Aff.scale(double x, double y) => Aff(x, 0, 0, y, 0, 0);

  factory Aff.rotate(double degrees) {
    final r = degrees * math.pi / 180;
    final cs = math.cos(r), sn = math.sin(r);
    return Aff(cs, sn, -sn, cs, 0, 0);
  }

  /// This transform after [o] (o is applied to points first).
  Aff mul(Aff o) => Aff(
    a * o.a + c * o.b,
    b * o.a + d * o.b,
    a * o.c + c * o.d,
    b * o.c + d * o.d,
    a * o.e + c * o.f + e,
    b * o.e + d * o.f + f,
  );

  Offset apply(Offset p) =>
      Offset(a * p.dx + c * p.dy + e, b * p.dx + d * p.dy + f);

  Rect applyRect(Rect r) {
    final pts = [
      apply(r.topLeft),
      apply(r.topRight),
      apply(r.bottomLeft),
      apply(r.bottomRight),
    ];
    var minX = pts[0].dx, maxX = pts[0].dx, minY = pts[0].dy, maxY = pts[0].dy;
    for (final p in pts) {
      minX = math.min(minX, p.dx);
      maxX = math.max(maxX, p.dx);
      minY = math.min(minY, p.dy);
      maxY = math.max(maxY, p.dy);
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  double get scale => math.sqrt((a * d - b * c).abs());

  bool get isIdentity =>
      a == 1 && b == 0 && c == 0 && d == 1 && e == 0 && f == 0;

  Float64List get storage => Float64List.fromList(
    [a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, e, f, 0, 1],
  );
}

final _numRe = RegExp(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?');
final _fnRe = RegExp(r'([a-zA-Z]+)\s*\(([^)]*)\)');

List<double> _nums(String s) =>
    [for (final m in _numRe.allMatches(s)) double.parse(m.group(0)!)];

Aff parseTransform(String? s) {
  if (s == null || s.trim().isEmpty) return Aff.identity;
  var m = Aff.identity;
  for (final fn in _fnRe.allMatches(s)) {
    final v = _nums(fn.group(2)!);
    switch (fn.group(1)) {
      case 'translate':
        if (v.isNotEmpty) {
          m = m.mul(Aff.translate(v[0], v.length > 1 ? v[1] : 0));
        }
      case 'scale':
        if (v.isNotEmpty) m = m.mul(Aff.scale(v[0], v.length > 1 ? v[1] : v[0]));
      case 'rotate':
        if (v.isEmpty) break;
        if (v.length >= 3) {
          m = m
              .mul(Aff.translate(v[1], v[2]))
              .mul(Aff.rotate(v[0]))
              .mul(Aff.translate(-v[1], -v[2]));
        } else {
          m = m.mul(Aff.rotate(v[0]));
        }
      case 'matrix':
        if (v.length == 6) m = m.mul(Aff(v[0], v[1], v[2], v[3], v[4], v[5]));
    }
  }
  return m;
}

final _pathTokRe = RegExp(
  r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
);

bool _isCmd(String t) {
  final c = t.codeUnitAt(0);
  return (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
}

/// Parses SVG path data (M L H V C S Q T A Z, absolute and relative).
Path parsePathData(String d) {
  final toks = [for (final m in _pathTokRe.allMatches(d)) m.group(0)!];
  final path = Path();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  var cx = 0.0, cy = 0.0; // last control point
  var prev = '';
  double n() => double.parse(toks[i++]);
  bool hasNum() => i < toks.length && !_isCmd(toks[i]);

  while (i < toks.length) {
    if (_isCmd(toks[i])) {
      cmd = toks[i++];
      if (cmd == 'Z' || cmd == 'z') {
        path.close();
        x = sx;
        y = sy;
        prev = 'Z';
        continue;
      }
    }
    if (!hasNum()) {
      if (i < toks.length && !_isCmd(toks[i])) i++;
      if (i >= toks.length) break;
      continue;
    }
    final rel = cmd.toLowerCase() == cmd;
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L';
        prev = 'M';
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
        prev = 'L';
      case 'H':
        x = ox + n();
        path.lineTo(x, y);
        prev = 'H';
      case 'V':
        y = oy + n();
        path.lineTo(x, y);
        prev = 'V';
      case 'C': {
        final x1 = ox + n(), y1 = oy + n();
        cx = ox + n();
        cy = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, cx, cy, x, y);
        prev = 'C';
      }
      case 'S': {
        final x1 = (prev == 'C' || prev == 'S') ? 2 * x - cx : x;
        final y1 = (prev == 'C' || prev == 'S') ? 2 * y - cy : y;
        cx = ox + n();
        cy = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, cx, cy, x, y);
        prev = 'S';
      }
      case 'Q':
        cx = ox + n();
        cy = oy + n();
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(cx, cy, x, y);
        prev = 'Q';
      case 'T':
        if (prev == 'Q' || prev == 'T') {
          cx = 2 * x - cx;
          cy = 2 * y - cy;
        } else {
          cx = x;
          cy = y;
        }
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(cx, cy, x, y);
        prev = 'T';
      case 'A': {
        final rx = n().abs(), ry = n().abs(), rot = n();
        final large = n() != 0, sweep = n() != 0;
        x = ox + n();
        y = oy + n();
        if (rx == 0 || ry == 0) {
          path.lineTo(x, y);
        } else {
          path.arcToPoint(
            Offset(x, y),
            radius: Radius.elliptical(rx, ry),
            rotation: rot,
            largeArc: large,
            clockwise: sweep,
          );
        }
        prev = 'A';
      }
      default:
        i++;
    }
  }
  return path;
}

Color? _hex(String v) {
  var s = v.trim();
  if (s == 'white') return const Color(0xFFFFFFFF);
  if (s == 'black') return const Color(0xFF000000);
  if (!s.startsWith('#')) return null;
  s = s.substring(1);
  if (s.length == 3) s = s.split('').map((c) => '$c$c').join();
  if (s.length != 6) return null;
  final value = int.tryParse(s, radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}

double _num(String? v, [double fallback = 0]) {
  if (v == null) return fallback;
  final m = _numRe.firstMatch(v);
  return m == null ? fallback : double.parse(m.group(0)!);
}

String? _urlId(String? v) {
  if (v == null) return null;
  final m = RegExp(r'url\(#([^)]+)\)').firstMatch(v);
  return m?.group(1);
}

// ---------------------------------------------------------------- style

class _Style {
  String? fill = '#000';
  String? stroke;
  double strokeWidth = 1;
  double fillOpacity = 1;
  double strokeOpacity = 1;
  List<double>? dash;
  StrokeCap cap = StrokeCap.butt;
  StrokeJoin join = StrokeJoin.miter;
  bool evenOdd = false;
  double fontSize = 16;
  String anchor = 'start';
  FontWeight weight = FontWeight.normal;
  double letterSpacing = 0;

  _Style();

  _Style inherit(Map<String, String> a) {
    final s = _Style()
      ..fill = fill
      ..stroke = stroke
      ..strokeWidth = strokeWidth
      ..fillOpacity = fillOpacity
      ..strokeOpacity = strokeOpacity
      ..dash = dash
      ..cap = cap
      ..join = join
      ..evenOdd = evenOdd
      ..fontSize = fontSize
      ..anchor = anchor
      ..weight = weight
      ..letterSpacing = letterSpacing;
    if (a['fill'] case final v?) s.fill = v == 'none' ? null : v;
    if (a['stroke'] case final v?) s.stroke = v == 'none' ? null : v;
    if (a['stroke-width'] case final v?) s.strokeWidth = _num(v, 1);
    if (a['fill-opacity'] case final v?) s.fillOpacity = _num(v, 1);
    if (a['stroke-opacity'] case final v?) s.strokeOpacity = _num(v, 1);
    if (a['stroke-dasharray'] case final v?) {
      final d = _nums(v);
      s.dash = d.isEmpty || d.every((e) => e == 0) ? null : d;
    }
    if (a['stroke-linecap'] case final v?) {
      s.cap = v == 'round'
          ? StrokeCap.round
          : v == 'square'
          ? StrokeCap.square
          : StrokeCap.butt;
    }
    if (a['stroke-linejoin'] case final v?) {
      s.join = v == 'round'
          ? StrokeJoin.round
          : v == 'bevel'
          ? StrokeJoin.bevel
          : StrokeJoin.miter;
    }
    if (a['fill-rule'] case final v?) s.evenOdd = v == 'evenodd';
    if (a['font-size'] case final v?) s.fontSize = _num(v, 16);
    if (a['text-anchor'] case final v?) s.anchor = v;
    if (a['font-weight'] case final v?) {
      s.weight = (v == 'bold' || _num(v, 400) >= 600)
          ? FontWeight.w700
          : FontWeight.normal;
    }
    if (a['letter-spacing'] case final v?) s.letterSpacing = _num(v);
    return s;
  }
}

// ---------------------------------------------------------------- compile

const _overlayKinds = {
  'flame',
  'twinkle',
  'twinkle2',
  'ff',
  'bird',
  'visitor',
  'drop',
  'lota',
  'stream',
  'ripple',
  'glint',
};

/// The watering pieces: drawn only while their one-shot runs.
const _wateringKinds = {'drop', 'lota', 'stream', 'ripple', 'glint'};

/// How long the watering runs, in seconds.
const wateringSeconds = 3.2;

String? _animKind(SvgNode n) {
  final cls = n['class'];
  if (cls == null) return null;
  for (final c in cls.split(RegExp(r'\s+'))) {
    if (c == 'sway' || _overlayKinds.contains(c)) return c;
  }
  return null;
}

double _delay(SvgNode n) {
  final style = n['style'];
  if (style == null) return 0;
  final m = RegExp(r'animation-delay\s*:\s*([-\d.]+)s').firstMatch(style);
  return m == null ? 0 : double.parse(m.group(1)!);
}

class _Overlay {
  final ui.Picture picture;
  final Rect bounds;
  final String kind;
  final double delay;

  _Overlay(this.picture, this.bounds, this.kind, this.delay);
}

class _Sway {
  final ui.Picture picture;
  final Rect bounds;

  _Sway(this.picture, this.bounds);
}

/// A compiled scene: static layers with swaying pieces between them, and
/// small animated pieces drawn on top. All pictures are in viewBox space.
class SvgScene {
  final Rect viewBox;
  final bool slice;
  final List<ui.Picture> layers;
  final List<_Sway> sways;
  final List<_Overlay> overlays;

  SvgScene._(this.viewBox, this.slice, this.layers, this.sways, this.overlays);

  bool get isAnimated => sways.isNotEmpty || overlays.isNotEmpty;

  /// Whether a one-shot animation (watering drops) is part of the scene.
  bool get hasDrops => overlays.any((o) => _wateringKinds.contains(o.kind));

  factory SvgScene.compile(String source) => _Compiler(parseSvg(source)).run();

  /// viewBox to a box of [size].
  Aff viewTransform(Size size) {
    final vb = viewBox;
    if (vb.width <= 0 || vb.height <= 0) return Aff.identity;
    final sx = size.width / vb.width, sy = size.height / vb.height;
    final s = slice ? math.max(sx, sy) : math.min(sx, sy);
    final tx = (size.width - vb.width * s) / 2 - vb.left * s;
    final ty = (size.height - vb.height * s) / 2 - vb.top * s;
    return Aff(s, 0, 0, s, tx, ty);
  }

  void dispose() {
    for (final p in layers) {
      p.dispose();
    }
    for (final s in sways) {
      s.picture.dispose();
    }
    for (final o in overlays) {
      o.picture.dispose();
    }
  }
}

class _Compiler {
  final SvgNode root;
  final Map<String, SvgNode> defs = {};

  final List<ui.Picture> layers = [];
  final List<_Sway> sways = [];
  final List<_Overlay> overlays = [];

  late ui.PictureRecorder _rec;
  late Canvas _canvas;
  int _layerDepth = 0;

  _Compiler(this.root);

  SvgScene run() {
    _collect(root);
    final vb = _nums(root['viewBox'] ?? '');
    final viewBox = vb.length == 4
        ? Rect.fromLTWH(vb[0], vb[1], vb[2], vb[3])
        : Rect.fromLTWH(
            0,
            0,
            _num(root['width'], 100),
            _num(root['height'], 100),
          );
    final slice = (root['preserveAspectRatio'] ?? '').contains('slice');
    _begin();
    final style = _Style().inherit(root.attrs);
    for (final c in root.children) {
      _walk(c, _canvas, Aff.identity, Aff.identity, style);
    }
    layers.add(_rec.endRecording());
    return SvgScene._(viewBox, slice, layers, sways, overlays);
  }

  void _collect(SvgNode n) {
    final id = n['id'];
    if (id != null) defs[id] = n;
    for (final c in n.children) {
      _collect(c);
    }
  }

  void _begin() {
    _rec = ui.PictureRecorder();
    _canvas = Canvas(_rec);
  }

  static const _skipTags = {
    'defs',
    'linearGradient',
    'radialGradient',
    'clipPath',
    'filter',
    'stop',
    'title',
    'desc',
    'style',
  };

  /// [rel] maps this node's parent space to [canvas]'s current space;
  /// [abs] maps it to viewBox space.
  void _walk(SvgNode n, Canvas canvas, Aff rel, Aff abs, _Style parent) {
    if (_skipTags.contains(n.tag)) return;
    if (n['display'] == 'none' || n['visibility'] == 'hidden') return;

    final kind = _layerDepth == 0 ? _animKind(n) : null;
    if (kind != null) {
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      final saved = _layerDepth;
      _drawNode(n, c, abs, abs, parent);
      _layerDepth = saved;
      final picture = rec.endRecording();
      final bounds = _bounds(n, abs);
      if (kind == 'sway') {
        layers.add(_rec.endRecording());
        sways.add(_Sway(picture, bounds));
        _begin();
      } else {
        overlays.add(_Overlay(picture, bounds, kind, _delay(n)));
      }
      return;
    }
    _drawNode(n, canvas, rel, abs, parent);
  }

  void _drawNode(SvgNode n, Canvas canvas, Aff rel, Aff abs, _Style parent) {
    final own = parseTransform(n['transform']);
    final rel2 = rel.mul(own), abs2 = abs.mul(own);
    final style = parent.inherit(n.attrs);
    final opacity = _num(n['opacity'], 1).clamp(0.0, 1.0);
    if (opacity <= 0) return;
    final filter = _filterOf(n['filter']);
    if (filter == _Filter.skip) return;
    final clipId = _urlId(n['clip-path']);

    if (n.tag == 'g' || n.tag == 'svg' || n.tag == 'a') {
      final layered = opacity < 1 || clipId != null || filter != null;
      if (!layered) {
        // Groups without a layer of their own never change the canvas
        // state, so after a swaying child closes the shared layer the
        // remaining children can simply move to the new one.
        final shared = identical(canvas, _canvas);
        for (final c in n.children) {
          _walk(c, shared ? _canvas : canvas, rel2, abs2, style);
        }
        return;
      }
      canvas.save();
      canvas.transform(rel2.storage);
      if (clipId != null) {
        final clip = _clipPath(clipId);
        if (clip != null) canvas.clipPath(clip);
      }
      _layerDepth++;
      if (filter is _Shadow) {
        _shadowLayer(canvas, filter, abs2.scale, () {
          for (final c in n.children) {
            _walk(c, canvas, Aff.identity, abs2, style);
          }
        });
      }
      final layerPaint = Paint()
        ..color = Color.fromRGBO(0, 0, 0, opacity);
      if (filter is _Blur) {
        final sigma = filter.sigma * abs2.scale;
        layerPaint.imageFilter = ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
        );
      }
      if (opacity < 1 || filter is _Blur) {
        canvas.saveLayer(null, layerPaint);
      }
      for (final c in n.children) {
        _walk(c, canvas, Aff.identity, abs2, style);
      }
      if (opacity < 1 || filter is _Blur) canvas.restore();
      _layerDepth--;
      canvas.restore();
      return;
    }

    canvas.save();
    canvas.transform(rel2.storage);
    if (clipId != null) {
      final clip = _clipPath(clipId);
      if (clip != null) canvas.clipPath(clip);
    }
    if (n.tag == 'text') {
      if (filter is _Shadow) {
        _shadowLayer(canvas, filter, abs2.scale, () {
          _text(canvas, n, style, opacity);
        });
      }
      _text(canvas, n, style, opacity);
    } else {
      final path = _shape(n);
      if (path != null) {
        if (filter is _Shadow) {
          _shadowLayer(canvas, filter, abs2.scale, () {
            _paintShape(canvas, path, style, opacity, null);
          });
        }
        _paintShape(
          canvas,
          path,
          style,
          opacity,
          filter is _Blur ? filter.sigma : null,
        );
      }
    }
    canvas.restore();
  }

  void _shadowLayer(
    Canvas canvas,
    _Shadow s,
    double scale,
    VoidCallback draw,
  ) {
    canvas.save();
    canvas.translate(s.dx, s.dy);
    final sigma = s.sigma * scale;
    canvas.saveLayer(
      null,
      Paint()
        ..colorFilter = ColorFilter.mode(
          Color.fromRGBO(0, 0, 0, s.opacity),
          BlendMode.srcIn,
        )
        ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    );
    draw();
    canvas.restore();
    canvas.restore();
  }

  Path? _shape(SvgNode n) {
    switch (n.tag) {
      case 'rect': {
        final x = _num(n['x']), y = _num(n['y']);
        final w = _num(n['width']), h = _num(n['height']);
        if (w <= 0 || h <= 0) return null;
        final rx = _num(n['rx'], _num(n['ry']));
        final ry = _num(n['ry'], rx);
        final r = Rect.fromLTWH(x, y, w, h);
        return Path()
          ..addRRect(
            rx > 0
                ? RRect.fromRectXY(r, math.min(rx, w / 2), math.min(ry, h / 2))
                : RRect.fromRectXY(r, 0, 0),
          );
      }
      case 'circle': {
        final r = _num(n['r']);
        if (r <= 0) return null;
        return Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(_num(n['cx']), _num(n['cy'])),
              radius: r,
            ),
          );
      }
      case 'ellipse': {
        final rx = _num(n['rx']), ry = _num(n['ry']);
        if (rx <= 0 || ry <= 0) return null;
        return Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset(_num(n['cx']), _num(n['cy'])),
              width: rx * 2,
              height: ry * 2,
            ),
          );
      }
      case 'line':
        return Path()
          ..moveTo(_num(n['x1']), _num(n['y1']))
          ..lineTo(_num(n['x2']), _num(n['y2']));
      case 'path': {
        final d = n['d'];
        return d == null || d.isEmpty ? null : parsePathData(d);
      }
      case 'polyline':
      case 'polygon': {
        final v = _nums(n['points'] ?? '');
        if (v.length < 4) return null;
        final p = Path()..moveTo(v[0], v[1]);
        for (var i = 2; i + 1 < v.length; i += 2) {
          p.lineTo(v[i], v[i + 1]);
        }
        if (n.tag == 'polygon') p.close();
        return p;
      }
    }
    return null;
  }

  void _paintShape(
    Canvas canvas,
    Path path,
    _Style st,
    double opacity,
    double? blur,
  ) {
    final box = path.getBounds();
    final fill = st.fill;
    if (fill != null && fill != 'none') {
      path.fillType = st.evenOdd ? PathFillType.evenOdd : PathFillType.nonZero;
      final paint = _paintFor(fill, box, opacity * st.fillOpacity)
        ..style = PaintingStyle.fill;
      if (blur != null && blur > 0) {
        paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      }
      canvas.drawPath(path, paint);
    }
    final stroke = st.stroke;
    if (stroke != null && stroke != 'none' && st.strokeWidth > 0) {
      final paint = _paintFor(stroke, box, opacity * st.strokeOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = st.strokeWidth
        ..strokeCap = st.cap
        ..strokeJoin = st.join;
      if (blur != null && blur > 0) {
        paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      }
      final dash = st.dash;
      canvas.drawPath(dash == null ? path : _dashed(path, dash), paint);
    }
  }

  Paint _paintFor(String value, Rect box, double alpha) {
    final paint = Paint()..isAntiAlias = true;
    final id = _urlId(value);
    if (id != null) {
      final shader = _shader(id, box);
      if (shader != null) {
        paint
          ..shader = shader
          ..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0.0, 1.0));
        return paint;
      }
      paint.color = const Color(0x00000000);
      return paint;
    }
    final c = _hex(value) ?? const Color(0xFF000000);
    paint.color = c.withValues(alpha: (c.a * alpha).clamp(0.0, 1.0));
    return paint;
  }

  ui.Shader? _shader(String id, Rect box) {
    final g = defs[id];
    if (g == null) return null;
    final colors = <Color>[];
    final stops = <double>[];
    for (final s in g.children) {
      if (s.tag != 'stop') continue;
      final c = _hex(s['stop-color'] ?? '#000') ?? const Color(0xFF000000);
      final op = _num(s['stop-opacity'], 1);
      colors.add(c.withValues(alpha: (c.a * op).clamp(0.0, 1.0)));
      final off = s['offset'] ?? '0';
      var v = _num(off);
      if (off.contains('%')) v /= 100;
      stops.add(v.clamp(0.0, 1.0));
    }
    if (colors.isEmpty) return null;
    if (colors.length == 1) {
      colors.add(colors.first);
      stops.add(1);
    }
    final w = math.max(box.width, 0.001), h = math.max(box.height, 0.001);
    final m = Float64List.fromList(
      [w, 0, 0, 0, 0, h, 0, 0, 0, 0, 1, 0, box.left, box.top, 0, 1],
    );
    if (g.tag == 'linearGradient') {
      return ui.Gradient.linear(
        Offset(_num(g['x1'], 0), _num(g['y1'], 0)),
        Offset(_num(g['x2'], 1), _num(g['y2'], 0)),
        colors,
        stops,
        TileMode.clamp,
        m,
      );
    }
    if (g.tag == 'radialGradient') {
      return ui.Gradient.radial(
        Offset(_num(g['cx'], .5), _num(g['cy'], .5)),
        _num(g['r'], .5),
        colors,
        stops,
        TileMode.clamp,
        m,
      );
    }
    return null;
  }

  Path? _clipPath(String id) {
    final node = defs[id];
    if (node == null) return null;
    Path? result;
    for (final c in node.children) {
      final p = _shape(c);
      if (p == null) continue;
      final t = parseTransform(c['transform']);
      final shaped = t.isIdentity ? p : p.transform(t.storage);
      if (c['clip-rule'] == 'evenodd' || c['fill-rule'] == 'evenodd') {
        shaped.fillType = PathFillType.evenOdd;
      }
      result = result == null
          ? shaped
          : Path.combine(PathOperation.union, result, shaped);
    }
    return result;
  }

  Object? _filterOf(String? attr) {
    final id = _urlId(attr);
    if (id == null) return null;
    final f = defs[id];
    if (f == null) return null;
    final tags = f.children.map((c) => c.tag).toSet();
    if (tags.contains('feDisplacementMap')) return null; // powder: draw plain
    if (tags.contains('feTurbulence')) return _Filter.skip; // noise texture
    for (final c in f.children) {
      if (c.tag == 'feGaussianBlur') return _Blur(_num(c['stdDeviation'], 2));
      if (c.tag == 'feDropShadow') {
        return _Shadow(
          _num(c['dx']),
          _num(c['dy'], 2),
          _num(c['stdDeviation'], 2),
          _num(c['flood-opacity'], .5),
        );
      }
    }
    return null;
  }

  void _text(Canvas canvas, SvgNode n, _Style st, double opacity) {
    final text = n.text;
    if (text.isEmpty) return;
    final fill = _hex(st.fill ?? '#000') ?? const Color(0xFF000000);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: st.fontSize,
          color: fill.withValues(
            alpha: (fill.a * opacity * st.fillOpacity).clamp(0.0, 1.0),
          ),
          fontWeight: st.weight,
          letterSpacing: st.letterSpacing,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final x = _num(n['x']), y = _num(n['y']);
    final dx = switch (st.anchor) {
      'middle' => tp.width / 2,
      'end' => tp.width,
      _ => 0.0,
    };
    final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, Offset(x - dx, y - baseline));
    tp.dispose();
  }

  /// Bounds of [n] in viewBox space, given its parent's transform [abs].
  Rect _bounds(SvgNode n, Aff abs) {
    final m = abs.mul(parseTransform(n['transform']));
    if (n.tag == 'g') {
      Rect? r;
      for (final c in n.children) {
        if (_skipTags.contains(c.tag)) continue;
        final b = _bounds(c, m);
        if (b.isEmpty && b.width == 0 && b.height == 0) continue;
        r = r == null ? b : r.expandToInclude(b);
      }
      return r ?? Rect.zero;
    }
    if (n.tag == 'text') {
      final size = _num(n['font-size'], 16);
      final x = _num(n['x']), y = _num(n['y']);
      final w = size * math.max(1, n.text.runes.length) * .6;
      final left = switch (n['text-anchor']) {
        'middle' => x - w / 2,
        'end' => x - w,
        _ => x,
      };
      return m.applyRect(Rect.fromLTWH(left, y - size, w, size * 1.2));
    }
    final p = _shape(n);
    if (p == null) return Rect.zero;
    return m.applyRect(p.getBounds());
  }

  static Path _dashed(Path source, List<double> pattern) {
    final intervals = pattern.length.isOdd ? [...pattern, ...pattern] : pattern;
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var dist = 0.0;
      var i = 0;
      var draw = true;
      while (dist < metric.length) {
        final len = math.max(0.01, intervals[i % intervals.length]);
        if (draw) {
          out.addPath(
            metric.extractPath(dist, math.min(dist + len, metric.length)),
            Offset.zero,
          );
        }
        dist += len;
        draw = !draw;
        i++;
      }
    }
    return out;
  }
}

enum _Filter { skip }

class _Blur {
  final double sigma;
  const _Blur(this.sigma);
}

class _Shadow {
  final double dx, dy, sigma, opacity;
  const _Shadow(this.dx, this.dy, this.sigma, this.opacity);
}

// ---------------------------------------------------------------- drawing

double _wave(double t, double period) =>
    0.5 - 0.5 * math.cos(2 * math.pi * ((t % period) / period));

/// Draws [scene] at time [t] (seconds) into a box of [size].
class _Raster {
  Size? size;
  double? dpr;
  List<ui.Image?> layers = [];
  List<(ui.Image, Rect)?> sways = [];

  void dispose() {
    for (final i in layers) {
      i?.dispose();
    }
    for (final s in sways) {
      s?.$1.dispose();
    }
    layers = [];
    sways = [];
    size = null;
  }

  void ensure(SvgScene scene, Size s, double ratio, Aff view) {
    if (size == s && dpr == ratio && layers.length == scene.layers.length) {
      return;
    }
    dispose();
    size = s;
    dpr = ratio;
    final w = (s.width * ratio).ceil(), h = (s.height * ratio).ceil();
    for (final layer in scene.layers) {
      layers.add(_tryImage(w, h, (c) {
        c.scale(ratio);
        c.transform(view.storage);
        c.drawPicture(layer);
      }));
    }
    for (final sway in scene.sways) {
      final dr = view.applyRect(sway.bounds).inflate(3);
      final iw = (dr.width * ratio).ceil(), ih = (dr.height * ratio).ceil();
      final img = _tryImage(iw, ih, (c) {
        c.scale(ratio);
        c.translate(-dr.left, -dr.top);
        c.transform(view.storage);
        c.drawPicture(sway.picture);
      });
      sways.add(img == null ? null : (img, dr));
    }
  }

  static ui.Image? _tryImage(int w, int h, void Function(Canvas) draw) {
    if (w <= 0 || h <= 0 || w > 8192 || h > 8192) return null;
    try {
      final rec = ui.PictureRecorder();
      draw(Canvas(rec));
      final pic = rec.endRecording();
      final img = pic.toImageSync(w, h);
      pic.dispose();
      return img;
    } catch (_) {
      return null;
    }
  }
}

void _paintScene(
  Canvas canvas,
  Size size,
  SvgScene scene,
  double t, {
  _Raster? raster,
  double dpr = 1,
  double? dropsAge,
}) {
  final view = scene.viewTransform(size);
  raster?.ensure(scene, size, dpr, view);
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  final imagePaint = Paint()..filterQuality = FilterQuality.medium;

  for (var i = 0; i < scene.layers.length; i++) {
    final img = raster != null && i < raster.layers.length
        ? raster.layers[i]
        : null;
    if (img != null) {
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        Offset.zero & size,
        imagePaint,
      );
    } else {
      canvas.save();
      canvas.transform(view.storage);
      canvas.drawPicture(scene.layers[i]);
      canvas.restore();
    }
    if (i < scene.sways.length) {
      final sway = scene.sways[i];
      final angle = 1.4 * _wave(t, 6) * math.pi / 180;
      final pivot = view.apply(Offset(sway.bounds.center.dx, sway.bounds.bottom));
      canvas.save();
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(angle);
      canvas.translate(-pivot.dx, -pivot.dy);
      final cached = raster != null && i < raster.sways.length
          ? raster.sways[i]
          : null;
      if (cached != null) {
        final (img, dr) = cached;
        canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          dr,
          imagePaint,
        );
      } else {
        canvas.transform(view.storage);
        canvas.drawPicture(sway.picture);
      }
      canvas.restore();
    }
  }

  canvas.save();
  canvas.transform(view.storage);
  for (final o in scene.overlays) {
    final tt = t - o.delay;
    final b = o.bounds;
    var dx = 0.0, dy = 0.0, sx = 1.0, sy = 1.0, rot = 0.0, alpha = 1.0;
    var pivot = b.center;
    switch (o.kind) {
      case 'flame': {
        final p = (math.max(0.0, tt) % 1.4) / 1.4;
        pivot = Offset(b.center.dx, b.bottom);
        final k = math.sin(p * 2 * math.pi);
        sx = 1 - 0.05 * k;
        sy = 1 + 0.07 * k;
        rot = 2 * math.sin(p * 4 * math.pi) * math.pi / 180;
      }
      case 'twinkle':
        alpha = 1 - 0.75 * _wave(math.max(0.0, tt), 3);
      case 'twinkle2':
        alpha = 1 - 0.3 * _wave(math.max(0.0, tt), 4);
      case 'ff': {
        final k = _wave(math.max(0.0, tt), 5);
        dx = 6 * k;
        dy = -10 * k;
        alpha = 0.2 + 0.8 * k;
      }
      case 'bird': {
        final p = (t % 14) / 14;
        dx = -40 + 160 * p;
        dy = 6 - 20 * p;
      }
      case 'visitor':
        dy = -4 * _wave(t, 2.4);
      // Watering: the lota tips in, pours a stream onto the plant, drops
      // and ripples follow, and the leaves glisten after.
      case 'lota': {
        final age = dropsAge ?? 99;
        if (age < 0 || age > wateringSeconds) continue;
        alpha = math.min(1.0, age / .25) *
            math.min(1.0, (wateringSeconds - age) / .4);
        final tilt = math.min(1.0, math.max(0.0, (age - .15) / .45)) *
            math.min(1.0, math.max(0.0, (2.75 - age) / .35));
        rot = -42 * tilt * math.pi / 180;
        dy = -6 * (1 - tilt);
      }
      case 'stream': {
        final age = dropsAge ?? 99;
        if (age < .55 || age > 2.5) continue;
        alpha = math.min(1.0, (age - .55) / .15) *
            math.min(1.0, (2.5 - age) / .25);
        pivot = Offset(b.center.dx, b.top);
        sx = 1 + 0.12 * math.sin(age * 22);
      }
      case 'drop': {
        final age = (dropsAge ?? 99) - .6 - o.delay;
        if (age < 0 || age > 1.9) continue;
        final p = (age % .7) / .7;
        dy = -34 * (1 - p) + 6 * p;
        dx = (o.delay * 37 % 1 - .5) * 10 * p;
        alpha = (p < .2 ? p / .2 : (1 - p) / .8) *
            math.min(1.0, (1.9 - age) / .3);
      }
      case 'ripple': {
        final age = (dropsAge ?? 99) - .8 - o.delay;
        if (age < 0 || age > 2.0) continue;
        final p = (age % 1.0) / 1.0;
        sx = sy = .35 + 1.1 * p;
        alpha = (1 - p) * math.min(1.0, (2.0 - age) / .3);
      }
      case 'glint': {
        final age = (dropsAge ?? 99) - 1.4 - o.delay;
        if (age < 0 || age > wateringSeconds + 1.6) continue;
        alpha = _wave(age, 1.2) * math.min(1.0, (wateringSeconds + 1.6 - age) / .6);
        sx = sy = .6 + .6 * alpha;
      }
    }
    if (alpha <= 0.01) continue;
    canvas.save();
    canvas.translate(dx, dy);
    if (sx != 1 || sy != 1 || rot != 0) {
      canvas.translate(pivot.dx, pivot.dy);
      if (rot != 0) canvas.rotate(rot);
      canvas.scale(sx, sy);
      canvas.translate(-pivot.dx, -pivot.dy);
    }
    if (alpha < 0.99) {
      canvas.saveLayer(
        b.inflate(8),
        Paint()..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0.0, 1.0)),
      );
      canvas.drawPicture(o.picture);
      canvas.restore();
    } else {
      canvas.drawPicture(o.picture);
    }
    canvas.restore();
  }
  canvas.restore();
  canvas.restore();
}

/// Renders [source] to an image of [size] logical pixels (no animation).
Future<ui.Image> rasterizeSvg(
  String source,
  Size size, {
  double pixelRatio = 2,
}) async {
  final scene = SvgScene.compile(source);
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)..scale(pixelRatio);
  _paintScene(canvas, size, scene, 0);
  final pic = rec.endRecording();
  final img = await pic.toImage(
    (size.width * pixelRatio).ceil(),
    (size.height * pixelRatio).ceil(),
  );
  pic.dispose();
  scene.dispose();
  return img;
}

// ---------------------------------------------------------------- widget

/// Shows an SVG string; animates its classes when [animate] is true and
/// the system allows animations.
class SvgLiteView extends StatefulWidget {
  final String svg;
  final bool animate;
  final String? semanticLabel;

  const SvgLiteView({
    super.key,
    required this.svg,
    this.animate = true,
    this.semanticLabel,
  });

  @override
  State<SvgLiteView> createState() => _SvgLiteViewState();
}

class _SvgLiteViewState extends State<SvgLiteView>
    with TickerProviderStateMixin {
  SvgScene? _scene;
  final _raster = _Raster();
  Ticker? _ticker;
  final ValueNotifier<double> _time = ValueNotifier(0);
  Duration _sceneStart = Duration.zero;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _compile();
  }

  void _compile() {
    _raster.dispose();
    _scene?.dispose();
    try {
      _scene = SvgScene.compile(widget.svg);
    } catch (error) {
      debugPrint('[SVG] could not draw scene: $error');
      _scene = null;
    }
    _sceneStart = _elapsed;
  }

  @override
  void didUpdateWidget(SvgLiteView old) {
    super.didUpdateWidget(old);
    if (old.svg != widget.svg) _compile();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  void _syncTicker() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final want = widget.animate && !reduce && (_scene?.isAnimated ?? false);
    if (want && _ticker == null) {
      _ticker = createTicker((elapsed) {
        _elapsed = elapsed;
        _time.value = elapsed.inMicroseconds / 1e6;
      })..start();
    } else if (!want && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _raster.dispose();
    _scene?.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncTicker();
    final scene = _scene;
    if (scene == null) return const SizedBox.shrink();
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SvgPainter(
            scene,
            _raster,
            _time,
            dpr,
            () => _sceneStart.inMicroseconds / 1e6,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _SvgPainter extends CustomPainter {
  final SvgScene scene;
  final _Raster raster;
  final ValueNotifier<double> time;
  final double dpr;
  final double Function() sceneStart;

  _SvgPainter(this.scene, this.raster, this.time, this.dpr, this.sceneStart)
    : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = time.value;
    _paintScene(
      canvas,
      size,
      scene,
      t,
      raster: raster,
      dpr: dpr,
      dropsAge: t - sceneStart(),
    );
  }

  @override
  bool shouldRepaint(_SvgPainter old) =>
      old.scene != scene || old.dpr != dpr;
}
