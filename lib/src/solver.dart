import 'package:cuber/src/cube.dart';
import 'package:cuber/src/solution.dart';

/// Represents a [Cube] solver algorithm.
abstract class Solver {
  /// Creates a [Solver].
  const Solver();

  /// Default maximum number of [Solution]'s moves.
  static const defaultMaxDepth = 25;

  /// Default timeout for solve the [Cube].
  static const defaultTimeout = Duration(seconds: 30);

  /// Default number of moves at which [solveBest] stops: no cube needs more.
  static const defaultTargetLength = 20;

  /// Gets this solver ready to solve, if there is something for it to do
  /// before the first cube, so that it doesn't wait for it.
  void warmUp() {}

  /// Returns the [Solution] for the [cube] with a maximum of
  /// [maxDepth] moves
  /// or `null` if the [timeout] is exceeded or there is no [Solution].
  ///
  /// Returns [Solution.empty] if the [cube] is already solved.
  Solution? solve(Cube cube, {int maxDepth = defaultMaxDepth, Duration timeout = defaultTimeout});

  /// Returns the shortest [Solution] that is found for the [cube] until it
  /// has at most [targetLength] moves or the [timeout] is exceeded, or `null`
  /// if none is found.
  ///
  /// It solves the [cube] again and again, each time in less moves than the
  /// time before, as [solveDeeply] does.
  Solution? solveBest(Cube cube, {int targetLength = defaultTargetLength, Duration timeout = defaultTimeout}) {
    final sw = Stopwatch()..start();
    Solution? best;
    var maxDepth = defaultMaxDepth;

    while (maxDepth > 0) {
      final s = solve(cube, maxDepth: maxDepth, timeout: timeout - sw.elapsed);

      if (s == null) break;

      best = Solution(algorithm: s.algorithm, elapsedTime: sw.elapsed);

      if (s.length <= targetLength) break;

      // Less moves each time, whatever the solver returns.
      maxDepth = (s.length < maxDepth ? s.length : maxDepth) - 1;
    }

    return best;
  }

  /// Gets the [Solution]s as much as possible until the
  /// minimum number of moves is reached or the [timeout] is exceeded.
  Stream<Solution> solveDeeply(Cube cube, {Duration timeout = defaultTimeout}) async* {
    var maxDepth = defaultMaxDepth;
    final solutions = <Solution>{};
    final sw = Stopwatch()..start();

    while (maxDepth > 0 && sw.elapsed < timeout) {
      final s = solve(cube, maxDepth: maxDepth, timeout: timeout - sw.elapsed);

      if (s == null || s.isEmpty) break;

      if (solutions.add(s)) {
        yield Solution(algorithm: s.algorithm, elapsedTime: sw.elapsed);
        maxDepth = s.length - 1;
      } else {
        maxDepth--;
      }
    }
  }
}
