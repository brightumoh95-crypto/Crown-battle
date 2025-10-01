import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_chess_board/flutter_chess_board.dart' hide Color;
import 'package:chess/chess.dart' as chess_logic;
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

class ChessGameScreen extends StatefulWidget {
  @override
  State<ChessGameScreen> createState() => _ChessGameScreenState();
}

class _ChessGameScreenState extends State<ChessGameScreen> {
  ChessBoardController controller = ChessBoardController();
  chess_logic.Chess game = chess_logic.Chess();
  bool isGameOver = false;
  bool isAIThinking = false;
  String aiDifficulty = 'medium';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _checkGameStatus() {
    if (controller.isCheckMate()) {
      setState(() {
        isGameOver = true;
      });
      _handleGameEnd(true);
    } else if (controller.isDraw()) {
      setState(() {
        isGameOver = true;
      });
      _handleGameEnd(false);
    } else if (!isGameOver) {
      Future.delayed(Duration(milliseconds: 500), () {
        _makeAIMove();
      });
    }
  }

  Future<void> _makeAIMove() async {
    if (isGameOver || isAIThinking) return;
    
    setState(() {
      isAIThinking = true;
    });

    await Future.delayed(Duration(milliseconds: 500 + Random().nextInt(1500)));

    game.load(controller.game.fen);
    final movesList = game.moves().cast<String>();
    
    if (movesList.isEmpty) {
      setState(() {
        isAIThinking = false;
      });
      return;
    }

    String selectedMove;
    switch (aiDifficulty) {
      case 'easy':
        selectedMove = movesList[Random().nextInt(movesList.length)];
        break;
      case 'medium':
        selectedMove = _getGoodMove(movesList);
        break;
      case 'hard':
        selectedMove = _getBestMoveString(movesList);
        break;
      default:
        selectedMove = movesList[Random().nextInt(movesList.length)];
    }

    game.move(selectedMove);
    controller.loadFen(game.fen);
    
    setState(() {
      isAIThinking = false;
    });

    Future.delayed(Duration(milliseconds: 100), () {
      _checkGameStatus();
    });
  }

  String _getGoodMove(List<String> moves) {
    final capturePattern = RegExp(r'x');
    final captureMoves = moves.where((m) => m.contains(capturePattern)).toList();
    
    if (captureMoves.isNotEmpty) {
      return captureMoves[Random().nextInt(captureMoves.length)];
    }
    
    return moves[Random().nextInt(moves.length)];
  }

  String _getBestMoveString(List<String> moves) {
    String bestMove = moves[0];
    double bestScore = -999999;
    
    for (final moveStr in moves) {
      double score = 0;
      
      if (moveStr.contains('x')) {
        score += 5.0;
      }
      
      if (moveStr.contains('+')) {
        score += 3.0;
      }
      
      final centerSquares = ['e4', 'e5', 'd4', 'd5', 'e3', 'e6', 'd3', 'd6'];
      for (final square in centerSquares) {
        if (moveStr.contains(square)) {
          score += 0.5;
          break;
        }
      }
      
      score += Random().nextDouble() * 0.3;
      
      if (score > bestScore) {
        bestScore = score;
        bestMove = moveStr;
      }
    }
    
    return bestMove;
  }

  void _handleGameEnd(bool won) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.incrementSoloPlays();
    userProvider.updateGameStats(won: won);
    
    if (won) {
      userProvider.updateCrowns(100);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: Text(
          won ? 'Checkmate!' : 'Draw',
          style: TextStyle(color: AppTheme.neonGold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              won ? Icons.emoji_events : Icons.handshake,
              size: 80,
              color: won ? AppTheme.neonGold : Colors.grey,
            ),
            SizedBox(height: 20),
            Text(
              won ? 'You won!' : 'Game ended in a draw',
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            if (won) ...[
              SizedBox(height: 10),
              Text(
                'You earned 100 Crowns!',
                style: TextStyle(
                  fontSize: 18,
                  color: AppTheme.neonGold,
                ),
              ),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                controller = ChessBoardController();
                game = chess_logic.Chess();
                isGameOver = false;
                isAIThinking = false;
              });
            },
            child: Text('Play Again'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Back to Menu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chess vs AI'),
        backgroundColor: AppTheme.chessFrame,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.settings),
            onSelected: (value) {
              setState(() => aiDifficulty = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'easy', child: Text('Easy AI')),
              PopupMenuItem(value: 'medium', child: Text('Medium AI')),
              PopupMenuItem(value: 'hard', child: Text('Hard AI')),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.chessFrame,
              Color(0xFF2A1508),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: ChessBoard(
                    controller: controller,
                    boardColor: BoardColor.brown,
                    boardOrientation: PlayerColor.white,
                    onMove: () {
                      Future.delayed(Duration(milliseconds: 100), () {
                        _checkGameStatus();
                      });
                    },
                  ),
                ).animate().fadeIn().scale(),
              ),
              if (isAIThinking)
                Container(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonGold),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'AI is thinking...',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.neonGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
