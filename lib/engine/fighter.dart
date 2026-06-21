import 'dart:math' as math;
import 'dart:ui' as ui;

import 'game.dart';
import 'move_type.dart';
import 'moves.dart';
import 'sprite_cache.dart';

const double kPlayerTop = 230;
const double kBlockDamage = 0.2;

/// A single fighter. Faithful port of mk.fighters.Fighter from mk.js, adapted
/// to a frame-driven update loop instead of per-move setInterval timers.
class Fighter {
  final String name;
  final SpriteCache cache;
  Game game;

  double life = 100;
  String orientation;

  // Visible hit-box dimensions (mk.js: _width / _height).
  double _width = 30;
  double _height = 60;

  bool locked = false;

  double x = 50;
  double y = kPlayerTop;

  late Map<String, Move> moves;
  Move? _currentMove;

  /// The sprite frame currently being displayed.
  ui.Image? state;

  Fighter({
    required this.name,
    required this.orientation,
    required this.cache,
    required this.game,
  }) {
    moves = buildMoves(this);
  }

  Move get currentMove => _currentMove!;
  Move? get currentMoveOrNull => _currentMove;

  // ---- dimensions -------------------------------------------------------

  /// Width of the current sprite (used for distance/collision math in mk.js).
  double get width => state != null ? state!.width.toDouble() : _width;
  double get visibleWidth => _width;
  double get visibleHeight => _height;

  void setHeight(double h) => _height = h;

  double get bottom {
    final h = (state?.height ?? _height).toDouble();
    return game.arenaHeight - (h + y);
  }

  // ---- state ------------------------------------------------------------

  void setStateFrame(String type, int index) {
    state = cache.frame(name, orientation, type, index);
  }

  /// In mk.js this redrew the canvas; here rendering is driven by the game
  /// loop's ticker, so this is a no-op kept for structural fidelity.
  void refresh() {}

  void lock() => locked = true;
  void unlock() => locked = false;

  bool get isJumping {
    final m = _currentMove?.type;
    return m == MoveType.jump ||
        m == MoveType.backwardJump ||
        m == MoveType.forwardJump ||
        m == MoveType.forwardJumpKick ||
        m == MoveType.backwardJumpKick ||
        m == MoveType.forwardJumpPunch ||
        m == MoveType.backwardJumpPunch;
  }

  void setX(double newX) {
    x = game.moveFighter(this, newX, y).dx;
  }

  void setY(double newY) => y = newY;

  void setLife(double l) => life = math.max(l, 0);

  // ---- combat -----------------------------------------------------------

  void attack(double damage) => game.fighterAttacked(this, damage);

  double endureAttack(double damage, String attackType) {
    if (currentMove.type == MoveType.block) {
      damage *= kBlockDamage;
    } else {
      unlock();
      if (currentMove.type == MoveType.squat) {
        setMove(MoveType.squatEndure);
      } else {
        if (attackType == MoveType.uppercut || attackType == MoveType.spinKick) {
          setMove(MoveType.knockDown);
        } else {
          setMove(MoveType.endure);
        }
      }
    }
    setLife(life - damage);
    if (life == 0) {
      game.fighterDead(this);
      unlock();
      setMove(MoveType.fall);
    }
    return life;
  }

  // ---- movement / move switching ---------------------------------------

  void setMove(String move, [int step = 0]) {
    final prev = _currentMove;

    final target = moves[move];
    if (target == null) {
      throw 'This fighter does not have the move - $move';
    }

    if (_currentMove != null && _currentMove!.type == move) return;

    if (move == MoveType.forwardJumpKick ||
        move == MoveType.backwardJumpKick ||
        move == MoveType.forwardJumpPunch ||
        move == MoveType.backwardJumpPunch) {
      if (prev != null && prev.currentStep >= prev.totalSteps / 2) {
        prev.stop();
        unlock();
        _currentMove = target;
        _currentMove!.totalSteps = prev.totalSteps - prev.currentStep;
      }
    }

    if (locked && move != MoveType.win) return;

    _currentMove?.stop();

    _currentMove = target;
    _currentMove!.go(step);
  }

  void update(double dtMs) => _currentMove?.update(dtMs);
}
