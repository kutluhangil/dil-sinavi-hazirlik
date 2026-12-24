import 'dart:math';
import 'dart:ui';

import 'package:dilsinavihazirlik/logic/physics.dart';
import 'package:flutter_test/flutter_test.dart';

/// A room of 350 by 300 with a floor, two walls and [n] word-sized boxes above it.
World room({int n = 18, int seed = 1}) {
  final r = Random(seed), w = World();
  w.bodies.addAll([
    Body.fixed(const Rect.fromLTWH(-400, 300, 1150, 200)),
    Body.fixed(const Rect.fromLTWH(-200, -3000, 200, 3400)),
    Body.fixed(const Rect.fromLTWH(350, -3000, 200, 3400)),
    for (var i = 0; i < n; i++) Body(position: Offset(60 + r.nextDouble() * 230, -40.0 - i * 60), width: 60 + r.nextDouble() * 60, height: 32, angle: r.nextDouble() - .5),
  ]);
  return w;
}

Iterable<Body> words(World w) => w.bodies.where((b) => !b.isFixed);

int settle(World w, {int limit = 1800}) {
  var n = 0;
  while (!w.resting && n < limit) {
    w.tick();
    n++;
  }
  return n;
}

void main() {
  test('words fall, pile up inside the room and come to rest', () {
    for (var seed = 0; seed < 8; seed++) {
      final w = room(seed: seed);
      final steps = settle(w);
      expect(w.resting, isTrue, reason: 'seed $seed still moves after $steps steps');
      for (final b in words(w)) {
        expect(b.position.dx, inInclusiveRange(10, 340), reason: 'seed $seed');
        expect(b.position.dy, inInclusiveRange(0, 290), reason: 'seed $seed');
      }
    }
  });

  test('words do not sink into each other', () {
    final w = room();
    settle(w);
    final all = words(w).toList();
    for (final a in all) {
      for (final b in all) {
        if (!identical(a, b)) expect(a.contains(b.position), isFalse);
      }
    }
  });

  test('turning the phone moves the pile, shaking it throws the pile up', () {
    final w = room();
    settle(w);
    double mean(double Function(Body) f) => words(w).map(f).reduce((a, b) => a + b) / words(w).length;
    final x = mean((b) => b.position.dx), y = mean((b) => b.position.dy);
    w
      ..gravity = const Offset(World.earth, 0)
      ..wake();
    for (var i = 0; i < 120; i++) {
      w.tick();
    }
    expect(mean((b) => b.position.dx), greaterThan(x + 25));

    final up = room()..tick();
    settle(up);
    up
      ..gravity = const Offset(0, -2 * World.earth)
      ..wake();
    for (var i = 0; i < 24; i++) {
      up.tick();
    }
    expect(words(up).map((b) => b.position.dy).reduce((a, b) => a + b) / words(up).length, lessThan(y - 40));
  });

  test('a word can be grabbed, follows the finger and is thrown', () {
    final w = room(n: 1);
    settle(w);
    final b = words(w).single;
    expect(w.grab(const Offset(5, 5)), isFalse);
    expect(w.grab(b.position), isTrue);
    for (var i = 0; i < 40; i++) {
      w
        ..drag(Offset(175, 250 - i * 4))
        ..tick();
    }
    expect(b.position.dy, closeTo(94, 40));
    w.release();
    expect(b.velocity.dy, lessThan(-150), reason: 'keeps the speed of the finger');
    settle(w);
    expect(b.position.dy, greaterThan(270));
  });

  test('a fixed thing in the way holds what lands on it', () {
    final w = room(n: 0);
    w.bodies.addAll([
      Body.fixed(const Rect.fromLTWH(100, 150, 150, 150)),
      Body(position: const Offset(175, 0), width: 80, height: 32),
    ]);
    settle(w);
    expect(words(w).single.position.dy, closeTo(134, 2));
  });

  test('a second of a full pile costs little', () {
    final w = room(n: 24);
    final time = Stopwatch()..start();
    for (var i = 0; i < 120; i++) {
      w.tick();
    }
    expect(time.elapsedMilliseconds, lessThan(500));
    printOnFailure('${time.elapsedMilliseconds} ms');
  });
}
