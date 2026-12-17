import 'dart:collection';
import 'dart:math';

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
  const Algorithm({List<Move> moves = const []}) : _moves = moves;

  /// Parses an [Algorithm] from [String].
  ///
  /// Whitespace, parentheses and brackets are ignored.
  /// Throws an [ArgumentError] if the [text] has an invalid move.
  factory Algorithm.parse(String text) {
    const ignoredChars = '()[]';
    const modifiers = "'’′2";
    final moves = <Move>[];

    for (var i = 0; i < text.length; i++) {
      final c = text[i];

      if (c.trim().isEmpty || ignoredChars.contains(c)) continue;

      if (i + 1 < text.length && modifiers.contains(text[i + 1])) {
        moves.add(Move.parse(c + text[++i]));
      } else {
        moves.add(Move.parse(c));
      }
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

  /// The [Algorithm]'s moves.
  List<Move> get moves => List.unmodifiable(_moves);

  /// Returns the [Algorithm] that undoes this one: its moves inverted, from
  /// the last one to the first one.
  Algorithm inverse() => Algorithm(moves: [for (final move in _moves.reversed) move.inverse()]);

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

  @override
  bool operator ==(Object other) => other is Algorithm && listEquals(_moves, other._moves);

  @override
  int get hashCode => Object.hashAll(_moves);

  @override
  String toString() => _moves.join(' ');
}
