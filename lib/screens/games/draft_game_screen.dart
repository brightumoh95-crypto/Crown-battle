import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

class DraftGameScreen extends StatefulWidget {
  @override
  State<DraftGameScreen> createState() => _DraftGameScreenState();
}

class _DraftGameScreenState extends State<DraftGameScreen> {
  List<List<int>> board = List.generate(8, (_) => List.filled(8, 0));
  int? selectedRow;
  int? selectedCol;
  bool isPlayerTurn = true;
  bool isGameOver = false;
  bool mustContinueCapture = false;
  List<List<int>> captureChainPath = [];

  @override
  void initState() {
    super.initState();
    _initializeBoard();
  }

  void _initializeBoard() {
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 8; col++) {
        if ((row + col) % 2 == 1) {
          board[row][col] = 2;
        }
      }
    }
    
    for (int row = 5; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        if ((row + col) % 2 == 1) {
          board[row][col] = 1;
        }
      }
    }
  }

  void _selectPiece(int row, int col) {
    if (!isPlayerTurn || isGameOver) return;

    if (board[row][col] == 1 || board[row][col] == 3) {
      setState(() {
        selectedRow = row;
        selectedCol = col;
      });
    } else if (selectedRow != null && selectedCol != null) {
      if (_isValidMove(selectedRow!, selectedCol!, row, col)) {
        _movePiece(selectedRow!, selectedCol!, row, col);
      }
    }
  }

  bool _isValidMove(int fromRow, int fromCol, int toRow, int toCol) {
    if (board[toRow][toCol] != 0) return false;
    
    int rowDiff = (toRow - fromRow).abs();
    int colDiff = (toCol - fromCol).abs();
    
    if (mustContinueCapture) {
      if (rowDiff != 2 || colDiff != 2) return false;
      
      final captures = _getAvailableCaptures(fromRow, fromCol);
      return captures.any((c) => c['toRow'] == toRow && c['toCol'] == toCol);
    }
    
    if (_hasCapturesAvailable(fromRow, fromCol)) {
      return rowDiff == 2 && colDiff == 2;
    }
    
    if (board[fromRow][fromCol] == 1) {
      if (rowDiff == 1 && colDiff == 1 && toRow < fromRow) {
        return true;
      }
    }
    
    if (board[fromRow][fromCol] == 3 || board[fromRow][fromCol] == 4) {
      if (rowDiff == 1 && colDiff == 1) {
        return true;
      }
    }
    
    return false;
  }

  List<Map<String, dynamic>> _getAvailableCaptures(int row, int col) {
    List<Map<String, dynamic>> captures = [];
    final piece = board[row][col];
    
    final directions = [
      [-1, -1], [-1, 1], [1, -1], [1, 1]
    ];
    
    for (final dir in directions) {
      final jumpRow = row + dir[0];
      final jumpCol = col + dir[1];
      final landRow = row + dir[0] * 2;
      final landCol = col + dir[1] * 2;
      
      if (landRow < 0 || landRow >= 8 || landCol < 0 || landCol >= 8) continue;
      
      final jumpPiece = board[jumpRow][jumpCol];
      final isOpponent = (piece == 1 || piece == 3) ? (jumpPiece == 2 || jumpPiece == 4) : (jumpPiece == 1 || jumpPiece == 3);
      
      if (isOpponent && board[landRow][landCol] == 0) {
        if (piece == 1 && dir[0] > 0) continue;
        if (piece == 2 && dir[0] < 0) continue;
        
        captures.add({
          'fromRow': row,
          'fromCol': col,
          'toRow': landRow,
          'toCol': landCol,
          'capturedRow': jumpRow,
          'capturedCol': jumpCol,
        });
      }
    }
    
    return captures;
  }

  bool _hasCapturesAvailable(int row, int col) {
    return _getAvailableCaptures(row, col).isNotEmpty;
  }

  void _movePiece(int fromRow, int fromCol, int toRow, int toCol) {
    final rowDiff = (toRow - fromRow).abs();
    final colDiff = (toCol - fromCol).abs();
    final isCapture = rowDiff == 2 && colDiff == 2;
    
    if (isCapture) {
      final capturedRow = (fromRow + toRow) ~/ 2;
      final capturedCol = (fromCol + toCol) ~/ 2;
      
      setState(() {
        board[toRow][toCol] = board[fromRow][fromCol];
        board[fromRow][fromCol] = 0;
        board[capturedRow][capturedCol] = 0;
        
        captureChainPath.add([fromRow, fromCol, toRow, toCol, capturedRow, capturedCol]);
        
        if (toRow == 0 && board[toRow][toCol] == 1) {
          board[toRow][toCol] = 3;
        }
        
        if (_hasCapturesAvailable(toRow, toCol)) {
          mustContinueCapture = true;
          selectedRow = toRow;
          selectedCol = toCol;
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Continue capturing!'),
              backgroundColor: AppTheme.neonGold,
              duration: Duration(seconds: 1),
            ),
          );
        } else {
          mustContinueCapture = false;
          selectedRow = null;
          selectedCol = null;
          isPlayerTurn = false;
          _animateCaptureChain();
        }
      });
    } else {
      setState(() {
        board[toRow][toCol] = board[fromRow][fromCol];
        board[fromRow][fromCol] = 0;
        
        if (toRow == 0 && board[toRow][toCol] == 1) {
          board[toRow][toCol] = 3;
        }
        
        selectedRow = null;
        selectedCol = null;
        isPlayerTurn = false;
      });
    }

    _checkWin();

    if (!isGameOver && !mustContinueCapture) {
      Future.delayed(Duration(seconds: 1), () {
        _aiMove();
      });
    }
  }

  Future<void> _animateCaptureChain() async {
    for (int i = 0; i < captureChainPath.length; i++) {
      await Future.delayed(Duration(milliseconds: 300));
    }
    captureChainPath.clear();
  }

  void _aiMove() {
    if (isGameOver) return;

    List<Map<String, int>> validMoves = [];
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        if (board[row][col] == 2 || board[row][col] == 4) {
          for (int newRow = 0; newRow < 8; newRow++) {
            for (int newCol = 0; newCol < 8; newCol++) {
              if (_isValidAIMove(row, col, newRow, newCol)) {
                validMoves.add({
                  'fromRow': row,
                  'fromCol': col,
                  'toRow': newRow,
                  'toCol': newCol,
                });
              }
            }
          }
        }
      }
    }

    if (validMoves.isNotEmpty) {
      final move = validMoves[Random().nextInt(validMoves.length)];
      setState(() {
        board[move['toRow']!][move['toCol']!] = board[move['fromRow']!][move['fromCol']!];
        board[move['fromRow']!][move['fromCol']!] = 0;
        
        if (move['toRow']! == 7 && board[move['toRow']!][move['toCol']!] == 2) {
          board[move['toRow']!][move['toCol']!] = 4;
        }
        
        isPlayerTurn = true;
      });

      _checkWin();
    }
  }

  bool _isValidAIMove(int fromRow, int fromCol, int toRow, int toCol) {
    if (board[toRow][toCol] != 0) return false;
    
    int rowDiff = (toRow - fromRow).abs();
    int colDiff = (toCol - fromCol).abs();
    
    if (board[fromRow][fromCol] == 2) {
      if (rowDiff == 1 && colDiff == 1 && toRow > fromRow) {
        return true;
      }
    }
    
    if (board[fromRow][fromCol] == 4) {
      if (rowDiff == 1 && colDiff == 1) {
        return true;
      }
    }
    
    return false;
  }

  void _checkWin() {
    int playerPieces = 0;
    int aiPieces = 0;
    
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        if (board[row][col] == 1 || board[row][col] == 3) playerPieces++;
        if (board[row][col] == 2 || board[row][col] == 4) aiPieces++;
      }
    }

    if (playerPieces == 0 || aiPieces == 0) {
      setState(() {
        isGameOver = true;
      });

      bool won = aiPieces == 0;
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
            won ? 'You Win!' : 'AI Wins!',
            style: TextStyle(color: AppTheme.neonGold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                won ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                size: 80,
                color: won ? AppTheme.neonGold : Colors.grey,
              ),
              if (won) ...[
                SizedBox(height: 20),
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
                  board = List.generate(8, (_) => List.filled(8, 0));
                  isGameOver = false;
                  isPlayerTurn = true;
                  _initializeBoard();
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Draft (Checkers)'),
        backgroundColor: AppTheme.draftWood,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.draftWood,
              Color(0xFF2C1810),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(20),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.draftRed, Color(0xFFAA0F28)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: AppTheme.neonGold, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.draftRed.withValues(alpha: 0.5),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Text(
                    isPlayerTurn ? 'Your Turn' : 'AI Turn',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 8,
                        ),
                        itemCount: 64,
                        itemBuilder: (context, index) {
                          int row = index ~/ 8;
                          int col = index % 8;
                          bool isSelected = selectedRow == row && selectedCol == col;
                          
                          return GestureDetector(
                            onTap: () => _selectPiece(row, col),
                            child: Container(
                              decoration: BoxDecoration(
                                color: (row + col) % 2 == 0
                                    ? AppTheme.draftMaple
                                    : AppTheme.draftMahogany,
                                border: isSelected
                                    ? Border.all(color: AppTheme.neonGold, width: 4)
                                    : Border.all(color: AppTheme.draftWood, width: 0.5),
                                boxShadow: isSelected 
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.neonGold.withValues(alpha: 0.6),
                                          blurRadius: 10,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: _buildPiece(board[row][col]),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPiece(int piece) {
    if (piece == 0) return SizedBox();
    
    Color color;
    bool isKing = false;
    
    if (piece == 1) {
      color = Colors.white;
    } else if (piece == 2) {
      color = AppTheme.draftRed;
    } else if (piece == 3) {
      color = Colors.white;
      isKing = true;
    } else {
      color = AppTheme.draftRed;
      isKing = true;
    }
    
    return Container(
      margin: EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.7),
          ],
          center: Alignment.topLeft,
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: color == Colors.white ? Colors.grey.shade400 : Color(0xFF8B0000),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 6,
            offset: Offset(2, 2),
          ),
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: isKing
          ? Icon(Icons.emoji_events, color: AppTheme.neonGold, size: 20)
          : null,
    ).animate().scale();
  }
}
