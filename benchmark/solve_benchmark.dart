// Simple benchmark for the solver.
//
// Run it in AOT mode for stable numbers:
//
//     dart compile exe benchmark/solve_benchmark.dart -o build/bench.exe
//     build/bench.exe
//
// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:math';

import 'package:cuber/cuber.dart';

const _cubes = 200;

void main() {
  final random = Random(1);
  final cubes = [for (var i = 0; i < _cubes; i++) Cube.scrambled(n: 30, random: random)];
  final stopwatch = Stopwatch()..start();

  // The first solution waits for the tables of the algorithm.
  final first = cubes.first.solve();
  _print('First solution', stopwatch, 1, '${first?.length} moves');

  // The solutions of at most 25 moves are the first ones that the search
  // finds, and the shorter ones take it further.
  for (final maxDepth in [25, 22, 21]) {
    var moves = 0;
    stopwatch.reset();

    for (final cube in cubes) {
      moves += cube.solve(maxDepth: maxDepth, timeout: const Duration(minutes: 5))!.length;
    }

    _print('Up to $maxDepth moves', stopwatch, cubes.length, '${(moves / cubes.length).toStringAsFixed(2)} moves');
  }

  // A long search: a solution in 18 moves.
  final cube = Cube.from('BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL');
  stopwatch.reset();
  final solution = cube.solve(maxDepth: 18, timeout: const Duration(minutes: 5));
  _print('Up to 18 moves', stopwatch, 1, '${solution?.length} moves');

  // The other operations on a cube.
  const algorithm = Algorithm(moves: Move.values);
  var other = Cube.solved;
  stopwatch.reset();

  for (var i = 0; i < 10000; i++) {
    other = algorithm.apply(other);
  }

  _print('Moves', stopwatch, 10000 * algorithm.length, other.isOk ? 'ok' : 'not ok');

  final definitions = [for (final cube in cubes) cube.definition];
  var ok = 0;
  stopwatch.reset();

  for (var i = 0; i < 100; i++) {
    for (final definition in definitions) {
      if (Cube.from(definition).isOk) ok++;
    }
  }

  _print('From a definition', stopwatch, 100 * definitions.length, '$ok ok');

  print('Memory: ${(ProcessInfo.maxRss / (1024 * 1024)).toStringAsFixed(1)} MiB');
}

void _print(String name, Stopwatch stopwatch, int count, String result) {
  final milliseconds = stopwatch.elapsedMicroseconds / 1000 / count;

  print('${name.padRight(18)} ${milliseconds.toStringAsFixed(milliseconds < 1 ? 5 : 2).padLeft(10)} ms  $result');
}
