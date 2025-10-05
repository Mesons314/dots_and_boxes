import 'dart:math';

enum Player { human, bot, none }

class EdgeMove {
  final bool isHorizontal;
  final int r;
  final int c;
  EdgeMove(this.isHorizontal, this.r, this.c);

  @override
  String toString() => '${isHorizontal ? 'H' : 'V'}($r,$c)';
}

class GameState {
  final int nDots;
  late final List<List<bool>> h;
  late final List<List<bool>> v;
  late final List<List<Player>> boxes;
  final Map<Player, int> scores;
  final bool lastMoveGavePoint;

  GameState({required this.nDots})
      : scores = {Player.human: 0, Player.bot: 0},
        lastMoveGavePoint = false {
    h = List.generate(nDots, (_) => List.generate(nDots - 1, (_) => false));
    v = List.generate(nDots - 1, (_) => List.generate(nDots, (_) => false));
    boxes = List.generate(nDots - 1, (_) => List.generate(nDots - 1, (_) => Player.none));
  }

  GameState._internal({
    required this.nDots,
    required this.h,
    required this.v,
    required this.boxes,
    required this.scores,
    required this.lastMoveGavePoint,
  });

  List<EdgeMove> legalMoves() {
    final moves = <EdgeMove>[];
    for (int r = 0; r < nDots; r++) {
      for (int c = 0; c < nDots - 1; c++) {
        if (!h[r][c]) moves.add(EdgeMove(true, r, c));
      }
    }
    for (int r = 0; r < nDots - 1; r++) {
      for (int c = 0; c < nDots; c++) {
        if (!v[r][c]) moves.add(EdgeMove(false, r, c));
      }
    }
    return moves;
  }

  bool get isGameOver => legalMoves().isEmpty;

  bool isLegalMove(EdgeMove m) {
    return m.isHorizontal ? !h[m.r][m.c] : !v[m.r][m.c];
  }

  GameState applyMove(EdgeMove m, Player player) {
    final newH = List.generate(nDots, (i) => List<bool>.from(h[i]));
    final newV = List.generate(nDots - 1, (i) => List<bool>.from(v[i]));
    final newBoxes = List.generate(nDots - 1, (i) => List<Player>.from(boxes[i]));
    final newScores = Map<Player, int>.from(scores);
    bool gavePoint = false;

    if (m.isHorizontal) newH[m.r][m.c] = true;
    else newV[m.r][m.c] = true;

    List<Point<int>> affected = [];
    if (m.isHorizontal) {
      if (m.r - 1 >= 0) affected.add(Point(m.r - 1, m.c));
      if (m.r < nDots - 1) affected.add(Point(m.r, m.c));
    } else {
      if (m.c - 1 >= 0) affected.add(Point(m.r, m.c - 1));
      if (m.c < nDots - 1) affected.add(Point(m.r, m.c));
    }

    for (final p in affected) {
      final r = p.x, c = p.y;
      if (newBoxes[r][c] == Player.none) {
        final top = newH[r][c];
        final bottom = newH[r + 1][c];
        final left = newV[r][c];
        final right = newV[r][c + 1];
        if (top && bottom && left && right) {
          newBoxes[r][c] = player;
          newScores[player] = (newScores[player] ?? 0) + 1;
          gavePoint = true;
        }
      }
    }

    return GameState._internal(
      nDots: nDots,
      h: newH,
      v: newV,
      boxes: newBoxes,
      scores: newScores,
      lastMoveGavePoint: gavePoint,
    );
  }
}
