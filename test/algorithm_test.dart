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
    for (final text in [
      'Q',
      "U''",
      'U 3',
      "'U",
      "U'2",
      'U22',
      'R, U',
      '2',
      '3U',
      'm',
      'e',
      's',
      'w',
      'Mw',
      'xw',
      'rw',
    ]) {
      expect(() => Algorithm.parse(text), throwsArgumentError, reason: text);
      expect(Algorithm.tryParse(text), isNull, reason: text);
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

  test('tryParse', () {
    expect(Algorithm.tryParse("R U R' U'"), sexyMove);
    expect(Algorithm.tryParse(''), Algorithm.empty);
    expect(Algorithm.tryParse("(r U r') M2"), Algorithm.parse("(r U r') M2"));
    expect(Algorithm.tryParse('R U ?'), isNull);
  });

  group('notation', () {
    const solved = Cube.solved;

    String moves(String text) => Algorithm.parse(text).toString();
    Cube cube(String text) => Algorithm.parse(text).apply(solved);

    test('rotations of the cube make no move, and change the faces of the next ones', () {
      expect(Algorithm.parse("x y2 z' X Y Z"), isEmpty);

      expect(moves('x U'), 'F');
      expect(moves("x' U"), 'B');
      expect(moves('x2 U'), 'D');
      expect(moves('x R L'), 'R L');
      expect(moves('y R'), 'B');
      expect(moves("y' R"), 'F');
      expect(moves('y2 R'), 'L');
      expect(moves("y U D'"), "U D'");
      expect(moves('z U'), 'L');
      expect(moves("z' U"), 'R');
      expect(moves('z2 U'), 'D');
      expect(moves('z F B2'), 'F B2');

      // One after the other, and back.
      expect(moves('x y U R'), 'F U');
      expect(moves("x U x' U"), 'F U');
      expect(moves("x y z z' y' x' U R F D L B"), 'U R F D L B');
      expect(moves('x x x x y y y y z z z z U R F'), 'U R F');
    });

    test('turns of two layers are the turn of the opposite face and a rotation', () {
      expect(moves('r'), 'L');
      expect(moves('Rw'), 'L');
      expect(moves('r U'), 'L F');
      expect(moves("r U r'"), "L F L'");
      expect(moves("Rw U Rw'"), "L F L'");
      expect(moves('l U'), 'R B');
      expect(moves('u R'), 'D B');
      expect(moves('d R'), 'U F');
      expect(moves('f U'), 'B L');
      expect(moves('b U'), 'F R');
      expect(moves('Rw2 U'), 'L2 D');
      expect(moves("r' U"), "L' B");
      expect(moves('r’ U'), "L' B");

      // A lowercase letter is not the turn of a face.
      expect(Algorithm.parse('r u'), isNot(Algorithm.parse('R U')));
    });

    test('turns of the layers between two faces are the turns of both and a rotation', () {
      expect(moves('M'), "R L'");
      expect(moves('M U'), "R L' B");
      expect(moves("M'"), "R' L");
      expect(moves("M' U"), "R' L F");
      expect(moves('M2'), 'R2 L2');
      expect(moves('M2 U'), 'R2 L2 D');
      expect(moves('E'), "U D'");
      expect(moves('E R'), "U D' F");
      expect(moves("E' R"), "U' D B");
      expect(moves('S'), "F' B");
      expect(moves('S U'), "F' B L");
      expect(moves("S' U"), "F B' R");
    });

    test('double turns have no direction', () {
      expect(moves("R2'"), 'R2');
      expect(moves("r2' U"), 'L2 D');
      expect(moves("M2' U"), 'R2 L2 D');
      expect(moves("x2' U"), 'D');
    });

    test('they are the same cube as the turns that they are made of', () {
      // Two layers are a face and the layer next to it, and the cube is its
      // three layers.
      const same = {
        'r U': "R M' U",
        'l U': 'L M U',
        'u R': "U E' R",
        'd R': 'D E R',
        'f U': 'F S U',
        'b U': "B S' U",
        'x U F': "R M' L' U F",
        'y R F': "U E' D' R F",
        'z U R': "F S B' U R",
        "x' U F": "r' L U F",
        'y2 R F': 'u2 D2 R F',
      };

      same.forEach((a, b) => expect(cube(a), cube(b), reason: '$a = $b'));
    });

    test('four of each of them change nothing', () {
      final scrambled = Cube.scrambled(random: Random(9));

      for (final turn in ['r', 'l', 'u', 'd', 'f', 'b', 'Rw', 'M', 'E', 'S', "M'", 'S2', 'x', 'y', 'z']) {
        final algorithm = Algorithm.parse('$turn $turn $turn $turn');

        expect(algorithm.apply(scrambled), scrambled, reason: turn);
        expect(algorithm.simplify(), isEmpty, reason: turn);
        // Nor the faces of the turns after them.
        expect(Algorithm.parse('$turn $turn $turn $turn U R F').simplify().toString(), 'U R F', reason: turn);

        final inverse = turn.endsWith("'") ? turn.substring(0, turn.length - 1) : "$turn'";
        expect(Algorithm.parse('$turn $inverse U').simplify().toString(), 'U', reason: turn);
      }
    });

    test('known algorithms', () {
      // The checkerboard of the three layers between the faces.
      expect(cube('M2 E2 S2').definition, 'UDUDUDUDURLRLRLRLRFBFBFBFBFDUDUDUDUDLRLRLRLRLBFBFBFBFB');

      // The H permutation: the edges of the up face change places with the
      // opposite ones.
      expect(cube('M2 U M2 U2 M2 U M2').definition, 'UUUUUUUUURLRRRRRRRFBFFFFFFFDDDDDDDDDLRLLLLLLLBFBBBBBBB');

      // The cube rotated is the same cube.
      expect(cube("x R U R' U' x'"), Algorithm.parse("R F R' F'").apply(solved));
      expect(cube("(r U r') U2"), cube("L F L' U2"));
    });
  });

  test('of copies the moves', () {
    final moves = [Move.right, Move.up];
    final algorithm = Algorithm.of(moves);

    moves.add(Move.left);

    expect(algorithm, [Move.right, Move.up]);
    expect(Algorithm.of(sexyMove.reversed).toString(), "U' R' U R");
    expect(Algorithm.of(const <Move>[]), Algorithm.empty);
    expect(() => algorithm.add(Move.left), throwsUnsupportedError);
  });

  test('sum', () {
    final twice = sexyMove + sexyMove;

    expect(twice, isA<Algorithm>());
    expect(twice.toString(), "R U R' U' R U R' U'");
    expect(twice.apply(Cube.solved), sexyMove.apply(Cube.solved, n: 2));
    expect(sexyMove + [Move.left], Algorithm.parse("R U R' U' L"));
    expect(Algorithm.empty + sexyMove, sexyMove);
    expect(sexyMove + Algorithm.empty, sexyMove);
    expect((sexyMove + sexyMove.inverse()).simplify(), isEmpty);
    expect(() => twice.add(Move.left), throwsUnsupportedError);
    expect(sexyMove, hasLength(4));
  });

  test('simplify', () {
    String simplify(String text) => Algorithm.parse(text).simplify().toString();

    expect(simplify('R R'), 'R2');
    expect(simplify('R R2'), "R'");
    expect(simplify("R R'"), '');
    expect(simplify('R2 R2'), '');
    expect(simplify('R R R R'), '');
    expect(simplify("R' R' R'"), 'R');
    expect(simplify("R U U' R'"), '');
    expect(simplify('R U2 U2 R U'), 'R2 U');
    expect(simplify("R U R' U'"), "R U R' U'");
    expect(simplify(''), '');

    // Around a turn of the opposite face.
    expect(simplify('R L R'), 'R2 L');
    expect(simplify("R L R'"), 'L');
    expect(simplify('L R L'), 'L2 R');
    expect(simplify('R L R L'), 'R2 L2');
    expect(simplify("U R L R' L' U'"), '');
    expect(simplify("U D U' D'"), '');
    // But not around another one.
    expect(simplify("R U R'"), "R U R'");
    expect(simplify("R L U L' R'"), "R L U L' R'");

    final random = Random(11);

    for (var i = 0; i < 200; i++) {
      // With turns of the same face in a row, unlike a scramble.
      final algorithm = Algorithm.of([for (var k = 0; k < 30; k++) Move.random(random)]);
      final simplified = algorithm.simplify();

      expect(simplified.apply(Cube.solved), algorithm.apply(Cube.solved));
      expect(simplified.length, lessThanOrEqualTo(algorithm.length));
      expect(simplified.simplify(), simplified);

      for (var k = 1; k < simplified.length; k++) {
        expect(simplified[k].color, isNot(simplified[k - 1].color), reason: '$simplified');
      }
    }
  });

  test('steps', () {
    const solved = Cube.solved;
    final steps = sexyMove.steps(solved).toList();

    expect(steps, hasLength(4));
    expect(steps.first, solved.move(Move.right));
    expect(steps[1], solved.move(Move.right).move(Move.up));
    expect(steps.last, sexyMove.apply(solved));
    expect(sexyMove.steps(solved, n: 6), hasLength(24));
    expect(sexyMove.steps(solved, n: 6).last, solved);
    expect(sexyMove.steps(solved, n: 0), isEmpty);
    expect(Algorithm.empty.steps(Cube.checkerboard), isEmpty);

    // One at a time.
    expect(sexyMove.steps(solved, n: 1000000).take(2).last, steps[1]);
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
