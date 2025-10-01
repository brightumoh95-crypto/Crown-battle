import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ShopScreen extends StatelessWidget {
  final List<Map<String, dynamic>> crownPackages = [
    {'crowns': 500, 'price': 500, 'bonus': 0},
    {'crowns': 1000, 'price': 1000, 'bonus': 100},
    {'crowns': 2500, 'price': 2500, 'bonus': 300},
    {'crowns': 5000, 'price': 5000, 'bonus': 750},
    {'crowns': 10000, 'price': 10000, 'bonus': 2000},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Crown Shop'),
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
                            Icon(Icons.emoji_events, color: AppTheme.neonGold, size: 60),
                            SizedBox(height: 10),
                            Text(
                              'Your Balance',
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
                              '≈ ${user.crowns}MB ≈ ₦${user.crowns}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms).scale(),
                    SizedBox(height: 30),
                    Text(
                      'Buy Crowns',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.neonGold,
                      ),
                    ).animate().fadeIn(delay: 300.ms),
                    SizedBox(height: 15),
                    ...crownPackages.asMap().entries.map((entry) {
                      final index = entry.key;
                      final package = entry.value;
                      return _buildCrownPackage(
                        context,
                        package['crowns'],
                        package['price'],
                        package['bonus'],
                        index,
                      );
                    }).toList(),
                    SizedBox(height: 30),
                    Card(
                      color: AppTheme.darkPurple,
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Convert Airtime to Crowns',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Convert your airtime balance to Crowns using VTpass API',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 15),
                            ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Airtime conversion coming soon! API keys required.'),
                                    backgroundColor: AppTheme.royalPurple,
                                  ),
                                );
                              },
                              icon: Icon(Icons.phone_android),
                              label: Text('Convert Airtime'),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 800.ms).slideX(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCrownPackage(
    BuildContext context,
    int crowns,
    int price,
    int bonus,
    int index,
  ) {
    return Card(
      child: InkWell(
        onTap: () {
          _handlePurchase(context, crowns, price, bonus);
        },
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppTheme.royalPurple,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.emoji_events,
                  color: AppTheme.neonGold,
                  size: 40,
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${crowns + bonus} Crowns',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (bonus > 0)
                      Text(
                        '+${bonus} BONUS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.greenAccent,
                        ),
                      ),
                    SizedBox(height: 5),
                    Text(
                      '₦$price',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.neonGold,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (400 + index * 100).ms).slideX();
  }

  void _handlePurchase(BuildContext context, int crowns, int price, int bonus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: Text(
          'Purchase Crowns',
          style: TextStyle(color: AppTheme.neonGold),
        ),
        content: Text(
          'Payment gateway integration requires API keys.\n\nThis will purchase ${crowns + bonus} Crowns for ₦$price.',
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
                  content: Text('Payment integration coming soon! Paystack/Flutterwave API keys required.'),
                  backgroundColor: AppTheme.royalPurple,
                ),
              );
            },
            child: Text('Proceed'),
          ),
        ],
      ),
    );
  }
}
