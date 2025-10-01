import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';

class TicTacToeGameScreen extends StatefulWidget {
  @override
  State<TicTacToeGameScreen> createState() => _TicTacToeGameScreenState();
}

class _TicTacToeGameScreenState extends State<TicTacToeGameScreen> {
  List<String> board = List.filled(9, '');
  bool isPlayerTurn = true;
  String? winner;
  bool isGameOver = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _makeMove(int index) {
    if (board[index].isEmpty && !isGameOver && isPlayerTurn) {
      setState(() {
        board[index] = 'X';
        isPlayerTurn = false;
      });
      
      _checkWinner();
      
      if (!isGameOver) {
        Future.delayed(Duration(milliseconds: 500), () {
          _aiMove();
        });
      }
    }
  }

  void _aiMove() {
    if (isGameOver) return;
    
    int? move = _findBestMove();
    
    if (move != null) {
      setState(() {
        board[move] = 'O';
        isPlayerTurn = true;
      });
      
      _checkWinner();
    }
  }

  int? _findBestMove() {
    for (int i = 0; i < 9; i++) {
      if (board[i].isEmpty) {
        board[i] = 'O';
        if (_checkWinnerForPlayer('O')) {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }
    
    for (int i = 0; i < 9; i++) {
      if (board[i].isEmpty) {
        board[i] = 'X';
        if (_checkWinnerForPlayer('X')) {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }
    
    List<int> emptySpots = [];
    for (int i = 0; i < 9; i++) {
      if (board[i].isEmpty) emptySpots.add(i);
    }
    
    if (emptySpots.isEmpty) return null;
    return emptySpots[(emptySpots.length * 0.5).toInt()];
  }

  bool _checkWinnerForPlayer(String player) {
    List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6],
    ];
    
    for (var pattern in winPatterns) {
      if (board[pattern[0]] == player &&
          board[pattern[1]] == player &&
          board[pattern[2]] == player) {
        return true;
      }
    }
    return false;
  }

  void _checkWinner() {
    if (_checkWinnerForPlayer('X')) {
      setState(() {
        winner = 'X';
        isGameOver = true;
      });
      _confettiController.play();
      _handleGameEnd(true);
    } else if (_checkWinnerForPlayer('O')) {
      setState(() {
        winner = 'O';
        isGameOver = true;
      });
      _handleGameEnd(false);
    } else if (!board.contains('')) {
      setState(() {
        winner = 'Draw';
        isGameOver = true;
      });
      _handleGameEnd(false);
    }
  }

  void _handleGameEnd(bool won) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.incrementSoloPlays();
    userProvider.updateGameStats(won: won);
    
    if (won) {
      userProvider.updateCrowns(50);
    }
  }

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      isPlayerTurn = true;
      winner = null;
      isGameOver = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tic Tac Toe'),
        backgroundColor: AppTheme.ticTacIndigo,
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.ticTacLavender,
                  AppTheme.ticTacSoftLavender,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isGameOver
                            ? (winner == 'X' 
                                ? [AppTheme.ticTacPink, Color(0xFFDB2777)]
                                : [AppTheme.ticTacBlue, Color(0xFF0891B2)])
                            : isPlayerTurn
                                ? [AppTheme.ticTacPink, Color(0xFFDB2777)]
                                : [AppTheme.ticTacBlue, Color(0xFF0891B2)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: isPlayerTurn 
                              ? AppTheme.ticTacPink.withValues(alpha: 0.5)
                              : AppTheme.ticTacBlue.withValues(alpha: 0.5),
                          blurRadius: 15,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Text(
                      isGameOver
                          ? winner == 'Draw'
                              ? 'It\'s a Draw!'
                              : winner == 'X'
                                  ? 'You Won! 🎉'
                                  : 'AI Won!'
                          : isPlayerTurn
                              ? 'Your Turn (X)'
                              : 'AI Thinking... (O)',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: 9,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => _makeMove(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppTheme.ticTacIndigo,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: board[index] == 'X'
                                        ? AppTheme.ticTacPink.withValues(alpha: 0.3)
                                        : board[index] == 'O'
                                            ? AppTheme.ticTacBlue.withValues(alpha: 0.3)
                                            : Colors.transparent,
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  board[index],
                                  style: TextStyle(
                                    fontSize: 56,
                                    fontWeight: FontWeight.w900,
                                    color: board[index] == 'X'
                                        ? AppTheme.ticTacPink
                                        : AppTheme.ticTacBlue,
                                    shadows: [
                                      Shadow(
                                        color: board[index] == 'X'
                                            ? AppTheme.ticTacPink.withValues(alpha: 0.5)
                                            : AppTheme.ticTacBlue.withValues(alpha: 0.5),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ).animate(key: ValueKey('$index-${board[index]}')).scale(),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  if (isGameOver)
                    ElevatedButton(
                      onPressed: _resetGame,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        backgroundColor: AppTheme.ticTacIndigo,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 8,
                        shadowColor: AppTheme.ticTacIndigo.withValues(alpha: 0.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.refresh, size: 24),
                          SizedBox(width: 10),
                          Text(
                            'Play Again',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ).animate().scale(),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: [
                AppTheme.ticTacPink,
                AppTheme.ticTacBlue,
                AppTheme.ticTacIndigo,
                AppTheme.neonGold,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
