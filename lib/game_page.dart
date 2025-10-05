import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'game_logic.dart';
import 'ai_bot.dart';
import 'board_painter.dart';

class GamePage extends StatefulWidget {
  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final int nDots = 4;
  late GameState state;
  bool botThinking = false;
  Player currentPlayer = Player.human; // track current player

  @override
  void initState() {
    super.initState();
    state = GameState(nDots: nDots);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showFirstPlayerDialog();
    });
  }

  Future<void> _showFirstPlayerDialog() async {
    final choice = await showDialog<Player>(
      context: context,
      barrierDismissible: false, // force selection
      builder: (context) {
        return AlertDialog(
          title: Text('Who plays first?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(Player.human),
              child: Text('You'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(Player.bot),
              child: Text('Bot'),
            ),
          ],
        );
      },
    );

    if (choice != null) {
      setState(() {
        currentPlayer = choice;
      });

      if (currentPlayer == Player.bot) {
        _botTurn();
      }
    }
  }

  // modify _performHumanMove to consider currentPlayer
  Future<void> _performHumanMove(EdgeMove m) async {
    if (botThinking || currentPlayer != Player.human) return;
    if (!state.isLegalMove(m)) return;
    setState(() {
      state = state.applyMove(m, Player.human);
    });
    if (state.isGameOver) {
      await _showWinnerDialog();
      return;
    }

    if (!state.lastMoveGavePoint) {
      setState(() => currentPlayer = Player.bot);
      await Future.delayed(Duration(milliseconds: 300));
      _botTurn();
    }
  }

  Future<void> _botTurn() async {
    if (currentPlayer != Player.bot) return;
    setState(() => botThinking = true);
    final Bot bot = Bot();
    EdgeMove best = await bot.findBestMove(state);
    await Future.delayed(Duration(milliseconds: 400));
    setState(() {
      state = state.applyMove(best, Player.bot);
      botThinking = false;
    });
    if (state.isGameOver) {
      await _showWinnerDialog();
      return;
    }


    if (state.lastMoveGavePoint) {
      await Future.delayed(Duration(milliseconds: 300));
      _botTurn();
    } else {
      setState(() => currentPlayer = Player.human);
    }
  }

  void _reset() {
    setState(() {
      state = GameState(nDots: nDots);
      botThinking = false;
      currentPlayer = Player.human;
      _showFirstPlayerDialog();
    });
  }
  Future<void> _showWinnerDialog() async {
    String message;
    if (state.scores[Player.human]! > state.scores[Player.bot]!) {
      message = 'You won!';
    } else if (state.scores[Player.human]! < state.scores[Player.bot]!) {
      message = 'Bot won!';
    } else {
      message = 'It\'s a draw!';
    }

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Game Over'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _reset();
            },
            child: Text('Play Again'),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dots & Boxes - Play vs Bot'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = min(constraints.maxWidth, constraints.maxHeight);
                  return Center(
                    child: GestureDetector(
                      onTapUp: (details) {
                        final RenderBox box = context.findRenderObject() as RenderBox;
                        final local = box.globalToLocal(details.globalPosition);
                        final tap = local - Offset((constraints.maxWidth - size) / 2, (constraints.maxHeight - size) / 2);
                        final move = PainterUtils.hitTestEdge(tap, size, state.nDots);
                        if (move != null) _performHumanMove(move);
                      },
                      child: Container(
                        width: size,
                        height: size,
                        color: Colors.white,
                        child: CustomPaint(
                          painter: BoardPainter(state: state, showCoords: false),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('You: ${state.scores[Player.human]}', style: TextStyle(fontSize: 18)),
                if (botThinking)
                  Row(children: [CircularProgressIndicator(strokeWidth: 2), SizedBox(width:8), Text('Bot thinking...')])
                else
                  Text('Bot: ${state.scores[Player.bot]}', style: TextStyle(fontSize: 18)),
                ElevatedButton(onPressed: _reset, child: Text('Restart')),
              ],
            ),
            SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
