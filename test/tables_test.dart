import 'dart:math';

import 'package:cuber/cuber.dart';
import 'package:cuber/src/tables/flip_move_table.dart';
import 'package:cuber/src/tables/front_right_to_bottom_right_move_table.dart';
import 'package:cuber/src/tables/merge_up_right_to_up_left_and_up_bottom_to_down_front_table.dart';
import 'package:cuber/src/tables/parity_table.dart';
import 'package:cuber/src/tables/twist_move_table.dart';
import 'package:cuber/src/tables/up_bottom_to_down_front_move_table.dart';
import 'package:cuber/src/tables/up_right_front_to_down_left_front_move_table.dart';
import 'package:cuber/src/tables/up_right_to_down_front_move_table.dart';
import 'package:cuber/src/tables/up_right_to_up_left_move_table.dart';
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

/// The moves of the second phase of the algorithm, which keep the edges of
/// the up and down faces on them.
const _phaseTwoMoves = [
  Move.up, Move.upDouble, Move.upInv, Move.rightDouble, Move.frontDouble, //
  Move.down, Move.downDouble, Move.downInv, Move.leftDouble, Move.bottomDouble, //
];

/// Checks the rows of a move [table], one in each [step], against the moves
/// of the cube that [cube] makes from a coordinate, whose coordinate is given
/// by [coordinate].
void _expectMoves(
  List<List<int>> table,
  int rows,
  Cube Function(int index) cube,
  int Function(Cube cube) coordinate, {
  int step = 1,
  List<Move> moves = _moves,
}) {
  expect(table, hasLength(rows));

  for (var i = 0; i < rows; i += step) {
    final from = cube(i);
    expect(coordinate(from), i);

    for (final move in moves) {
      expect(table[i][_moves.indexOf(move)], coordinate(from.move(move)), reason: 'coordinate $i, move $move');
    }
  }
}

void main() {
  const solved = Cube.solved;

  test('twist', () {
    _expectMoves(twistMoveTable, 2187, solved.twist, (cube) => cube.computeTwist());
  });

  test('flip', () {
    _expectMoves(flipMoveTable, 2048, solved.flip, (cube) => cube.computeFlip());
  });

  test('front-right to bottom-right edges', () {
    _expectMoves(
      frontRightToBottomRightMoveTable,
      11880,
      solved.frontRightToBottomRight,
      (cube) => cube.computeFrontRightToBottomRight(),
      step: 7,
    );
  });

  test('up-right-front to down-left-front corners', () {
    _expectMoves(
      upRightFrontToDownLeftFrontMoveTable,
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
      upRightToDownFrontMoveTable,
      20160,
      solved.upRightToDownFront,
      (cube) => cube.computeUpRightToDownFront(),
      step: 13,
      moves: _phaseTwoMoves,
    );
  });

  test('up-right to up-left edges', () {
    _expectMoves(upRightToUpLeftMoveTable, 1320, solved.upRightToUpLeft, (cube) => cube.computeUpRightToUpLeft());
  });

  test('up-bottom to down-front edges', () {
    _expectMoves(
      upBottomToDownFrontMoveTable,
      1320,
      solved.upBottomToDownFront,
      (cube) => cube.computeUpBottomToDownFront(),
    );
  });

  test('parity', () {
    final random = Random(3);

    for (var i = 0; i < 20; i++) {
      final cube = Cube.scrambled(random: random);
      expect(cube.computeCornerParity(), cube.computeEdgeParity());

      for (final move in _moves) {
        expect(parityTable[cube.computeCornerParity()][_moves.indexOf(move)], cube.move(move).computeCornerParity());
      }
    }
  });

  test('merge of the up-right to up-left and up-bottom to down-front edges', () {
    final random = Random(4);
    var cube = solved;

    expect(mergeUpRightToUpLeftAndUpBottomToDownFrontTable, hasLength(336));

    // After the moves of the second phase, those six edges are on the up and
    // down faces, where the table merges their coordinates.
    for (var i = 0; i < 500; i++) {
      cube = cube.move(_phaseTwoMoves[random.nextInt(_phaseTwoMoves.length)]);

      expect(
        mergeUpRightToUpLeftAndUpBottomToDownFrontTable[cube.computeUpRightToUpLeft()][cube
            .computeUpBottomToDownFront()],
        cube.computeUpRightToDownFront(),
      );
    }
  });
}
