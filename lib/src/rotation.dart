import 'package:cuber/src/axis.dart';
import 'package:cuber/src/color.dart';
import 'package:cuber/src/cube.dart';

/// The rotation move to rotate the entire cube [n] times on [axis].
final class Rotation {
  /// Creates an instance of [Rotation] class.
  ///
  /// A negative [n] rotates in the opposite direction.
  const Rotation({required this.axis, int n = 1}) : n = n % 4;

  /// Creates an instance of [Rotation] class to rotate [n] times on [Axis.x].
  const Rotation.x([int n = 1]) : this(axis: Axis.x, n: n);

  /// Creates an instance of [Rotation] class to rotate [n] times on [Axis.y].
  const Rotation.y([int n = 1]) : this(axis: Axis.y, n: n);

  /// Creates an instance of [Rotation] class to rotate [n] times on [Axis.z].
  const Rotation.z([int n = 1]) : this(axis: Axis.z, n: n);

  /// The axis.
  final Axis axis;

  /// The number of times to rotate, from 0 to 3.
  final int n;

  /// An instance of [Rotation] class that does not apply the rotation.
  static const none = Rotation(axis: Axis.x, n: 0);

  /// Invert the [Rotation].
  Rotation inverse() => Rotation(axis: axis, n: -n);

  /// Corrects the [Cube] orientation from
  /// the your [definition] colors U..R..F..D..L..B.
  ///
  /// Rotates the entire cube until the [Color.up] center is on the up face
  /// and the [Color.right] center is on the right face.
  ///
  /// Returns a new list: the [definition] is not changed.
  /// Throws an [ArgumentError] if the [definition] doesn't have 54 colors.
  static List<Color> correctOrientation(List<Color> definition) {
    _checkLength(definition);

    // The faces are in the order U, R, F, D, L, B.
    definition = rotate(definition, switch (_faceOf(definition, Color.up)) {
      1 => const Rotation.z(3),
      2 => const Rotation.x(),
      3 => const Rotation.x(2),
      4 => const Rotation.z(),
      5 => const Rotation.x(3),
      _ => none,
    });

    // With the up face in place, only the rotations on Y keep it there.
    return rotate(definition, switch (_faceOf(definition, Color.right)) {
      2 => const Rotation.y(3),
      4 => const Rotation.y(2),
      5 => const Rotation.y(),
      _ => none,
    });
  }

  /// Applies the [rotation] to a [Cube] [definition] colors.
  ///
  /// Returns a new list: the [definition] is not changed.
  /// Throws an [ArgumentError] if the [definition] doesn't have 54 colors.
  static List<Color> rotate(List<Color> definition, Rotation rotation) {
    _checkLength(definition);

    var colors = List.of(definition);

    for (var i = 0; i < rotation.n; i++) {
      colors = switch (rotation.axis) {
        Axis.x => _rotateX(colors),
        Axis.y => _rotateY(colors),
        Axis.z => _rotateZ(colors),
      };
    }

    return colors;
  }

  static void _checkLength(List<Color> definition) {
    if (definition.length != 54) {
      throw ArgumentError('The definition must have 54 colors, but has ${definition.length}');
    }
  }

  /// The index of the face whose center has the [color], or -1 if there is
  /// none.
  static int _faceOf(List<Color> definition, Color color) {
    for (var face = 0; face < 6; face++) {
      if (definition[face * 9 + 4] == color) return face;
    }

    return -1;
  }

  static void _rotateCW(List<Color> input) {
    final a = input[0];
    final b = input[1];
    input[0] = input[6];
    input[1] = input[3];
    input[6] = input[8];
    input[3] = input[7];
    input[8] = input[2];
    input[7] = input[5];
    input[2] = a;
    input[5] = b;
  }

  static void _rotateCCW(List<Color> input) {
    final a = input[0];
    final b = input[1];
    input[0] = input[2];
    input[1] = input[5];
    input[2] = input[8];
    input[5] = input[7];
    input[8] = input[6];
    input[7] = input[3];
    input[6] = a;
    input[3] = b;
  }

  static List<Color> _rotateX(List<Color> input) {
    final up = input.sublist(0, 9).reversed;
    final right = input.sublist(9, 18);
    final front = input.sublist(18, 27);
    final down = input.sublist(27, 36);
    final left = input.sublist(36, 45);
    final bottom = input.sublist(45, 54).reversed;

    _rotateCW(right);
    _rotateCCW(left);

    return [...front, ...right, ...down, ...bottom, ...left, ...up];
  }

  static List<Color> _rotateY(List<Color> input) {
    final up = input.sublist(0, 9);
    final right = input.sublist(9, 18);
    final front = input.sublist(18, 27);
    final down = input.sublist(27, 36);
    final left = input.sublist(36, 45);
    final bottom = input.sublist(45, 54);

    _rotateCW(up);
    _rotateCCW(down);

    return [...up, ...bottom, ...right, ...down, ...front, ...left];
  }

  static List<Color> _rotateZ(List<Color> input) {
    final up = input.sublist(0, 9);
    final right = input.sublist(9, 18);
    final front = input.sublist(18, 27);
    final down = input.sublist(27, 36);
    final left = input.sublist(36, 45);
    final bottom = input.sublist(45, 54);

    _rotateCW(front);
    _rotateCCW(bottom);
    _rotateCW(up);
    _rotateCW(right);
    _rotateCW(down);
    _rotateCW(left);

    return [...left, ...up, ...front, ...right, ...down, ...bottom];
  }

  @override
  bool operator ==(Object other) => other is Rotation && axis == other.axis && n == other.n;

  @override
  int get hashCode => Object.hash(axis, n);

  @override
  String toString() => '${axis.name.toUpperCase()}$n';
}
