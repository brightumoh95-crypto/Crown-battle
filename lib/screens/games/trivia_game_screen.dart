import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TriviaGameScreen extends StatefulWidget {
  @override
  State<TriviaGameScreen> createState() => _TriviaGameScreenState();
}

class _TriviaGameScreenState extends State<TriviaGameScreen> {
  int currentQuestionIndex = 0;
  int score = 0;
  bool answered = false;
  int? selectedAnswer;

  final List<Map<String, dynamic>> questions = [
    {
      'question': 'What is the capital of Nigeria?',
      'options': ['Lagos', 'Abuja', 'Port Harcourt', 'Kano'],
      'correct': 1,
    },
    {
      'question': 'Which planet is known as the Red Planet?',
      'options': ['Venus', 'Jupiter', 'Mars', 'Saturn'],
      'correct': 2,
    },
    {
      'question': 'What year did Nigeria gain independence?',
      'options': ['1958', '1960', '1962', '1963'],
      'correct': 1,
    },
    {
      'question': 'What is the largest ocean on Earth?',
      'options': ['Atlantic', 'Indian', 'Arctic', 'Pacific'],
      'correct': 3,
    },
    {
      'question': 'Who painted the Mona Lisa?',
      'options': ['Van Gogh', 'Leonardo da Vinci', 'Picasso', 'Michelangelo'],
      'correct': 1,
    },
  ];

  void _selectAnswer(int index) {
    if (answered) return;

    setState(() {
      selectedAnswer = index;
      answered = true;
      
      if (index == questions[currentQuestionIndex]['correct']) {
        score += 20;
      }
    });

    Future.delayed(Duration(seconds: 2), () {
      if (currentQuestionIndex < questions.length - 1) {
        setState(() {
          currentQuestionIndex++;
          answered = false;
          selectedAnswer = null;
        });
      } else {
        _endGame();
      }
    });
  }

  void _endGame() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.incrementSoloPlays();
    userProvider.updateGameStats(won: score >= 60);
    
    userProvider.updateCrowns(score);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: Text(
          'Game Over!',
          style: TextStyle(color: AppTheme.neonGold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              score >= 60 ? Icons.emoji_events : Icons.sentiment_dissatisfied,
              size: 80,
              color: score >= 60 ? AppTheme.neonGold : Colors.grey,
            ),
            SizedBox(height: 20),
            Text(
              'Your Score: $score/100',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'You earned $score Crowns!',
              style: TextStyle(
                fontSize: 18,
                color: AppTheme.neonGold,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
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
    final question = questions[currentQuestionIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Trivia Battle'),
        backgroundColor: AppTheme.triviaPurple,
        actions: [
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 20),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.triviaGold, Color(0xFFFFB700)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.triviaGold.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events, color: AppTheme.triviaPurple, size: 20),
                    SizedBox(width: 5),
                    Text(
                      '$score',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.triviaPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E27),
              Color(0xFF1A1F3A),
              Color(0xFF2E1065),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (currentQuestionIndex + 1) / questions.length,
                      backgroundColor: AppTheme.triviaDeepPurple,
                      valueColor: AlwaysStoppedAnimation(AppTheme.triviaGold),
                      minHeight: 12,
                    ),
                  ),
                ).animate().fadeIn(),
                SizedBox(height: 12),
                Text(
                  'Question ${currentQuestionIndex + 1}/${questions.length}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ).animate().fadeIn(delay: 100.ms),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white,
                        Color(0xFFFFFBF0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: Color(0xFFFFB700),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFFB700).withValues(alpha: 0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                      BoxShadow(
                        color: Color(0xFFFFB700).withValues(alpha: 0.3),
                        blurRadius: 50,
                        spreadRadius: 20,
                      ),
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Text(
                    question['question'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1F3A),
                      height: 1.3,
                    ),
                  ),
                ).animate().fadeIn(delay: 200.ms).scale(),
                SizedBox(height: 24),
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.5,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  children: List.generate(4, (index) {
                    final isCorrect = index == question['correct'];
                    final isSelected = selectedAnswer == index;
                    
                    Color cardColor;
                    Color borderColor;
                    if (answered) {
                      if (isSelected) {
                        cardColor = isCorrect ? Color(0xFF10B981) : Color(0xFFEF4444);
                        borderColor = isCorrect ? Color(0xFF059669) : Color(0xFFDC2626);
                      } else if (isCorrect) {
                        cardColor = Color(0xFF10B981);
                        borderColor = Color(0xFF059669);
                      } else {
                        cardColor = Color(0xFF1A1F3A);
                        borderColor = Colors.transparent;
                      }
                    } else {
                      cardColor = Color(0xFF1A1F3A);
                      borderColor = Color(0xFFFFB700).withValues(alpha: 0.3);
                    }
                    
                    return Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: borderColor,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: answered && (isSelected || isCorrect)
                                ? (isCorrect ? Color(0xFF10B981) : Color(0xFFEF4444)).withValues(alpha: 0.5)
                                : Color(0xFFFFB700).withValues(alpha: 0.2),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () => _selectAnswer(index),
                        borderRadius: BorderRadius.circular(15),
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: answered && isCorrect 
                                        ? [Color(0xFF10B981), Color(0xFF059669)]
                                        : answered && isSelected && !isCorrect
                                            ? [Color(0xFFEF4444), Color(0xFFDC2626)]
                                            : [Color(0xFFFFB700), Color(0xFFFF8C00)],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    String.fromCharCode(65 + index) + ':',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 6),
                              Expanded(
                                child: Text(
                                  question['options'][index],
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: answered && (isCorrect || isSelected) 
                                        ? Colors.white 
                                        : Colors.white70,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (answered && isCorrect)
                                Icon(Icons.check_circle, color: Colors.white, size: 20),
                              if (answered && isSelected && !isCorrect)
                                Icon(Icons.cancel, color: Colors.white, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ).animate(key: ValueKey('$currentQuestionIndex-$index'))
                      .fadeIn(delay: (300 + index * 100).ms)
                      .scale();
                  }),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildLifelineButton('50:50', Icons.exposure_zero),
                    _buildLifelineButton('📞', Icons.phone),
                    _buildLifelineButton('👥', Icons.people),
                  ],
                ).animate().fadeIn(delay: 600.ms),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildLifelineButton(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lifeline feature coming soon!'),
            duration: Duration(seconds: 2),
            backgroundColor: AppTheme.triviaGold,
          ),
        );
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2A2F47),
              Color(0xFF1A1F3A),
            ],
          ),
          shape: BoxShape.circle,
          border: Border.all(
            color: Color(0xFFFFB700),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFFFB700).withValues(alpha: 0.3),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (label != '📞' && label != '👥')
              Icon(icon, color: Color(0xFFFFB700), size: 20)
            else
              Text(label, style: TextStyle(fontSize: 20)),
            SizedBox(height: 2),
            Text(
              label == '📞' ? 'Phone' : label == '👥' ? 'Ask' : '50:50',
              style: TextStyle(
                fontSize: 9,
                color: Color(0xFFFFB700),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
