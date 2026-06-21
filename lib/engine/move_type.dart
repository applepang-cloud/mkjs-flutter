/// Move type identifiers. The string values double as the sprite folder names,
/// e.g. assets/images/fighters/<name>/<orientation>/<type>/<frame>.png
class MoveType {
  static const stand = 'stand';
  static const walk = 'walking';
  static const walkBackward = 'walking-backward';
  static const squat = 'squating';
  static const standUp = 'stand-up';
  static const highKick = 'high-kick';
  static const jump = 'jumping';
  static const forwardJump = 'forward-jump';
  static const backwardJump = 'backward-jump';
  static const lowKick = 'low-kick';
  static const lowPunch = 'low-punch';
  static const highPunch = 'high-punch';
  static const fall = 'fall';
  static const win = 'win';
  static const endure = 'endure';
  static const squatEndure = 'squat-endure';
  static const uppercut = 'uppercut';
  static const squatLowKick = 'squat-low-kick';
  static const squatHighKick = 'squat-high-kick';
  static const squatLowPunch = 'squat-low-punch';
  static const knockDown = 'knock-down';
  static const attractiveStandUp = 'attractive-stand-up';
  static const spinKick = 'spin-kick';
  static const block = 'blocking';
  static const forwardJumpKick = 'forward-jump-kick';
  static const backwardJumpKick = 'backward-jump-kick';
  static const backwardJumpPunch = 'backward-jump-punch';
  static const forwardJumpPunch = 'forward-jump-punch';

  /// Number of sprite frames to preload for each move type.
  /// Mirrors the `steps` / `totalSteps` values from mk.js so every required
  /// frame index exists for both fighters.
  static const Map<String, int> frameCount = {
    stand: 9,
    walk: 9,
    walkBackward: 9,
    squat: 3,
    standUp: 3,
    highKick: 7,
    jump: 6,
    forwardJump: 8,
    backwardJump: 8,
    lowKick: 6,
    lowPunch: 5,
    highPunch: 5,
    fall: 7,
    win: 10,
    endure: 3,
    squatEndure: 3,
    uppercut: 5,
    squatLowKick: 3,
    squatHighKick: 4,
    squatLowPunch: 3,
    knockDown: 10,
    attractiveStandUp: 4,
    spinKick: 8,
    block: 3,
    forwardJumpKick: 3,
    backwardJumpKick: 3,
    backwardJumpPunch: 3,
    forwardJumpPunch: 3,
  };
}

class Orientation {
  static const left = 'left';
  static const right = 'right';
}
