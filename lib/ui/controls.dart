import 'package:flutter/material.dart';

import '../engine/input.dart';

/// A press-and-hold button that reports down/up so multiple can be held at once.
class HoldButton extends StatefulWidget {
  final String label;
  final Color color;
  final double size;
  final VoidCallback onDown;
  final VoidCallback onUp;

  const HoldButton({
    super.key,
    required this.label,
    required this.onDown,
    required this.onUp,
    this.color = const Color(0xFF3A3A4A),
    this.size = 58,
  });

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> {
  bool _down = false;

  void _set(bool v) {
    if (v == _down) return;
    setState(() => _down = v);
    v ? widget.onDown() : widget.onUp();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: Container(
        width: widget.size,
        height: widget.size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _down ? widget.color.withValues(alpha: 1) : widget.color.withValues(alpha: 0.6),
          shape: BoxShape.circle,
          border: Border.all(
            color: _down ? Colors.amber : Colors.white24,
            width: _down ? 3 : 1.5,
          ),
        ),
        child: Text(
          widget.label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: widget.size * 0.28,
          ),
        ),
      ),
    );
  }
}

/// The full on-screen gamepad: a directional pad on the left and attack buttons
/// on the right. Updates the shared [pressed] set via [onChanged].
class TouchControls extends StatelessWidget {
  final void Function(Btn btn, bool down) onChanged;

  const TouchControls({super.key, required this.onChanged});

  Widget _btn(Btn b, String label,
      {Color color = const Color(0xFF3A3A4A), double size = 58}) {
    return HoldButton(
      label: label,
      color: color,
      size: size,
      onDown: () => onChanged(b, true),
      onUp: () => onChanged(b, false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Directional pad.
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _btn(Btn.up, '↑'),
              const SizedBox(height: 6),
              Row(
                children: [
                  _btn(Btn.left, '←'),
                  const SizedBox(width: 56),
                  _btn(Btn.right, '→'),
                ],
              ),
              const SizedBox(height: 6),
              _btn(Btn.down, '↓'),
            ],
          ),
          // Attack cluster.
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _btn(Btn.block, 'BLK',
                      color: const Color(0xFF2E5A8A), size: 50),
                  const SizedBox(width: 8),
                  _btn(Btn.hp, 'HP', color: const Color(0xFF8A2E4A)),
                  const SizedBox(width: 8),
                  _btn(Btn.hk, 'HK', color: const Color(0xFF8A6A2E)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _btn(Btn.lp, 'LP', color: const Color(0xFF6A2E8A)),
                  const SizedBox(width: 8),
                  _btn(Btn.lk, 'LK', color: const Color(0xFF2E8A6A)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
