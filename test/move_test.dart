import 'dart:math';

import 'package:cuber/cuber.dart';
import 'package:test/test.dart';

void main() {
  test('parse', () {
    expect(Move.parse('U'), Move.up);
    expect(Move.parse("R'"), Move.rightInv);
    expect(Move.parse('B2'), Move.bottomDouble);

    // The typographic apostrophe and the prime.
    expect(Move.parse('R’'), Move.rightInv);
    expect(Move.parse('R′'), Move.rightInv);
  });

  test('parse rejects invalid moves', () {
    for (final move in ['', 'X', "U'2", 'U3', "'", '2U', ' U', 'U ', 'UU', 'U`', '’', 'u', 'Rw', 'M', 'x']) {
      expect(() => Move.parse(move), throwsArgumentError, reason: move);
      expect(Move.tryParse(move), isNull, reason: move);
    }
  });

  test('tryParse', () {
    expect(Move.tryParse('U'), Move.up);
    expect(Move.tryParse("R'"), Move.rightInv);
    expect(Move.tryParse('R’'), Move.rightInv);
    expect(Move.tryParse('B2'), Move.bottomDouble);

    for (final move in Move.values) {
      expect(Move.tryParse(move.toString()), move);
    }
  });

  test('quarter turns', () {
    expect(Move.up.quarterTurns, 1);
    expect(Move.upDouble.quarterTurns, 2);
    expect(Move.upInv.quarterTurns, 3);

    for (final move in Move.values) {
      expect(Move.of(move.color, move.quarterTurns), move);
      expect(move.quarterTurns + move.inverse().quarterTurns, 4);
    }

    // Any number of them, clockwise or not.
    expect(Move.of(Color.left, 5), Move.left);
    expect(Move.of(Color.left, 6), Move.leftDouble);
    expect(Move.of(Color.left, -1), Move.leftInv);
    expect(Move.of(Color.left, -2), Move.leftDouble);
    expect(Move.of(Color.left, -3), Move.left);

    for (final quarterTurns in [0, 4, -4, 8]) {
      expect(() => Move.of(Color.left, quarterTurns), throwsArgumentError, reason: '$quarterTurns');
    }
  });

  test('toString', () {
    expect(Move.values.join(' '), "U R F D L B U' R' F' D' L' B' U2 R2 F2 D2 L2 B2");

    for (final move in Move.values) {
      expect(Move.parse(move.toString()), move);
    }
  });

  test('inverse', () {
    expect(Move.downDouble.inverse(), Move.downDouble);
    expect(Move.down.inverse(), Move.downInv);
    expect(Move.downInv.inverse(), Move.down);
  });

  test('equality', () {
    // Not constants, so they aren't canonicalized.
    final a = Move(Color.values[2], inverted: true);
    final b = Move(Color.values[2], inverted: true);

    expect(identical(a, b), false);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, Move.frontInv);
    expect(a, isNot(Move.front));
    expect(a, isNot(Move.frontDouble));
    expect(a, isNot(Move.upInv));
    expect(Move.values.toSet(), hasLength(18));
  });

  test('random', () {
    final moves = {for (var i = 0; i < 1000; i++) Move.random()};
    expect(moves, unorderedEquals(Move.values));

    expect(Move.random(Random(7)), Move.random(Random(7)));
  });
}
