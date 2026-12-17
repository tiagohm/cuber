import 'package:cuber/src/color.dart';
import 'package:cuber/src/facelet.dart';

/// The names of the corner positions of the cube, which are also the names of
/// its corners: the ones that are in those positions in the solved cube.
enum Corner {
  /// Up-Right-Front corner.
  upRightFront([Facelet.u9, Facelet.r1, Facelet.f3], [Color.up, Color.right, Color.front]),

  /// Up-Front-Left corner.
  upFrontLeft([Facelet.u7, Facelet.f1, Facelet.l3], [Color.up, Color.front, Color.left]),

  /// Up-Left-Bottom corner.
  upLeftBottom([Facelet.u1, Facelet.l1, Facelet.b3], [Color.up, Color.left, Color.bottom]),

  /// Up-Right-Bottom corner.
  upBottomRight([Facelet.u3, Facelet.b1, Facelet.r3], [Color.up, Color.bottom, Color.right]),

  /// Down-Right-Front corner.
  downFrontRight([Facelet.d3, Facelet.f9, Facelet.r7], [Color.down, Color.front, Color.right]),

  /// Down-Left-Front corner.
  downLeftFront([Facelet.d1, Facelet.l9, Facelet.f7], [Color.down, Color.left, Color.front]),

  /// Down-Left-Bottom corner.
  downBottomLeft([Facelet.d7, Facelet.b9, Facelet.l7], [Color.down, Color.bottom, Color.left]),

  /// Down-Right-Bottom corner.
  downRightBottom([Facelet.d9, Facelet.r9, Facelet.b7], [Color.down, Color.right, Color.bottom]);

  const Corner(this.facelets, this.colors);

  /// The three facelets of this position, clockwise from the one of the up or
  /// down face.
  final List<Facelet> facelets;

  /// The three colors of this corner, which are the ones of its [facelets] in
  /// the solved cube.
  final List<Color> colors;

  /// Number of corners of the cube.
  static const count = 8;
}
