import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

class LudoGameScreen extends StatefulWidget {
  @override
  State<LudoGameScreen> createState() => _LudoGameScreenState();
}

class _LudoGameScreenState extends State<LudoGameScreen> {
  final Random random = Random();
  int diceValue = 1;
  bool isRolling = false;
  List<int> playerPositions = [0, 0, 0, 0];
  List<int> aiPositions = [0, 0, 0, 0];
  bool isPlayerTurn = true;
  int? selectedPiece;
  int consecutiveSixes = 0;
  String selectedRuleSet = 'nigerian';

  void _rollDice() {
    if (isRolling) return;

    setState(() {
      isRolling = true;
    });

    int rolls = 10;
    _animateDiceRoll(rolls);
  }

  void _animateDiceRoll(int remaining) {
    if (remaining == 0) {
      setState(() {
        diceValue = random.nextInt(6) + 1;
        isRolling = false;
        
        if (selectedRuleSet == 'nigerian' && diceValue == 6) {
          consecutiveSixes++;
          if (consecutiveSixes >= 3) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Three 6\'s! Turn ended.'),
                backgroundColor: Colors.red,
              ),
            );
            consecutiveSixes = 0;
            isPlayerTurn = false;
            Future.delayed(Duration(seconds: 1), () => _aiTurn());
          }
        } else {
          consecutiveSixes = 0;
        }
      });
      return;
    }

    setState(() {
      diceValue = random.nextInt(6) + 1;
    });

    Future.delayed(Duration(milliseconds: 100), () {
      _animateDiceRoll(remaining - 1);
    });
  }

  void _movePiece(int pieceIndex) {
    if (selectedPiece == null || !isPlayerTurn) return;

    setState(() {
      playerPositions[pieceIndex] = min(playerPositions[pieceIndex] + diceValue, 56);
      selectedPiece = null;
      isPlayerTurn = false;
    });

    _checkWin();

    if (!isPlayerTurn) {
      Future.delayed(Duration(seconds: 1), () {
        _aiTurn();
      });
    }
  }

  void _aiTurn() {
    _rollDice();
    
    Future.delayed(Duration(seconds: 2), () {
      int pieceToMove = random.nextInt(4);
      setState(() {
        aiPositions[pieceToMove] = min(aiPositions[pieceToMove] + diceValue, 56);
        isPlayerTurn = true;
      });
      
      _checkWin();
    });
  }

  void _checkWin() {
    bool playerWon = playerPositions.every((pos) => pos == 56);
    bool aiWon = aiPositions.every((pos) => pos == 56);

    if (playerWon || aiWon) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.incrementSoloPlays();
      userProvider.updateGameStats(won: playerWon);
      
      if (playerWon) {
        userProvider.updateCrowns(120);
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.darkPurple,
          title: Text(
            playerWon ? 'You Win!' : 'AI Wins!',
            style: TextStyle(color: AppTheme.neonGold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                playerWon ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                size: 80,
                color: playerWon ? AppTheme.neonGold : Colors.grey,
              ),
              if (playerWon) ...[
                SizedBox(height: 20),
                Text(
                  'You earned 120 Crowns!',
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
                _resetGame();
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

  void _resetGame() {
    setState(() {
      playerPositions = [0, 0, 0, 0];
      aiPositions = [0, 0, 0, 0];
      diceValue = 1;
      isPlayerTurn = true;
      selectedPiece = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ludo'),
        backgroundColor: AppTheme.ludoCream,
        foregroundColor: AppTheme.draftWood,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.settings),
            onSelected: (value) {
              setState(() => selectedRuleSet = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'nigerian', child: Text('Nigerian Ludo')),
              PopupMenuItem(value: 'classic', child: Text('Classic Ludo')),
              PopupMenuItem(value: 'custom', child: Text('Custom Rules')),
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
              AppTheme.ludoCream,
              Color(0xFFE8D5C0),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.ludoRed, AppTheme.ludoBlue, AppTheme.ludoGreen, AppTheme.ludoYellow],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  isPlayerTurn ? 'Your Turn' : 'AI Turn',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),
              GestureDetector(
                onTap: isPlayerTurn ? _rollDice : null,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.black, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 12,
                        offset: Offset(4, 4),
                      ),
                      BoxShadow(
                        color: Colors.white70,
                        blurRadius: 8,
                        offset: Offset(-2, -2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      diceValue.toString(),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ).animate(key: ValueKey(diceValue)).scale().shake(),
              SizedBox(height: 50),
              _buildPlayerSection('Your Pieces', playerPositions, Colors.blue, true),
              SizedBox(height: 30),
              _buildPlayerSection('AI Pieces', aiPositions, Colors.red, false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerSection(String title, List<int> positions, Color color, bool isPlayer) {
    final displayColor = isPlayer ? AppTheme.ludoBlue : AppTheme.ludoRed;
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.draftWood,
          ),
        ),
        SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: GestureDetector(
                onTap: isPlayer && isPlayerTurn && !isRolling
                    ? () => _movePiece(index)
                    : null,
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            displayColor,
                            displayColor.withValues(alpha: 0.7),
                          ],
                          center: Alignment.topLeft,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: displayColor.withValues(alpha: 0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 6,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '${positions[index]}/56',
                      style: TextStyle(
                        color: AppTheme.draftWood,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ).animate().scale(),
            );
          }),
        ),
      ],
    );
  }
}
