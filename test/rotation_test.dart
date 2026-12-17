import 'package:cuber/cuber.dart';
import 'package:test/test.dart';

/// A valid scrambled cube, in the standard orientation.
const _definition = 'BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL';

List<Color> _colors(String definition) => [for (final letter in definition.split('')) Color.of(letter)];

void main() {
  test('axis', () {
    expect(const Rotation.x().axis, Axis.x);
    expect(const Rotation.y().axis, Axis.y);
    expect(const Rotation.z().axis, Axis.z);
    expect(const Rotation.x(), isNot(const Rotation.z()));
  });

  test('number of turns is normalized', () {
    const turns = {
      -8: 0,
      -7: 1,
      -6: 2,
      -5: 3,
      -4: 0,
      -3: 1,
      -2: 2,
      -1: 3,
      0: 0,
      1: 1,
      2: 2,
      3: 3,
      4: 0,
      5: 1,
      6: 2,
      7: 3,
    };

    turns.forEach((n, expected) {
      expect(
        Rotation(axis: Axis.y, n: n).n,
        expected,
        reason: '$n',
      );
      expect(Rotation.x(n).n, expected, reason: '$n');
    });

    expect(const Rotation.x().n, 1);
    expect(const Rotation.x(4), Rotation.none);
    expect(const Rotation.x(-4), Rotation.none);
  });

  test('inverse', () {
    expect(const Rotation.x().inverse(), const Rotation.x(-1));
    expect(const Rotation.x().inverse(), const Rotation.x(3));
    expect(const Rotation.z(2).inverse(), const Rotation.z(2));
    expect(Rotation.none.inverse(), Rotation.none);
  });

  test('equality', () {
    final a = Rotation(axis: Axis.values[1], n: 6);

    expect(a, const Rotation.y(2));
    expect(a.hashCode, const Rotation.y(2).hashCode);
    expect(a, isNot(const Rotation.y()));
    expect(a, isNot(const Rotation.x(2)));
  });

  test('toString', () {
    expect(const Rotation.x().toString(), 'X1');
    expect(const Rotation.y(2).toString(), 'Y2');
    expect(const Rotation.z(-1).toString(), 'Z3');
  });

  test('rotate moves the centers', () {
    String centers(Rotation rotation) {
      final colors = Rotation.rotate(Cube.solved.colors, rotation);
      return [for (var i = 4; i < 54; i += 9) colors[i].letter].join();
    }

    // As U R F D L B.
    expect(centers(Rotation.none), 'URFDLB');
    expect(centers(const Rotation.x()), 'FRDBLU');
    expect(centers(const Rotation.y()), 'UBRDFL');
    expect(centers(const Rotation.z()), 'LUFRDB');
    expect(centers(const Rotation.x(2)), 'DRBULF');
    expect(centers(const Rotation.y(-1)), 'UFLDBR');
    expect(centers(const Rotation.z(3)), 'RDFLUB');
  });

  test('rotate does not change its input', () {
    final colors = _colors(_definition);

    for (final rotation in const [Rotation.none, Rotation.x(), Rotation.y(), Rotation.z(), Rotation.y(4)]) {
      final rotated = Rotation.rotate(colors, rotation);
      expect(identical(rotated, colors), false);
      expect(colors, _colors(_definition));

      // Nor is it changed through the result.
      rotated[0] = rotated[0] == Color.up ? Color.down : Color.up;
      expect(colors, _colors(_definition));
    }

    final corrected = Rotation.correctOrientation(colors);
    expect(identical(corrected, colors), false);
    expect(corrected, colors);
  });

  test('definitions without 54 colors are rejected', () {
    for (final colors in [
      <Color>[],
      Cube.solved.colors.sublist(1),
      [...Cube.solved.colors, Color.up],
    ]) {
      expect(() => Rotation.rotate(colors, const Rotation.x()), throwsArgumentError);
      expect(() => Rotation.rotate(colors, Rotation.none), throwsArgumentError);
      expect(() => Rotation.correctOrientation(colors), throwsArgumentError);
      expect(() => Cube.of(colors), throwsArgumentError);
    }
  });

  test('four turns on an axis are the identity', () {
    for (final axis in Axis.values) {
      var colors = _colors(_definition);

      for (var i = 1; i <= 4; i++) {
        colors = Rotation.rotate(colors, Rotation(axis: axis));
        expect(colors, i == 4 ? _colors(_definition) : isNot(_colors(_definition)));
      }

      final rotation = Rotation(axis: axis);
      expect(
        Rotation.rotate(Rotation.rotate(_colors(_definition), rotation), rotation.inverse()),
        _colors(_definition),
      );
    }
  });

  test('correct orientation from every orientation', () {
    final orientations = <String>{};

    for (var x = 0; x < 4; x++) {
      for (var y = 0; y < 4; y++) {
        for (var z = 0; z < 4; z++) {
          var colors = _colors(_definition);

          for (final rotation in [Rotation.x(x), Rotation.y(y), Rotation.z(z)]) {
            colors = Rotation.rotate(colors, rotation);
          }

          orientations.add(colors.map((color) => color.letter).join());

          final reason = 'X$x Y$y Z$z';
          expect(Rotation.correctOrientation(colors), _colors(_definition), reason: reason);
          expect(Cube.of(colors), Cube.from(_definition), reason: reason);
          expect(Cube.of(colors).isOk, true, reason: reason);
        }
      }
    }

    expect(orientations, hasLength(24));
  });
}
