import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/core/astro/swiss_eph_loader.dart';

void main() {
  test('background jobs run one after another', () async {
    final order = <String>[];
    final first = Completer<void>();
    final a = SwissEphGate.runExclusive(() async {
      order.add('a start');
      await first.future;
      order.add('a end');
    });
    final b = SwissEphGate.runExclusive(() async => order.add('b'));
    await Future<void>.delayed(Duration.zero);
    expect(order, ['a start']);
    first.complete();
    await Future.wait([a, b]);
    expect(order, ['a start', 'a end', 'b']);
  });

  test('main-isolate users wait until no job is running', () async {
    final release = Completer<void>();
    var jobDone = false;
    final job = SwissEphGate.runExclusive(() async {
      await release.future;
      jobDone = true;
    });
    var idle = false;
    final waiting = SwissEphGate.idle().then((_) => idle = true);
    await Future<void>.delayed(Duration.zero);
    expect(idle, isFalse);
    release.complete();
    await Future.wait([job, waiting]);
    expect(jobDone, isTrue);
    expect(idle, isTrue);
  });

  test('a failing job does not block the next one', () async {
    final failed = SwissEphGate.runExclusive<void>(
      () async => throw StateError('isolate refused'),
    );
    await expectLater(failed, throwsStateError);
    expect(await SwissEphGate.runExclusive(() async => 42), 42);
  });
}
