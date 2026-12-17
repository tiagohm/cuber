import 'dart:math';

import 'package:cuber/src/algorithm.dart';
import 'package:cuber/src/cube.dart';
import 'package:cuber/src/move.dart';
import 'package:cuber/src/solution.dart';
import 'package:cuber/src/solver.dart';
import 'package:cuber/src/tables/flip_move_table.dart';
import 'package:cuber/src/tables/front_right_to_bottom_right_move_table.dart';
import 'package:cuber/src/tables/merge_up_right_to_up_left_and_up_bottom_to_down_front_table.dart';
import 'package:cuber/src/tables/parity_table.dart';
import 'package:cuber/src/tables/slice_flip_prune_table.dart';
import 'package:cuber/src/tables/slice_twist_prune_table.dart';
import 'package:cuber/src/tables/slice_up_right_front_to_down_left_front_parity_prune_table.dart';
import 'package:cuber/src/tables/slice_up_right_to_down_front_parity_prune_table.dart';
import 'package:cuber/src/tables/twist_move_table.dart';
import 'package:cuber/src/tables/up_bottom_to_down_front_move_table.dart';
import 'package:cuber/src/tables/up_right_front_to_down_left_front_move_table.dart';
import 'package:cuber/src/tables/up_right_to_down_front_move_table.dart';
import 'package:cuber/src/tables/up_right_to_up_left_move_table.dart';

/// The state of a search, by the number of moves done.
final class _Search {
  /// A search of at most [maxDepth] moves, whose last state is at [maxDepth].
  _Search() : this._(maxDepth + 1);

  _Search._(int length)
    : ax = List.filled(length, 0),
      po = List.filled(length, 0),
      flip = List.filled(length, 0),
      twist = List.filled(length, 0),
      slice = List.filled(length, 0),
      parity = List.filled(length, 0),
      upRightFrontToDownLeftFront = List.filled(length, 0),
      frontRightToBottomRight = List.filled(length, 0),
      upRightToUpLeft = List.filled(length, 0),
      upBottomToDownFront = List.filled(length, 0),
      upRightToDownFront = List.filled(length, 0),
      minDistPhaseOne = List.filled(length, 0),
      minDistPhaseTwo = List.filled(length, 0);

  final List<int> ax;
  final List<int> po;
  final List<int> flip;
  final List<int> twist;
  final List<int> slice;
  final List<int> parity;
  final List<int> upRightFrontToDownLeftFront;
  final List<int> frontRightToBottomRight;
  final List<int> upRightToUpLeft;
  final List<int> upBottomToDownFront;
  final List<int> upRightToDownFront;
  final List<int> minDistPhaseOne;
  final List<int> minDistPhaseTwo;

  /// The most moves of a search, as in the original algorithm: many more than
  /// the ones of the longest solution that it finds.
  static const maxDepth = 30;
}

/// Default instance of [KociembaSolver] class.
const KociembaSolver kociemba = KociembaSolver();

/// Herbert Kociemba's two-phase algorithm implementation.
final class KociembaSolver extends Solver {
  /// Creates an instance of [KociembaSolver] class.
  const KociembaSolver();

  @override
  Solution? solve(Cube cube, {int maxDepth = Solver.defaultMaxDepth, Duration timeout = Solver.defaultTimeout}) {
    if (cube.isNotOk) {
      return null;
    }

    if (cube.isSolved) {
      return Solution.empty;
    }

    final twist = cube.computeTwist();
    final flip = cube.computeFlip();
    final parity = cube.computeCornerParity();
    final frontRightToBottomRight = cube.computeFrontRightToBottomRight();
    final upRightFrontToDownLeftFront = cube.computeUpRightFrontToDownLeftFront();
    final upRightToUpLeft = cube.computeUpRightToUpLeft();
    final upBottomToDownFront = cube.computeUpBottomToDownFront();
    // final upRightToDownFront = cube.computeUpRightToDownFront();

    // A search never gets to that depth, so a larger one makes no difference.
    maxDepth = min(maxDepth, _Search.maxDepth);

    final search = _Search();
    search.po[0] = 0;
    search.ax[0] = 0;
    search.flip[0] = flip;
    search.twist[0] = twist;
    search.parity[0] = parity;
    search.slice[0] = frontRightToBottomRight ~/ 24;
    search.upRightFrontToDownLeftFront[0] = upRightFrontToDownLeftFront;
    search.frontRightToBottomRight[0] = frontRightToBottomRight;
    search.upRightToUpLeft[0] = upRightToUpLeft;
    search.upBottomToDownFront[0] = upBottomToDownFront;
    search.minDistPhaseOne[1] = 1; // else failure for depth=1, n=0

    var n = 0;
    var busy = false;
    var depthPhaseOne = 1;
    final sw = Stopwatch()..start();
    final timeoutInMicroseconds = timeout.inMicroseconds;
    var exhausted = 0;

    while (true) {
      do {
        if ((depthPhaseOne - n > search.minDistPhaseOne[n + 1]) && !busy) {
          // Initialize next move
          if (search.ax[n] == 0 || search.ax[n] == 3) {
            search.ax[++n] = 1;
          } else {
            search.ax[++n] = 0;
          }

          search.po[n] = 1;
        } else if (++search.po[n] > 3) {
          do {
            // increment axis
            if (++search.ax[n] > 5) {
              // Checked wherever the search goes back, and not only at its
              // first move, where it would wait for the end of a depth: each
              // one takes many times as long as the one before it. The clock
              // is only read once in 1024 times, which take less than a
              // millisecond, starting with the first one.
              if ((exhausted++ & 0x3ff) == 0 && sw.elapsedMicroseconds > timeoutInMicroseconds) {
                return null;
              }

              if (n == 0) {
                if (depthPhaseOne >= maxDepth) {
                  return null;
                } else {
                  depthPhaseOne++;
                  search.ax[n] = 0;
                  search.po[n] = 1;
                  busy = false;
                  break;
                }
              } else {
                n--;
                busy = true;
                break;
              }
            } else {
              search.po[n] = 1;
              busy = false;
            }
          } while (n != 0 && (search.ax[n - 1] == search.ax[n] || search.ax[n - 1] - 3 == search.ax[n]));
        } else {
          busy = false;
        }
      } while (busy);

      // compute new coordinates and new minDistPhaseOne
      // if minDistPhaseOne = 0, the H subgroup is reached
      final mv = 3 * search.ax[n] + search.po[n] - 1;
      search.flip[n + 1] = flipMoveTable[search.flip[n]][mv];
      search.twist[n + 1] = twistMoveTable[search.twist[n]][mv];
      search.slice[n + 1] = frontRightToBottomRightMoveTable[search.slice[n] * 24][mv] ~/ 24;
      search.minDistPhaseOne[n + 1] = max(
        _pruning(sliceFlipPrunTable, 495 * search.flip[n + 1] + search.slice[n + 1]),
        _pruning(sliceTwistPrunTable, 495 * search.twist[n + 1] + search.slice[n + 1]),
      );

      // With `n >= depthPhaseOne - 1` instead, other initial solutions are found.
      if (search.minDistPhaseOne[n + 1] == 0 && n >= depthPhaseOne - 5) {
        // instead of 10 any value > 5 is possible
        search.minDistPhaseOne[n + 1] = 10;
        int s;

        if (n == depthPhaseOne - 1 && (s = _phaseTwo(search, depthPhaseOne, maxDepth)) >= 0) {
          if (s == depthPhaseOne ||
              (search.ax[depthPhaseOne - 1] != search.ax[depthPhaseOne] &&
                  search.ax[depthPhaseOne - 1] != search.ax[depthPhaseOne] + 3)) {
            final algorithm = _algorithm(search, s);
            return Solution(algorithm: algorithm, elapsedTime: sw.elapsed);
          }
        }
      }
    }
  }

  static int _phaseTwo(_Search search, int depthPhaseOne, int maxDepth) {
    // With 12 instead of 10, other initial solutions are found.
    final maxDepthPhaseTwo = min(10, maxDepth - depthPhaseOne);

    for (var i = 0; i < depthPhaseOne; i++) {
      final mv = 3 * search.ax[i] + search.po[i] - 1;
      search.upRightFrontToDownLeftFront[i + 1] =
          upRightFrontToDownLeftFrontMoveTable[search.upRightFrontToDownLeftFront[i]][mv];
      search.frontRightToBottomRight[i + 1] = frontRightToBottomRightMoveTable[search.frontRightToBottomRight[i]][mv];
      search.parity[i + 1] = parityTable[search.parity[i]][mv];
    }

    final d1 = _pruning(
      sliceUpRightFrontToDownLeftFrontParityPrunTable,
      (24 * search.upRightFrontToDownLeftFront[depthPhaseOne] + search.frontRightToBottomRight[depthPhaseOne]) * 2 +
          search.parity[depthPhaseOne],
    );

    if (d1 > maxDepthPhaseTwo) return -1;

    for (var i = 0; i < depthPhaseOne; i++) {
      final mv = 3 * search.ax[i] + search.po[i] - 1;
      search.upRightToUpLeft[i + 1] = upRightToUpLeftMoveTable[search.upRightToUpLeft[i]][mv];
      search.upBottomToDownFront[i + 1] = upBottomToDownFrontMoveTable[search.upBottomToDownFront[i]][mv];
    }

    search.upRightToDownFront[depthPhaseOne] =
        mergeUpRightToUpLeftAndUpBottomToDownFrontTable[search.upRightToUpLeft[depthPhaseOne]][search
            .upBottomToDownFront[depthPhaseOne]];

    final d2 = _pruning(
      sliceUpRightToDownFrontParityPrunTable,
      (24 * search.upRightToDownFront[depthPhaseOne] + search.frontRightToBottomRight[depthPhaseOne]) * 2 +
          search.parity[depthPhaseOne],
    );

    if (d2 > maxDepthPhaseTwo) return -1;

    search.minDistPhaseTwo[depthPhaseOne] = max(d1, d2);

    // already solved
    if (search.minDistPhaseTwo[depthPhaseOne] == 0) {
      return depthPhaseOne;
    }

    // now set up search

    var depthPhaseTwo = 1;
    var n = depthPhaseOne;
    var busy = false;

    search.po[depthPhaseOne] = 0;
    search.ax[depthPhaseOne] = 0;
    search.minDistPhaseTwo[n + 1] = 1;

    do {
      do {
        if ((depthPhaseOne + depthPhaseTwo - n > search.minDistPhaseTwo[n + 1]) && !busy) {
          // Initialize next move
          if (search.ax[n] == 0 || search.ax[n] == 3) {
            search.ax[++n] = 1;
            search.po[n] = 2;
          } else {
            search.ax[++n] = 0;
            search.po[n] = 1;
          }
        } else if ((search.ax[n] == 0 || search.ax[n] == 3)
            ? (++search.po[n] > 3)
            : ((search.po[n] = search.po[n] + 2) > 3)) {
          // increment axis
          do {
            if (++search.ax[n] > 5) {
              if (n == depthPhaseOne) {
                if (depthPhaseTwo >= maxDepthPhaseTwo) {
                  return -1;
                } else {
                  depthPhaseTwo++;
                  search.ax[n] = 0;
                  search.po[n] = 1;
                  busy = false;
                  break;
                }
              } else {
                n--;
                busy = true;
                break;
              }
            } else {
              if (search.ax[n] == 0 || search.ax[n] == 3) {
                search.po[n] = 1;
              } else {
                search.po[n] = 2;
              }

              busy = false;
            }
          } while (n != depthPhaseOne && (search.ax[n - 1] == search.ax[n] || search.ax[n - 1] - 3 == search.ax[n]));
        } else {
          busy = false;
        }
      } while (busy);

      final mv = 3 * search.ax[n] + search.po[n] - 1;

      search.upRightFrontToDownLeftFront[n + 1] =
          upRightFrontToDownLeftFrontMoveTable[search.upRightFrontToDownLeftFront[n]][mv];
      search.frontRightToBottomRight[n + 1] = frontRightToBottomRightMoveTable[search.frontRightToBottomRight[n]][mv];
      search.parity[n + 1] = parityTable[search.parity[n]][mv];
      search.upRightToDownFront[n + 1] = upRightToDownFrontMoveTable[search.upRightToDownFront[n]][mv];

      search.minDistPhaseTwo[n + 1] = max(
        _pruning(
          sliceUpRightToDownFrontParityPrunTable,
          (24 * search.upRightToDownFront[n + 1] + search.frontRightToBottomRight[n + 1]) * 2 + search.parity[n + 1],
        ),
        _pruning(
          sliceUpRightFrontToDownLeftFrontParityPrunTable,
          (24 * search.upRightFrontToDownLeftFront[n + 1] + search.frontRightToBottomRight[n + 1]) * 2 +
              search.parity[n + 1],
        ),
      );
    } while (search.minDistPhaseTwo[n + 1] != 0);

    return depthPhaseOne + depthPhaseTwo;
  }

  static int _pruning(List<int> table, int index) {
    if ((index & 1) == 0) {
      return table[index ~/ 2] & 0x0f;
    } else {
      return (table[index ~/ 2] >> 4) & 0x0f;
    }
  }

  static const _moveTable = [
    [Move.up, Move.upDouble, Move.upInv],
    [Move.right, Move.rightDouble, Move.rightInv],
    [Move.front, Move.frontDouble, Move.frontInv],
    [Move.down, Move.downDouble, Move.downInv],
    [Move.left, Move.leftDouble, Move.leftInv],
    [Move.bottom, Move.bottomDouble, Move.bottomInv],
  ];

  static Algorithm _algorithm(_Search search, int length) {
    final moves = <Move>[];

    for (var i = 0; i < length; i++) {
      moves.add(_moveTable[search.ax[i]][search.po[i] - 1]);
    }

    return Algorithm(moves: moves);
  }
}
