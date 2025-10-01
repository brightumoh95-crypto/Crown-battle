import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'config/app_theme.dart';
import 'config/app_routes.dart';
import 'providers/user_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/games/game_menu_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/shop/shop_screen.dart';
import 'screens/subscription/subscription_screen.dart';
import 'screens/withdrawal/withdrawal_screen.dart';
import 'screens/games/whot_game_screen.dart';
import 'screens/games/ludo_game_screen.dart';
import 'screens/games/chess_game_screen.dart';
import 'screens/games/draft_game_screen.dart';
import 'screens/games/trivia_game_screen.dart';
import 'screens/games/tictactoe_game_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const CrownBattleApp());
}

class CrownBattleApp extends StatelessWidget {
  const CrownBattleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'Crown Battle',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (context) => SplashScreen(),
          AppRoutes.login: (context) => LoginScreen(),
          AppRoutes.register: (context) => RegisterScreen(),
          AppRoutes.home: (context) => HomeScreen(),
          AppRoutes.gameMenu: (context) => GameMenuScreen(),
          AppRoutes.profile: (context) => ProfileScreen(),
          AppRoutes.shop: (context) => ShopScreen(),
          AppRoutes.subscription: (context) => SubscriptionScreen(),
          AppRoutes.withdrawal: (context) => WithdrawalScreen(),
          AppRoutes.whotGame: (context) => WhotGameScreen(),
          AppRoutes.ludoGame: (context) => LudoGameScreen(),
          AppRoutes.chessGame: (context) => ChessGameScreen(),
          AppRoutes.draftGame: (context) => DraftGameScreen(),
          AppRoutes.triviaGame: (context) => TriviaGameScreen(),
          AppRoutes.ticTacToeGame: (context) => TicTacToeGameScreen(),
        },
      ),
    );
  }
}
