## 1.0.0

This release modernizes the package for Dart 3.

### Breaking changes

- Requires Dart 3.8 or later.
- `Cube`, `Move`, `Algorithm`, `Rotation`, `Solution` and `KociembaSolver` are
  now `final` classes and can no longer be extended or implemented.
- Those classes no longer extend `Equatable`, so `props` and `stringify` are
  gone. They are still compared by value. The package has no dependencies
  anymore.
- `Cube.fromJson` takes a `Map<String, dynamic>`.
- `Cube.toString()` returns the definition of the cube, instead of `Cube`.
- An `Algorithm` throws an `UnsupportedError` when it is changed, as the other
  unmodifiable lists do, instead of an `UnimplementedError`.
- `Move.parse` rejects a move whose second character isn't `'` or `2`.
  Before, `U3` was read as `U`.
- `Cube.from` and `Cube.of` throw an `ArgumentError` when the centers of the
  faces aren't the ones of a cube. Before, the centers were only used to
  reorient the cube.
- `Cube.fromJson` throws an `ArgumentError` when the object isn't the one of a
  cube, instead of a `TypeError`, a `RangeError` or a broken cube.
- The methods that make a cube from a coordinate, like `Cube.twist`, throw a
  `RangeError` when it's out of range.

### Fixes

- The `timeout` of `solve` and `solveDeeply` is no longer exceeded. It was only
  checked between the depths of the search, each of which takes many times as
  long as the one before it, so a search could go on long after its timeout.
- `Cube.from` and `Cube.of` no longer take colors that no piece of the cube has
  for a valid cube. A corner or an edge with wrong colors could be read as the
  piece of that place, as in the solved cube, and a corner seen in a mirror was
  read as another corner. Now those cubes have a piece twice, so they are
  never ok: `verify` finds a missing corner or edge in them.
- `Cube.frontRightToBottomRight` now places the edges of the up and down faces.
  It left the same edge in their eight places.
- The methods that compute a coordinate from the places of the pieces, like
  `Cube.computeUpRightToDownFront`, throw a `StateError` for a cube with
  missing pieces. Before, they could never return.
- Fixed the reorientation of `Cube.from`, `Cube.of` and
  `Rotation.correctOrientation`, which only gave the right cube for 8 of the
  24 orientations.
- `Rotation.z` now rotates on the Z axis. It rotated on X.
- A `Rotation` with less than -4 turns now has the right number of turns:
  -5 turns are 3, not 1.
- The lists of the object returned by `Cube.toJson` are no longer the ones of
  the cube, which could be changed through them.

### Improvements

- New `random` parameter in `Cube.scrambled`, `Algorithm.scramble` and
  `Move.random`, for reproducible scrambles.
- `Algorithm.parse` ignores any whitespace, like tabs and line breaks, and the
  typographic apostrophe (`’`) and the prime (`′`) are read as `'`.
- `Rotation.rotate` and `Rotation.correctOrientation` always return a new list,
  and throw an `ArgumentError` for a list without 54 colors.
- Stricter static analysis, API documentation for every public member and a
  runnable example.

## 0.4.0

- Dart SDK >= 2.17.

## 0.3.0

- Null safety support.

## 0.2.0

- Implement auto-reorientation when using `Cube.from` and `Cube.of`.
- Support to generate SVG image of the cube.
- Add more predefined patterns.

## 0.1.1

- Drop `dart:isolate` dependency to support Flutter Web.
- Minor bug fix.

## 0.1.0

- Initial release.
