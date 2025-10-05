import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

import 'game_logic.dart';

class Bot {
  final int maxDepth;
  Bot({this.maxDepth = 6});

  Future<EdgeMove> findBestMove(GameState state) async {
    return compute(_computeBestMove, state);
  }

  EdgeMove _computeBestMove(GameState state) {
    final moves = state.legalMoves();
    if (moves.isEmpty) throw Exception('No moves available');
    EdgeMove bestMove = moves[0];
    int bestVal = -1 << 30;
    for (final m in moves) {
      final next = state.applyMove(m, Player.bot);
      int val;
      if (next.lastMoveGavePoint) {
        val = _minimax(next, maxDepth - 1, true, -1 << 30, 1 << 30);
      } else {
        val = _minimax(next, maxDepth - 1, false, -1 << 30, 1 << 30);
      }
      if (val > bestVal) {
        bestVal = val;
        bestMove = m;
      }
    }
    return bestMove;
  }

  int _minimax(GameState state, int depth, bool maximizingPlayer, int alpha, int beta) {
    if (depth <= 0 || state.isGameOver) return _evaluate(state);

    final moves = state.legalMoves();
    if (maximizingPlayer) {
      int value = -1 << 30;
      for (final m in moves) {
        final next = state.applyMove(m, Player.bot);
        int childVal;
        if (next.lastMoveGavePoint) {
          childVal = _minimax(next, depth - 1, true, alpha, beta);
        } else {
          childVal = _minimax(next, depth - 1, false, alpha, beta);
        }
        value = max(value, childVal);
        alpha = max(alpha, value);
        if (alpha >= beta) break;
      }
      return value;
    } else {
      int value = 1 << 30;
      for (final m in moves) {
        final next = state.applyMove(m, Player.human);
        int childVal;
        if (next.lastMoveGavePoint) {
          childVal = _minimax(next, depth - 1, false, alpha, beta);
        } else {
          childVal = _minimax(next, depth - 1, true, alpha, beta);
        }
        value = min(value, childVal);
        beta = min(beta, value);
        if (alpha >= beta) break;
      }
      return value;
    }
  }

  int _evaluate(GameState s) {
    int scoreDiff = (s.scores[Player.bot] ?? 0) - (s.scores[Player.human] ?? 0);
    int potential = 0;
    for (int r = 0; r < s.nDots - 1; r++) {
      for (int c = 0; c < s.nDots - 1; c++) {
        if (s.boxes[r][c] == Player.none) {
          int sides = 0;
          if (s.h[r][c]) sides++;
          if (s.h[r + 1][c]) sides++;
          if (s.v[r][c]) sides++;
          if (s.v[r][c + 1]) sides++;
          if (sides == 3) potential -= 5;
          if (sides == 2) potential += 1;
        }
      }
    }
    return scoreDiff * 100 + potential;
  }
}
