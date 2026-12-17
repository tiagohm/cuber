import 'dart:math';
import 'dart:typed_data';

import 'package:cuber/src/algorithm.dart';
import 'package:cuber/src/cube.dart';
import 'package:cuber/src/move.dart';
import 'package:cuber/src/solution.dart';
import 'package:cuber/src/solver.dart';
import 'package:cuber/src/tables/tables.dart';

/// The state of a search, by the number of moves done.
final class _Search {
  final ax = Int32List(_length);
  final po = Int32List(_length);
  final flip = Int32List(_length);
  final twist = Int32List(_length);
  final slice = Int32List(_length);
  final parity = Int32List(_length);
  final upRightFrontToDownLeftFront = Int32List(_length);
  final frontRightToBottomRight = Int32List(_length);
  final upRightToUpLeft = Int32List(_length);
  final upBottomToDownFront = Int32List(_length);
  final upRightToDownFront = Int32List(_length);
  final minDistPhaseOne = Int32List(_length);
  final minDistPhaseTwo = Int32List(_length);

  /// The most moves of a search, as in the original algorithm: many more than
  /// the ones of the longest solution that it finds.
  static const maxDepth = 30;

  /// A state for each number of moves done, from none to [maxDepth].
  static const _length = maxDepth + 1;
}

/// Default instance of [KociembaSolver] class.
const KociembaSolver kociemba = KociembaSolver();

/// Herbert Kociemba's two-phase algorithm implementation.
final class KociembaSolver extends Solver {
  /// Creates an instance of [KociembaSolver] class.
  const KociembaSolver();

  /// The number of moves, which is the number of columns of the move tables.
  static const _moves = Tables.moves;
  static const _slices = Tables.slices;
  static const _sliceOrders = Tables.sliceOrders;

  /// Decodes the tables of the algorithm, which the first cube that is solved
  /// waits for otherwise.
  @override
  void warmUp() => Tables.instance;

  @override
  Solution? solve(Cube cube, {int maxDepth = Solver.defaultMaxDepth, Duration timeout = Solver.defaultTimeout}) {
    if (cube.isNotOk) {
      return null;
    }

    if (cube.isSolved) {
      return Solution.empty;
    }

    // A search never gets to that depth, so a larger one makes no difference.
    maxDepth = min(maxDepth, _Search.maxDepth);

    // In local variables, as everything that the loop of the search reads.
    final tables = Tables.instance;
    final flipMove = tables.flipMove;
    final twistMove = tables.twistMove;
    final sliceMove = tables.sliceMove;
    final sliceFlipPrune = tables.sliceFlipPrune;
    final sliceTwistPrune = tables.sliceTwistPrune;

    final search = _Search();
    final ax = search.ax;
    final po = search.po;
    final flip = search.flip;
    final twist = search.twist;
    final slice = search.slice;
    final minDist = search.minDistPhaseOne;

    final frontRightToBottomRight = cube.computeFrontRightToBottomRight();

    po[0] = 0;
    ax[0] = 0;
    flip[0] = cube.computeFlip();
    twist[0] = cube.computeTwist();
    slice[0] = frontRightToBottomRight ~/ 24;
    search.parity[0] = cube.computeCornerParity();
    search.upRightFrontToDownLeftFront[0] = cube.computeUpRightFrontToDownLeftFront();
    search.frontRightToBottomRight[0] = frontRightToBottomRight;
    search.upRightToUpLeft[0] = cube.computeUpRightToUpLeft();
    search.upBottomToDownFront[0] = cube.computeUpBottomToDownFront();
    minDist[1] = 1; // else failure for depth=1, n=0

    var n = 0;
    var busy = false;
    var depthPhaseOne = 1;
    final sw = Stopwatch()..start();
    final timeoutInMicroseconds = timeout.inMicroseconds;
    var exhausted = 0;

    while (true) {
      do {
        if ((depthPhaseOne - n > minDist[n + 1]) && !busy) {
          // Initialize next move
          if (ax[n] == 0 || ax[n] == 3) {
            ax[++n] = 1;
          } else {
            ax[++n] = 0;
          }

          po[n] = 1;
        } else if (++po[n] > 3) {
          do {
            // increment axis
            if (++ax[n] > 5) {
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
                  ax[n] = 0;
                  po[n] = 1;
                  busy = false;
                  break;
                }
              } else {
                n--;
                busy = true;
                break;
              }
            } else {
              po[n] = 1;
              busy = false;
            }
          } while (n != 0 && (ax[n - 1] == ax[n] || ax[n - 1] - 3 == ax[n]));
        } else {
          busy = false;
        }
      } while (busy);

      // compute new coordinates and new minDistPhaseOne
      // if minDistPhaseOne = 0, the H subgroup is reached
      final mv = 3 * ax[n] + po[n] - 1;
      final newSlice = sliceMove[slice[n] * _moves + mv];
      final newFlip = flipMove[flip[n] * _moves + mv];
      var dist = _pruning(sliceFlipPrune, _slices * newFlip + newSlice);

      slice[n + 1] = newSlice;
      flip[n + 1] = newFlip;

      // The search only goes on from this move if the largest of the two
      // distances lets it, so the other one is only read if this one does.
      if (dist < depthPhaseOne - n) {
        final newTwist = twistMove[twist[n] * _moves + mv];
        final twistDist = _pruning(sliceTwistPrune, _slices * newTwist + newSlice);

        twist[n + 1] = newTwist;
        if (twistDist > dist) dist = twistDist;
      }

      minDist[n + 1] = dist;

      // With `n >= depthPhaseOne - 1` instead, other initial solutions are found.
      if (dist == 0 && n >= depthPhaseOne - 5) {
        // instead of 10 any value > 5 is possible
        minDist[n + 1] = 10;
        int s;

        if (n == depthPhaseOne - 1 && (s = _phaseTwo(search, tables, depthPhaseOne, maxDepth)) >= 0) {
          if (s == depthPhaseOne ||
              (ax[depthPhaseOne - 1] != ax[depthPhaseOne] && ax[depthPhaseOne - 1] != ax[depthPhaseOne] + 3)) {
            final algorithm = _algorithm(search, s);
            return Solution(algorithm: algorithm, elapsedTime: sw.elapsed);
          }
        }
      }
    }
  }

  /// Searches the moves of the second phase after the [depthPhaseOne] moves
  /// of the first one.
  ///
  /// Returns the number of moves of the solution, or -1 if there is none of at
  /// most [maxDepth] moves.
  static int _phaseTwo(_Search search, Tables tables, int depthPhaseOne, int maxDepth) {
    // With 12 instead of 10, other initial solutions are found.
    final maxDepthPhaseTwo = min(10, maxDepth - depthPhaseOne);

    final upRightFrontToDownLeftFrontMove = tables.upRightFrontToDownLeftFrontMove;
    final frontRightToBottomRightMove = tables.frontRightToBottomRightMove;
    final upRightToDownFrontMove = tables.upRightToDownFrontMove;
    final cornerPrune = tables.sliceUpRightFrontToDownLeftFrontParityPrune;
    final edgePrune = tables.sliceUpRightToDownFrontParityPrune;

    final ax = search.ax;
    final po = search.po;
    final parity = search.parity;
    final upRightFrontToDownLeftFront = search.upRightFrontToDownLeftFront;
    final frontRightToBottomRight = search.frontRightToBottomRight;
    final upRightToDownFront = search.upRightToDownFront;
    final minDist = search.minDistPhaseTwo;

    for (var i = 0; i < depthPhaseOne; i++) {
      final mv = 3 * ax[i] + po[i] - 1;
      upRightFrontToDownLeftFront[i + 1] =
          upRightFrontToDownLeftFrontMove[upRightFrontToDownLeftFront[i] * _moves + mv];
      frontRightToBottomRight[i + 1] = frontRightToBottomRightMove[frontRightToBottomRight[i] * _moves + mv];
      // A quarter turn, which is the first or the third turn of a face,
      // changes the parity.
      parity[i + 1] = parity[i] ^ (po[i] & 1);
    }

    final d1 = _pruning(
      cornerPrune,
      (24 * upRightFrontToDownLeftFront[depthPhaseOne] + frontRightToBottomRight[depthPhaseOne]) * 2 +
          parity[depthPhaseOne],
    );

    if (d1 > maxDepthPhaseTwo) return -1;

    final upRightToUpLeftMove = tables.upRightToUpLeftMove;
    final upBottomToDownFrontMove = tables.upBottomToDownFrontMove;
    final upRightToUpLeft = search.upRightToUpLeft;
    final upBottomToDownFront = search.upBottomToDownFront;

    for (var i = 0; i < depthPhaseOne; i++) {
      final mv = 3 * ax[i] + po[i] - 1;
      upRightToUpLeft[i + 1] = upRightToUpLeftMove[upRightToUpLeft[i] * _moves + mv];
      upBottomToDownFront[i + 1] = upBottomToDownFrontMove[upBottomToDownFront[i] * _moves + mv];
    }

    upRightToDownFront[depthPhaseOne] =
        tables.merge[upRightToUpLeft[depthPhaseOne] * Tables.mergeSize + upBottomToDownFront[depthPhaseOne]];

    final d2 = _pruning(
      edgePrune,
      (24 * upRightToDownFront[depthPhaseOne] + frontRightToBottomRight[depthPhaseOne]) * 2 + parity[depthPhaseOne],
    );

    if (d2 > maxDepthPhaseTwo) return -1;

    minDist[depthPhaseOne] = max(d1, d2);

    // already solved
    if (minDist[depthPhaseOne] == 0) {
      return depthPhaseOne;
    }

    // now set up search

    var depthPhaseTwo = 1;
    var n = depthPhaseOne;
    var busy = false;

    po[depthPhaseOne] = 0;
    ax[depthPhaseOne] = 0;
    minDist[n + 1] = 1;

    int dist;

    do {
      do {
        if ((depthPhaseOne + depthPhaseTwo - n > minDist[n + 1]) && !busy) {
          // Initialize next move
          if (ax[n] == 0 || ax[n] == 3) {
            ax[++n] = 1;
            po[n] = 2;
          } else {
            ax[++n] = 0;
            po[n] = 1;
          }
        } else if ((ax[n] == 0 || ax[n] == 3) ? (++po[n] > 3) : ((po[n] = po[n] + 2) > 3)) {
          // increment axis
          do {
            if (++ax[n] > 5) {
              if (n == depthPhaseOne) {
                if (depthPhaseTwo >= maxDepthPhaseTwo) {
                  return -1;
                } else {
                  depthPhaseTwo++;
                  ax[n] = 0;
                  po[n] = 1;
                  busy = false;
                  break;
                }
              } else {
                n--;
                busy = true;
                break;
              }
            } else {
              if (ax[n] == 0 || ax[n] == 3) {
                po[n] = 1;
              } else {
                po[n] = 2;
              }

              busy = false;
            }
          } while (n != depthPhaseOne && (ax[n - 1] == ax[n] || ax[n - 1] - 3 == ax[n]));
        } else {
          busy = false;
        }
      } while (busy);

      final mv = 3 * ax[n] + po[n] - 1;
      final newSlice = frontRightToBottomRightMove[frontRightToBottomRight[n] * _moves + mv];
      final newParity = parity[n] ^ (po[n] & 1);
      final newEdges = upRightToDownFrontMove[upRightToDownFront[n] * _moves + mv];

      dist = _pruning(edgePrune, (_sliceOrders * newEdges + newSlice) * 2 + newParity);

      frontRightToBottomRight[n + 1] = newSlice;
      parity[n + 1] = newParity;
      upRightToDownFront[n + 1] = newEdges;

      // As in the first phase, the other distance is only read if this one
      // lets the search go on.
      if (dist < depthPhaseOne + depthPhaseTwo - n) {
        final newCorners = upRightFrontToDownLeftFrontMove[upRightFrontToDownLeftFront[n] * _moves + mv];
        final cornerDist = _pruning(cornerPrune, (_sliceOrders * newCorners + newSlice) * 2 + newParity);

        upRightFrontToDownLeftFront[n + 1] = newCorners;
        if (cornerDist > dist) dist = cornerDist;
      }

      minDist[n + 1] = dist;
    } while (dist != 0);

    return depthPhaseOne + depthPhaseTwo;
  }

  /// The value at [index] in a pruning [table], which has two in each byte.
  static int _pruning(Uint8List table, int index) => (table[index >> 1] >> ((index & 1) << 2)) & 0x0f;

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
