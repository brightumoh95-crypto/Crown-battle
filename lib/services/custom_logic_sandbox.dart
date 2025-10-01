import 'dart:isolate';

class CustomLogicSandbox {
  static bool validateCode(String jsCode) {
    final prohibited = [
      'http://',
      'https://',
      'File(',
      'XMLHttpRequest',
      'fetch(',
      'eval(',
      'Function(',
      'require(',
      'import(',
    ];
    
    for (final term in prohibited) {
      if (jsCode.contains(term)) {
        return false;
      }
    }
    
    return true;
  }
  
  static Future<Map<String, dynamic>> executeLogic({
    required String code,
    required String function,
    required Map<String, dynamic> params,
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (!validateCode(code)) {
      throw Exception('Custom logic contains prohibited operations');
    }
    
    final receivePort = ReceivePort();
    
    try {
      await Isolate.spawn(
        _executionWorker,
        {
          'sendPort': receivePort.sendPort,
          'code': code,
          'function': function,
          'params': params,
        },
      );
      
      final result = await receivePort.first.timeout(
        timeout,
        onTimeout: () => throw Exception('Custom logic execution timed out'),
      );
      
      if (result is Exception) {
        throw result;
      }
      
      return result as Map<String, dynamic>;
    } finally {
      receivePort.close();
    }
  }
  
  static void _executionWorker(Map<String, dynamic> message) {
    final sendPort = message['sendPort'] as SendPort;
    // TODO: Implement actual JS execution using flutter_js package
    // final code = message['code'] as String;
    // final function = message['function'] as String;
    final params = message['params'] as Map<String, dynamic>;
    
    try {
      sendPort.send({'success': true, 'result': params});
    } catch (e) {
      sendPort.send(Exception('Execution failed: $e'));
    }
  }
}
