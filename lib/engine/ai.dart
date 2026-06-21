import 'dart:math' as math;

import 'fighter.dart';
import 'game.dart';
import 'move_type.dart';

/// A lightweight AI opponent. mk.js's "basic" mode left the second fighter as
/// an inert dummy; this drives it so the game is playable single-player.
class AiController {
  final Game game;
  final Fighter self;
  final math.Random _rng;

  double _decideCooldown = 0;

  AiController(this.game, this.self, {int seed = 0})
      : _rng = math.Random(seed);

  void update(double dtMs) {
    if (game.ended) return;
    _decideCooldown -= dtMs;
    if (_decideCooldown > 0) return;
    _decideCooldown = 180 + _rng.nextDouble() * 220;

    final opp = game.getOpponent(self);

    // Don't interrupt our own committed animation.
    final cur = self.currentMoveOrNull?.type;
    final busy = self.locked &&
        cur != MoveType.walk &&
        cur != MoveType.walkBackward &&
        cur != MoveType.stand;
    if (busy) return;

    final selfMid = self.x + self.width / 2;
    final oppMid = opp.x + opp.width / 2;
    final distance = (selfMid - oppMid).abs();
    final inRange = distance <= opp.width * 1.1;
    final towardRight = oppMid > selfMid; // opponent is to our right

    // If opponent is attacking and we're close, sometimes block.
    final oppType = opp.currentMoveOrNull?.type;
    final oppAttacking = oppType != null &&
        const {
          MoveType.highKick,
          MoveType.lowKick,
          MoveType.highPunch,
          MoveType.lowPunch,
          MoveType.uppercut,
          MoveType.spinKick,
        }.contains(oppType);

    if (inRange) {
      if (oppAttacking && _rng.nextDouble() < 0.45) {
        _apply(MoveType.block);
        _decideCooldown = 250;
        return;
      }
      // Pick an attack.
      final roll = _rng.nextDouble();
      if (roll < 0.28) {
        _apply(MoveType.highPunch);
      } else if (roll < 0.5) {
        _apply(MoveType.highKick);
      } else if (roll < 0.68) {
        _apply(MoveType.lowKick);
      } else if (roll < 0.82) {
        _apply(MoveType.uppercut);
      } else if (roll < 0.92) {
        _apply(MoveType.lowPunch);
      } else {
        _apply(MoveType.spinKick);
      }
    } else {
      // Approach the player.
      if (towardRight) {
        _apply(self.orientation == Orientation.right ? MoveType.walk : MoveType.walkBackward);
      } else {
        _apply(self.orientation == Orientation.left ? MoveType.walk : MoveType.walkBackward);
      }
      _decideCooldown = 90; // step quickly while approaching
    }
  }

  void _apply(String move) {
    if (game.ended) return;
    self.setMove(move);
  }
}
