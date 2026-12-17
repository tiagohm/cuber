import 'dart:math';

import 'package:cuber/src/color.dart';

/// A turn of a face of the cube.
final class Move {
  /// Creates a [Move] instance of a cube face [color],
  /// and if the turn is [inverted] or [double].
  ///
  /// A move can't be both [inverted] and [double].
  const Move(this.color, {this.inverted = false, this.double = false}) : assert(!inverted || !double);

  /// Creates the [Move] that turns the face of a [color] a number of
  /// [quarterTurns] clockwise, or counterclockwise if it is negative.
  ///
  /// Throws an [ArgumentError] for a multiple of 4, which is no move.
  factory Move.of(Color color, int quarterTurns) => switch (quarterTurns % 4) {
    1 => Move(color),
    2 => Move(color, double: true),
    3 => Move(color, inverted: true),
    _ => throw ArgumentError.value(quarterTurns, 'quarterTurns', 'Not a turn of the face'),
  };

  /// Parses a [move] from [String]: the letter of a face, optionally followed
  /// by `'` (counterclockwise) or `2` (double turn).
  ///
  /// The typographic apostrophe `’` and the prime `′` are taken as `'`.
  ///
  /// Throws an [ArgumentError] if the [move] is invalid. A lowercase letter
  /// is: it's the turn of two layers, which `Algorithm.parse` takes.
  factory Move.parse(String move) => tryParse(move) ?? (throw ArgumentError.value(move, 'move', 'Invalid move'));

  /// Picks a random [Move], using [random] as the source of randomness if
  /// given.
  factory Move.random([Random? random]) => values[(random ?? _random).nextInt(values.length)];

  /// The color of the cube face.
  final Color color;

  /// The direction of the move.
  final bool inverted;

  /// The double turn.
  final bool double;

  /// Front clockwise move.
  static const front = Move(Color.front);

  /// Up clockwise move.
  static const up = Move(Color.up);

  /// Right clockwise move.
  static const right = Move(Color.right);

  /// Left clockwise move.
  static const left = Move(Color.left);

  /// Bottom clockwise move.
  static const bottom = Move(Color.bottom);

  /// Down clockwise move.
  static const down = Move(Color.down);

  /// Front counterclockwise move.
  static const frontInv = Move(Color.front, inverted: true);

  /// Up counterclockwise move.
  static const upInv = Move(Color.up, inverted: true);

  /// Right counterclockwise move.
  static const rightInv = Move(Color.right, inverted: true);

  /// Left counterclockwise move.
  static const leftInv = Move(Color.left, inverted: true);

  /// Bottom counterclockwise move.
  static const bottomInv = Move(Color.bottom, inverted: true);

  /// Down counterclockwise move.
  static const downInv = Move(Color.down, inverted: true);

  /// Front double turn move.
  static const frontDouble = Move(Color.front, double: true);

  /// Up double turn move.
  static const upDouble = Move(Color.up, double: true);

  /// Right double turn move.
  static const rightDouble = Move(Color.right, double: true);

  /// Left double turn move.
  static const leftDouble = Move(Color.left, double: true);

  /// Bottom double turn move.
  static const bottomDouble = Move(Color.bottom, double: true);

  /// Down double turn move.
  static const downDouble = Move(Color.down, double: true);

  /// The available moves.
  static const values = [
    up,
    right,
    front,
    down,
    left,
    bottom,
    upInv,
    rightInv,
    frontInv,
    downInv,
    leftInv,
    bottomInv,
    upDouble,
    rightDouble,
    frontDouble,
    downDouble,
    leftDouble,
    bottomDouble,
  ];

  static final _random = Random();

  /// Parses a [move] as [Move.parse] does, but returns `null` if it is
  /// invalid.
  static Move? tryParse(String move) {
    if (move.isEmpty || move.length > 2) return null;

    final color = Color.tryOf(move[0]);

    if (color == null) return null;

    return switch (move.substring(1)) {
      '' => Move(color),
      "'" || '’' || '′' => Move(color, inverted: true),
      '2' => Move(color, double: true),
      _ => null,
    };
  }

  /// The number of clockwise quarter turns of this move: 1, 2 for a [double]
  /// one, or 3 for an [inverted] one.
  int get quarterTurns => switch (this) {
    Move(inverted: true) => 3,
    Move(double: true) => 2,
    _ => 1,
  };

  /// Inverts the [Move].
  Move inverse() => switch (this) {
    Move(inverted: true) => Move(color),
    Move(double: true) => this,
    _ => Move(color, inverted: true),
  };

  @override
  bool operator ==(Object other) =>
      other is Move && color == other.color && inverted == other.inverted && double == other.double;

  @override
  int get hashCode => Object.hash(color, inverted, double);

  @override
  String toString() => switch (this) {
    Move(inverted: true) => "${color.letter}'",
    Move(double: true) => '${color.letter}2',
    _ => color.letter,
  };
}
