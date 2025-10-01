import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GameMenuScreen extends StatelessWidget {
  Map<String, List<Color>> _getGameColors(String gameName) {
    switch (gameName.toLowerCase()) {
      case 'whot':
        return {
          'gradient': [AppTheme.whotGreen, AppTheme.whotDarkGreen],
          'accent': [AppTheme.neonGold],
        };
      case 'ludo':
        return {
          'gradient': [AppTheme.ludoCream, Color(0xFFE8D5C0)],
          'accent': [AppTheme.ludoRed, AppTheme.ludoBlue, AppTheme.ludoGreen, AppTheme.ludoYellow],
        };
      case 'chess':
        return {
          'gradient': [AppTheme.chessFrame, Color(0xFF2A1508)],
          'accent': [AppTheme.chessLight],
        };
      case 'draft':
        return {
          'gradient': [AppTheme.draftWood, Color(0xFF2C1810)],
          'accent': [AppTheme.draftRed],
        };
      case 'trivia':
        return {
          'gradient': [AppTheme.triviaDeepPurple, AppTheme.triviaPurple],
          'accent': [AppTheme.triviaGold],
        };
      case 'tic tac toe':
        return {
          'gradient': [AppTheme.ticTacLavender, AppTheme.ticTacSoftLavender],
          'accent': [AppTheme.ticTacPink, AppTheme.ticTacBlue],
        };
      default:
        return {
          'gradient': [AppTheme.deepPurple, AppTheme.darkPurple],
          'accent': [AppTheme.neonGold],
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final gameName = args['gameName'] as String;
    final gameRoute = args['gameRoute'] as String;
    final gameColors = _getGameColors(gameName);

    return Scaffold(
      appBar: AppBar(
        title: Text(gameName),
        backgroundColor: gameColors['gradient']![1],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gameColors['gradient']!,
          ),
        ),
        child: SafeArea(
          child: Consumer<UserProvider>(
            builder: (context, userProvider, child) {
              final user = userProvider.currentUser;
              
              if (user == null) {
                return Center(child: CircularProgressIndicator());
              }

              return SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gameColors['accent']!.length > 1
                              ? gameColors['accent']!
                              : [gameColors['accent']![0], gameColors['accent']![0]],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: gameColors['accent']![0].withValues(alpha: 0.5),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Text(
                        'Select Game Mode',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: gameName.toLowerCase() == 'ludo' || gameName.toLowerCase() == 'tic tac toe'
                              ? AppTheme.draftWood
                              : Colors.white,
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    SizedBox(height: 30),
                    _buildModeCard(
                      context,
                      'Solo Mode',
                      'Play against AI',
                      Icons.person,
                      () {
                        Navigator.pushNamed(context, gameRoute, arguments: {
                          'mode': 'solo',
                          'gameName': gameName,
                        });
                      },
                      subtitle: user.soloPlaysToday < 7 
                          ? '${7 - user.soloPlaysToday} free plays remaining today'
                          : 'Daily limit reached',
                      enabled: user.soloPlaysToday < 7,
                      delay: 300,
                    ),
                    SizedBox(height: 15),
                    _buildModeCard(
                      context,
                      '1v1 PvP',
                      'Battle against real players',
                      Icons.people,
                      user.isSubscribed
                          ? () {
                              Navigator.pushNamed(context, gameRoute, arguments: {
                                'mode': 'pvp',
                                'gameName': gameName,
                              });
                            }
                          : null,
                      subtitle: user.isSubscribed 
                          ? 'Stake Crowns to win big!'
                          : 'Subscription required',
                      enabled: user.isSubscribed,
                      delay: 400,
                    ),
                    SizedBox(height: 15),
                    _buildModeCard(
                      context,
                      'Tournaments',
                      'Compete in tournaments',
                      Icons.emoji_events,
                      user.isSubscribed
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Tournament feature coming soon!')),
                              );
                            }
                          : null,
                      subtitle: user.isSubscribed 
                          ? 'Win massive prizes!'
                          : 'Subscription required',
                      enabled: user.isSubscribed,
                      delay: 500,
                    ),
                    SizedBox(height: 15),
                    _buildModeCard(
                      context,
                      'Friendly Match',
                      'Play with friends',
                      Icons.favorite,
                      user.isSubscribed
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Friendly match feature coming soon!')),
                              );
                            }
                          : null,
                      subtitle: user.isSubscribed 
                          ? 'Invite friends to play'
                          : 'Subscription required',
                      enabled: user.isSubscribed,
                      delay: 600,
                    ),
                    if (!user.isSubscribed) ...[
                      SizedBox(height: 30),
                      Card(
                        color: AppTheme.royalPurple,
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(Icons.lock, color: AppTheme.neonGold, size: 50),
                              SizedBox(height: 15),
                              Text(
                                'Unlock All Modes',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.neonGold,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Subscribe for ₦1,000/month to access PvP, Tournaments, and more!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 15),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/subscription');
                                },
                                child: Text('Subscribe Now'),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 700.ms).scale(),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    VoidCallback? onTap, {
    String? subtitle,
    bool enabled = true,
    int delay = 0,
  }) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final gameName = args['gameName'] as String;
    final gameColors = _getGameColors(gameName);
    
    return Card(
      color: enabled 
          ? (gameName.toLowerCase() == 'ludo' || gameName.toLowerCase() == 'tic tac toe'
              ? Colors.white.withValues(alpha: 0.95)
              : Colors.black.withValues(alpha: 0.3))
          : Colors.black.withValues(alpha: 0.2),
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: enabled
                        ? gameColors['accent']!
                        : [Colors.grey.shade400, Colors.grey.shade500],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: enabled
                      ? [
                          BoxShadow(
                            color: gameColors['accent']![0].withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  color: enabled 
                      ? (gameName.toLowerCase() == 'ludo' || gameName.toLowerCase() == 'tic tac toe'
                          ? AppTheme.draftWood
                          : Colors.white)
                      : Colors.white60,
                  size: 40,
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: enabled 
                            ? (gameName.toLowerCase() == 'ludo' || gameName.toLowerCase() == 'tic tac toe'
                                ? AppTheme.draftWood
                                : Colors.white)
                            : Colors.grey.shade400,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: enabled 
                            ? (gameName.toLowerCase() == 'ludo' || gameName.toLowerCase() == 'tic tac toe'
                                ? Colors.grey.shade700
                                : Colors.white70)
                            : Colors.grey.shade500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: enabled 
                              ? gameColors['accent']![0]
                              : Colors.grey.shade400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: enabled 
                    ? gameColors['accent']![0]
                    : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: delay.ms).slideX();
  }
}
