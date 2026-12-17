import 'dart:math';
import 'dart:typed_data';

import 'package:cuber/cuber.dart';
import 'package:cuber/src/tables/tables.dart';
import 'package:test/test.dart';

/// The moves, in the order of the columns of the move tables.
const _moves = [
  Move.up, Move.upDouble, Move.upInv, //
  Move.right, Move.rightDouble, Move.rightInv, //
  Move.front, Move.frontDouble, Move.frontInv, //
  Move.down, Move.downDouble, Move.downInv, //
  Move.left, Move.leftDouble, Move.leftInv, //
  Move.bottom, Move.bottomDouble, Move.bottomInv, //
];

/// The columns of all the moves.
const _allMoves = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17];

/// The columns of the moves of the second phase of the algorithm, which keep
/// the edges of the up and down faces on them: the turns of those faces and
/// the double turns of the other ones.
const _phaseTwoMoves = [0, 1, 2, 4, 7, 9, 10, 11, 13, 16];

/// Checks the rows of a move [table], one in each [step], against the moves
/// of the cube that [cube] makes from a coordinate, whose coordinate is given
/// by [coordinate].
void _expectMoves(
  Uint16List table,
  int rows,
  Cube Function(int index) cube,
  int Function(Cube cube) coordinate, {
  int step = 1,
  List<int> moves = _allMoves,
}) {
  expect(table, hasLength(rows * _moves.length));

  for (var i = 0; i < rows; i += step) {
    final from = cube(i);
    expect(coordinate(from), i);

    for (final move in moves) {
      expect(
        table[i * _moves.length + move],
        coordinate(from.move(_moves[move])),
        reason: 'coordinate $i, move ${_moves[move]}',
      );
    }
  }
}

/// Checks that a pruning [table] has the least number of the [moves] from
/// each of the [size] indexes to the index 0, where [next] gives the index
/// after a move.
///
/// It does if only the index 0 has no moves, and every other one has one more
/// than the least of the indexes that the moves take it to.
void _expectLeastMoves(Uint8List table, int size, List<int> moves, int Function(int index, int move) next) {
  int value(int index) => (table[index >> 1] >> ((index & 1) << 2)) & 0x0f;

  expect(table, hasLength((size + 1) ~/ 2));
  expect(value(0), 0);

  var wrong = 0;
  var most = 0;

  for (var index = 1; index < size; index++) {
    var least = 0x0f;

    for (final move in moves) {
      final other = value(next(index, move));
      if (other < least) least = other;
    }

    if (value(index) != least + 1) wrong++;
    if (value(index) > most) most = value(index);
  }

  expect(wrong, 0);
  // The 4 bits of a value are enough.
  expect(most, lessThan(0x0f));
}

void main() {
  const solved = Cube.solved;
  final tables = Tables.instance;

  test('twist', () {
    _expectMoves(tables.twistMove, 2187, solved.twist, (cube) => cube.computeTwist());
  });

  test('flip', () {
    _expectMoves(tables.flipMove, 2048, solved.flip, (cube) => cube.computeFlip());
  });

  test('front-right to bottom-right edges', () {
    _expectMoves(
      tables.frontRightToBottomRightMove,
      11880,
      solved.frontRightToBottomRight,
      (cube) => cube.computeFrontRightToBottomRight(),
      step: 7,
    );
  });

  test('places of the front-right to bottom-right edges', () {
    final moves = tables.frontRightToBottomRightMove;

    expect(tables.sliceMove, hasLength(Tables.slices * 18));

    // The places of those edges after a move don't depend on their order.
    for (var i = 0; i < 11880 * 18; i++) {
      expect(tables.sliceMove[(i ~/ 18 ~/ Tables.sliceOrders) * 18 + i % 18], moves[i] ~/ Tables.sliceOrders);
    }
  });

  test('up-right-front to down-left-front corners', () {
    _expectMoves(
      tables.upRightFrontToDownLeftFrontMove,
      20160,
      solved.upRightFrontToDownLeftFront,
      (cube) => cube.computeUpRightFrontToDownLeftFront(),
      step: 13,
    );
  });

  test('up-right to down-front edges', () {
    // Only the moves of the second phase are right in this table: the others
    // take those edges out of the 20160 coordinates that it has.
    _expectMoves(
      tables.upRightToDownFrontMove,
      20160,
      solved.upRightToDownFront,
      (cube) => cube.computeUpRightToDownFront(),
      step: 13,
      moves: _phaseTwoMoves,
    );
  });

  test('up-right to up-left edges', () {
    _expectMoves(tables.upRightToUpLeftMove, 1320, solved.upRightToUpLeft, (cube) => cube.computeUpRightToUpLeft());
  });

  test('up-bottom to down-front edges', () {
    _expectMoves(
      tables.upBottomToDownFrontMove,
      1320,
      solved.upBottomToDownFront,
      (cube) => cube.computeUpBottomToDownFront(),
    );
  });

  test('parity', () {
    final random = Random(3);

    // The solver takes the parity to change with each quarter turn.
    for (var i = 0; i < 20; i++) {
      final cube = Cube.scrambled(random: random);
      expect(cube.computeCornerParity(), cube.computeEdgeParity());

      for (final move in Move.values) {
        expect(cube.move(move).computeCornerParity(), cube.computeCornerParity() ^ (move.double ? 0 : 1));
      }
    }
  });

  test('merge of the up-right to up-left and up-bottom to down-front edges', () {
    final random = Random(4);
    var cube = solved;

    expect(tables.merge, hasLength(Tables.mergeSize * Tables.mergeSize));

    // After the moves of the second phase, those six edges are on the up and
    // down faces, where the table merges their coordinates.
    for (var i = 0; i < 500; i++) {
      cube = cube.move(_moves[_phaseTwoMoves[random.nextInt(_phaseTwoMoves.length)]]);

      expect(
        tables.merge[cube.computeUpRightToUpLeft() * Tables.mergeSize + cube.computeUpBottomToDownFront()],
        cube.computeUpRightToDownFront(),
      );
    }

    // The edges of both coordinates in the same place can't be merged.
    expect(tables.merge[0], 0xffff);
  });

  group('least moves', () {
    const slices = Tables.slices;
    const orders = Tables.sliceOrders;

    int Function(int index, int move) phaseOne(Uint16List moveTable) {
      return (index, move) =>
          slices * moveTable[(index ~/ slices) * 18 + move] + tables.sliceMove[index % slices * 18 + move];
    }

    // The index has the parity of the corners, the order of the edges of the
    // middle layer in it and another coordinate.
    int Function(int index, int move) phaseTwo(Uint16List moveTable) {
      return (index, move) {
        final order = tables.frontRightToBottomRightMove[(index ~/ 2) % orders * 18 + move];
        final coordinate = moveTable[(index ~/ 2) ~/ orders * 18 + move];

        return (orders * coordinate + order) * 2 + ((index % 2) ^ (move % 3 == 1 ? 0 : 1));
      };
    }

    test('of the first phase, from the flip of the edges', () {
      _expectLeastMoves(tables.sliceFlipPrune, slices * 2048, _allMoves, phaseOne(tables.flipMove));
    });

    test('of the first phase, from the twist of the corners', () {
      _expectLeastMoves(tables.sliceTwistPrune, slices * 2187, _allMoves, phaseOne(tables.twistMove));
    });

    test('of the second phase, from the corners', () {
      _expectLeastMoves(
        tables.sliceUpRightFrontToDownLeftFrontParityPrune,
        orders * 20160 * 2,
        _phaseTwoMoves,
        phaseTwo(tables.upRightFrontToDownLeftFrontMove),
      );
    });

    test('of the second phase, from the edges', () {
      _expectLeastMoves(
        tables.sliceUpRightToDownFrontParityPrune,
        orders * 20160 * 2,
        _phaseTwoMoves,
        phaseTwo(tables.upRightToDownFrontMove),
      );
    });
  });
}
