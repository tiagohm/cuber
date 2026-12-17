<p align="center">
<img src="https://raw.githubusercontent.com/tiagohm/cuber/master/cube.svg" height="128" alt="Cuber" />
</p>
<h1 align="center">Cuber</h1>

<p align="center">
<a href="https://pub.dev/packages/cuber"><img alt="pub package" src="https://img.shields.io/pub/v/cuber"></a>
<a href="https://github.com/tiagohm/cuber/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/tiagohm/cuber/actions/workflows/ci.yml/badge.svg"></a>
<a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
</p>

A pure Dart implementation of Herbert Kociemba's two-phase algorithm for
solving the Rubik's Cube, inspired by the C implementations of
[muodov/kociemba](https://github.com/muodov/kociemba) and
[tremwil/TwoPhaseSolver](https://github.com/tremwil/TwoPhaseSolver).

- **No dependencies**: works anywhere Dart runs — the Dart VM, Flutter (mobile
  and desktop), and the web.
- **Fast**: a solution of at most 25 moves takes a few tens of milliseconds.
  The tables of the algorithm are precomputed, so there is no setup to wait
  for.
- **Shorter solutions on demand**: a stream gives shorter and shorter
  solutions for as long as you let it search.
- **More than solving**: moves, algorithms in the usual notation, random
  cubes and scrambles, patterns, validation, JSON and SVG images of the cube.

## Installation

```sh
dart pub add cuber
```

## Usage

### Creating a cube

```dart
import 'package:cuber/cuber.dart';

// The solved cube.
const solved = Cube.solved;

// From the colors of its facelets (see "Cube string notation" below).
final cube = Cube.from('BLRRULDLR FDDBRFLFR FFUBFULRD BBFUDRFRB LDRULDUFU BBDDBLUUL');

// From any other names of the colors, like their initials: each one is the
// color of the face whose center has it.
final sameCube = Cube.fromStickers('BORRWOYOR GYYBRGOGR GGWBGWORY BBGWYRGRB OYRWOYWGW BBYYBOWWO');

// Any cube, each one as likely as the others.
final random = Cube.random();

// After 20 random moves.
final scrambled = Cube.scrambled();

// Predefined patterns, which `Cube.patterns` has by their names.
final checkerboard = Cube.checkerboard;
final cubeInCube = Cube.cubeInCube;
```

The cube may be given in any orientation: `Cube.from` and `Cube.of` rotate it
until the `U` center is on the up face and the `R` center is on the right face.

A cube that was assembled wrongly, or whose colors were read wrongly, can't be
solved. Check it with `verify`:

```dart
if (cube.isNotOk) {
  print(cube.verify()); // CubeStatus.twistedCorner, for example.
}
```

`Cube.from` and `Cube.of` throw an `ArgumentError` for what can't be a cube at
all: a definition without 54 colors, or whose centers aren't the six colors.
`Cube.tryFrom` and `Cube.tryOf` return `null` instead.

### Moves and algorithms

A `Cube` is immutable: turning a face returns another cube.

```dart
final cube = Cube.solved.move(Move.front).move(Move.rightDouble).move(Move.upInv);

// An algorithm is a list of moves.
final algorithm = Algorithm.parse("R U R' U'");
final other = Cube.solved.apply(algorithm);

// Six times, it takes the cube back to where it was.
print(Cube.solved.apply(algorithm, n: 6).isSolved); // true

// The cube after each move, as to show them one by one.
for (final step in algorithm.steps(Cube.solved)) {
  print(step.definition);
}

// Algorithms can be added, inverted and simplified.
final twice = algorithm + algorithm;
final back = algorithm.inverse(); // U R U' R'
final nothing = (algorithm + back).simplify(); // No moves.
```

`Algorithm.parse` reads the usual notation, with the turns of two layers (`r`
or `Rw`), the turns of the layers between two faces (`M`, `E` and `S`) and the
rotations of the cube (`x`, `y` and `z`). As a `Move` is the turn of a face,
they become the turns of faces that do the same to the cube:

```dart
print(Algorithm.parse("r U r'")); // L F L'
print(Algorithm.parse('M2 U M2 U2 M2 U M2')); // R2 L2 D R2 L2 U2 R2 L2 D R2 L2
```

`Algorithm.tryParse` and `Move.tryParse` return `null` for a text that is not
valid, instead of throwing.

### Solving

```dart
// The first solution found, in at most 25 moves.
// It is null if there is none or if the timeout (30 seconds) is exceeded.
final solution = cube.solve();
print(solution); // U D R F U D2 R' U F' U' B' L2 U L2 U' R2 U2 B2 L2 U F2
print(solution?.length); // 21

// With other limits.
final shorter = cube.solve(maxDepth: 20, timeout: const Duration(minutes: 1));

// The shortest one that is found in a second, or the first one of at most 20
// moves.
final best = cube.solveBest(timeout: const Duration(seconds: 1));

// Shorter and shorter solutions, until the timeout is exceeded.
await for (final s in cube.solveDeeply(timeout: const Duration(minutes: 1))) {
  print('${s.length} moves in ${s.elapsedTime}: $s');
}
```

The search is synchronous and may take long with a low `maxDepth`. In an
application, run it in another isolate, with `Isolate.run` or Flutter's
`compute`.

The first cube that is solved waits for the tables of the algorithm to be
decoded. `kociemba.warmUp()` decodes them before, when it suits the
application.

### From a cube to another

`solveTo` finds the moves that take a cube to another one, instead of to the
solved cube, and `solveDeeplyTo` finds shorter and shorter ones:

```dart
final from = Cube.from('UUFLUFBULDLRURUUFBUBBFFLDBRFDBLDRDRRFDLBLDFBRURLFBRDDL');
final to = Cube.from('RRRUUFRLBLDFRRDULLUBDBFUULLRUFFDFLLDBFBRLUURFDDDBBBFDB');
final solution = from.solveTo(to, maxDepth: 20);
```

From the solved cube, they are a scramble: for a random cube, as in a
competition, or for a case, like the one that an algorithm solves.

```dart
// The moves to a random cube.
final scramble = Cube.solved.solveTo(Cube.random());

// The case of the last layer that Sune solves.
final sune = Algorithm.parse("R U R' U R U2 R'");
final suneCase = sune.inverse().apply(Cube.solved);

print(Cube.solved.solveTo(suneCase)); // R U2 R' U' R U' R'
```

The same cubes always give the same moves. They are the solution of the cube
that `from.patternize(to)` gives.

### Reading the cube

```dart
// The colors of a face, row by row, and of a facelet.
final up = cube.face(Color.up);
final center = cube.colorAt(Facelet.f5);

// The piece that is in a position, and how it is turned there.
final (:corner, :orientation) = cube.cornerAt(Corner.upRightFront);
final flipped = cube.edgeAt(Edge.upFront).orientation == 1;

// The facelets of a position, and the colors of a piece.
print(Corner.upRightFront.facelets); // [Facelet.u9, Facelet.r1, Facelet.f3]
print(Edge.upFront.colors); // [Color.up, Color.front]
```

### JSON and SVG

```dart
// To and from a JSON object.
final json = cube.toJson();
final same = Cube.fromJson(json);

// An SVG image of the cube, showing its up, right and front faces.
final svg = cube.svg(width: 512, height: 512);
File('cube.svg').writeAsStringSync(svg);

// Rotated first, to show other faces.
final back = cube.svg(orientation: const [Rotation.y(2)]);

// Or of its six faces, unfolded.
final net = cube.svgNet();
```

## Cube string notation

```
             |************|
             |*U1**U2**U3*|
             |************|
             |*U4**U5**U6*|
             |************|
             |*U7**U8**U9*|
 ************|************|************|************
 *L1**L2**L3*|*F1**F2**F3*|*R1**R2**R3*|*B1**B2**B3*
 ************|************|************|************
 *L4**L5**L6*|*F4**F5**F6*|*R4**R5**R6*|*B4**B5**B6*
 ************|************|************|************
 *L7**L8**L9*|*F7**F8**F9*|*R7**R8**R9*|*B7**B8**B9*
 ************|************|************|************
             |*D1**D2**D3*|
             |************|
             |*D4**D5**D6*|
             |************|
             |*D7**D8**D9*|
             |************|
```

A cube definition string "UBL..." means that in position U1 we have the
U-color, in position U2 we have the B-color, in position U3 we have the L-color
etc., in the order `U1`…`U9`, `R1`…`R9`, `F1`…`F9`, `D1`…`D9`, `L1`…`L9` and
`B1`…`B9`. The color of a facelet is the letter of the face whose center has
that color.

So, for example, the definition of a solved cube is
`UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB`.

A solution is a list of moves: the letter of the face to turn clockwise,
followed by `'` if it's turned counterclockwise or by `2` if it's turned twice.

## Performance

For 200 random cubes, compiled ahead of time (`dart compile exe`) with Dart
3.14 on an Intel Core i5-6500T:

| Solution                         | Time per cube | Moves, on average |
| -------------------------------- | ------------: | ----------------: |
| Of at most 25 moves, the default |         22 ms |              20.7 |
| Of at most 21 moves              |         47 ms |              20.5 |

A lower `maxDepth` takes the search much further: a solution of 18 moves took
3.7 seconds for the cube of the example. In a Chromium browser, compiled to
JavaScript or to WebAssembly, the times were about 30% longer.

The tables of the algorithm take 6 MB of the package and of a compiled program.
They are decoded when the first cube is solved, which took 12 ms there, and
from 50 to 80 ms in the browser, and then take 4.4 MB of memory. Numbers change
with the machine and the cubes.

## Development

```sh
dart pub get
dart format .
dart analyze --fatal-infos
dart test                          # VM
dart test -p chrome                # web, JavaScript
dart test -p chrome -c dart2wasm   # web, WebAssembly
```

The benchmark is meant to run compiled ahead of time:

```sh
dart compile exe benchmark/solve_benchmark.dart -o build/bench.exe && build/bench.exe
```

The tables of the algorithm in `lib/src/tables` are generated, and never edited
by hand. The tool computes them from the moves of the cube, and with `check` it
compares them with the ones of the package:

```sh
dart run tool/generate_tables.dart && dart format lib/src/tables
dart run tool/generate_tables.dart check
```

## License

[MIT](LICENSE)
