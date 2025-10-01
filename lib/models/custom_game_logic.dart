abstract class CustomGameLogic {
  bool validateMove(Map<String, dynamic> state, Map<String, dynamic> move);
  
  Map<String, dynamic>? computeAIMove(Map<String, dynamic> state, String difficulty);
  
  int calculateScore(Map<String, dynamic> state) => 0;
  
  bool checkWinCondition(Map<String, dynamic> state) => false;
}
