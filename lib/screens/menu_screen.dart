import 'package:flutter/material.dart';

import 'game_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const fighters = ['subzero', 'kano'];
  int _player = 0;
  int _arena = 1;

  @override
  Widget build(BuildContext context) {
    final opponent = _player == 0 ? 1 : 0;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A12),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'MK.JS',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                  ),
                ),
                const Text(
                  'FLUTTER EDITION',
                  style: TextStyle(
                    color: Colors.white54,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 32),
                const Text('CHOOSE YOUR FIGHTER',
                    style: TextStyle(color: Colors.white70, letterSpacing: 3)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < fighters.length; i++)
                      _FighterCard(
                        name: fighters[i],
                        selected: _player == i,
                        onTap: () => setState(() => _player = i),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('ARENA',
                    style: TextStyle(color: Colors.white70, letterSpacing: 3)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var a = 0; a < 2; a++)
                      _ArenaChip(
                        id: a,
                        label: a == 0 ? 'THE TOWER' : 'THRONE ROOM',
                        selected: _arena == a,
                        onTap: () => setState(() => _arena = a),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  'You: ${fighters[_player].toUpperCase()}   vs   '
                  'CPU: ${fighters[opponent].toUpperCase()}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 48, vertical: 16),
                    textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => GameScreen(
                        player: fighters[_player],
                        opponent: fighters[opponent],
                        arenaId: _arena,
                      ),
                    ));
                  },
                  child: const Text('FIGHT'),
                ),
                const SizedBox(height: 28),
                const _Controls(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FighterCard extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _FighterCard(
      {required this.name, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 150,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF15151F),
          border: Border.all(
            color: selected ? Colors.amber : Colors.white24,
            width: selected ? 3 : 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  'assets/images/fighters/$name/right/stand/0.png',
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
            Text(
              name.toUpperCase(),
              style: TextStyle(
                color: selected ? Colors.amber : Colors.white70,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _ArenaChip extends StatelessWidget {
  final int id;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ArenaChip(
      {required this.id,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.amber : const Color(0xFF15151F),
          border: Border.all(color: Colors.white24),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white70,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF15151F),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('KEYBOARD',
              style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
          SizedBox(height: 8),
          Text(
            '← → move   ↑ jump   ↓ crouch   Shift block\n'
            'A high punch   S low punch   D low kick   F high kick\n'
            'Down+A uppercut   →+F / ←+F spin kick   jump + attack = air attack',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
          SizedBox(height: 8),
          Text('On touch devices, use the on-screen pad.',
              style: TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }
}
