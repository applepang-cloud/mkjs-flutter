import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'fighter.dart';
import 'move_type.dart';
import 'sprite_cache.dart';

typedef AttackCallback = void Function(
    Fighter attacker, Fighter opponent, double damageDealt);
typedef GameEndCallback = void Function(Fighter loser);

/// The match controller. Combines mk.controllers.Base and mk.arenas.Arena from
/// mk.js: owns the two fighters, resolves collisions, distance and damage.
class Game {
  final double arenaWidth;
  final double arenaHeight;
  final int arenaId;
  final SpriteCache cache;

  late final List<Fighter> fighters;
  final Map<String, Fighter> _opponents = {};

  AttackCallback? onAttack;
  GameEndCallback? onGameEnd;
  bool ended = false;

  Game({
    required this.cache,
    required List<String> fighterNames,
    this.arenaWidth = 600,
    this.arenaHeight = 400,
    this.arenaId = 1,
  }) {
    fighters = [];
    for (var i = 0; i < fighterNames.length; i++) {
      final orient = i == 0 ? Orientation.left : Orientation.right;
      fighters.add(Fighter(
        name: fighterNames[i].toLowerCase(),
        orientation: orient,
        cache: cache,
        game: this,
      ));
    }
    _opponents[fighters[0].name] = fighters[1];
    _opponents[fighters[1].name] = fighters[0];
  }

  Fighter getOpponent(Fighter f) => _opponents[f.name]!;

  /// Places fighters into their starting positions and idle stance.
  void start() {
    for (final f in fighters) {
      f.setMove(MoveType.stand);
    }
    fighters[0].x = 50;
    fighters[1].setX(470);
  }

  void update(double dtMs) {
    for (final f in List<Fighter>.from(fighters)) {
      f.update(dtMs);
    }
  }

  // ---- combat -----------------------------------------------------------

  void fighterAttacked(Fighter fighter, double damage) {
    final opponent = getOpponent(fighter);
    final before = opponent.life;
    if (_requiredDistance(fighter, opponent) &&
        _attackCompatible(fighter.currentMove.type, opponent.currentMove.type)) {
      opponent.endureAttack(damage, fighter.currentMove.type);
      onAttack?.call(fighter, opponent, before - opponent.life);
    }
  }

  bool _attackCompatible(String attack, String opponentStand) {
    if (opponentStand == MoveType.squat) {
      if (attack != MoveType.lowPunch && attack != MoveType.lowKick) return false;
    }
    return true;
  }

  bool _requiredDistance(Fighter attacker, Fighter opponent) {
    final fMiddle = attacker.x + attacker.width / 2;
    final oMiddle = opponent.x + opponent.width / 2;
    final distance = (fMiddle - oMiddle).abs();
    final type = attacker.currentMove.type;
    final width = opponent.width;
    if (distance <= width) return true;
    if (type == MoveType.uppercut && distance <= width * 1.2) return true;
    if ((type == MoveType.backwardJumpKick ||
            type == MoveType.forwardJumpKick ||
            type == MoveType.forwardJumpPunch ||
            type == MoveType.backwardJumpPunch) &&
        distance <= width * 1.5) {
      return true;
    }
    return false;
  }

  void fighterDead(Fighter fighter) {
    final opponent = getOpponent(fighter);
    opponent.currentMove.stop();
    opponent.setMove(MoveType.win);
    ended = true;
    onGameEnd?.call(fighter);
  }

  // ---- positioning (mk.arenas.Arena) -----------------------------------

  Offset moveFighter(Fighter fighter, double newX, double newY) {
    final opponent = getOpponent(fighter);
    final opX = opponent.x;
    final opY = opponent.y;
    var pos = Offset(newX, newY);
    final isOver = pos.dy + fighter.visibleHeight <= opY;

    if (pos.dx <= 0) pos = Offset(0, pos.dy);
    if (pos.dx >= arenaWidth - fighter.visibleWidth) {
      pos = Offset(arenaWidth - fighter.visibleWidth, pos.dy);
    }

    if (!isOver) {
      if (fighter.orientation == Orientation.left) {
        if (pos.dx + fighter.visibleWidth > opX) {
          pos = _synchronizeFighters(pos, fighter, opponent);
        }
      } else {
        if (pos.dx < opX + opponent.visibleWidth) {
          pos = _synchronizeFighters(pos, fighter, opponent);
        }
      }
    }

    _setFightersOrientation(fighter, opponent);
    return pos;
  }

  Offset _synchronizeFighters(Offset pos, Fighter fighter, Fighter opponent) {
    if (fighter.currentMove.type == MoveType.forwardJump ||
        fighter.currentMove.type == MoveType.backwardJump) {
      return Offset(fighter.x, pos.dy);
    }
    double px = pos.dx;
    if (fighter.orientation == Orientation.left) {
      final diff = math.min(
        arenaWidth - (opponent.x + opponent.visibleWidth + fighter.visibleWidth),
        pos.dx - fighter.x,
      );
      px = fighter.x + diff;
      if (diff > 0) opponent.x = opponent.x + diff;
    } else {
      final diff = math.min(opponent.x, fighter.x - pos.dx);
      if (diff > 0) {
        px = fighter.x - diff;
        opponent.x = opponent.x - diff;
        if (opponent.x + opponent.width > px) {
          px = opponent.x + opponent.visibleWidth;
        }
      } else {
        px = fighter.x;
        if (opponent.x + opponent.width > px) {
          px = opponent.x + opponent.visibleWidth;
        }
      }
    }
    return Offset(px, pos.dy);
  }

  void _setFightersOrientation(Fighter f1, Fighter f2) {
    if (f1.x < f2.x) {
      f1.orientation = Orientation.left;
      f2.orientation = Orientation.right;
    } else {
      f1.orientation = Orientation.right;
      f2.orientation = Orientation.left;
    }
  }
}
