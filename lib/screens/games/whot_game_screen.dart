import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

class WhotGameScreen extends StatefulWidget {
  @override
  State<WhotGameScreen> createState() => _WhotGameScreenState();
}

class _WhotGameScreenState extends State<WhotGameScreen> {
  List<Map<String, dynamic>> playerHand = [];
  List<Map<String, dynamic>> aiHand = [];
  Map<String, dynamic>? currentCard;
  List<Map<String, dynamic>> deck = [];
  bool isPlayerTurn = true;
  bool isGameOver = false;
  final Random random = Random();

  final List<String> shapes = ['Circle', 'Triangle', 'Square', 'Cross', 'Star'];
  final List<int> numbers = [1, 2, 3, 4, 5, 7, 8, 10, 11, 12, 13, 14];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    deck = [];
    for (var shape in shapes) {
      for (var number in numbers) {
        deck.add({'shape': shape, 'number': number});
      }
    }
    
    for (int i = 0; i < 4; i++) {
      deck.add({'shape': 'Whot', 'number': 20});
    }
    
    deck.shuffle(random);
    
    playerHand = deck.sublist(0, 6);
    aiHand = deck.sublist(6, 12);
    currentCard = deck[12];
    deck = deck.sublist(13);
    
    setState(() {});
  }

  bool _canPlayCard(Map<String, dynamic> card) {
    if (card['shape'] == 'Whot' || currentCard!['shape'] == 'Whot') return true;
    return card['shape'] == currentCard!['shape'] || card['number'] == currentCard!['number'];
  }

  void _playCard(Map<String, dynamic> card) {
    if (!_canPlayCard(card)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid move!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      currentCard = card;
      playerHand.remove(card);
      isPlayerTurn = false;
    });

    if (playerHand.isEmpty) {
      _endGame(true);
      return;
    }

    Future.delayed(Duration(seconds: 1), () {
      _aiTurn();
    });
  }

  void _aiTurn() {
    if (isGameOver) return;

    Map<String, dynamic>? playableCard;
    for (var card in aiHand) {
      if (_canPlayCard(card)) {
        playableCard = card;
        break;
      }
    }

    setState(() {
      if (playableCard != null) {
        currentCard = playableCard;
        aiHand.remove(playableCard);
      } else {
        if (deck.isNotEmpty) {
          aiHand.add(deck.removeAt(0));
        }
      }
      isPlayerTurn = true;
    });

    if (aiHand.isEmpty) {
      _endGame(false);
    }
  }

  void _drawCard() {
    if (deck.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deck is empty!')),
      );
      return;
    }

    setState(() {
      playerHand.add(deck.removeAt(0));
      isPlayerTurn = false;
    });

    Future.delayed(Duration(milliseconds: 500), () {
      _aiTurn();
    });
  }

  void _endGame(bool won) {
    setState(() {
      isGameOver = true;
    });

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.incrementSoloPlays();
    userProvider.updateGameStats(won: won);
    
    if (won) {
      userProvider.updateCrowns(80);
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
                'You earned 80 Crowns!',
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
              _initializeGame();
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
        title: Text('Whot (Nigerian Rules)'),
        backgroundColor: AppTheme.whotDarkGreen,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              AppTheme.whotGreen,
              AppTheme.whotDarkGreen,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.whotDarkGreen.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.neonGold, width: 2),
                      ),
                      child: Text(
                        'AI: ${aiHand.length} cards',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.whotDarkGreen.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.neonGold, width: 2),
                      ),
                      child: Text(
                        'Deck: ${deck.length}',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.neonGold, Color(0xFFFFB700)],
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.neonGold.withValues(alpha: 0.5),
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
                            color: AppTheme.whotDarkGreen,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      if (currentCard != null)
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.neonGold.withValues(alpha: 0.6),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: _buildCard(currentCard!, isPlayable: false)
                              .animate().scale(),
                        ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 180,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppTheme.whotDarkGreen.withValues(alpha: 0.5),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Your Hand',
                      style: TextStyle(
                        color: AppTheme.neonGold,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Expanded(
                      child: Row(
                        children: [
                          ...playerHand.map((card) => Padding(
                            padding: EdgeInsets.only(right: 5),
                            child: GestureDetector(
                              onTap: isPlayerTurn ? () => _playCard(card) : null,
                              child: _buildCard(card, isPlayable: _canPlayCard(card))
                                  .animate().scale(),
                            ),
                          )),
                          if (isPlayerTurn)
                            GestureDetector(
                              onTap: _drawCard,
                              child: Container(
                                width: 80,
                                height: 120,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppTheme.whotDarkGreen,
                                      AppTheme.whotGreen,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.neonGold, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black38,
                                      blurRadius: 8,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.add,
                                    size: 40,
                                    color: AppTheme.neonGold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> card, {required bool isPlayable}) {
    final colors = {
      'Circle': Color(0xFF00BFFF),
      'Triangle': Color(0xFFFF6B35),
      'Square': Color(0xFF7B2CBF),
      'Cross': Color(0xFFDC143C),
      'Star': Color(0xFFFFD700),
      'Whot': AppTheme.neonGold,
    };

    return Container(
      width: 80,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPlayable ? Color(0xFF10B981) : Colors.grey.shade400,
          width: isPlayable ? 4 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isPlayable 
                ? Color(0xFF10B981).withValues(alpha: 0.6)
                : Colors.black26,
            blurRadius: isPlayable ? 12 : 6,
            spreadRadius: isPlayable ? 2 : 0,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Container(
        margin: EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: card['shape'] == 'Whot'
              ? LinearGradient(
                  colors: [
                    Colors.red,
                    Colors.orange,
                    Colors.yellow,
                    Colors.green,
                    Colors.blue,
                    Colors.purple,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: card['shape'] == 'Whot' ? null : Colors.white,
        ),
        child: Stack(
          children: [
            CustomPaint(
              size: Size.infinite,
              painter: CardTexturePainter(),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildShapeSymbol(card['shape'], colors[card['shape']]!),
                SizedBox(height: 5),
                Text(
                  card['number'].toString(),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: card['shape'] == 'Whot' ? Colors.white : colors[card['shape']] ?? Colors.black,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 2,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 5),
                Transform.rotate(
                  angle: 3.14159,
                  child: _buildShapeSymbol(card['shape'], colors[card['shape']]!),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShapeSymbol(String shape, Color color) {
    return CustomPaint(
      size: Size(24, 24),
      painter: ShapeSymbolPainter(shape: shape, color: color),
    );
  }
}

class CardTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.05)
      ..strokeWidth = 1;
    
    for (double i = 0; i < size.width + size.height; i += 5) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(0, i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ShapeSymbolPainter extends CustomPainter {
  final String shape;
  final Color color;

  ShapeSymbolPainter({required this.shape, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.width / 2);
    final radius = size.width / 2;

    switch (shape) {
      case 'Circle':
        canvas.drawCircle(center, radius, paint);
        break;
      case 'Triangle':
        final path = Path()
          ..moveTo(center.dx, radius * 0.3)
          ..lineTo(radius * 0.3, radius * 1.7)
          ..lineTo(radius * 1.7, radius * 1.7)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case 'Square':
        canvas.drawRect(
          Rect.fromCenter(center: center, width: radius * 1.6, height: radius * 1.6),
          paint,
        );
        break;
      case 'Cross':
        paint.strokeWidth = radius * 0.4;
        paint.style = PaintingStyle.stroke;
        canvas.drawLine(Offset(radius * 0.5, radius * 0.5), Offset(radius * 1.5, radius * 1.5), paint);
        canvas.drawLine(Offset(radius * 1.5, radius * 0.5), Offset(radius * 0.5, radius * 1.5), paint);
        break;
      case 'Star':
        final path = Path();
        for (int i = 0; i < 5; i++) {
          final angle = (i * 4 * 3.14159 / 5) - 3.14159 / 2;
          final x = center.dx + radius * (i % 2 == 0 ? 1 : 0.5) * cos(angle);
          final y = center.dy + radius * (i % 2 == 0 ? 1 : 0.5) * sin(angle);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant ShapeSymbolPainter oldDelegate) =>
      shape != oldDelegate.shape || color != oldDelegate.color;
}
