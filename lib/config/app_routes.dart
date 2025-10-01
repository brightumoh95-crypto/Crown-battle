import 'package:flutter/material.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String subscription = '/subscription';
  static const String gameMenu = '/game-menu';
  static const String profile = '/profile';
  static const String shop = '/shop';
  static const String withdrawal = '/withdrawal';
  static const String tournaments = '/tournaments';
  static const String leaderboard = '/leaderboard';
  
  static const String whotGame = '/game/whot';
  static const String ludoGame = '/game/ludo';
  static const String chessGame = '/game/chess';
  static const String draftGame = '/game/draft';
  static const String triviaGame = '/game/trivia';
  static const String ticTacToeGame = '/game/tictactoe';
  
  static Map<String, WidgetBuilder> getRoutes() {
    return {};
  }
}
