import 'package:cuber/cuber.dart';
import 'package:test/test.dart';

void main() {
  test('color', () {
    expect(Color.values.map((color) => color.letter).join(), 'URFDLB');

    for (final color in Color.values) {
      expect(Color.of(color.letter), color);
      expect(Color.tryOf(color.letter), color);
      expect(Color.tryOf(color.letter.toLowerCase()), isNull);
      expect(() => Color.of(color.letter.toLowerCase()), throwsArgumentError);
    }

    for (final letter in ['', 'X', 'UR', ' ', '1']) {
      expect(Color.tryOf(letter), isNull, reason: letter);
      expect(() => Color.of(letter), throwsArgumentError, reason: letter);
    }
  });

  test('opposite colors', () {
    expect(Color.up.opposite, Color.down);
    expect(Color.right.opposite, Color.left);
    expect(Color.front.opposite, Color.bottom);

    for (final color in Color.values) {
      expect(color.opposite, isNot(color));
      expect(color.opposite.opposite, color);
    }
  });

  test('facelets', () {
    expect(Facelet.values, hasLength(54));
    expect(Facelet.u1.face, Color.up);
    expect(Facelet.r5.face, Color.right);
    expect(Facelet.f9.face, Color.front);
    expect(Facelet.d1.face, Color.down);
    expect(Facelet.l5.face, Color.left);
    expect(Facelet.b9.face, Color.bottom);

    for (final facelet in Facelet.values) {
      expect(facelet.name[0].toUpperCase(), facelet.face.letter);
      expect(facelet.isCenter, facelet.name.endsWith('5'));
    }

    expect(Facelet.values.where((facelet) => facelet.isCenter).map((facelet) => facelet.face), Color.values);
  });

  test('corners and edges', () {
    expect(Corner.values, hasLength(Corner.count));
    expect(Edge.values, hasLength(Edge.count));

    for (final corner in Corner.values) {
      expect(corner.facelets, hasLength(3));
      expect(corner.colors, [for (final facelet in corner.facelets) facelet.face]);
      expect(corner.colors.toSet(), hasLength(3));
      expect(corner.colors.first, anyOf(Color.up, Color.down));
      expect(() => corner.facelets.add(Facelet.u1), throwsUnsupportedError);
    }

    for (final edge in Edge.values) {
      expect(edge.facelets, hasLength(2));
      expect(edge.colors, [for (final facelet in edge.facelets) facelet.face]);
      expect(edge.colors.first, isNot(edge.colors.last.opposite));
      expect(() => edge.colors.add(Color.up), throwsUnsupportedError);
    }

    // The names say the colors.
    expect(Corner.upRightFront.colors, [Color.up, Color.right, Color.front]);
    expect(Corner.downBottomLeft.facelets, [Facelet.d7, Facelet.b9, Facelet.l7]);
    expect(Edge.frontRight.colors, [Color.front, Color.right]);
    expect(Edge.upBottom.facelets, [Facelet.u2, Facelet.b2]);

    // Each facelet is the center of a face, or of one corner or edge.
    final facelets = [
      for (final corner in Corner.values) ...corner.facelets,
      for (final edge in Edge.values) ...edge.facelets,
      ...Facelet.values.where((facelet) => facelet.isCenter),
    ];

    expect(facelets, hasLength(54));
    expect(facelets.toSet(), Facelet.values.toSet());

    // No two pieces have the same colors.
    expect({
      for (final corner in Corner.values) corner.colors.toSet().map((color) => color.letter).join(),
    }, hasLength(8));
    expect({for (final edge in Edge.values) edge.colors.map((color) => color.letter).join()}, hasLength(12));
  });
}
