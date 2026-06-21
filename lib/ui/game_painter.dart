import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../engine/game.dart';

/// Renders the arena background and both fighter sprites at the original
/// mk.js logical resolution (600x400). The parent scales this to fit.
class GamePainter extends CustomPainter {
  final Game game;
  final Listenable repaint;

  GamePainter(this.game, this.repaint) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.none;

    // Arena, scaled to fill the logical canvas.
    final arena = game.cache.arena(game.arenaId);
    if (arena != null) {
      canvas.drawImageRect(
        arena,
        Rect.fromLTWH(0, 0, arena.width.toDouble(), arena.height.toDouble()),
        Rect.fromLTWH(0, 0, game.arenaWidth, game.arenaHeight),
        paint,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, game.arenaWidth, game.arenaHeight),
        Paint()..color = const Color(0xFF101018),
      );
    }

    // Fighters drawn at native sprite size.
    for (final f in game.fighters) {
      final ui.Image? img = f.state;
      if (img == null) continue;
      canvas.drawImage(img, Offset(f.x, f.y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => false;
}
