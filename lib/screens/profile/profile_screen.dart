import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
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
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: AppTheme.royalPurple,
                              child: Icon(
                                Icons.person,
                                size: 50,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 15),
                            Text(
                              user.username,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            Text(
                              user.email,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            if (user.phoneNumber != null) ...[
                              SizedBox(height: 5),
                              Text(
                                user.phoneNumber!,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms).scale(),
                    SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Statistics',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 15),
                            _buildStatRow('Total Wins', user.totalWins.toString()),
                            _buildStatRow('Total Losses', user.totalLosses.toString()),
                            _buildStatRow('Win Rate', 
                              user.totalWins + user.totalLosses > 0
                                ? '${((user.totalWins / (user.totalWins + user.totalLosses)) * 100).toStringAsFixed(1)}%'
                                : '0%'
                            ),
                            _buildStatRow('ELO Rating', user.eloRating.toString()),
                            _buildStatRow('Crowns', user.crowns.toString()),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideX(),
                    SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Subscription Status',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 15),
                            Row(
                              children: [
                                Icon(
                                  user.isSubscribed ? Icons.check_circle : Icons.cancel,
                                  color: user.isSubscribed ? Colors.green : Colors.red,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  user.isSubscribed ? 'Active' : 'Inactive',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            if (user.isSubscribed && user.subscriptionExpiryDate != null) ...[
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
                    ).animate().fadeIn(delay: 400.ms).slideX(),
                    SizedBox(height: 20),
                    Card(
                      color: AppTheme.royalPurple,
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Referral Program',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.neonGold,
                              ),
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Your Referral Code:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 5),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppTheme.darkPurple,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    user.referralCode ?? 'N/A',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.neonGold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.share, color: AppTheme.neonGold),
                                    onPressed: () {
                                      Share.share(
                                        'Join Crown Battle and use my referral code: ${user.referralCode}\n\nDownload now and start earning!',
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Earn ₦200 for every friend who subscribes!',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 500.ms).scale(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
