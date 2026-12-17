// Generates the tables of the algorithm, which are the files with a name
// ending in `_table.dart` in lib/src/tables, except the ones of the moves of
// the corners and of the edges.
//
//     dart run tool/generate_tables.dart
//     dart format lib/src/tables
//
// With `check`, it compares the tables that it computes with the ones of the
// package instead of writing them, and fails if they differ.
//
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cuber/cuber.dart';
import 'package:cuber/src/tables/tables.dart';

/// The moves, in the order of the columns of the move tables.
const _moves = [
  Move.up, Move.upDouble, Move.upInv, //
  Move.right, Move.rightDouble, Move.rightInv, //
  Move.front, Move.frontDouble, Move.frontInv, //
  Move.down, Move.downDouble, Move.downInv, //
  Move.left, Move.leftDouble, Move.leftInv, //
  Move.bottom, Move.bottomDouble, Move.bottomInv, //
];

/// The columns of the moves of the second phase of the algorithm: the turns
/// of the up and down faces, and the double turns of the other ones.
const _phaseTwoMoves = [0, 1, 2, 4, 7, 9, 10, 11, 13, 16];

const _all = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17];

/// The number of positions of the four edges of the middle layer, whatever
/// their order, which is the slice coordinate of the first phase.
const _slices = 495;

/// The number of orders of those edges.
const _sliceOrders = 24;

void main(List<String> args) {
  const solved = Cube.solved;

  print('Move tables...');

  final twistMove = _moveTable(2187, solved.twist, (cube) => cube.computeTwist());
  final flipMove = _moveTable(2048, solved.flip, (cube) => cube.computeFlip());
  final frontRightToBottomRightMove = _moveTable(
    11880,
    solved.frontRightToBottomRight,
    (cube) => cube.computeFrontRightToBottomRight(),
  );
  final upRightFrontToDownLeftFrontMove = _moveTable(
    20160,
    solved.upRightFrontToDownLeftFront,
    (cube) => cube.computeUpRightFrontToDownLeftFront(),
  );
  // Only its moves of the second phase keep the coordinate below 20160, and in
  // 16 bits. The values of the other moves are never used.
  final upRightToDownFrontMove = _moveTable(
    20160,
    solved.upRightToDownFront,
    (cube) => cube.computeUpRightToDownFront(),
  );
  final upRightToUpLeftMove = _moveTable(1320, solved.upRightToUpLeft, (cube) => cube.computeUpRightToUpLeft());
  final upBottomToDownFrontMove = _moveTable(
    1320,
    solved.upBottomToDownFront,
    (cube) => cube.computeUpBottomToDownFront(),
  );

  print('Merge table...');

  final merge = _mergeTable();

  print('Pruning tables...');

  int slice(int index, int move) => frontRightToBottomRightMove[index * _sliceOrders * 18 + move] ~/ _sliceOrders;

  final sliceFlipPrune = _pruneTable(
    _slices * 2048,
    _all,
    (index, move) => _slices * flipMove[(index ~/ _slices) * 18 + move] + slice(index % _slices, move),
  );
  final sliceTwistPrune = _pruneTable(
    _slices * 2187,
    _all,
    (index, move) => _slices * twistMove[(index ~/ _slices) * 18 + move] + slice(index % _slices, move),
  );

  // The index has the parity of the corners, the order of the edges of the
  // middle layer in it, and another coordinate.
  int Function(int index, int move) phaseTwo(Uint16List moveTable) => (index, move) {
    final parity = index % 2;
    final order = (index ~/ 2) % _sliceOrders;
    final coordinate = (index ~/ 2) ~/ _sliceOrders;

    return (_sliceOrders * moveTable[coordinate * 18 + move] + frontRightToBottomRightMove[order * 18 + move]) * 2 +
        (parity ^ (move % 3 == 1 ? 0 : 1));
  };

  final sliceUpRightFrontToDownLeftFrontParityPrune = _pruneTable(
    _sliceOrders * 20160 * 2,
    _phaseTwoMoves,
    phaseTwo(upRightFrontToDownLeftFrontMove),
  );
  final sliceUpRightToDownFrontParityPrune = _pruneTable(
    _sliceOrders * 20160 * 2,
    _phaseTwoMoves,
    phaseTwo(upRightToDownFrontMove),
  );

  final tables = [
    _Table(
      'twist_move_table',
      'twistMoveTable',
      'The twist of the corners after each move',
      '2187 * 18',
      twistMove,
      () => Tables.instance.twistMove,
    ),
    _Table(
      'flip_move_table',
      'flipMoveTable',
      'The flip of the edges after each move',
      '2048 * 18',
      flipMove,
      () => Tables.instance.flipMove,
    ),
    _Table(
      'front_right_to_bottom_right_move_table',
      'frontRightToBottomRightMoveTable',
      'The positions of the four edges of the middle layer after each move',
      '11880 * 18',
      frontRightToBottomRightMove,
      () => Tables.instance.frontRightToBottomRightMove,
    ),
    _Table(
      'up_right_front_to_down_left_front_move_table',
      'upRightFrontToDownLeftFrontMoveTable',
      'The positions of the six corners from up-right-front to down-left-front after each move',
      '20160 * 18',
      upRightFrontToDownLeftFrontMove,
      () => Tables.instance.upRightFrontToDownLeftFrontMove,
    ),
    _Table(
      'up_right_to_down_front_move_table',
      'upRightToDownFrontMoveTable',
      'The positions of the six edges from up-right to down-front after each move, which are only right for the '
          'moves of the second phase',
      '20160 * 18',
      upRightToDownFrontMove,
      () => Tables.instance.upRightToDownFrontMove,
    ),
    _Table(
      'up_right_to_up_left_move_table',
      'upRightToUpLeftMoveTable',
      'The positions of the three edges from up-right to up-left after each move',
      '1320 * 18',
      upRightToUpLeftMove,
      () => Tables.instance.upRightToUpLeftMove,
    ),
    _Table(
      'up_bottom_to_down_front_move_table',
      'upBottomToDownFrontMoveTable',
      'The positions of the three edges from up-bottom to down-front after each move',
      '1320 * 18',
      upBottomToDownFrontMove,
      () => Tables.instance.upBottomToDownFrontMove,
    ),
    _Table(
      'merge_up_right_to_up_left_and_up_bottom_to_down_front_table',
      'mergeUpRightToUpLeftAndUpBottomToDownFrontTable',
      'The positions of the six edges from up-right to down-front, from the ones of the three edges from up-right to '
          'up-left and of the three edges from up-bottom to down-front, or 65535 where both have an edge in a place',
      '336 * 336',
      merge,
      () => Tables.instance.merge,
    ),
    _Table(
      'slice_flip_prune_table',
      'sliceFlipPruneTable',
      'The least moves that put the edges of the middle layer in it and leave no edge flipped, as the first phase '
          'does, from each of their positions and flips',
      '495 * 2048 / 2',
      sliceFlipPrune,
      () => Tables.instance.sliceFlipPrune,
    ),
    _Table(
      'slice_twist_prune_table',
      'sliceTwistPruneTable',
      'The least moves that put the edges of the middle layer in it and leave no corner twisted, as the first '
          'phase does, from each of their positions and twists',
      '495 * 2187 / 2 + 1',
      sliceTwistPrune,
      () => Tables.instance.sliceTwistPrune,
    ),
    _Table(
      'slice_up_right_front_to_down_left_front_parity_prune_table',
      'sliceUpRightFrontToDownLeftFrontParityPruneTable',
      'The least moves of the second phase that solve the corners and the edges of the middle layer, from each of '
          'their positions',
      '24 * 20160 * 2 / 2',
      sliceUpRightFrontToDownLeftFrontParityPrune,
      () => Tables.instance.sliceUpRightFrontToDownLeftFrontParityPrune,
    ),
    _Table(
      'slice_up_right_to_down_front_parity_prune_table',
      'sliceUpRightToDownFrontParityPruneTable',
      'The least moves of the second phase that solve the edges, from each of their positions',
      '24 * 20160 * 2 / 2',
      sliceUpRightToDownFrontParityPrune,
      () => Tables.instance.sliceUpRightToDownFrontParityPrune,
    ),
  ];

  if (args.contains('check')) {
    var different = 0;

    for (final table in tables) {
      final other = table.current();
      var same = other.length == table.values.length;

      for (var i = 0; same && i < other.length; i++) {
        same = other[i] == table.values[i];
      }

      print('${same ? 'same     ' : 'DIFFERENT'} ${table.name} (${table.values.length} values)');
      if (!same) different++;
    }

    exitCode = different == 0 ? 0 : 1;
    return;
  }

  for (final table in tables) {
    final file = File('lib/src/tables/${table.file}.dart');
    file.writeAsStringSync(table.source());
    print('${file.path}: ${table.values.length} values');
  }
}

/// The table of a coordinate after each move, from each of its [rows] values:
/// the one that [coordinate] gives for the [cube] of the value after the move.
Uint16List _moveTable(int rows, Cube Function(int index) cube, int Function(Cube cube) coordinate) {
  final table = Uint16List(rows * _moves.length);

  for (var i = 0; i < rows; i++) {
    final from = cube(i);

    for (var move = 0; move < _moves.length; move++) {
      // Only the lower 16 bits are kept.
      table[i * _moves.length + move] = coordinate(from.move(_moves[move]));
    }
  }

  return table;
}

/// The coordinate of the six edges from up-right to down-front of the second
/// phase, where they are on the up and down faces, from the coordinates of
/// its first three edges and of its last three ones.
Uint16List _mergeTable() {
  const size = 336;
  const none = Edge.bottomRight;
  final table = Uint16List(size * size);

  List<int> edges(Cube cube) => (cube.toJson()['ep'] as List<int>).sublist(0, 8);

  final first = [for (var i = 0; i < size; i++) edges(Cube.solved.upRightToUpLeft(i))];
  final last = [for (var i = 0; i < size; i++) edges(Cube.solved.upBottomToDownFront(i))];

  for (var i = 0; i < size; i++) {
    for (var j = 0; j < size; j++) {
      final merged = List.of(last[j]);
      var collision = false;

      for (var place = 0; place < 8; place++) {
        if (first[i][place] == none.index) continue;
        if (merged[place] != none.index) collision = true;
        merged[place] = first[i][place];
      }

      // The edges of the middle layer are in it.
      final cube = Cube.fromJson({
        ...Cube.solved.toJson(),
        'ep': [...merged, 8, 9, 10, 11],
      });

      table[i * size + j] = collision ? 0xffff : cube.computeUpRightToDownFront();
    }
  }

  return table;
}

/// The least number of the [moves] from each of the [size] indexes to the
/// index 0, in 4 bits each, where [next] gives the index after a move.
Uint8List _pruneTable(int size, List<int> moves, int Function(int index, int move) next) {
  final table = Uint8List(size ~/ 2 + size % 2)..fillRange(0, size ~/ 2 + size % 2, 0xff);

  int get(int index) => (table[index >> 1] >> ((index & 1) << 2)) & 0x0f;

  void set(int index, int value) {
    final shift = (index & 1) << 2;
    table[index >> 1] = (table[index >> 1] & ~(0x0f << shift)) | (value << shift);
  }

  var depth = 0;
  var done = 1;

  set(0, 0);

  while (done != size) {
    final before = done;

    for (var index = 0; index < size; index++) {
      if (get(index) != depth) continue;

      for (final move in moves) {
        final other = next(index, move);

        if (get(other) == 0x0f) {
          set(other, depth + 1);
          done++;
        }
      }
    }

    if (done == before) throw StateError('Only $done of $size indexes are reached');

    depth++;
  }

  return table;
}

final class _Table {
  _Table(this.file, this.name, this.description, this.size, this.values, this.current);

  final String file;
  final String name;
  final String description;
  final String size;
  final List<int> values;

  /// The one of the package.
  final List<int> Function() current;

  String source() {
    final values = this.values;
    final Uint8List bytes;

    if (values is Uint16List) {
      final data = ByteData(values.length * 2);

      for (var i = 0; i < values.length; i++) {
        data.setUint16(i * 2, values[i], Endian.little);
      }

      bytes = data.buffer.asUint8List();
    } else {
      bytes = values as Uint8List;
    }

    final encoded = base64.encode(bytes);
    final buffer = StringBuffer()
      ..writeln('// Generated by tool/generate_tables.dart. Do not edit.')
      ..writeln()
      ..writeln('/// $description.')
      ..writeln('///')
      ..writeln(
        '/// $size = ${values.length} values of ${values is Uint16List ? '16 bits, the lower 8 bits first' : '8 bits'}, '
        'in Base64.',
      )
      ..writeln('const $name =');

    const width = 100;

    for (var i = 0; i < encoded.length; i += width) {
      final end = i + width < encoded.length ? i + width : encoded.length;
      buffer.writeln("    '${encoded.substring(i, end)}'${end == encoded.length ? ';' : ''}");
    }

    return buffer.toString();
  }
}
