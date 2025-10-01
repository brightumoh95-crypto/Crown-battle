import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_constants.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SubscriptionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Subscription'),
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
                    Icon(
                      Icons.star,
                      size: 100,
                      color: AppTheme.neonGold,
                    ).animate().scale(duration: 600.ms),
                    SizedBox(height: 20),
                    Text(
                      'Crown Battle Premium',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.neonGold,
                      ),
                    ).animate().fadeIn(delay: 300.ms),
                    SizedBox(height: 10),
                    Text(
                      '₦${AppConstants.subscriptionPriceNaira}/month',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                    SizedBox(height: 40),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Premium Features',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 20),
                            _buildFeature('Unlimited 1v1 PvP Matches', Icons.people),
                            _buildFeature('Join Tournaments', Icons.emoji_events),
                            _buildFeature('Create Friendly Matches', Icons.favorite),
                            _buildFeature('Higher Crown Earning Potential', Icons.trending_up),
                            _buildFeature('Voice Chat in Games', Icons.mic),
                            _buildFeature('Premium Avatar Tiers', Icons.diamond),
                            _buildFeature('Priority Matchmaking', Icons.fast_forward),
                            _buildFeature('Exclusive Cosmetics', Icons.palette),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 500.ms).scale(),
                    SizedBox(height: 30),
                    if (user.isSubscribed) ...[
                      Card(
                        color: Colors.green.shade900,
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 60,
                                color: Colors.greenAccent,
                              ),
                              SizedBox(height: 15),
                              Text(
                                'You are subscribed!',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (user.subscriptionExpiryDate != null) ...[
                                SizedBox(height: 10),
                                Text(
                                  'Expires: ${user.subscriptionExpiryDate!.toString().split(' ')[0]}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 600.ms).scale(),
                    ] else ...[
                      ElevatedButton(
                        onPressed: () {
                          _handleSubscription(context, userProvider);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          'SUBSCRIBE NOW',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ).animate().fadeIn(delay: 600.ms).scale(),
                      SizedBox(height: 15),
                      Text(
                        'Cancel anytime. Auto-renews monthly.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white60,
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

  Widget _buildFeature(String text, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppTheme.neonGold,
            size: 24,
          ),
          SizedBox(width: 15),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
          Icon(
            Icons.check,
            color: Colors.greenAccent,
            size: 20,
          ),
        ],
      ),
    );
  }

  void _handleSubscription(BuildContext context, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPurple,
        title: Text(
          'Subscribe to Premium',
          style: TextStyle(color: AppTheme.neonGold),
        ),
        content: Text(
          'Payment gateway integration requires API keys (Paystack/Flutterwave).\n\nThis will charge ₦${AppConstants.subscriptionPriceNaira} for a monthly subscription.',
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
                  content: Text('Payment integration coming soon! API keys required from user.'),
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
}
