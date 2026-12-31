import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jotrockenmitlocken/Pages/ColonyPage/colony_page.dart';
import 'package:jotrockenmitlocken/Pages/ColonyPage/colony_sim.dart';

void main() {
  test('the colony finds both piles and carries food home by scent', () {
    final ColonySim sim = newColony();
    for (int i = 0; i < 1000; i++) {
      sim.step();
    }
    expect(sim.delivered, greaterThan(1000));
    // Trails form: some cells hold far more food scent than the average.
    final double peak = sim.foodScent.reduce((a, b) => a > b ? a : b);
    final double mean =
        sim.foodScent.reduce((a, b) => a + b) / sim.foodScent.length;
    expect(peak, greaterThan(mean * 10));
  });

  test('the same seed walks the same way', () {
    final ColonySim a = newColony(), b = newColony();
    for (int i = 0; i < 200; i++) {
      a.step();
      b.step();
    }
    expect(a.x, b.x);
    expect(a.y, b.y);
  });

  test('ants stay on the grid and scent stays in 0..1', () {
    final ColonySim sim = ColonySim(width: 40, height: 30, ants: 200, seed: 3);
    for (int i = 0; i < 500; i++) {
      sim.step();
    }
    for (int i = 0; i < sim.antCount; i++) {
      expect(sim.x[i], inInclusiveRange(0, 40));
      expect(sim.y[i], inInclusiveRange(0, 30));
    }
    for (final double v in sim.homeScent) {
      expect(v, inInclusiveRange(0, 1));
    }
  });

  test('a pile is used up and removed', () {
    final ColonySim sim = ColonySim(width: 40, height: 30, ants: 300)
      ..addFood(20, 15, amount: 5);
    sim.step();
    expect(sim.food, isEmpty);
  });

  test('scent pixels are opaque RGBA for every cell', () {
    final ColonySim sim = newColony();
    final pixels = scentPixels(
      sim,
      ColonyColors.of(ColorScheme.fromSeed(seedColor: Colors.green)),
    );
    expect(pixels.length, colonyWidth * colonyHeight * 4);
    expect(pixels[3], 255);
  });

  test('without trails every open cell is plain ground', () {
    final ColonySim sim = newColony();
    for (int i = 0; i < 300; i++) {
      sim.step();
    }
    final ColonyColors colors = ColonyColors.of(
      ColorScheme.fromSeed(seedColor: Colors.green),
    );
    final trailed = scentPixels(sim, colors);
    final without = scentPixels(sim, colors, null, false);
    final int ground = (colors.ground.r * 255).round();
    bool differs = false;
    for (int i = 0; i < sim.walls.length; i++) {
      if (sim.walls[i] == 1) continue;
      expect(without[i * 4], ground);
      differs |= trailed[i * 4] != ground;
    }
    expect(differs, isTrue, reason: 'after 300 steps some trail shows');
  });

  test('no ant gets stuck along the walls', () {
    final ColonySim sim = newColony();
    for (int i = 0; i < 1500; i++) {
      sim.step();
    }
    int atEdge = 0;
    for (int i = 0; i < sim.antCount; i++) {
      if (sim.x[i] < 2 ||
          sim.y[i] < 2 ||
          sim.x[i] > sim.width - 2 ||
          sim.y[i] > sim.height - 2) {
        atEdge++;
      }
    }
    expect(atEdge, lessThan(sim.antCount ~/ 50));
  });

  test('every offered colony size starts with that many ants at the nest', () {
    expect(colonySizes, contains(newColony().antCount));
    for (final int ants in colonySizes) {
      final ColonySim sim = newColony(ants: ants);
      expect(sim.antCount, ants);
      expect(sim.x.every((double v) => v == sim.nestX), isTrue);
    }
  });

  test('a wall keeps the nest open and holds neither ants nor scent', () {
    final ColonySim sim = newColony();
    sim.addWall(sim.nestX, sim.nestY, radius: 4);
    expect(sim.blocked(sim.nestX, sim.nestY), isFalse);
    for (double wy = 5; wy < 100; wy += 0.5) {
      sim.addWall(80, wy);
    }
    expect(sim.blocked(80, 50), isTrue);
    expect(sim.blocked(-1, 50), isTrue);
    for (int i = 0; i < 1500; i++) {
      sim.step();
      for (int a = 0; a < sim.antCount; a++) {
        expect(
          sim.blocked(sim.x[a], sim.y[a]),
          isFalse,
          reason: 'ant $a, step $i',
        );
      }
    }
    for (int c = 0; c < sim.walls.length; c++) {
      if (sim.walls[c] == 1) {
        expect(sim.homeScent[c] + sim.foodScent[c], 0);
      }
    }
    // The pile behind the wall is reached around its open end.
    expect(sim.delivered, greaterThan(0));
  });

  test('the eraser opens a wall where it passes and leaves the rest', () {
    final ColonySim sim = newColony();
    for (double wy = 5; wy < 100; wy += 0.5) {
      sim.addWall(80, wy);
    }
    sim.removeWall(80, 50);
    expect(sim.blocked(80, 50), isFalse);
    expect(sim.blocked(80, 52), isFalse);
    expect(sim.blocked(80, 20), isTrue);
    expect(sim.blocked(80, 80), isTrue);
  });

  test(
    'the maze walls the nest off on both sides, and the ants still bring food',
    () {
      final ColonySim sim = newColony();
      addMaze(sim);
      int wall(int x, int y) => sim.walls[y * colonyWidth + x];
      expect(wall(80, 50), 1);
      expect(wall(80, 130), 0, reason: 'the first wall is open at the bottom');
      expect(wall(160, 100), 1);
      expect(wall(160, 20), 0, reason: 'the second wall is open at the top');
      for (int i = 0; i < 4000; i++) {
        sim.step();
      }
      expect(sim.delivered, greaterThan(0));
    },
  );

  test('scent fades at the rate set for the colony', () {
    double after(double rate) {
      final ColonySim sim = newColony()..evaporation = rate;
      for (int i = 0; i < 200; i++) {
        sim.step();
      }
      return sim.homeScent.fold(0.0, (double a, double b) => a + b);
    }

    expect(after(scentFades[0]), lessThan(after(scentFades[1])));
    expect(after(scentFades[1]), lessThan(after(scentFades[2])));
  });

  test('the log keeps the food count every 50 steps, at most 120 of them', () {
    final ColonySim sim = newColony();
    for (int i = 0; i < 1000; i++) {
      sim.step();
    }
    expect(sim.deliveredLog, hasLength(1000 ~/ ColonySim.logEvery));
    expect(sim.deliveredLog.last, sim.delivered);
    for (int i = 1; i < sim.deliveredLog.length; i++) {
      expect(
        sim.deliveredLog[i],
        greaterThanOrEqualTo(sim.deliveredLog[i - 1]),
      );
    }
    for (int i = 0; i < ColonySim.logEvery * (ColonySim.logLength + 10); i++) {
      sim.step();
    }
    expect(sim.deliveredLog, hasLength(ColonySim.logLength));
  });
}
