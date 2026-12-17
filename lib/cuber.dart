/// A pure Dart implementation of Herbert Kociemba's two-phase algorithm for
/// solving the Rubik's Cube.
///
/// Create a `Cube` from its facelets with `Cube.from`, turn its faces with
/// `Cube.move` or an `Algorithm`, and solve it with `Cube.solve`.
library;

export 'src/algorithm.dart';
export 'src/axis.dart';
export 'src/color.dart';
export 'src/corner.dart';
export 'src/cube.dart';
export 'src/edge.dart';
export 'src/facelet.dart';
export 'src/kociemba_solver.dart';
export 'src/move.dart';
export 'src/rotation.dart';
export 'src/solution.dart';
export 'src/solver.dart';
