/// The names of the edge positions of the cube.
enum Edge {
  /// Up-Right edge.
  upRight,

  /// Up-Front edge.
  upFront,

  /// Up-Left edge.
  upLeft,

  /// Up-Bottom edge.
  upBottom,

  /// Down-Right edge.
  downRight,

  /// Down-Front edge.
  downFront,

  /// Down-Left edge.
  downLeft,

  /// Down-Bottom edge.
  downBottom,

  /// Front-Right edge.
  frontRight,

  /// Front-Left edge.
  frontLeft,

  /// Bottom-Left edge.
  bottomLeft,

  /// Bottom-Right edge.
  bottomRight;

  /// Number of edges of the cube.
  static const count = 12;
}
