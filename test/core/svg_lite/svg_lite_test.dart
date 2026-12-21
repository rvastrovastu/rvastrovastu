import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rv_astro_vastu/core/svg_lite/svg_lite.dart';
import 'package:rv_astro_vastu/features/angan/domain/angan.dart';
import 'package:rv_astro_vastu/features/angan/presentation/scene/angan_scene.dart';

AnganSceneInput _input({
  String plant = 'tulsi',
  String home = 'house',
  int growth = 30,
  bool morning = false,
  Set<String> decor = const {},
  String? visitor,
  bool done = false,
  int tithi = 12,
}) => AnganSceneInput(
  plant: plant,
  home: home,
  growth: growth,
  blossoms: 10,
  morning: morning,
  watered: true,
  diyaLit: true,
  purnaToday: done,
  droop: false,
  drops: true,
  tithi: tithi,
  phase: (tithi - .5) / 30,
  nakshatra: 3,
  nakshatraLabel: 'Rohini',
  luckyColour: LuckyColour.green.hex,
  luckyIsWhite: false,
  festival: festivalOf(tithi - 1),
  decor: decor,
  visitor: visitor,
);

void main() {
  group('path data', () {
    test('absolute and relative commands', () {
      final p = parsePathData('M10 10 L20 10 l0 10 H10 v-10Z');
      expect(p.getBounds(), const Rect.fromLTRB(10, 10, 20, 20));
    });

    test('curves, smooth curves and arcs stay where they are drawn', () {
      final p = parsePathData(
        'M0 0 C 10 -10 20 -10 30 0 S 50 10 60 0 Q 70 -10 80 0 T 100 0 A 10 10 0 0 1 120 0',
      );
      final b = p.getBounds();
      expect(b.left, closeTo(0, .01));
      expect(b.right, closeTo(120, .01));
      expect(b.top, lessThan(-4));
    });

    test('numbers written together still split', () {
      final p = parsePathData('M.5.5L-1-1');
      expect(p.getBounds().left, closeTo(-1, .01));
    });
  });

  test('transforms combine in order', () {
    final m = parseTransform('translate(10 20) rotate(90) scale(2)');
    final pt = m.apply(const Offset(1, 0));
    expect(pt.dx, closeTo(10, 1e-6));
    expect(pt.dy, closeTo(22, 1e-6));
    final r = parseTransform('rotate(180 5 5)').apply(Offset.zero);
    expect(r.dx, closeTo(10, 1e-6));
    expect(r.dy, closeTo(10, 1e-6));
  });

  test('parses attributes, text and nesting', () {
    final root = parseSvg(
      '<svg viewBox="0 0 10 10"><g fill="#fff"><text x="1" y="2">ॐ &amp; 1</text><rect width="2" height="3"/></g></svg>',
    );
    expect(root.tag, 'svg');
    final g = root.children.single;
    expect(g.children.first.text, 'ॐ & 1');
    expect(g.children.last['height'], '3');
  });

  group('angan scenes', () {
    test('every plant in every home, morning and evening, compiles', () {
      for (final plant in anganPlants) {
        for (final home in anganHomes) {
          for (final morning in [true, false]) {
            final scene = SvgScene.compile(
              anganSceneSvg(
                _input(
                  plant: plant,
                  home: home,
                  morning: morning,
                  decor: anganDecor.toSet(),
                  visitor: 'peacock',
                  done: true,
                ),
              ),
            );
            expect(scene.viewBox, const Rect.fromLTWH(0, 0, 360, 440));
            // The plant sways between the layers behind and in front of it.
            expect(scene.sways, hasLength(1), reason: '$plant in $home');
            expect(scene.layers, hasLength(2));
            expect(scene.isAnimated, isTrue);
            expect(scene.hasDrops, isTrue);
            scene.dispose();
          }
        }
      }
    });

    test('watering pours from a lota: stream, drops, ripples, glints', () {
      final svg = anganSceneSvg(_input());
      for (final kind in ['lota', 'stream', 'drop', 'ripple', 'glint']) {
        expect(svg, contains('class="$kind"'), reason: kind);
      }
      // A plant that has grown tall still keeps the lota inside the picture.
      expect(anganSceneSvg(_input(growth: 120)), contains('class="lota"'));
      final scene = SvgScene.compile(svg);
      expect(scene.hasDrops, isTrue);
      scene.dispose();
    });

    test('growth and milestones change the picture', () {
      final small = anganSceneSvg(_input(growth: 1));
      final big = anganSceneSvg(_input(growth: 60));
      expect(big.length, greaterThan(small.length));
      expect(anganSceneSvg(_input(growth: 25)), contains('#f0c766')); // brass
      expect(anganSceneSvg(_input(growth: 3)), contains('#cf7552')); // clay
      expect(anganSceneSvg(_input(growth: 110)), contains('#fff0b0')); // gold
      // No moon on Amavasya.
      expect(anganSceneSvg(_input(tithi: 30)), isNot(contains('id="mclip"')));
    });

    test('plant pictures for setup compile', () {
      for (final plant in anganPlants) {
        final scene = SvgScene.compile(plantThumbSvg(plant));
        expect(scene.layers, isNotEmpty);
        scene.dispose();
      }
    });
  });

  testWidgets('draws a scene and animates without errors', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 180,
            height: 220,
            child: SvgLiteView(svg: anganSceneSvg(_input(done: true))),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(find.byType(SvgLiteView), findsOneWidget);
  });

  test('rasterizes for the home-screen widget', () async {
    final image = await rasterizeSvg(
      cropScene(anganSceneSvg(_input()), '50 150 260 260'),
      const Size(60, 60),
      pixelRatio: 1,
    );
    expect(image.width, 60);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    // Something was drawn.
    expect(bytes!.buffer.asUint8List().any((b) => b != 0), isTrue);
    image.dispose();
  });
}
