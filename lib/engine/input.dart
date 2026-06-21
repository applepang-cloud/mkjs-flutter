import 'fighter.dart';
import 'move_type.dart';

/// Logical input buttons. The player presses any subset of these at once and
/// [resolveMove] converts the pressed set into a move, exactly like
/// mk.controllers.Basic._getMove in mk.js.
enum Btn { left, right, up, down, block, hp, lp, lk, hk }

/// Translates the currently-pressed buttons into the move a fighter should
/// perform. Returns null when no move change is implied.
String? resolveMove(Set<Btn> pressed, Fighter f) {
  final orient = f.orientation;
  final cur = f.currentMoveOrNull?.type;

  if (cur == MoveType.squat && !pressed.contains(Btn.down)) return MoveType.standUp;
  if (cur == MoveType.block && !pressed.contains(Btn.block)) return MoveType.stand;
  if (pressed.isEmpty) return MoveType.stand;

  if (pressed.contains(Btn.block)) return MoveType.block;

  if (pressed.contains(Btn.left)) {
    if (pressed.contains(Btn.up)) return MoveType.backwardJump;
    if (pressed.contains(Btn.hk) && orient == Orientation.left) return MoveType.spinKick;
    return MoveType.walkBackward;
  } else if (pressed.contains(Btn.right)) {
    if (pressed.contains(Btn.up)) return MoveType.forwardJump;
    if (pressed.contains(Btn.hk) && orient == Orientation.right) return MoveType.spinKick;
    return MoveType.walk;
  } else if (pressed.contains(Btn.down)) {
    if (pressed.contains(Btn.hp)) return MoveType.uppercut;
    if (pressed.contains(Btn.lk)) return MoveType.squatLowKick;
    if (pressed.contains(Btn.hk)) return MoveType.squatHighKick;
    if (pressed.contains(Btn.lp)) return MoveType.squatLowPunch;
    return MoveType.squat;
  } else if (pressed.contains(Btn.hk)) {
    if (cur == MoveType.forwardJump) return MoveType.forwardJumpKick;
    if (cur == MoveType.backwardJump) return MoveType.backwardJumpKick;
    return MoveType.highKick;
  } else if (pressed.contains(Btn.up)) {
    return MoveType.jump;
  } else if (pressed.contains(Btn.lk)) {
    if (cur == MoveType.forwardJump) return MoveType.forwardJumpKick;
    if (cur == MoveType.backwardJump) return MoveType.backwardJumpKick;
    return MoveType.lowKick;
  } else if (pressed.contains(Btn.lp)) {
    if (cur == MoveType.forwardJump) return MoveType.forwardJumpPunch;
    if (cur == MoveType.backwardJump) return MoveType.backwardJumpPunch;
    return MoveType.lowPunch;
  } else if (pressed.contains(Btn.hp)) {
    if (cur == MoveType.forwardJump) return MoveType.forwardJumpPunch;
    if (cur == MoveType.backwardJump) return MoveType.backwardJumpPunch;
    return MoveType.highPunch;
  }
  return null;
}
