import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../config/app_constants.dart';
import '../../providers/user_provider.dart';
import '../../services/auth_service.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  int? _hoveredCard;
  Timer? _hoverDebounceTimer;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _authService.currentUser;
    if (user != null) {
      await Provider.of<UserProvider>(context, listen: false).loadUserData(user.uid);
    } else {
      Provider.of<UserProvider>(context, listen: false).setDemoUser();
    }
  }

  @override
  void dispose() {
    _hoverDebounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A0E27),
              Color(0xFF1A1F3A),
              Color(0xFF2D1B4E),
            ],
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome,',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              user.username,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(Icons.person, color: AppTheme.neonGold, size: 32),
                          onPressed: () {
                            Navigator.pushNamed(context, AppRoutes.profile);
                          },
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms),
                    SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF9D4EDD).withOpacity(0.3),
                            Color(0xFF00D4FF).withOpacity(0.2),
                          ],
                        ),
                        border: Border.all(
                          color: AppTheme.neonGold.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonGold.withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          color: Colors.black.withOpacity(0.4),
                          padding: EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.neonGold.withOpacity(0.5),
                                          blurRadius: 15,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: Icon(Icons.emoji_events, color: Colors.black87, size: 36),
                                  ),
                                  SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your Crowns',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF00D4FF),
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        '${user.crowns}',
                                        style: TextStyle(
                                          fontSize: 42,
                                          fontWeight: FontWeight.bold,
                                          foreground: Paint()
                                            ..shader = LinearGradient(
                                              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                                            ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                                        ),
                                      ),
                                      Text(
                                        '≈ ${user.crowns}MB / ₦${user.crowns}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF10B981),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    child: Container(
                                      margin: EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: LinearGradient(
                                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0xFF10B981).withOpacity(0.4),
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.pushNamed(context, AppRoutes.shop);
                                        },
                                        icon: Icon(Icons.add_circle, color: Colors.white),
                                        label: Text('Buy Crowns', style: TextStyle(fontWeight: FontWeight.bold)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: Colors.white,
                                          shadowColor: Colors.transparent,
                                          padding: EdgeInsets.symmetric(vertical: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      margin: EdgeInsets.only(left: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: LinearGradient(
                                          colors: [Color(0xFF00D4FF), Color(0xFF0284C7)],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0xFF00D4FF).withOpacity(0.4),
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.pushNamed(context, AppRoutes.withdrawal);
                                        },
                                        icon: Icon(Icons.download, color: Colors.white),
                                        label: Text('Withdraw', style: TextStyle(fontWeight: FontWeight.bold)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: Colors.white,
                                          shadowColor: Colors.transparent,
                                          padding: EdgeInsets.symmetric(vertical: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 300.ms).scale(),
                    SizedBox(height: 20),
                    if (!user.isSubscribed)
                      Card(
                        color: AppTheme.royalPurple,
                        child: InkWell(
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.subscription);
                          },
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Icon(Icons.star, color: AppTheme.neonGold, size: 40),
                                SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Unlock PvP Mode!',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.neonGold,
                                        ),
                                      ),
                                      Text(
                                        'Subscribe for ₦${AppConstants.subscriptionPriceNaira}/month',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios, color: AppTheme.neonGold),
                              ],
                            ),
                          ),
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideX(),
                    SizedBox(height: 20),
                    Text(
                      'Choose Your Game',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.neonGold,
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                    SizedBox(height: 15),
                    GridView.count(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      childAspectRatio: 0.85,
                      children: [
                        _buildGameCard('Whot', Icons.style, AppRoutes.whotGame, 0, [Color(0xFF0B6623), Color(0xFF0D7B2A)]),
                        _buildGameCard('Ludo', Icons.casino, AppRoutes.ludoGame, 1, [Color(0xFFDC143C), Color(0xFF4169E1), Color(0xFF228B22), Color(0xFFFFD700)]),
                        _buildGameCard('Chess', Icons.grid_4x4, AppRoutes.chessGame, 2, [Color(0xFFB58863), Color(0xFF4A2511)]),
                        _buildGameCard('Draft', Icons.blur_circular, AppRoutes.draftGame, 3, [Color(0xFFDC143C), Color(0xFF1C1C1C)]),
                        _buildGameCard('Trivia', Icons.quiz, AppRoutes.triviaGame, 4, [Color(0xFF4C1D95), Color(0xFFFFD700)]),
                        _buildGameCard('Tic Tac Toe', Icons.grid_on, AppRoutes.ticTacToeGame, 5, [Color(0xFFEC4899), Color(0xFF06B6D4)]),
                      ],
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        await _authService.signOut();
                        if (mounted) {
                          Provider.of<UserProvider>(context, listen: false).clearUser();
                          Navigator.pushReplacementNamed(context, AppRoutes.login);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade900,
                      ),
                      child: Text('Logout'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard(String title, IconData icon, String route, int index, List<Color> colors) {
    return MouseRegion(
      onEnter: (_) {
        _hoverDebounceTimer?.cancel();
        _hoverDebounceTimer = Timer(Duration(milliseconds: 50), () {
          if (mounted) setState(() => _hoveredCard = index);
        });
      },
      onExit: (_) {
        _hoverDebounceTimer?.cancel();
        if (mounted) setState(() => _hoveredCard = null);
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..translate(0.0, _hoveredCard == index ? -6.0 : 0.0)
          ..scale(_hoveredCard == index ? 1.02 : 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.length > 2 ? [colors[0], colors[1]] : colors,
          ),
          boxShadow: [
            BoxShadow(
              color: colors[0].withOpacity(_hoveredCard == index ? 0.6 : 0.4),
              blurRadius: _hoveredCard == index ? 20 : 15,
              spreadRadius: _hoveredCard == index ? 4 : 2,
              offset: Offset(0, _hoveredCard == index ? 8 : 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.gameMenu, arguments: {
                'gameName': title,
                'gameRoute': route,
              });
            },
            child: Container(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 40, color: Colors.white),
                  ),
                  SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'PLAY NOW',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (600 + index * 100).ms).scale();
  }
}
