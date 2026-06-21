import 'package:flutter_test/flutter_test.dart';
import 'package:mk_flutter/engine/game.dart';
import 'package:mk_flutter/engine/move_type.dart';
import 'package:mk_flutter/engine/sprite_cache.dart';

/// These tests exercise the ported combat/movement logic. Sprite frames are not
/// loaded (SpriteCache stays empty), so fighters fall back to their 30x60 hit
/// box — fine for verifying the rules.
Game newGame() {
  final g = Game(cache: SpriteCache(), fighterNames: ['subzero', 'kano']);
  g.start();
  return g;
}

/// Advance the game loop by [ms] in ~16ms ticks.
void run(Game g, double ms) {
  var left = ms;
  while (left > 0) {
    final dt = left > 16 ? 16.0 : left;
    g.update(dt);
    left -= dt;
  }
}

void main() {
  test('fighters start at opposite ends, facing each other', () {
    final g = newGame();
    expect(g.fighters[0].x, lessThan(g.fighters[1].x));
    expect(g.fighters[0].orientation, Orientation.left);
    expect(g.fighters[1].orientation, Orientation.right);
  });

  test('high punch in range damages the opponent', () {
    final g = newGame();
    // Place the two fighters adjacent.
    g.fighters[0].x = 200;
    g.fighters[1].x = 230;
    final before = g.fighters[1].life;
    g.fighters[0].setMove(MoveType.highPunch);
    run(g, 400); // let the attack reach its hit frame
    expect(g.fighters[1].life, lessThan(before),
        reason: 'high punch should connect and deal damage');
  });

  test('attack out of range deals no damage', () {
    final g = newGame();
    g.fighters[0].x = 50;
    g.fighters[1].x = 470;
    final before = g.fighters[1].life;
    g.fighters[0].setMove(MoveType.highPunch);
    run(g, 400);
    expect(g.fighters[1].life, before);
  });

  test('blocking reduces incoming damage to 20%', () {
    final unblocked = newGame();
    unblocked.fighters[0].x = 200;
    unblocked.fighters[1].x = 230;
    final beforeU = unblocked.fighters[1].life;
    unblocked.fighters[0].setMove(MoveType.highPunch);
    run(unblocked, 400);
    final fullDamage = beforeU - unblocked.fighters[1].life;

    final blocked = newGame();
    blocked.fighters[0].x = 200;
    blocked.fighters[1].x = 230;
    blocked.fighters[1].setMove(MoveType.block);
    final beforeB = blocked.fighters[1].life;
    blocked.fighters[0].setMove(MoveType.highPunch);
    run(blocked, 400);
    final blockedDamage = beforeB - blocked.fighters[1].life;

    expect(fullDamage, greaterThan(0));
    expect(blockedDamage, closeTo(fullDamage * 0.2, 0.001));
  });

  test('a squatting opponent ignores high attacks but takes low ones', () {
    final high = newGame();
    high.fighters[0].x = 200;
    high.fighters[1].x = 230;
    high.fighters[1].setMove(MoveType.squat);
    run(high, 200); // settle squat
    final beforeHigh = high.fighters[1].life;
    high.fighters[0].setMove(MoveType.highKick);
    run(high, 500);
    expect(high.fighters[1].life, beforeHigh,
        reason: 'high attacks miss a crouching fighter');

    final low = newGame();
    low.fighters[0].x = 200;
    low.fighters[1].x = 230;
    low.fighters[1].setMove(MoveType.squat);
    run(low, 200);
    final beforeLow = low.fighters[1].life;
    low.fighters[0].setMove(MoveType.lowKick);
    run(low, 500);
    expect(low.fighters[1].life, lessThan(beforeLow),
        reason: 'low attacks connect with a crouching fighter');
  });

  test('depleting life ends the match with the attacker winning', () {
    final g = newGame();
    var ended = false;
    g.onGameEnd = (_) => ended = true;
    g.fighters[1].life = 5; // one solid hit away
    g.fighters[0].x = 200;
    g.fighters[1].x = 230;
    g.fighters[0].setMove(MoveType.uppercut);
    run(g, 600);
    expect(g.fighters[1].life, 0);
    expect(ended, isTrue);
    expect(g.fighters[0].currentMove.type, MoveType.win);
  });
}
