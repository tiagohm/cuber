import 'package:cuber/src/color.dart';
import 'package:cuber/src/facelet.dart';

/// The names of the edge positions of the cube, which are also the names of
/// its edges: the ones that are in those positions in the solved cube.
enum Edge {
  /// Up-Right edge.
  upRight([Facelet.u6, Facelet.r2], [Color.up, Color.right]),

  /// Up-Front edge.
  upFront([Facelet.u8, Facelet.f2], [Color.up, Color.front]),

  /// Up-Left edge.
  upLeft([Facelet.u4, Facelet.l2], [Color.up, Color.left]),

  /// Up-Bottom edge.
  upBottom([Facelet.u2, Facelet.b2], [Color.up, Color.bottom]),

  /// Down-Right edge.
  downRight([Facelet.d6, Facelet.r8], [Color.down, Color.right]),

  /// Down-Front edge.
  downFront([Facelet.d2, Facelet.f8], [Color.down, Color.front]),

  /// Down-Left edge.
  downLeft([Facelet.d4, Facelet.l8], [Color.down, Color.left]),

  /// Down-Bottom edge.
  downBottom([Facelet.d8, Facelet.b8], [Color.down, Color.bottom]),

  /// Front-Right edge.
  frontRight([Facelet.f6, Facelet.r4], [Color.front, Color.right]),

  /// Front-Left edge.
  frontLeft([Facelet.f4, Facelet.l6], [Color.front, Color.left]),

  /// Bottom-Left edge.
  bottomLeft([Facelet.b6, Facelet.l4], [Color.bottom, Color.left]),

  /// Bottom-Right edge.
  bottomRight([Facelet.b4, Facelet.r6], [Color.bottom, Color.right]);

  const Edge(this.facelets, this.colors);

  /// The two facelets of this position. The first one is of the up or down
  /// face, or of the front or bottom face for an edge of the middle layer.
  final List<Facelet> facelets;

  /// The two colors of this edge, which are the ones of its [facelets] in the
  /// solved cube.
  final List<Color> colors;

  /// Number of edges of the cube.
  static const count = 12;
}
