// ignore_for_file: avoid_print

import 'package:cuber/cuber.dart';

/// Solves the cube given as argument, as the colors of its facelets in the
/// order U, R, F, D, L and B, or a scrambled one without arguments.
///
///     dart run example/main.dart BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL
Future<void> main(List<String> args) async {
  final cube = args.isEmpty ? Cube.scrambled() : Cube.from(args.first);

  print(cube.prettyDefinition);

  if (cube.isNotOk) {
    print('Invalid cube: ${cube.verify().name}');
    return;
  }

  // The first solution found, in at most 25 moves.
  final solution = cube.solve();
  print('Solution: $solution (${solution?.length} moves)');

  // Shorter and shorter solutions, for at most 10 seconds.
  await for (final s in cube.solveDeeply(timeout: const Duration(seconds: 10))) {
    print('[${s.elapsedTime}]: (${s.length} moves) $s');
  }
}
