/// The names of the colors of the cube facelets.
enum Color {
  /// Up face color.
  up('U'),

  /// Right face color.
  right('R'),

  /// Front face color.
  front('F'),

  /// Down face color.
  down('D'),

  /// Left face color.
  left('L'),

  /// Bottom face color.
  bottom('B');

  const Color(this.letter);

  /// The letter representing this color.
  final String letter;

  /// Gets the [Color] from a representation [letter].
  ///
  /// Throws an [ArgumentError] if the [letter] isn't one of `U`, `R`, `F`,
  /// `D`, `L` or `B`.
  static Color of(String letter) => switch (letter) {
    'U' => up,
    'R' => right,
    'F' => front,
    'D' => down,
    'L' => left,
    'B' => bottom,
    _ => throw ArgumentError.value(letter, 'letter', 'Invalid color letter'),
  };
}
