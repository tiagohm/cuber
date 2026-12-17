import 'dart:math';

import 'package:cuber/src/algorithm.dart';
import 'package:cuber/src/color.dart';
import 'package:cuber/src/corner.dart';
import 'package:cuber/src/edge.dart';
import 'package:cuber/src/facelet.dart';
import 'package:cuber/src/kociemba_solver.dart';
import 'package:cuber/src/list_equals.dart';
import 'package:cuber/src/move.dart';
import 'package:cuber/src/rotation.dart';
import 'package:cuber/src/solution.dart';
import 'package:cuber/src/solver.dart';
import 'package:cuber/src/tables/corner_move_table.dart';
import 'package:cuber/src/tables/edge_move_table.dart';

/// The [Cube]'s status.
enum CubeStatus {
  /// The cube is ok.
  ok,

  /// The cube has missing edges.
  missingEdge,

  /// The cube has twisted edge.
  twistedEdge,

  /// The cube has missing corners.
  missingCorner,

  /// The cube has twisted corner.
  twistedCorner,

  /// The cube has parity error.
  parityError,
}

/// The Rubik's [Cube].
///
/// A cube is immutable: the methods that change it return another cube.
/// Two cubes are equal if their corners and edges are in the same places, with
/// the same orientations.
final class Cube {
  /// Corner permutation.
  final List<Corner> _cp;

  /// Corner orientation.
  final List<int> _co;

  /// Edge permutation.
  final List<Edge> _ep;

  /// Edge orientation.
  final List<int> _eo;

  static const _defaultCornerPositions = [
    Corner.upRightFront,
    Corner.upFrontLeft,
    Corner.upLeftBottom,
    Corner.upBottomRight,
    Corner.downFrontRight,
    Corner.downLeftFront,
    Corner.downBottomLeft,
    Corner.downRightBottom,
  ];

  static const _defaultEdgePositions = [
    Edge.upRight,
    Edge.upFront,
    Edge.upLeft,
    Edge.upBottom,
    Edge.downRight,
    Edge.downFront,
    Edge.downLeft,
    Edge.downBottom,
    Edge.frontRight,
    Edge.frontLeft,
    Edge.bottomLeft,
    Edge.bottomRight,
  ];

  const Cube._({
    List<Corner> cp = _defaultCornerPositions,
    List<int> co = const [0, 0, 0, 0, 0, 0, 0, 0],
    List<Edge> ep = _defaultEdgePositions,
    List<int> eo = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  }) : _cp = cp,
       _co = co,
       _ep = ep,
       _eo = eo;

  /// The solved [Cube].
  static const solved = Cube._();

  /// Returns `true` if the [Cube] is solved.
  bool get isSolved => this == solved;

  /// Creates a [Cube] from the your [definition] string U..R..F..D..L..B.
  ///
  /// Whitespace is ignored, as the one that separates the faces.
  ///
  /// Throws an [ArgumentError] if the [definition] doesn't have the letters
  /// of 54 colors, or as [Cube.of] does. [Cube.tryFrom] returns `null`
  /// instead.
  factory Cube.from(String definition) {
    final colors = _colorsOf(definition);

    if (colors == null) {
      throw ArgumentError.value(definition, 'definition', 'Must have the letters of 54 colors');
    }

    return Cube.of(colors);
  }

  /// Creates a [Cube] from the your [definition] colors U..R..F..D..L..B.
  ///
  /// The cube may be in any orientation: it's rotated until the [Color.up]
  /// center is on the up face and the [Color.right] center is on the right
  /// face.
  ///
  /// Throws an [ArgumentError] if the [definition] doesn't have 54 colors, or
  /// if the centers of its faces aren't the ones of a cube: the six colors,
  /// around the cube as in the solved one. [Cube.tryOf] returns `null`
  /// instead.
  ///
  /// Where the colors of a corner or of an edge are not the ones of a piece
  /// of the cube, the cube gets a piece that it already has in another place.
  /// So it is not ok: [verify] returns [CubeStatus.missingEdge] or
  /// [CubeStatus.missingCorner], unless it finds a flipped edge before a
  /// missing corner.
  factory Cube.of(List<Color> definition) {
    if (definition.length != 54) {
      throw ArgumentError('The definition must have 54 colors, but has ${definition.length}');
    }

    return _tryOf(definition) ??
        (throw ArgumentError('The centers of the faces of the definition are not the ones of a cube'));
  }

  /// Creates a [Cube] from the 54 [stickers] of its facelets, in the order of
  /// a definition (U..R..F..D..L..B), where a sticker is any character: the
  /// initial of its color, for example.
  ///
  /// The color of a sticker is the one of the face whose center has it, so
  /// `W` is [Color.up] where the center of the first face is `W`. Whitespace
  /// is ignored.
  ///
  /// Throws an [ArgumentError] if there aren't 54 stickers, if the centers of
  /// two faces have the same one, or if a sticker is on no center. Stickers
  /// that don't make the pieces of a cube give a cube that is not ok, as in
  /// [Cube.of].
  factory Cube.fromStickers(String stickers) {
    final all = [
      for (var i = 0; i < stickers.length; i++)
        if (stickers[i].trim().isNotEmpty) stickers[i],
    ];

    if (all.length != 54) {
      throw ArgumentError.value(stickers, 'stickers', 'Must have 54 stickers');
    }

    final colors = {for (final color in Color.values) all[color.index * 9 + 4]: color};

    if (colors.length != Color.values.length) {
      throw ArgumentError.value(stickers, 'stickers', 'The centers of two faces have the same sticker');
    }

    return Cube.of([
      for (final sticker in all)
        colors[sticker] ?? (throw ArgumentError.value(stickers, 'stickers', 'No center has the sticker $sticker')),
    ]);
  }

  /// Creates a scrambled [Cube] after [n] random moves, using [random] as
  /// the source of randomness if given.
  ///
  /// [Cube.random] makes every cube as likely as the others.
  factory Cube.scrambled({int n = 20, Random? random}) {
    return Algorithm.scramble(n: n, random: random).apply(Cube.solved);
  }

  /// Creates a random [Cube]: any of the cubes that are ok, each as likely as
  /// the others, using [random] as the source of randomness if given.
  ///
  /// It is what a cube is scrambled to in a competition. The moves that
  /// scramble the solved cube into it are the ones of
  /// `Cube.solved.solveTo(cube)`.
  factory Cube.random({Random? random}) {
    random ??= _random;

    final cube = solved
        .upRightFrontToDownLeftBottom(random.nextInt(40320))
        .upRightToBottomRight(random.nextInt(479001600))
        .twist(random.nextInt(2187))
        .flip(random.nextInt(2048));

    // The corners and the edges of a cube that is ok have the same parity.
    // Where they don't, two edges change places, which changes theirs: half
    // of the positions of the edges become the other half.
    if (cube.computeCornerParity() == cube.computeEdgeParity()) return cube;

    final ep = List.of(cube._ep);
    ep[0] = cube._ep[1];
    ep[1] = cube._ep[0];

    return Cube._(cp: cube._cp, co: cube._co, ep: ep, eo: cube._eo);
  }

  static final _random = Random();

  /// Creates a [Cube] as [Cube.from] does, but returns `null` if the
  /// [definition] is one that it rejects.
  static Cube? tryFrom(String definition) {
    final colors = _colorsOf(definition);

    return colors == null ? null : _tryOf(colors);
  }

  /// Creates a [Cube] as [Cube.of] does, but returns `null` if the
  /// [definition] is one that it rejects.
  static Cube? tryOf(List<Color> definition) => definition.length == 54 ? _tryOf(definition) : null;

  /// The colors of the letters of a [definition], without its whitespace, or
  /// `null` if they aren't the letters of 54 colors.
  static List<Color>? _colorsOf(String definition) {
    final colors = <Color>[];

    for (var i = 0; i < definition.length; i++) {
      final letter = definition[i];

      if (letter.trim().isEmpty) continue;

      final color = Color.tryOf(letter);

      if (color == null) return null;

      colors.add(color);
    }

    return colors.length == 54 ? colors : null;
  }

  /// The cube of the 54 colors of a [definition], or `null` if the centers of
  /// its faces aren't the ones of a cube.
  static Cube? _tryOf(List<Color> definition) {
    definition = Rotation.correctOrientation(definition);

    for (var face = 0; face < Color.values.length; face++) {
      if (definition[face * 9 + 4] != Color.values[face]) return null;
    }

    // Null where the colors are not the ones of a piece.
    final cp = List<Corner?>.filled(Corner.count, null);
    final co = List.filled(Corner.count, 0);
    final ep = List<Edge?>.filled(Edge.count, null);
    final eo = List.filled(Edge.count, 0);

    for (var i = 0; i < Corner.count; i++) {
      final colors = [for (final facelet in Corner.values[i].facelets) definition[facelet.index]];

      // The orientation of the corner is where its U or D color is.
      final ori = colors.indexWhere((color) => color == Color.up || color == Color.down);

      if (ori < 0) continue;

      for (var j = 0; j < Corner.count; j++) {
        // The three colors, clockwise: a corner seen in a mirror is not one.
        if (colors[ori] == Corner.values[j].colors[0] &&
            colors[(ori + 1) % 3] == Corner.values[j].colors[1] &&
            colors[(ori + 2) % 3] == Corner.values[j].colors[2]) {
          cp[i] = Corner.values[j];
          co[i] = ori;
          break;
        }
      }
    }

    for (var i = 0; i < Edge.count; i++) {
      final a = definition[Edge.values[i].facelets[0].index];
      final b = definition[Edge.values[i].facelets[1].index];

      for (var j = 0; j < Edge.count; j++) {
        if (a == Edge.values[j].colors[0] && b == Edge.values[j].colors[1]) {
          ep[i] = Edge.values[j];
          eo[i] = 0;
          break;
        }

        if (a == Edge.values[j].colors[1] && b == Edge.values[j].colors[0]) {
          ep[i] = Edge.values[j];
          eo[i] = 1;
          break;
        }
      }
    }

    // A place without a piece gets one that another place has, or that all
    // the other places without a piece get: the cube has it more than once.
    final corner = cp.firstWhere((corner) => corner != null, orElse: () => Corner.upRightFront)!;
    final edge = ep.firstWhere((edge) => edge != null, orElse: () => Edge.upRight)!;

    return Cube._(cp: [for (final c in cp) c ?? corner], co: co, ep: [for (final e in ep) e ?? edge], eo: eo);
  }

  /// Creates a [Cube] instance from a [json] object, as returned by [toJson].
  ///
  /// Throws an [ArgumentError] if the [json] doesn't have the positions and
  /// the orientations of the eight corners and of the twelve edges.
  factory Cube.fromJson(Map<String, dynamic> json) {
    // A list of `length` integers from 0 to `max`.
    List<int> read(String key, int length, int max) {
      final value = json[key];

      if (value is! List || value.length != length || value.any((item) => item is! int || item < 0 || item > max)) {
        throw ArgumentError.value(value, key, 'Must be a list of $length integers from 0 to $max');
      }

      return List<int>.from(value);
    }

    return Cube._(
      cp: [for (final index in read('cp', Corner.count, Corner.count - 1)) Corner.values[index]],
      co: read('co', Corner.count, 2),
      ep: [for (final index in read('ep', Edge.count, Edge.count - 1)) Edge.values[index]],
      eo: read('eo', Edge.count, 1),
    );
  }

  /// A [Cube] from a checkerboard-like pattern.
  static final checkerboard = Cube.from('UFUFUFUFURURURURURFRFRFRFRFDBDBDBDBDLDLDLDLDLBLBLBLBLB');

  /// A [Cube] from a wire-like pattern.
  static final wire = Cube.from('UUUUUUUUURLLRRRLLRBBFFFFFBBDDDDDDDDDLRRLLLRRLFFBBBBBFF');

  /// A [Cube] from a spiral-like pattern.
  static final spiral = Cube.from('FFFFUFFUURRUURUUUURRFRFFRRRBBBBDBDDBDDDDLDLLDLLLLBBLLB');

  /// A [Cube] from a stripe-like pattern.
  static final stripes = Cube.from('UUUUUUUUUBRFBRFBRFLFRLFRLFRDDDDDDDDDFLBFLBFLBRBLRBLRBL');

  /// A [Cube] from a cross-like pattern.
  static final crossOne = Cube.from('DUDUUUDUDFRFRRRFRFRFRFFFRFRUDUDDDUDUBLBLLLBLBLBLBBBLBL');

  /// A [Cube] from a cross-like pattern.
  static final crossTwo = Cube.from('RURUUURURFRFRRRFRFUFUFFFUFULDLDDDLDLBLBLLLBLBDBDBBBDBD');

  /// A [Cube] from a cube-in-cube-like pattern.
  static final cubeInCube = Cube.from('FFFFUUFUURRURRUUUURFFRFFRRRBBBDDBDDBDDDLLDLLDLLLLBBLBB');

  /// A [Cube] from a cube-in-cube-in-cube-like pattern.
  static final cubeInCubeInCube = Cube.from('RRRRUURUFURFRRFFFFUFRUFFUUULLLDDLBDLBBBLLBDLBDDDDBBDBL');

  /// A [Cube] from a anaconda-like pattern.
  static final anaconda = Cube.from('FUFUUFFFFUUUURRURURRRFFRRFRBDBBDDBBBDLDDLLDDDLBLBBLLLL');

  /// A [Cube] from a python-like pattern.
  static final python = Cube.from('DUDDUDDUDFFFFRRFRFRFRFFRRRRUUUDDDUUUBBBBLLBLBLBLBBLLLL');

  /// A [Cube] from a twister-like pattern.
  static final twister = Cube.from('RURRUURUURRFRRFFRFUFFFFFUUULLLDDDDDLBBBLLLLLBDBDDBBDBB');

  /// A [Cube] from a tetris-like pattern.
  static final tetris = Cube.from('FFBFUBFBBUDDURDUUDRLLRFLRRLBBFBDFBFFUDDULDUUDLRRLBRLLR');

  /// A [Cube] from a chicken-feet-like pattern.
  static final chickenFeet = Cube.from('RRRRURRRURFFFRFFFFUUFUFUUUULLLLDLDLLBBBBLBLBBDDDDBDDDB');

  /// A [Cube] from a four-spots pattern.
  static final fourSpots = Cube.from('UUUUUUUUULLLLRLLLLBBBBFBBBBDDDDDDDDDRRRRLRRRRFFFFBFFFF');

  /// A [Cube] from a six-spots pattern.
  static final sixSpots = Cube.from('FFFFUFFFFUUUURUUUURRRRFRRRRBBBBDBBBBDDDDLDDDDLLLLBLLLL');

  /// A [Cube] from a six-Ts pattern.
  static final sixTs = Cube.from('DDUUUUDDURLLRRRRLLFFFBFBBFBDUUDDDDUULRRLLLLRRFBFFBFBBB');

  /// The patterns that the cube has, by their names: the ones of the
  /// properties that have them, like `checkerboard`.
  static final Map<String, Cube> patterns = Map.unmodifiable({
    'checkerboard': checkerboard,
    'wire': wire,
    'spiral': spiral,
    'stripes': stripes,
    'crossOne': crossOne,
    'crossTwo': crossTwo,
    'cubeInCube': cubeInCube,
    'cubeInCubeInCube': cubeInCubeInCube,
    'anaconda': anaconda,
    'python': python,
    'twister': twister,
    'tetris': tetris,
    'chickenFeet': chickenFeet,
    'fourSpots': fourSpots,
    'sixSpots': sixSpots,
    'sixTs': sixTs,
  });

  /// Rubik's Cube World Record by Feliks Zemdegs on May 6th, 2018,
  /// at Cube for Cambodia 2018 (Melbourne, Australia) in 4.22 seconds.
  static final feliksZemdegs422 = Cube.from('FFUUUULRUBLFURFULBFURLFBBRBLDLLDDURRRFDDLFLBDRRDDBBDBF');

  /// Rubik's Cube World Record by Yusheng Du (杜宇生) on Nov 24th, 2018,
  /// at Wuhu Open 2018 (Wuhu, China) in 3.47 seconds.
  static final yushengDu347 = Cube.from('LRUUUBBRRDLFDRRFFBRFFFFLUULLRDBDDLURULUULLBDBRBFDBFDBD');

  static int _cnk(int n, int k) {
    if (n < k) return 0;
    if (k > n / 2) k = n - k;

    var s = 1;

    for (var i = n, j = 1; i != n - k; i--, j++) {
      s *= i;
      s ~/= j;
    }

    return s;
  }

  static void _rotateLeft<T>(List<T> input, int left, int right) {
    final temp = input[left];

    for (var i = left; i < right; i++) {
      input[i] = input[i + 1];
    }

    input[right] = temp;
  }

  static void _rotateRight<T>(List<T> input, int left, int right) {
    final temp = input[right];

    for (var i = right; i > left; i--) {
      input[i] = input[i - 1];
    }

    input[left] = temp;
  }

  /// Returns the [Cube] state as a json object.
  Map<String, dynamic> toJson() {
    return {
      'cp': [for (final item in _cp) item.index],
      'co': List.of(_co),
      'ep': [for (final item in _ep) item.index],
      'eo': List.of(_eo),
    };
  }

  /// Multiplies the corners of this cube by the corners of [b].
  ///
  /// The edges are the ones of this cube.
  Cube cornerMultiply(Cube b) {
    final cp = List.filled(Corner.count, Corner.upRightFront);
    final co = List.filled(Corner.count, 0);

    for (var corner = 0; corner < Corner.count; corner++) {
      cp[corner] = _cp[b._cp[corner].index];

      final oriA = _co[b._cp[corner].index];
      final oriB = b._co[corner];
      var ori = 0;

      // if both cubes are regular cubes...
      if (oriA < 3 && oriB < 3) {
        // just do an addition modulo 3 here.
        ori = oriA + oriB;
        // the composition is a regular cube.
        if (ori >= 3) {
          ori -= 3;
        }
      }
      // if cube b is a mirrored.
      else if (oriA < 3 && oriB >= 3) {
        ori = oriA + oriB;
        // the composition is a mirrored cube.
        if (ori >= 6) {
          ori -= 3;
        }
      }
      // if cube a is a mirrored.
      else if (oriA >= 3 && oriB < 3) {
        ori = oriA - oriB;
        // the composition is a mirrored cube.
        if (ori < 3) {
          ori += 3;
        }
      }
      // if both cubes are in mirrored.
      else if (oriA >= 3 && oriB >= 3) {
        ori = oriA - oriB;
        // the composition is a regular cube.
        if (ori < 0) {
          ori += 3;
        }
      }

      co[corner] = ori;
    }

    return Cube._(cp: cp, co: co, ep: _ep, eo: _eo);
  }

  /// Multiplies the edges of this cube by the edges of [b].
  ///
  /// The corners are the ones of this cube.
  Cube edgeMultiply(Cube b) {
    final ep = List.filled(12, Edge.upRight);
    final eo = List.filled(12, 0);

    for (var edge = 0; edge < Edge.count; edge++) {
      ep[edge] = _ep[b._ep[edge].index];
      eo[edge] = (b._eo[edge] + _eo[b._ep[edge].index]) % 2;
    }

    return Cube._(cp: _cp, co: _co, ep: ep, eo: eo);
  }

  /// Multiplies this cube by [b]: the result is this cube after the moves
  /// that take a solved cube to [b].
  Cube multiply(Cube b) {
    return cornerMultiply(b).edgeMultiply(b);
  }

  /// Returns the inverse of this cube: the one that, multiplied by this cube,
  /// gives the [solved] cube.
  Cube inverse() {
    final cpA = List.of(_cp);
    final cpB = List.filled(Corner.count, Corner.upRightFront);
    final coA = List.of(_co);
    final coB = List.filled(Corner.count, 0);
    final epA = List.of(_ep);
    final epB = List.filled(Edge.count, Edge.upRight);
    final eoA = List.of(_eo);
    final eoB = List.filled(Edge.count, 0);

    for (var edge = 0; edge < Edge.count; edge++) {
      epB[epA[edge].index] = Edge.values[edge];
    }

    for (var edge = 0; edge < Edge.count; edge++) {
      eoB[edge] = eoA[epB[edge].index];
    }

    for (var corner = 0; corner < Corner.count; corner++) {
      cpB[cpA[corner].index] = Corner.values[corner];
    }

    for (var corner = 0; corner < Corner.count; corner++) {
      final ori = coA[cpB[corner].index];
      // Just for completeness. We do not invert mirrored.
      if (ori >= 3) {
        // cubes in the program.
        coB[corner] = ori;
      }
      // the standard case.
      else {
        coB[corner] = -ori;

        if (coB[corner] < 0) {
          coB[corner] += 3;
        }
      }
    }

    return Cube._(cp: cpB, co: coB, ep: epB, eo: eoB);
  }

  /// Returns the [Cube]'s [definition] string U..R..F..D..L..B.
  String get definition => colors.map((e) => e.letter).join();

  /// Returns the nine colors of a [face], row by row, as in a definition.
  List<Color> face(Color face) => colors.sublist(face.index * 9, face.index * 9 + 9);

  /// Returns the color of a [facelet].
  ///
  /// For all of them, [colors] has the color of each one at its index.
  Color colorAt(Facelet facelet) => colors[facelet.index];

  /// Returns the corner that is in a [position], and its orientation there:
  /// which of the facelets of the position has its up or down color, the
  /// first one in a corner that is not twisted.
  ({Corner corner, int orientation}) cornerAt(Corner position) =>
      (corner: _cp[position.index], orientation: _co[position.index]);

  /// Returns the edge that is in a [position], and its orientation there: 0,
  /// or 1 if it is flipped, with its first color on the second facelet of the
  /// position.
  ({Edge edge, int orientation}) edgeAt(Edge position) => (edge: _ep[position.index], orientation: _eo[position.index]);

  /// Returns the facelet colors.
  List<Color> get colors {
    final res = List.filled(54, Color.up);

    for (var i = 0; i < Corner.count; i++) {
      final k = _cp[i].index;
      final ori = _co[i];

      for (var n = 0; n < 3; n++) {
        res[Corner.values[i].facelets[(n + ori) % 3].index] = Corner.values[k].colors[n];
      }
    }

    for (var i = 0; i < Edge.count; i++) {
      final k = _ep[i].index;
      final ori = _eo[i];

      for (var n = 0; n < 2; n++) {
        res[Edge.values[i].facelets[(n + ori) % 2].index] = Edge.values[k].colors[n];
      }
    }

    // Center.
    for (var i = 0; i < 6; i++) {
      res[i * 9 + 4] = Color.values[i];
    }

    return res;
  }

  /// The twist coordinate: the orientation of the corners, from 0 to 2186.
  int computeTwist() {
    var res = 0;

    for (var i = Corner.upRightFront.index; i < Corner.downRightBottom.index; i++) {
      res = 3 * res + _co[i];
    }

    return res;
  }

  /// Returns this cube with the corners oriented as the twist coordinate
  /// [value] says.
  ///
  /// Throws a [RangeError] if the [value] is not a coordinate.
  Cube twist(int value) {
    RangeError.checkValueInInterval(value, 0, 2186, 'value');

    final co = List.of(_co);
    var twistParity = 0;

    for (var i = Corner.downRightBottom.index - 1; i >= Corner.upRightFront.index; i--) {
      co[i] = value % 3;
      twistParity += co[i];
      value ~/= 3;
    }

    co[Corner.downRightBottom.index] = (3 - twistParity % 3) % 3;

    return Cube._(cp: _cp, co: co, ep: _ep, eo: _eo);
  }

  /// The flip coordinate: the orientation of the edges, from 0 to 2047.
  int computeFlip() {
    var res = 0;

    for (var i = Edge.upRight.index; i < Edge.bottomRight.index; i++) {
      res = 2 * res + _eo[i];
    }

    return res;
  }

  /// Returns this cube with the edges oriented as the flip coordinate [value]
  /// says.
  ///
  /// Throws a [RangeError] if the [value] is not a coordinate.
  Cube flip(int value) {
    RangeError.checkValueInInterval(value, 0, 2047, 'value');

    final eo = List.of(_eo);
    var flipParity = 0;

    for (var i = Edge.bottomRight.index - 1; i >= Edge.upRight.index; i--) {
      eo[i] = value % 2;
      flipParity += eo[i];
      value ~/= 2;
    }

    eo[Edge.bottomRight.index] = (2 - flipParity % 2) % 2;

    return Cube._(cp: _cp, co: _co, ep: _ep, eo: eo);
  }

  /// The parity of the permutation of the corners: 0 if even, 1 if odd.
  int computeCornerParity() {
    var s = 0;

    for (var i = Corner.downRightBottom.index; i >= Corner.upRightFront.index + 1; i--) {
      for (var j = i - 1; j >= Corner.upRightFront.index; j--) {
        if (_cp[j].index > _cp[i].index) {
          s++;
        }
      }
    }

    return s % 2;
  }

  /// The parity of the permutation of the edges: 0 if even, 1 if odd.
  ///
  /// In a valid cube, it is the same as [computeCornerParity].
  int computeEdgeParity() {
    var s = 0;

    for (var i = Edge.bottomRight.index; i >= Edge.upRight.index + 1; i--) {
      for (var j = i - 1; j >= Edge.upRight.index; j--) {
        if (_ep[j].index > _ep[i].index) {
          s++;
        }
      }
    }

    return s % 2;
  }

  /// The index of the permutation of [count] [pieces], whose indexes start at
  /// [first]: the rotations that put them in order, as a number lower than
  /// the factorial of [count].
  ///
  /// Throws a [StateError] unless the [pieces] are each of those pieces once,
  /// which they are not in a cube with missing pieces: no rotation would put
  /// them in order.
  static int _permutationIndex<T extends Enum>(List<T> pieces, int first, int count) {
    if (pieces.length != count) throw _missingPieces();

    var b = 0;

    for (var j = count - 1; j > 0; j--) {
      var k = 0;

      while (pieces[j].index != first + j) {
        // After j rotations, each of the pieces up to j has been at j.
        if (k == j) throw _missingPieces();
        _rotateLeft(pieces, 0, j);
        k++;
      }

      b = (j + 1) * b + k;
    }

    if (pieces[0].index != first) throw _missingPieces();

    return b;
  }

  static StateError _missingPieces() => StateError('The cube has missing or repeated pieces');

  /// The coordinate of the positions of the four edges of the middle layer,
  /// from [Edge.frontRight] to [Edge.bottomRight]: from 0 to 11879.
  ///
  /// Throws a [StateError] if the cube doesn't have each of those edges once.
  int computeFrontRightToBottomRight() {
    final edge = <Edge>[];
    var a = 0;

    // compute the index a < (12 choose 4) and the permutation array.
    for (var j = Edge.bottomRight.index; j >= Edge.upRight.index; j--) {
      if (Edge.frontRight.index <= _ep[j].index && _ep[j].index <= Edge.bottomRight.index) {
        a += _cnk(11 - j, edge.length + 1);
        edge.insert(0, _ep[j]);
      }
    }

    // compute the index b < 4! for the permutation.
    return 24 * a + _permutationIndex(edge, Edge.frontRight.index, 4);
  }

  /// Returns this cube with the edges placed as the coordinate [index] of
  /// [computeFrontRightToBottomRight] says, and the other edges in order.
  ///
  /// Throws a [RangeError] if the [index] is not a coordinate.
  Cube frontRightToBottomRight(int index) {
    RangeError.checkValueInInterval(index, 0, 11879, 'index');

    // The edge of the last place that the other edges may get, as a mark for
    // the places that have none yet.
    final ep = List.filled(Edge.count, Edge.downBottom);

    final sliceEdge = [
      Edge.frontRight, Edge.frontLeft, //
      Edge.bottomLeft, Edge.bottomRight,
    ];

    final otherEdge = [
      Edge.upRight, Edge.upFront, //
      Edge.upLeft, Edge.upBottom, //
      Edge.downRight, Edge.downFront, //
      Edge.downLeft, Edge.downBottom, //
    ];

    var b = index % 24; // Permutation
    var a = index ~/ 24; // Combination
    var k = 0;

    // generate permutation from index b
    for (var j = 1; j < 4; j++) {
      k = b % (j + 1);
      b ~/= j + 1;

      while (k-- > 0) {
        _rotateRight(sliceEdge, 0, j);
      }
    }

    // generate combination and set slice edges
    var x = 3;

    for (var j = Edge.upRight.index; j <= Edge.bottomRight.index; j++) {
      if (a - _cnk(11 - j, x + 1) >= 0) {
        ep[j] = sliceEdge[3 - x];
        a -= _cnk(11 - j, x-- + 1);
      }
    }

    x = 0;

    // set the remaining edges UR..DB
    for (var j = Edge.upRight.index; j <= Edge.bottomRight.index; j++) {
      if (ep[j] == Edge.downBottom) {
        ep[j] = otherEdge[x++];
      }
    }

    return Cube._(cp: _cp, co: _co, ep: ep, eo: _eo);
  }

  /// The coordinate of the positions of the six corners from
  /// [Corner.upRightFront] to [Corner.downLeftFront]: from 0 to 20159.
  ///
  /// Throws a [StateError] if the cube doesn't have each of those corners
  /// once.
  int computeUpRightFrontToDownLeftFront() {
    final corner = <Corner>[];
    var a = 0;

    // compute the index a < (8 choose 6) and the permutation array.
    for (var j = Corner.upRightFront.index; j <= Corner.downRightBottom.index; j++) {
      if (_cp[j].index <= Corner.downLeftFront.index) {
        a += _cnk(j, corner.length + 1);
        corner.add(_cp[j]);
      }
    }

    // compute the index b < 6! for the permutation.
    return 720 * a + _permutationIndex(corner, Corner.upRightFront.index, 6);
  }

  /// Returns this cube with the corners placed as the coordinate [index] of
  /// [computeUpRightFrontToDownLeftFront] says, and the other corners in order.
  ///
  /// Throws a [RangeError] if the [index] is not a coordinate.
  Cube upRightFrontToDownLeftFront(int index) {
    RangeError.checkValueInInterval(index, 0, 20159, 'index');

    final cp = List.filled(Corner.count, Corner.downRightBottom);
    final corner = [
      Corner.upRightFront, Corner.upFrontLeft, //
      Corner.upLeftBottom, Corner.upBottomRight, //
      Corner.downFrontRight, Corner.downLeftFront, //
    ];
    final otherCorner = [Corner.downBottomLeft, Corner.downRightBottom];

    var b = index % 720; // Permutation
    var a = index ~/ 720; // Combination

    // generate permutation from index b
    for (var j = 1; j < 6; j++) {
      var k = b % (j + 1);
      b ~/= j + 1;

      while (k-- > 0) {
        _rotateRight(corner, 0, j);
      }
    }

    var x = 5;

    // generate combination and set corners
    for (var j = Corner.downRightBottom.index; j >= 0; j--) {
      if (a - _cnk(j, x + 1) >= 0) {
        cp[j] = corner[x];
        a -= _cnk(j, x-- + 1);
      }
    }

    x = 0;

    for (var j = Corner.upRightFront.index; j <= Corner.downRightBottom.index; j++) {
      if (cp[j] == Corner.downRightBottom) {
        cp[j] = otherCorner[x++];
      }
    }

    return Cube._(cp: cp, co: _co, ep: _ep, eo: _eo);
  }

  /// The coordinate of the positions of the six edges from [Edge.upRight] to
  /// [Edge.downFront]: from 0 to 665279.
  ///
  /// Throws a [StateError] if the cube doesn't have each of those edges once.
  int computeUpRightToDownFront() {
    final edge = <Edge>[];
    var a = 0;

    // compute the index a < (12 choose 6) and the permutation array.
    for (var j = Edge.upRight.index; j <= Edge.bottomRight.index; j++) {
      if (_ep[j].index <= Edge.downFront.index) {
        a += _cnk(j, edge.length + 1);
        edge.add(_ep[j]);
      }
    }

    // compute the index b < 6! for the permutation.
    return 720 * a + _permutationIndex(edge, Edge.upRight.index, 6);
  }

  /// Returns this cube with the edges placed as the coordinate [index] of
  /// [computeUpRightToDownFront] says, and the other edges in order.
  ///
  /// Throws a [RangeError] if the [index] is not a coordinate.
  Cube upRightToDownFront(int index) {
    RangeError.checkValueInInterval(index, 0, 665279, 'index');

    final ep = List.filled(Edge.count, Edge.bottomRight);

    final edge = [
      Edge.upRight, Edge.upFront, //
      Edge.upLeft, Edge.upBottom, //
      Edge.downRight, Edge.downFront, //
    ];

    final otherEdge = [
      Edge.downLeft, Edge.downBottom, //
      Edge.frontRight, Edge.frontLeft, //
      Edge.bottomLeft, Edge.bottomRight, //
    ];

    var b = index % 720; // Permutation
    var a = index ~/ 720; // Combination
    var k = 0;

    // generate permutation from index b
    for (var j = 1; j < 6; j++) {
      k = b % (j + 1);
      b ~/= j + 1;

      while (k-- > 0) {
        _rotateRight(edge, 0, j);
      }
    }

    // generate combination and set edges
    var x = 5;

    for (var j = Edge.bottomRight.index; j >= 0; j--) {
      if (a - _cnk(j, x + 1) >= 0) {
        ep[j] = edge[x];
        a -= _cnk(j, x-- + 1);
      }
    }

    x = 0;

    // set the remaining edges DL..BR
    for (var j = Edge.upRight.index; j <= Edge.bottomRight.index; j++) {
      if (ep[j] == Edge.bottomRight) {
        ep[j] = otherEdge[x++];
      }
    }

    return Cube._(cp: _cp, co: _co, ep: ep, eo: _eo);
  }

  /// The coordinate of the positions of the three edges from [Edge.upRight]
  /// to [Edge.upLeft]: from 0 to 1319.
  ///
  /// Throws a [StateError] if the cube doesn't have each of those edges once.
  int computeUpRightToUpLeft() {
    final edge = <Edge>[];
    var a = 0;

    // compute the index a < (12 choose 3) and the permutation array.
    for (var j = Edge.upRight.index; j <= Edge.bottomRight.index; j++) {
      if (_ep[j].index <= Edge.upLeft.index) {
        a += _cnk(j, edge.length + 1);
        edge.add(_ep[j]);
      }
    }

    // compute the index b < 3! for the permutation.
    return 6 * a + _permutationIndex(edge, Edge.upRight.index, 3);
  }

  /// Returns this cube with the edges placed as the coordinate [index] of
  /// [computeUpRightToUpLeft] says.
  ///
  /// The other edges are all [Edge.bottomRight], so the cube is not valid.
  ///
  /// Throws a [RangeError] if the [index] is not a coordinate.
  Cube upRightToUpLeft(int index) {
    RangeError.checkValueInInterval(index, 0, 1319, 'index');

    final ep = List.filled(Edge.count, Edge.bottomRight);
    final edge = [Edge.upRight, Edge.upFront, Edge.upLeft];

    var b = index % 6; // Permutation
    var a = index ~/ 6; // Combination

    // generate permutation from index b
    for (var j = 1; j < 3; j++) {
      var k = b % (j + 1);
      b ~/= j + 1;

      while (k-- > 0) {
        _rotateRight(edge, 0, j);
      }
    }

    var x = 2;

    // generate combination and set edges
    for (var j = Edge.bottomRight.index; j >= 0; j--) {
      if (a - _cnk(j, x + 1) >= 0) {
        ep[j] = edge[x];
        a -= _cnk(j, x-- + 1);
      }
    }

    return Cube._(cp: _cp, co: _co, ep: ep, eo: _eo);
  }

  /// The coordinate of the positions of the three edges from [Edge.upBottom]
  /// to [Edge.downFront]: from 0 to 1319.
  ///
  /// Throws a [StateError] if the cube doesn't have each of those edges once.
  int computeUpBottomToDownFront() {
    final edge = <Edge>[];
    var a = 0;

    // compute the index a < (12 choose 3) and the permutation array.
    for (var j = Edge.upRight.index; j <= Edge.bottomRight.index; j++) {
      if (Edge.upBottom.index <= _ep[j].index && _ep[j].index <= Edge.downFront.index) {
        a += _cnk(j, edge.length + 1);
        edge.add(_ep[j]);
      }
    }

    // compute the index b < 3! for the permutation.
    return 6 * a + _permutationIndex(edge, Edge.upBottom.index, 3);
  }

  /// Returns this cube with the edges placed as the coordinate [index] of
  /// [computeUpBottomToDownFront] says.
  ///
  /// The other edges are all [Edge.bottomRight], so the cube is not valid.
  ///
  /// Throws a [RangeError] if the [index] is not a coordinate.
  Cube upBottomToDownFront(int index) {
    RangeError.checkValueInInterval(index, 0, 1319, 'index');

    final ep = List.filled(Edge.count, Edge.bottomRight);
    final edge = [Edge.upBottom, Edge.downRight, Edge.downFront];

    var b = index % 6; // Permutation
    var a = index ~/ 6; // Combination

    // generate permutation from index b
    for (var j = 1; j < 3; j++) {
      var k = b % (j + 1);
      b ~/= j + 1;

      while (k-- > 0) {
        _rotateRight(edge, 0, j);
      }
    }

    var x = 2;

    // generate combination and set edges
    for (var j = Edge.bottomRight.index; j >= 0; j--) {
      if (a - _cnk(j, x + 1) >= 0) {
        ep[j] = edge[x];
        a -= _cnk(j, x-- + 1);
      }
    }

    return Cube._(cp: _cp, co: _co, ep: ep, eo: _eo);
  }

  /// The coordinate of the permutation of the eight corners: from 0 to 40319.
  ///
  /// Throws a [StateError] if the cube doesn't have each corner once.
  int computeUpRightFrontToDownLeftBottom() {
    // compute the index b < 8! for the permutation
    return _permutationIndex(List.of(_cp), Corner.upRightFront.index, Corner.count);
  }

  /// Returns this cube with the corners placed as the coordinate [index] of
  /// [computeUpRightFrontToDownLeftBottom] says.
  ///
  /// Throws a [RangeError] if the [index] is not a coordinate.
  Cube upRightFrontToDownLeftBottom(int index) {
    RangeError.checkValueInInterval(index, 0, 40319, 'index');

    final perm = List.of(Corner.values);

    for (var j = 1; j < 8; j++) {
      var k = index % (j + 1);
      index ~/= j + 1;

      while (k-- > 0) {
        _rotateRight(perm, 0, j);
      }
    }

    return Cube._(cp: perm, co: _co, ep: _ep, eo: _eo);
  }

  /// The coordinate of the permutation of the twelve edges: from 0 to
  /// 479001599.
  ///
  /// Throws a [StateError] if the cube doesn't have each edge once.
  int computeUpRightToBottomRight() {
    // compute the index b < 12! for the permutation
    return _permutationIndex(List.of(_ep), Edge.upRight.index, Edge.count);
  }

  /// Returns this cube with the edges placed as the coordinate [index] of
  /// [computeUpRightToBottomRight] says.
  ///
  /// Throws a [RangeError] if the [index] is not a coordinate.
  Cube upRightToBottomRight(int index) {
    RangeError.checkValueInInterval(index, 0, 479001599, 'index');

    final perm = List.of(Edge.values);

    for (var j = 1; j < 12; j++) {
      var k = index % (j + 1);
      index ~/= j + 1;

      while (k-- > 0) {
        _rotateRight(perm, 0, j);
      }
    }

    return Cube._(cp: _cp, co: _co, ep: perm, eo: _eo);
  }

  /// Verifies if the [Cube] has invalid facelet positions.
  CubeStatus verify() {
    final ec = List<int>.filled(Edge.count, 0);
    final cc = List<int>.filled(Corner.count, 0);

    for (var e = 0; e < Edge.count; e++) {
      ec[_ep[e].index]++;
    }

    for (var i = 0; i < Edge.count; i++) {
      // missing edges
      if (ec[i] != 1) {
        return CubeStatus.missingEdge;
      }
    }

    var sum = 0;

    for (var i = 0; i < Edge.count; i++) {
      sum += _eo[i];
    }

    if (sum % 2 != 0) {
      return CubeStatus.twistedEdge;
    }

    for (var c = 0; c < Corner.count; c++) {
      cc[_cp[c].index]++;
    }

    for (var i = 0; i < Corner.count; i++) {
      if (cc[i] != 1) {
        return CubeStatus.missingCorner;
      }
    }

    sum = 0;

    for (var i = 0; i < Corner.count; i++) {
      sum += _co[i];
    }

    if (sum % 3 != 0) {
      return CubeStatus.twistedCorner;
    }

    // parity error
    if ((computeEdgeParity() ^ computeCornerParity()) != 0) {
      return CubeStatus.parityError;
    }

    // cube ok
    return CubeStatus.ok;
  }

  /// Checks if [Cube]'s status is okay.
  bool get isOk => verify() == CubeStatus.ok;

  /// Checks if [Cube]'s status is not okay.
  bool get isNotOk => !isOk;

  /// Turns a face of the [Cube] applying a [move].
  Cube move(Move move) => _turn(_turns[move.color.index * 3 + move.quarterTurns - 1]);

  /// Applies [n] times an [algorithm] to the [Cube].
  Cube apply(Algorithm algorithm, {int n = 1}) => algorithm.apply(this, n: n);

  /// The solved cube after one, two and three quarter turns of each face, in
  /// the order of the colors.
  static final List<Cube> _turns = [for (var face = 0; face < Color.values.length; face++) ..._turnsOf(face)];

  static List<Cube> _turnsOf(int face) {
    final one = Cube._(
      cp: [for (final corner in cornerMoveTable[face]) Corner.values[corner[0]]],
      co: [for (final corner in cornerMoveTable[face]) corner[1]],
      ep: [for (final edge in edgeMoveTable[face]) Edge.values[edge[0]]],
      eo: [for (final edge in edgeMoveTable[face]) edge[1]],
    );
    final two = one._turn(one);

    return [one, two, two._turn(one)];
  }

  /// Returns this cube after the turn that takes the solved cube to [turn]:
  /// its multiplication by [turn], without the cases of the mirrored cubes.
  Cube _turn(Cube turn) {
    final cp = List.filled(Corner.count, Corner.upRightFront);
    final co = List.filled(Corner.count, 0);
    final ep = List.filled(Edge.count, Edge.upRight);
    final eo = List.filled(Edge.count, 0);

    for (var k = 0; k < Corner.count; k++) {
      final from = turn._cp[k].index;
      cp[k] = _cp[from];
      co[k] = (turn._co[k] + _co[from]) % 3;
    }

    for (var k = 0; k < Edge.count; k++) {
      final from = turn._ep[k].index;
      ep[k] = _ep[from];
      eo[k] = (turn._eo[k] + _eo[from]) % 2;
    }

    return Cube._(cp: cp, co: co, ep: ep, eo: eo);
  }

  /// Returns the patternized [Cube]
  /// to solve the pattern from this cube to [to] cube.
  ///
  /// Its solution is the one that [solveTo] returns.
  Cube patternize(Cube to) {
    return to.inverse().multiply(this);
  }

  /// Gets the [Solution]s as much as possible
  /// using the [solver] algorithm until the
  /// minimum number of moves is reached or the [timeout] is exceeded.
  Stream<Solution> solveDeeply({Solver solver = kociemba, Duration timeout = Solver.defaultTimeout}) {
    return solver.solveDeeply(this, timeout: timeout);
  }

  /// Returns the [Solution] for the [Cube] using the [solver] algorithm
  /// or `null` if the [timeout] is exceeded or there is no [Solution].
  ///
  /// Returns [Solution.empty] if the [Cube] is already [solved].
  Solution? solve({
    Solver solver = kociemba,
    int maxDepth = Solver.defaultMaxDepth,
    Duration timeout = Solver.defaultTimeout,
  }) {
    return solver.solve(this, maxDepth: maxDepth, timeout: timeout);
  }

  /// Returns the shortest [Solution] that the [solver] algorithm finds for
  /// the [Cube] until it has at most [targetLength] moves or the [timeout] is
  /// exceeded, or `null` if it finds none.
  ///
  /// It is the shortest one that is found, and not the shortest one that
  /// there is, unless it has 20 moves or less by chance: no cube needs more.
  Solution? solveBest({
    Solver solver = kociemba,
    int targetLength = Solver.defaultTargetLength,
    Duration timeout = Solver.defaultTimeout,
  }) {
    return solver.solveBest(this, targetLength: targetLength, timeout: timeout);
  }

  /// Returns the [Solution] that takes this cube to the [to] cube, instead of
  /// to the [solved] one, using the [solver] algorithm, or `null` if the
  /// [timeout] is exceeded or there is none.
  ///
  /// It is the solution of the cube that [patternize] gives. So it is
  /// [Solution.empty] if the cubes are equal, and the cubes don't have to be
  /// ok, as long as the moves of the cube take one to the other.
  Solution? solveTo(
    Cube to, {
    Solver solver = kociemba,
    int maxDepth = Solver.defaultMaxDepth,
    Duration timeout = Solver.defaultTimeout,
  }) {
    return patternize(to).solve(solver: solver, maxDepth: maxDepth, timeout: timeout);
  }

  /// Gets the [Solution]s that take this cube to the [to] cube, as [solveTo],
  /// as much as possible using the [solver] algorithm until the minimum number
  /// of moves is reached or the [timeout] is exceeded.
  Stream<Solution> solveDeeplyTo(Cube to, {Solver solver = kociemba, Duration timeout = Solver.defaultTimeout}) {
    return patternize(to).solveDeeply(solver: solver, timeout: timeout);
  }

  /// Generates an SVG image of the [Cube].
  String svg({
    int width = 1024,
    int height = 1024,
    Map<Color, String> colors = const <Color, String>{},
    List<Rotation> orientation = const [],
  }) {
    return _svg(this.colors, width: width, height: height, colors: colors, orientation: orientation);
  }

  /// Generates an SVG image of the six faces of the [Cube], unfolded: the
  /// up face above the front one, the down face below it, the left face on
  /// its left, and the right and bottom faces on its right.
  ///
  /// The [colors] replace the ones of the image, for the faces that it has.
  String svgNet({int width = 1024, int height = 768, Map<Color, String> colors = const <Color, String>{}}) {
    // The column and the row of the first facelet of each face, in facelets.
    const origins = [(3, 0), (6, 3), (3, 3), (3, 6), (0, 3), (9, 3)];
    const size = 100;
    final cube = this.colors;
    final sb = StringBuffer();

    sb.write(
      '<svg xmlns="http://www.w3.org/2000/svg" version="1.1"'
      ' width="$width" height="$height"'
      ' viewBox="0 0 ${12 * size} ${9 * size}">',
    );

    for (final face in Color.values) {
      final (column, row) = origins[face.index];

      sb.write(
        '<rect x="${column * size}" y="${row * size}" width="${3 * size}" height="${3 * size}"'
        ' rx="14" fill="#000000" />',
      );

      for (var i = 0; i < 9; i++) {
        final color = cube[face.index * 9 + i];

        sb.write(
          '<rect x="${(column + i % 3) * size + 6}" y="${(row + i ~/ 3) * size + 6}"'
          ' width="${size - 12}" height="${size - 12}" rx="12"'
          ' fill="${colors[color] ?? _defaultSVGColors[color]!}" />',
        );
      }
    }

    sb.write('</svg>');

    return '$sb';
  }

  static const _defaultSVGColors = {
    Color.up: '#FFFF00',
    Color.right: '#FF9800',
    Color.front: '#4CAF50',
    Color.down: '#FFFFFF',
    Color.left: '#F44336',
    Color.bottom: '#3F51B5',
  };

  static String _svg(
    List<Color> cube, {
    int width = 1024,
    int height = 1024,
    Map<Color, String> colors = const <Color, String>{},
    List<Rotation> orientation = const [],
  }) {
    for (final rotation in orientation) {
      cube = Rotation.rotate(cube, rotation);
    }

    final sb = StringBuffer();

    sb.write(
      '<svg xmlns="http://www.w3.org/2000/svg" version="1.1"'
      ' width="$width" height="$height"'
      ' viewBox="-0.9 -0.9 1.8 1.8">',
    );
    sb.write('<g style="stroke-width:0.1;stroke-linejoin:round;opacity:1">');
    sb.write(
      '<polygon fill="#000000" stroke="#000000"'
      ' points="-4.84653508457E-17,-0.707127090835'
      ' 0.714632556057,-0.418930531644 6.65952705638E-17,-0.0229253960154'
      ' -0.714632556057,-0.418930531644" />',
    );
    sb.write(
      '<polygon fill="#000000" stroke="#000000"'
      ' points="6.65952705638E-17,-0.0229253960154'
      ' 0.714632556057,-0.418930531644 0.621255187784,0.36419102922'
      ' 5.65124685731E-17,0.82453746441" />',
    );
    sb.write(
      '<polygon fill="#000000" stroke="#000000"'
      ' points="-0.714632556057,-0.418930531644'
      ' 6.65952705638E-17,-0.0229253960154 5.65124685731E-17,0.82453746441'
      ' -0.621255187784,0.36419102922" />',
    );
    sb.write('</g>');

    sb.write(
      '<g style="opacity:1;stroke-opacity:0.5;stroke-width:0;'
      'stroke-linejoin:round">',
    );

    final facelets = <String>[];

    for (var i = 0; i < 3; i++) {
      for (var k = 0; k < 9; k++) {
        final color = cube[i * 9 + k];
        facelets.add(colors[color] ?? _defaultSVGColors[color]!);
      }
    }

    _polygons(facelets).forEach(sb.write);

    sb.write('</g>');
    sb.write('</svg>');

    return '$sb';
  }

  static List<String> _polygons(List<String> c) {
    return [
      '<polygon fill="${c[0]}" stroke="#000000" points="-4.87551797431E-17,-0.737698233548 0.194927184994,-0.659088123315 -1.69798662097E-17,-0.572632437735 -0.194927184994,-0.659088123315" />',
      '<polygon fill="${c[1]}" stroke="#000000" points="0.231132827495,-0.643722159841 0.445514455592,-0.557266474262 0.251609072518,-0.461728998466 0.036205642501,-0.557266474262" />',
      '<polygon fill="${c[2]}" stroke="#000000" points="0.485543858527,-0.540273655293 0.722445335488,-0.444736179497 0.530923413951,-0.338606583425 0.291638475453,-0.444736179497" />',
      '<polygon fill="${c[3]}" stroke="#000000" points="-0.231132827495,-0.643722159841 -0.036205642501,-0.557266474262 -0.251609072518,-0.461728998466 -0.445514455592,-0.557266474262" />',
      '<polygon fill="${c[4]}" stroke="#000000" points="-1.19318607633E-17,-0.540273655293 0.215403430017,-0.444736179497 1.3503554096E-17,-0.338606583425 -0.215403430017,-0.444736179497" />',
      '<polygon fill="${c[5]}" stroke="#000000" points="0.255646658169,-0.425842878909 0.494931596668,-0.319713282838 0.280929717193,-0.201126685309 0.0402432281522,-0.319713282838" />',
      '<polygon fill="${c[6]}" stroke="#000000" points="-0.485543858527,-0.540273655293 -0.291638475453,-0.444736179497 -0.530923413951,-0.338606583425 -0.722445335488,-0.444736179497" />',
      '<polygon fill="${c[7]}" stroke="#000000" points="-0.255646658169,-0.425842878909 -0.0402432281522,-0.319713282838 -0.280929717193,-0.201126685309 -0.494931596668,-0.319713282838" />',
      '<polygon fill="${c[8]}" stroke="#000000" points="1.98802186902E-17,-0.29858065171 0.240686489041,-0.179994054182 6.67136692317E-17,-0.0466204974798 -0.240686489041,-0.179994054182" />',
      '<polygon fill="${c[9]}" stroke="#000000" points="0.0201111765828,-0.011857046289 0.260797665624,-0.145230602991 0.248037844521,0.130168579642 0.0201111765828,0.272261733054" />',
      '<polygon fill="${c[10]}" stroke="#000000" points="0.300028166812,-0.168216269351 0.514030046287,-0.28680286688 0.491194203476,-0.0199477487617 0.28726834571,0.107182913282" />',
      '<polygon fill="${c[11]}" stroke="#000000" points="0.54910606962,-0.307361681575 0.740627991156,-0.413491277647 0.709796611771,-0.154919865813 0.526270226809,-0.0405065634573" />',
      '<polygon fill="${c[12]}" stroke="#000000" points="0.0190986741114,0.319184192481 0.247025342049,0.177091039068 0.235550314041,0.424760133224 0.0190986741114,0.573100884905" />',
      '<polygon fill="${c[13]}" stroke="#000000" points="0.284320264841,0.152776875121 0.488246122608,0.0256462130776 0.467594360539,0.266978597956 0.272845236833,0.400445969277" />',
      '<polygon fill="${c[14]}" stroke="#000000" points="0.521782650322,0.00377667342169 0.705309035284,-0.110636628934 0.677285677909,0.124384937577 0.501130888253,0.2451090583" />',
      '<polygon fill="${c[15]}" stroke="#000000" points="0.0181832343963,0.615263518691 0.234634874326,0.466922767011 0.224259890887,0.690849257498 0.0181832343963,0.843550846245" />',
      '<polygon fill="${c[16]}" stroke="#000000" points="0.270176847485,0.441649489407 0.464925971191,0.308182118085 0.446159253256,0.527486252065 0.259801864047,0.665575979894" />',
      '<polygon fill="${c[17]}" stroke="#000000" points="0.497051417024,0.285333873902 0.67320620668,0.164609753178 0.647623961491,0.379158611785 0.478284699089,0.504638007881" />',
      '<polygon fill="${c[18]}" stroke="#000000" points="-0.741333479677,-0.412760362386 -0.549811558141,-0.306630766315 -0.52697571533,-0.039775648197 -0.710502100292,-0.154188950552" />',
      '<polygon fill="${c[19]}" stroke="#000000" points="-0.514919107026,-0.286048978834 -0.300917227551,-0.167462381306 -0.288157406448,0.107936801328 -0.492083264215,-0.0191938607162" />',
      '<polygon fill="${c[20]}" stroke="#000000" points="-0.261923532191,-0.144461226811 -0.0212370431507,-0.0110876701087 -0.0212370431507,0.273031109235 -0.249163711089,0.130937955822" />',
      '<polygon fill="${c[21]}" stroke="#000000" points="-0.705959470164,-0.110079792019 -0.522433085202,0.0043335103365 -0.501781323133,0.245665895215 -0.677936112789,0.124941774492" />',
      '<polygon fill="${c[22]}" stroke="#000000" points="-0.489055834437,0.0262053344844 -0.28512997667,0.153335996528 -0.273654948662,0.401005090684 -0.468404072368,0.267537719363" />',
      '<polygon fill="${c[23]}" stroke="#000000" points="-0.248037844521,0.177642297739 -0.0201111765828,0.319735451152 -0.0201111765828,0.573652143575 -0.236562816513,0.425311391895" />',
      '<polygon fill="${c[24]}" stroke="#000000" points="-0.673807576732,0.1650293363 -0.497652787076,0.285753457023 -0.478886069141,0.505057591002 -0.648225331543,0.379578194906" />',
      '<polygon fill="${c[25]}" stroke="#000000" points="-0.465666418353,0.308589973071 -0.270917294647,0.442057344393 -0.260542311208,0.66598383488 -0.446899700418,0.527894107051" />',
      '<polygon fill="${c[26]}" stroke="#000000" points="-0.235550314041,0.467307546752 -0.0190986741114,0.615648298432 -0.0190986741114,0.843935625986 -0.225175330603,0.691234037239" />',
    ];
  }

  /// Returns the [Cube]'s pretty [definition].
  String get prettyDefinition {
    final d = definition;

    return '''
            |***********|
            |**${d[0]}**${d[1]}**${d[2]}**|
            |***********|
            |**${d[3]}**${d[4]}**${d[5]}**|
            |***********|
            |**${d[6]}**${d[7]}**${d[8]}**|
|***********|***********|***********|***********|
|**${d[36]}**${d[37]}**${d[38]}**|**${d[18]}**${d[19]}**${d[20]}**|**${d[9]}**${d[10]}**${d[11]}**|**${d[45]}**${d[46]}**${d[47]}**|
|***********|***********|***********|***********|
|**${d[39]}**${d[40]}**${d[41]}**|**${d[21]}**${d[22]}**${d[23]}**|**${d[12]}**${d[13]}**${d[14]}**|**${d[48]}**${d[49]}**${d[50]}**|
|***********|***********|***********|***********|
|**${d[42]}**${d[43]}**${d[44]}**|**${d[24]}**${d[25]}**${d[26]}**|**${d[15]}**${d[16]}**${d[17]}**|**${d[51]}**${d[52]}**${d[53]}**|
|***********|***********|***********|***********|
            |**${d[27]}**${d[28]}**${d[29]}**|
            |***********|
            |**${d[30]}**${d[31]}**${d[32]}**|
            |***********|
            |**${d[33]}**${d[34]}**${d[35]}**|
            |***********|
    ''';
  }

  @override
  bool operator ==(Object other) =>
      other is Cube &&
      listEquals(_cp, other._cp) &&
      listEquals(_co, other._co) &&
      listEquals(_ep, other._ep) &&
      listEquals(_eo, other._eo);

  @override
  int get hashCode => Object.hash(Object.hashAll(_cp), Object.hashAll(_co), Object.hashAll(_ep), Object.hashAll(_eo));

  @override
  String toString() => definition;
}
