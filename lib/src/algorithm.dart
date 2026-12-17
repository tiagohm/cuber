import 'dart:collection';
import 'dart:math';

import 'package:cuber/src/color.dart';
import 'package:cuber/src/cube.dart';
import 'package:cuber/src/list_equals.dart';
import 'package:cuber/src/move.dart';

/// An unmodifiable [List] of [Move]s.
///
/// Two algorithms are equal if they have the same moves, in the same order.
final class Algorithm with ListMixin<Move> {
  /// Creates an instance of [Algorithm] class.
  ///
  /// The list of [moves] is not copied, so it must not be changed afterwards.
  /// [Algorithm.of] copies them.
  const Algorithm({List<Move> moves = const []}) : _moves = moves;

  /// Creates an [Algorithm] with a copy of the [moves].
  factory Algorithm.of(Iterable<Move> moves) => Algorithm(moves: List.unmodifiable(moves));

  /// Parses an [Algorithm] from [String], in the usual notation:
  ///
  /// - The letter of a face (`U`, `R`, `F`, `D`, `L` or `B`) turns it.
  /// - A lowercase one (`r`), or one followed by `w` (`Rw`), turns two layers:
  ///   the face and the layer next to it.
  /// - `M`, `E` and `S` turn the layer between two faces: the one between `L`
  ///   and `R` as `L`, the one between `U` and `D` as `D`, and the one between
  ///   `F` and `B` as `F`.
  /// - `x`, `y` and `z` rotate the entire cube, as `R`, `U` and `F`.
  ///
  /// Each one may be followed by `2`, for a double turn, and by `'`, for a
  /// counterclockwise one. The typographic apostrophe `’` and the prime `′`
  /// are taken as `'`. Whitespace, parentheses and brackets are ignored.
  ///
  /// As a [Move] is the turn of a face, the algorithm gets the turns of faces
  /// that do the same to the cube, apart from its orientation: `r` becomes
  /// `L`, and the letters after it name the faces that are then in their
  /// places, so `r U` becomes `L F`.
  ///
  /// Throws an [ArgumentError] if the [text] has an invalid move.
  factory Algorithm.parse(String text) {
    final (moves, invalid) = _parse(text);

    if (moves == null) {
      throw ArgumentError.value(text, 'text', 'Invalid move at $invalid');
    }

    return Algorithm(moves: moves);
  }

  /// Generates an [Algorithm] with [n] random moves, using [random] as the
  /// source of randomness if given.
  ///
  /// Consecutive moves never turn the same face.
  factory Algorithm.scramble({int n = 20, Random? random}) {
    final moves = <Move>[];

    for (var i = 0; i < n; i++) {
      Move move;

      do {
        move = Move.random(random);
      } while (moves.isNotEmpty && move.color == moves.last.color);

      moves.add(move);
    }

    return Algorithm(moves: moves);
  }

  final List<Move> _moves;

  /// An [Algorithm] without moves.
  static const empty = Algorithm();

  /// Parses an [Algorithm] as [Algorithm.parse] does, but returns `null` if
  /// the [text] has an invalid move.
  static Algorithm? tryParse(String text) {
    final (moves, _) = _parse(text);

    return moves == null ? null : Algorithm(moves: moves);
  }

  /// The moves of a [text], or `null` and the index of its first invalid
  /// character.
  static (List<Move>?, int) _parse(String text) {
    const ignoredChars = '()[]';
    const primes = "'’′";
    final moves = <Move>[];

    // The face that is on each side of the cube, in the order of the colors.
    // The rotations of the cube change it, and the turns of two layers and of
    // the layers between two faces rotate it: they are turns of faces in the
    // other direction, seen from a rotated cube.
    var faces = Color.values;

    void turn(Color side, int quarterTurns) => moves.add(Move.of(faces[side.index], quarterTurns));

    for (var i = 0; i < text.length;) {
      final start = i;
      final c = text[i++];

      if (c.trim().isEmpty || ignoredChars.contains(c)) continue;

      var side = Color.tryOf(c);
      var twoLayers = false;

      if (side != null) {
        if (i < text.length && text[i] == 'w') {
          twoLayers = true;
          i++;
        }
      } else if (c != c.toUpperCase()) {
        side = Color.tryOf(c.toUpperCase());
        twoLayers = side != null;
      }

      var turns = 1;

      if (i < text.length && text[i] == '2') {
        turns = 2;
        i++;
      }

      if (i < text.length && primes.contains(text[i])) {
        turns = 4 - turns;
        i++;
      }

      if (side != null) {
        if (twoLayers) {
          turn(side.opposite, turns);
          faces = _rotate(faces, side, turns);
        } else {
          turn(side, turns);
        }

        continue;
      }

      switch (c) {
        case 'M':
          turn(Color.right, turns);
          turn(Color.left, -turns);
          faces = _rotate(faces, Color.left, turns);
        case 'E':
          turn(Color.up, turns);
          turn(Color.down, -turns);
          faces = _rotate(faces, Color.down, turns);
        case 'S':
          turn(Color.front, -turns);
          turn(Color.bottom, turns);
          faces = _rotate(faces, Color.front, turns);
        case 'x' || 'X':
          faces = _rotate(faces, Color.right, turns);
        case 'y' || 'Y':
          faces = _rotate(faces, Color.up, turns);
        case 'z' || 'Z':
          faces = _rotate(faces, Color.front, turns);
        default:
          return (null, start);
      }
    }

    return (moves, -1);
  }

  /// The sides that the face of each of them goes to with a rotation of the
  /// cube as the turn of the up, right and front faces.
  static const _rotations = [
    [Color.front, Color.left, Color.bottom, Color.right],
    [Color.front, Color.up, Color.bottom, Color.down],
    [Color.up, Color.right, Color.down, Color.left],
  ];

  /// The [faces] on each side of the cube after it's rotated as a number of
  /// [quarterTurns] of the face on a [side].
  static List<Color> _rotate(List<Color> faces, Color side, int quarterTurns) {
    // As the opposite face, in the other direction.
    if (side.index >= _rotations.length) {
      side = side.opposite;
      quarterTurns = -quarterTurns;
    }

    final sides = _rotations[side.index];
    final rotated = List.of(faces);

    for (var i = 0; i < sides.length; i++) {
      rotated[sides[(i + quarterTurns) % sides.length].index] = faces[sides[i].index];
    }

    return rotated;
  }

  /// Number of [Move]s.
  @override
  int get length => _moves.length;

  @override
  set length(int newLength) => throw UnsupportedError('The algorithm is read-only');

  /// Returns the [Move] at the given [index].
  @override
  Move operator [](int index) => _moves[index];

  @override
  void operator []=(int index, Move value) => throw UnsupportedError('The algorithm is read-only');

  /// Returns the [Algorithm] with the moves of this one and then the [other]
  /// ones.
  @override
  Algorithm operator +(List<Move> other) => Algorithm(moves: List.unmodifiable([..._moves, ...other]));

  /// The [Algorithm]'s moves.
  List<Move> get moves => List.unmodifiable(_moves);

  /// Returns the [Algorithm] that undoes this one: its moves inverted, from
  /// the last one to the first one.
  Algorithm inverse() => Algorithm(moves: [for (final move in _moves.reversed) move.inverse()]);

  /// Returns the [Algorithm] that does the same in less moves, where this one
  /// has turns of a face that add up or cancel each other: `R R` becomes `R2`
  /// and `R U U' R'` becomes nothing.
  ///
  /// The turns of opposite faces can be done in any order, so the ones of a
  /// face also add up around a turn of the opposite one: `R L R` becomes
  /// `R2 L`.
  Algorithm simplify() {
    final moves = <Move>[];

    for (final move in _moves) {
      // The last turn of the same face, if all there is after it is a turn of
      // the opposite one.
      var last = moves.length - 1;

      if (last > 0 && moves[last].color == move.color.opposite) last--;

      if (last < 0 || moves[last].color != move.color) {
        moves.add(move);
        continue;
      }

      final quarterTurns = (moves[last].quarterTurns + move.quarterTurns) % 4;

      if (quarterTurns == 0) {
        moves.removeAt(last);
      } else {
        moves[last] = Move.of(move.color, quarterTurns);
      }
    }

    return Algorithm(moves: moves);
  }

  /// Applies [n] times the [Algorithm] to [cube].
  Cube apply(Cube cube, {int n = 1, void Function(Cube cube, Move move, int step, int total)? onProgress}) {
    final total = length * n;

    for (var i = 0, step = 1; i < n; i++) {
      for (final move in _moves) {
        cube = cube.move(move);
        onProgress?.call(cube, move, step++, total);
      }
    }

    return cube;
  }

  /// The cubes that the [Algorithm] makes of the [cube] when applied [n]
  /// times: the one after each of its moves, as to show them one by one.
  ///
  /// The last one is the cube that [apply] returns.
  Iterable<Cube> steps(Cube cube, {int n = 1}) sync* {
    for (var i = 0; i < n; i++) {
      for (final move in _moves) {
        yield cube = cube.move(move);
      }
    }
  }

  @override
  bool operator ==(Object other) => other is Algorithm && listEquals(_moves, other._moves);

  @override
  int get hashCode => Object.hashAll(_moves);

  @override
  String toString() => _moves.join(' ');
}
