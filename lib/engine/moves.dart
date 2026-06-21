import 'fighter.dart';
import 'move_type.dart';

/// Base class for all moves. Each move owns an animation made of sprite frames
/// that advance every [stepDuration] ms. Ported from mk.moves.Move (mk.js),
/// driven by [update] ticks rather than setInterval.
abstract class Move {
  final Fighter owner;
  final String type;
  final int stepDuration;

  int totalSteps = 1;
  int currentStep = 0;
  bool running = false;
  double _accumMs = 0;

  Move(this.owner, this.type, [this.stepDuration = 80]);

  // Hooks (overridable).
  void beforeGo() {}
  void beforeStop() {}
  void action() {}

  /// Advance [currentStep] for the next tick. Defines the looping behaviour.
  void moveNextStep();

  void go([int step = 0]) {
    beforeGo();
    currentStep = step;
    running = true;
    _accumMs = 0;
    _nextStep();
  }

  void _nextStep() {
    owner.setStateFrame(type, currentStep);
    action();
    owner.refresh();
    moveNextStep();
  }

  void update(double dtMs) {
    if (!running) return;
    _accumMs += dtMs;
    var guard = 0;
    while (running && _accumMs >= stepDuration && guard < 16) {
      _accumMs -= stepDuration;
      _nextStep();
      guard++;
    }
  }

  void stop() {
    beforeStop();
    running = false;
  }

  /// Keeps the fighter's feet anchored as frame heights change.
  void keepDistance() {
    final currentBottom = owner.bottom;
    if (currentBottom > _bottom) {
      owner.setY(owner.y + currentBottom - _bottom);
    }
    if (currentBottom < _bottom) {
      owner.setY(owner.y - (_bottom - currentBottom));
    }
  }

  double _bottom = 0;
}

/// Loops forever: step = (step + 1) % totalSteps.
abstract class CycleMove extends Move {
  CycleMove(super.owner, super.type, int steps, [super.duration = 80]) {
    totalSteps = steps;
  }

  @override
  void moveNextStep() {
    currentStep = (currentStep + 1) % totalSteps;
  }
}

/// Plays once and holds on the last frame.
abstract class FiniteMove extends Move {
  FiniteMove(super.owner, super.type, [super.duration]);

  @override
  void moveNextStep() {
    if (currentStep >= totalSteps - 1) {
      currentStep = totalSteps - 1;
    } else {
      currentStep += 1;
    }
  }

  @override
  void beforeGo() {
    _bottom = owner.bottom;
    owner.lock();
  }

  @override
  void beforeStop() {
    owner.unlock();
  }
}

// ---------------------------------------------------------------------------
// Idle / locomotion
// ---------------------------------------------------------------------------

class Stand extends CycleMove {
  Stand(Fighter owner) : super(owner, MoveType.stand, 9);
  @override
  void beforeGo() {
    owner.setY(kPlayerTop);
  }
}

class Walk extends CycleMove {
  Walk(Fighter owner) : super(owner, MoveType.walk, 9);
  @override
  void action() {
    owner.setX(owner.x + 10);
    owner.setY(kPlayerTop);
  }
}

class WalkBack extends CycleMove {
  WalkBack(Fighter owner) : super(owner, MoveType.walkBackward, 9);
  @override
  void action() {
    owner.setX(owner.x - 10);
    owner.setY(kPlayerTop);
  }
}

class Fall extends FiniteMove {
  Fall(Fighter owner) : super(owner, MoveType.fall, 100) {
    totalSteps = 7;
  }
  @override
  void action() => keepDistance();
}

class Win extends FiniteMove {
  Win(Fighter owner) : super(owner, MoveType.win, 100) {
    totalSteps = 10;
  }
  @override
  void action() => keepDistance();
  @override
  void beforeGo() {
    owner.lock();
    owner.setY(kPlayerTop);
    _bottom = owner.bottom;
  }
}

class Squat extends FiniteMove {
  Squat(Fighter owner) : super(owner, MoveType.squat, 40) {
    totalSteps = 3;
  }
  @override
  void action() {
    keepDistance();
    if (currentStep == 2) stop();
  }
}

class Block extends FiniteMove {
  Block(Fighter owner) : super(owner, MoveType.block, 40) {
    totalSteps = 3;
  }
  @override
  void action() {
    keepDistance();
    if (currentStep == 2) stop();
  }
}

class StandUp extends FiniteMove {
  StandUp(Fighter owner) : super(owner, MoveType.standUp, 100) {
    totalSteps = 3;
  }
  @override
  void action() {
    if (currentStep == 2) {
      stop();
      owner.setMove(MoveType.stand);
      owner.setY(kPlayerTop);
    }
    keepDistance();
  }
}

class AttractiveStandUp extends FiniteMove {
  AttractiveStandUp(Fighter owner)
      : super(owner, MoveType.attractiveStandUp, 100) {
    totalSteps = 4;
  }
  @override
  void action() {
    if (currentStep == totalSteps - 1) {
      stop();
      owner.setMove(MoveType.stand);
    } else {
      keepDistance();
    }
  }
  @override
  void beforeStop() {
    owner.unlock();
    owner.setY(kPlayerTop);
  }
}

// ---------------------------------------------------------------------------
// Reactions (non-locking timing -> plays each tick regardless of duration)
// ---------------------------------------------------------------------------

class Endure extends Move {
  Endure(Fighter owner) : super(owner, MoveType.endure) {
    totalSteps = 3;
  }
  @override
  void action() {
    if (currentStep == totalSteps - 1) {
      stop();
      owner.setMove(MoveType.stand);
    }
  }
  @override
  void beforeGo() => owner.lock();
  @override
  void beforeStop() => owner.unlock();
  @override
  void moveNextStep() => currentStep += 1;
}

class KnockDown extends Move {
  KnockDown(Fighter owner) : super(owner, MoveType.knockDown, 80) {
    totalSteps = 10;
  }
  @override
  void action() {
    if (currentStep == totalSteps - 1) {
      stop();
      owner.setMove(MoveType.attractiveStandUp);
    } else {
      var dx = 25.0;
      if (owner.orientation == Orientation.left) dx = -dx;
      owner.setY(owner.y + 10);
      owner.setX(owner.x + dx);
    }
  }
  @override
  void beforeGo() => owner.lock();
  @override
  void beforeStop() => owner.unlock();
  @override
  void moveNextStep() => currentStep += 1;
}

class SquatEndure extends Move {
  bool _bottomSet = false;
  SquatEndure(Fighter owner) : super(owner, MoveType.squatEndure) {
    totalSteps = 3;
  }
  @override
  void action() {
    if (currentStep == totalSteps - 1) {
      stop();
      owner.setMove(MoveType.squat);
    }
    keepDistance();
  }
  @override
  void beforeGo() {
    owner.lock();
    if (!_bottomSet) {
      _bottom = owner.bottom;
      _bottomSet = true;
    }
  }
  @override
  void beforeStop() => owner.unlock();
  @override
  void moveNextStep() => currentStep += 1;
}

// ---------------------------------------------------------------------------
// Jumps
// ---------------------------------------------------------------------------

class Jump extends Move {
  bool _moveBack = false;
  Jump(Fighter owner) : super(owner, MoveType.jump, 60) {
    totalSteps = 6;
  }
  @override
  void moveNextStep() {
    if (!_moveBack) currentStep += 1;
    if (_moveBack) {
      currentStep -= 1;
      if (currentStep <= 0) {
        stop();
        owner.setMove(MoveType.stand);
      }
    }
    if (currentStep >= totalSteps) {
      _moveBack = true;
      currentStep -= 1;
    }
  }

  @override
  void action() {
    if (!_moveBack) {
      if (currentStep == 0) {
        owner.setY(owner.y + 20);
      } else {
        owner.setY(owner.y - 20);
      }
    } else {
      if (currentStep == totalSteps - 1) {
        owner.setY(owner.y - 20);
      } else {
        owner.setY(owner.y + 25);
      }
    }
  }

  @override
  void beforeStop() => owner.unlock();
  @override
  void beforeGo() {
    _moveBack = false;
    owner.lock();
  }
}

class ForwardJump extends Move {
  late double _ownerHeight;
  ForwardJump(Fighter owner) : super(owner, MoveType.forwardJump, 80) {
    totalSteps = 8;
    _ownerHeight = owner.visibleHeight;
  }
  @override
  void beforeStop() {
    owner.unlock();
    owner.setHeight(_ownerHeight);
  }
  @override
  void beforeGo() {
    owner.lock();
    owner.setHeight(_ownerHeight / 2);
  }
  @override
  void moveNextStep() {
    currentStep += 1;
    if (currentStep >= totalSteps) {
      stop();
      owner.setMove(MoveType.stand);
    }
  }
  @override
  void action() {
    if (currentStep > (totalSteps - 1) / 2) {
      owner.setY(owner.y + 26);
      owner.setX(owner.x + 23);
    } else {
      owner.setY(owner.y - 26);
      owner.setX(owner.x + 23);
    }
  }
}

class BackwardJump extends Move {
  late double _ownerHeight;
  BackwardJump(Fighter owner) : super(owner, MoveType.backwardJump, 80) {
    totalSteps = 8;
    _ownerHeight = owner.visibleHeight;
  }
  @override
  void beforeStop() {
    owner.unlock();
    owner.setHeight(_ownerHeight);
  }
  @override
  void beforeGo() {
    owner.lock();
    owner.setHeight(_ownerHeight / 2);
  }
  @override
  void moveNextStep() {
    currentStep += 1;
    if (currentStep >= totalSteps) {
      stop();
      owner.setMove(MoveType.stand);
    }
  }
  @override
  void action() {
    if (currentStep > (totalSteps - 1) / 2) {
      owner.setY(owner.y + 26);
      owner.setX(owner.x - 23);
    } else {
      owner.setY(owner.y - 26);
      owner.setX(owner.x - 23);
    }
  }
}

// ---------------------------------------------------------------------------
// Standard attacks
// ---------------------------------------------------------------------------

class Attack extends Move {
  final double damage;
  bool moveBack = false;
  bool hitPassed = false;
  bool dontReturn = false;
  final String returnStand;
  final int returnStandStep;

  Attack(
    Fighter owner,
    String type, {
    required int steps,
    required this.damage,
    int duration = 40,
    this.returnStand = MoveType.stand,
    this.returnStandStep = 0,
  }) : super(owner, type, duration) {
    totalSteps = steps;
  }

  @override
  void moveNextStep() {
    if (!moveBack) currentStep += 1;
    if (moveBack) {
      currentStep -= 1;
      if (currentStep <= 0) {
        stop();
        owner.setMove(returnStand, returnStandStep);
      }
    }
    if (currentStep >= totalSteps) {
      if (dontReturn) {
        stop();
        owner.setMove(returnStand);
      } else {
        moveBack = true;
        currentStep -= 1;
      }
    }
  }

  @override
  void action() {
    keepDistance();
    if (!hitPassed && currentStep == (totalSteps / 2).round()) {
      owner.attack(damage);
      hitPassed = true;
    }
  }

  @override
  void beforeStop() => owner.unlock();

  @override
  void beforeGo() {
    moveBack = false;
    hitPassed = false;
    owner.lock();
    _bottom = owner.bottom;
  }
}

class Uppercut extends Attack {
  Uppercut(Fighter owner)
      : super(owner, MoveType.uppercut,
            steps: 5, damage: 13, duration: 60);
  @override
  void beforeStop() {
    owner.unlock();
    keepDistance();
  }
}

class SpinKick extends Attack {
  SpinKick(Fighter owner)
      : super(owner, MoveType.spinKick,
            steps: 8, damage: 13, duration: 60) {
    dontReturn = true;
  }
}

/// Jump attacks (forward/backward kick & punch). Ported from mk.moves.JumpAttack.
class JumpAttack extends Attack {
  final double offsetX;
  final double offsetY;
  int totalPics = 2;
  int counter = 0;

  JumpAttack(
    Fighter owner,
    String type, {
    required double damage,
    required bool isForward,
  }) : offsetX = isForward ? 23 : -23,
       offsetY = 26,
       super(owner, type, steps: 3, damage: damage, duration: 80);

  @override
  void moveNextStep() {
    currentStep += 1;
    counter += 1;
    if (totalPics <= currentStep) currentStep = totalPics;
    if (counter >= totalSteps) {
      if (owner.currentMove.type != MoveType.win) {
        stop();
        owner.setMove(MoveType.stand);
        owner.setY(kPlayerTop);
      }
    }
  }

  @override
  void action() {
    if (!hitPassed && currentStep == totalPics) {
      owner.attack(damage);
      hitPassed = true;
    }
    owner.setY(owner.y + offsetY);
    owner.setX(owner.x + offsetX);
  }

  @override
  void beforeGo() {
    hitPassed = false;
    counter = 0;
    owner.lock();
  }
}

// ---------------------------------------------------------------------------
// Move registry
// ---------------------------------------------------------------------------

Map<String, Move> buildMoves(Fighter f) {
  return {
    MoveType.stand: Stand(f),
    MoveType.walk: Walk(f),
    MoveType.walkBackward: WalkBack(f),
    MoveType.squat: Squat(f),
    MoveType.block: Block(f),
    MoveType.standUp: StandUp(f),
    MoveType.attractiveStandUp: AttractiveStandUp(f),
    MoveType.highKick: Attack(f, MoveType.highKick, steps: 7, damage: 10),
    MoveType.lowKick: Attack(f, MoveType.lowKick, steps: 6, damage: 6),
    MoveType.spinKick: SpinKick(f),
    MoveType.lowPunch: Attack(f, MoveType.lowPunch, steps: 5, damage: 5),
    MoveType.highPunch: Attack(f, MoveType.highPunch, steps: 5, damage: 8),
    MoveType.uppercut: Uppercut(f),
    MoveType.squatLowKick: Attack(f, MoveType.squatLowKick,
        steps: 3, damage: 4, duration: 70, returnStand: MoveType.squat, returnStandStep: 2),
    MoveType.squatHighKick: Attack(f, MoveType.squatHighKick,
        steps: 4, damage: 6, duration: 70, returnStand: MoveType.squat, returnStandStep: 2),
    MoveType.squatLowPunch: Attack(f, MoveType.squatLowPunch,
        steps: 3, damage: 4, duration: 70, returnStand: MoveType.squat, returnStandStep: 2),
    MoveType.fall: Fall(f),
    MoveType.knockDown: KnockDown(f),
    MoveType.win: Win(f),
    MoveType.jump: Jump(f),
    MoveType.forwardJumpKick: JumpAttack(f, MoveType.forwardJumpKick, damage: 10, isForward: true),
    MoveType.backwardJumpKick: JumpAttack(f, MoveType.backwardJumpKick, damage: 10, isForward: false),
    MoveType.forwardJumpPunch: JumpAttack(f, MoveType.forwardJumpPunch, damage: 9, isForward: true),
    MoveType.backwardJumpPunch: JumpAttack(f, MoveType.backwardJumpPunch, damage: 9, isForward: false),
    MoveType.endure: Endure(f),
    MoveType.squatEndure: SquatEndure(f),
    MoveType.forwardJump: ForwardJump(f),
    MoveType.backwardJump: BackwardJump(f),
  };
}
