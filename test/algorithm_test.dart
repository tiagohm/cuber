import 'dart:math';

import 'package:cuber/cuber.dart';
import 'package:test/test.dart';

void main() {
  const sexyMove = Algorithm(moves: [Move.right, Move.up, Move.rightInv, Move.upInv]);

  test('parse', () {
    final random = Random(1);
    final moves = [for (var i = 0; i < 30; i++) Move.random(random)];

    expect(Algorithm.parse(moves.join(' ')).moves, moves);
    expect(Algorithm.parse(moves.join()).moves, moves);
    expect(Algorithm.parse("(R U R' U') [F2 B2]"), [...sexyMove, Move.frontDouble, Move.bottomDouble]);
    expect(Algorithm.parse(''), isEmpty);
    expect(Algorithm.parse(' \t\r\n'), isEmpty);

    // As it comes from a text with lines, tabs and typographic apostrophes.
    expect(Algorithm.parse("R U R’ U′\n\tR'U'\r\n(F2)\u00a0B2"), [
      ...sexyMove,
      Move.rightInv,
      Move.upInv,
      Move.frontDouble,
      Move.bottomDouble,
    ]);
    expect(Algorithm.parse(''), Algorithm.empty);
  });

  test('parse rejects invalid moves', () {
    for (final text in ['X', "U''", 'U 3', "'U", "U2'", 'U22', 'R, U', '2']) {
      expect(() => Algorithm.parse(text), throwsArgumentError, reason: text);
    }
  });

  test('toString', () {
    expect(sexyMove.toString(), "R U R' U'");
    expect(Algorithm.empty.toString(), '');
    expect(Algorithm.parse(sexyMove.toString()), sexyMove);
  });

  test('scramble', () {
    final algorithm = Algorithm.scramble(random: Random(42));

    expect(algorithm, hasLength(20));
    expect(Algorithm.scramble(n: 5), hasLength(5));
    expect(Algorithm.scramble(n: 0), isEmpty);
    expect(Algorithm.scramble(random: Random(42)), algorithm);
    expect(algorithm.apply(Cube.solved).isSolved, false);

    for (var i = 1; i < algorithm.length; i++) {
      expect(algorithm[i].color, isNot(algorithm[i - 1].color));
    }
  });

  test('apply', () {
    const algorithm = Algorithm(
      moves: [
        Move.front, Move.right, Move.up, //
        Move.rightInv, Move.upInv, Move.frontInv,
      ],
    );

    expect(algorithm.apply(Cube.solved), isNot(Cube.solved));
    expect(algorithm.apply(Cube.solved, n: 6), Cube.solved);
    expect(sexyMove.apply(Cube.solved, n: 6), Cube.solved);
    expect(Algorithm.empty.apply(Cube.checkerboard), Cube.checkerboard);
  });

  test('inverse', () {
    expect(sexyMove.inverse().toString(), "U R U' R'");
    expect(sexyMove.inverse().inverse(), sexyMove);
    expect(Algorithm.parse('R2 U').inverse().toString(), "U' R2");
    expect(Algorithm.empty.inverse(), Algorithm.empty);

    final scramble = Algorithm.scramble(random: Random(5));

    for (final cube in [Cube.solved, Cube.checkerboard]) {
      expect(scramble.inverse().apply(scramble.apply(cube)), cube);
      expect(scramble.apply(scramble.inverse().apply(cube)), cube);
    }

    // The algorithm is not changed, and its inverse is not to be changed.
    expect(sexyMove.toString(), "R U R' U'");
    expect(() => sexyMove.inverse().add(Move.left), throwsUnsupportedError);
  });

  test('apply reports the progress', () {
    final steps = <String>[];

    final cube = sexyMove.apply(
      Cube.solved,
      n: 2,
      onProgress: (cube, move, step, total) => steps.add('$step/$total $move ${cube.definition}'),
    );

    expect(steps, hasLength(8));
    expect(steps.first, '1/8 R ${Cube.solved.move(Move.right).definition}');
    expect(steps.last, "8/8 U' ${cube.definition}");
  });

  test('is an unmodifiable list', () {
    final algorithm = Algorithm.parse("R U R' U'");

    expect(algorithm, [Move.right, Move.up, Move.rightInv, Move.upInv]);
    expect(algorithm.first, Move.right);
    expect(algorithm.reversed.first, Move.upInv);
    expect(algorithm.map((move) => move.inverse()).join(' '), "R' U' R U");
    expect(() => algorithm[0] = Move.left, throwsUnsupportedError);
    expect(() => algorithm.add(Move.left), throwsUnsupportedError);
    expect(algorithm.clear, throwsUnsupportedError);
    expect(() => algorithm.moves.add(Move.left), throwsUnsupportedError);
    expect(algorithm, sexyMove);
  });

  test('equality', () {
    final a = Algorithm.parse("R U R' U'");

    expect(a, sexyMove);
    expect(a.hashCode, sexyMove.hashCode);
    expect(a, isNot(Algorithm.parse("R U R'")));
    expect(a, isNot(Algorithm.parse("R U R' U")));
    expect(Algorithm.empty, Algorithm.parse(' '));
    expect({a, sexyMove, Algorithm.empty}, hasLength(2));
  });
}
