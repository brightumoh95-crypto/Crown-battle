import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/custom_logic_sandbox.dart';

class CustomLogicEditorDialog extends StatefulWidget {
  final String gameName;
  
  const CustomLogicEditorDialog({required this.gameName});

  @override
  State<CustomLogicEditorDialog> createState() => _CustomLogicEditorDialogState();
}

class _CustomLogicEditorDialogState extends State<CustomLogicEditorDialog> {
  final _codeController = TextEditingController();
  String? _validationError;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.darkPurple,
      title: Text(
        'Custom Logic Editor - ${widget.gameName}',
        style: TextStyle(color: AppTheme.neonGold),
      ),
      content: SizedBox(
        width: 600,
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Paste your custom game logic module:',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.royalPurple),
                ),
                child: TextField(
                  controller: _codeController,
                  maxLines: null,
                  expands: true,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: Colors.green.shade300,
                    fontSize: 12,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(12),
                    hintText: 'function validateMove(state, move) {\n  // Your logic here (important-comment)\n  return true;\n}',
                    hintStyle: TextStyle(color: Colors.white38),
                  ),
                ),
              ),
            ),
            if (_validationError != null) ...[
              SizedBox(height: 10),
              Text(
                _validationError!,
                style: TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _validateAndSave,
          child: Text('Validate & Save'),
        ),
      ],
    );
  }

  void _validateAndSave() {
    setState(() => _validationError = null);
    
    final code = _codeController.text;
    if (!CustomLogicSandbox.validateCode(code)) {
      setState(() {
        _validationError = 'Code contains prohibited operations (network, file I/O, eval, etc.)';
      });
      return;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Custom logic validated and saved!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }
}
