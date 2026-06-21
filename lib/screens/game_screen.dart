import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../engine/ai.dart';
import '../engine/game.dart';
import '../engine/input.dart';
import '../engine/sprite_cache.dart';
import '../ui/controls.dart';
import '../ui/game_painter.dart';

class GameScreen extends StatefulWidget {
  final String player;
  final String opponent;
  final int arenaId;

  const GameScreen({
    super.key,
    required this.player,
    required this.opponent,
    required this.arenaId,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final SpriteCache _cache = SpriteCache();
  Game? _game;
  AiController? _ai;
  Ticker? _ticker;
  Duration _last = Duration.zero;

  final ValueNotifier<int> _tick = ValueNotifier(0);
  final Set<Btn> _pressed = {};
  final FocusNode _focus = FocusNode();

  bool _loading = true;
  String? _winnerText;

  static final Map<LogicalKeyboardKey, Btn> _keyMap = {
    LogicalKeyboardKey.arrowRight: Btn.right,
    LogicalKeyboardKey.arrowLeft: Btn.left,
    LogicalKeyboardKey.arrowUp: Btn.up,
    LogicalKeyboardKey.arrowDown: Btn.down,
    LogicalKeyboardKey.shiftLeft: Btn.block,
    LogicalKeyboardKey.shiftRight: Btn.block,
    LogicalKeyboardKey.keyA: Btn.hp,
    LogicalKeyboardKey.keyS: Btn.lp,
    LogicalKeyboardKey.keyD: Btn.lk,
    LogicalKeyboardKey.keyF: Btn.hk,
  };

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await _cache.loadAll([widget.player, widget.opponent]);
    final game = Game(
      cache: _cache,
      fighterNames: [widget.player, widget.opponent],
      arenaId: widget.arenaId,
    );
    game.onGameEnd = (loser) {
      final winner =
          loser.name == game.fighters[0].name ? widget.opponent : widget.player;
      setState(() => _winnerText = '${winner.toUpperCase()} WINS');
    };
    game.start();
    _game = game;
    _ai = AiController(game, game.fighters[1], seed: 7);

    _ticker = createTicker(_onTick)..start();
    setState(() => _loading = false);
    _focus.requestFocus();
  }

  void _onTick(Duration elapsed) {
    final game = _game;
    if (game == null) return;
    var dtMs = (elapsed - _last).inMicroseconds / 1000.0;
    _last = elapsed;
    if (dtMs <= 0) return;
    if (dtMs > 64) dtMs = 64; // clamp after stalls
    _ai?.update(dtMs);
    game.update(dtMs);
    _tick.value++;
  }

  void _setBtn(Btn b, bool down) {
    final changed = down ? _pressed.add(b) : _pressed.remove(b);
    if (changed) _applyPlayerMove();
  }

  void _applyPlayerMove() {
    final game = _game;
    if (game == null || game.ended) return;
    final move = resolveMove(_pressed, game.fighters[0]);
    if (move != null) game.fighters[0].setMove(move);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    final b = _keyMap[e.logicalKey];
    if (b == null) return KeyEventResult.ignored;
    if (e is KeyDownEvent) {
      _setBtn(b, true);
      return KeyEventResult.handled;
    } else if (e is KeyUpEvent) {
      _setBtn(b, false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _restart() {
    final game = _game;
    if (game == null) return;
    setState(() {
      _winnerText = null;
      _pressed.clear();
    });
    game.ended = false;
    for (final f in game.fighters) {
      f.life = 100;
      f.unlock();
    }
    game.start();
    _ai = AiController(game, game.fighters[1], seed: DateTime.now().millisecond);
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _tick.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _game == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.amber),
              SizedBox(height: 16),
              Text('LOADING...',
                  style: TextStyle(color: Colors.amber, letterSpacing: 4)),
            ],
          ),
        ),
      );
    }

    final game = _game!;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: SafeArea(
          child: Column(
            children: [
              _Hud(game: game, tick: _tick, names: [widget.player, widget.opponent]),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: game.arenaWidth / game.arenaHeight,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: GamePainter(game, _tick),
                          ),
                        ),
                        if (_winnerText != null) _winOverlay(),
                      ],
                    ),
                  ),
                ),
              ),
              TouchControls(onChanged: _setBtn),
            ],
          ),
        ),
      ),
    );
  }

  Widget _winOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _winnerText!,
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _restart,
                  child: const Text('REMATCH'),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('MENU'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  final Game game;
  final ValueNotifier<int> tick;
  final List<String> names;

  const _Hud({required this.game, required this.tick, required this.names});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: AnimatedBuilder(
        animation: tick,
        builder: (_, __) {
          return Row(
            children: [
              Expanded(
                  child: _LifeBar(
                      name: names[0],
                      life: game.fighters[0].life,
                      alignEnd: false)),
              const SizedBox(width: 16),
              Expanded(
                  child: _LifeBar(
                      name: names[1],
                      life: game.fighters[1].life,
                      alignEnd: true)),
            ],
          );
        },
      ),
    );
  }
}

class _LifeBar extends StatelessWidget {
  final String name;
  final double life;
  final bool alignEnd;

  const _LifeBar(
      {required this.name, required this.life, required this.alignEnd});

  @override
  Widget build(BuildContext context) {
    final frac = (life / 100).clamp(0.0, 1.0);
    final color = Color.lerp(Colors.red, Colors.yellow, frac)!;
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          name.toUpperCase(),
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 2),
        ),
        const SizedBox(height: 4),
        Container(
          height: 18,
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white70, width: 2),
          ),
          child: Align(
            alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: frac == 0 ? 0.0001 : frac,
              child: Container(color: color),
            ),
          ),
        ),
      ],
    );
  }
}
