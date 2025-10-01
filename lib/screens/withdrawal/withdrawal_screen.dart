import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_constants.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WithdrawalScreen extends StatefulWidget {
  @override
  State<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends State<WithdrawalScreen> {
  final _amountController = TextEditingController();
  String _selectedType = 'Airtime';
  String _selectedNetwork = 'MTN';
  final _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Withdraw Crowns'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.deepPurple,
              AppTheme.darkPurple,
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
                    Card(
                      color: AppTheme.royalPurple,
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(Icons.account_balance_wallet, color: AppTheme.neonGold, size: 60),
                            SizedBox(height: 10),
                            Text(
                              'Available Balance',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              '${user.crowns} Crowns',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            Text(
                              'Minimum: ${AppConstants.minimumWithdrawalCrowns} Crowns',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms).scale(),
                    SizedBox(height: 30),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Withdrawal Type',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 15),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTypeButton('Airtime'),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: _buildTypeButton('Data'),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Network Provider',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 15),
                            DropdownButtonFormField<String>(
                              value: _selectedNetwork,
                              dropdownColor: AppTheme.darkPurple,
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppTheme.darkPurple,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(color: AppTheme.royalPurple),
                                ),
                              ),
                              items: ['MTN', 'Airtel', 'Glo', '9mobile'].map((network) {
                                return DropdownMenuItem(
                                  value: network,
                                  child: Text(network),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedNetwork = value!;
                                });
                              },
                            ),
                            SizedBox(height: 20),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                labelStyle: TextStyle(color: AppTheme.neonGold),
                                prefixIcon: Icon(Icons.phone, color: AppTheme.neonGold),
                                filled: true,
                                fillColor: AppTheme.darkPurple,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(color: AppTheme.royalPurple),
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            TextFormField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Amount (Crowns)',
                                labelStyle: TextStyle(color: AppTheme.neonGold),
                                prefixIcon: Icon(Icons.emoji_events, color: AppTheme.neonGold),
                                filled: true,
                                fillColor: AppTheme.darkPurple,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(color: AppTheme.royalPurple),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideX(),
                    SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: user.crowns >= AppConstants.minimumWithdrawalCrowns
                          ? () => _handleWithdrawal(context, userProvider)
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        'WITHDRAW',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms).scale(),
                    if (user.crowns < AppConstants.minimumWithdrawalCrowns) ...[
                      SizedBox(height: 15),
                      Text(
                        'You need at least ${AppConstants.minimumWithdrawalCrowns} Crowns to withdraw',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red.shade300,
                        ),
                      ),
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

  Widget _buildTypeButton(String type) {
    final isSelected = _selectedType == type;
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedType = type;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? AppTheme.royalPurple : AppTheme.darkPurple,
        padding: EdgeInsets.symmetric(vertical: 15),
      ),
      child: Text(type),
    );
  }

  void _handleWithdrawal(BuildContext context, UserProvider userProvider) {
    final amount = int.tryParse(_amountController.text) ?? 0;
    
    if (amount < AppConstants.minimumWithdrawalCrowns) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Minimum withdrawal is ${AppConstants.minimumWithdrawalCrowns} Crowns'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (amount > userProvider.currentUser!.crowns) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient balance'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: Text(
          'Confirm Withdrawal',
          style: TextStyle(color: AppTheme.neonGold),
        ),
        content: Text(
          'VTpass API integration requires API keys from user.\n\nThis will convert $amount Crowns to $_selectedType on $_selectedNetwork.',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('VTpass API integration coming soon! API keys required.'),
                  backgroundColor: AppTheme.royalPurple,
                  duration: Duration(seconds: 3),
                ),
              );
            },
            child: Text('Proceed'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
