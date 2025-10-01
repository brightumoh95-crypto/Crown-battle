import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isSubscribed => _currentUser?.isSubscribed ?? false;

  Future<void> loadUserData(String uid) async {
    _isLoading = true;
    notifyListeners();

    _currentUser = await _authService.getUserData(uid);
    
    _isLoading = false;
    notifyListeners();
  }

  void setDemoUser() {
    _currentUser = UserModel(
      uid: 'demo_user_123',
      email: 'demo@crownbattle.com',
      username: 'DemoPlayer',
      phoneNumber: '+2348012345678',
      crowns: 1500,
      isSubscribed: false,
      soloPlaysToday: 3,
      totalWins: 12,
      totalLosses: 5,
      createdAt: DateTime.now(),
      referralCode: 'DEMO2024',
    );
    notifyListeners();
  }

  Future<void> updateCrowns(int amount) async {
    if (_currentUser == null) return;

    final newCrowns = _currentUser!.crowns + amount;
    await _firestore.collection('users').doc(_currentUser!.uid).update({
      'crowns': newCrowns,
    });

    _currentUser = _currentUser!.copyWith(crowns: newCrowns);
    notifyListeners();
  }

  Future<void> deductCrowns(int amount) async {
    if (_currentUser == null || _currentUser!.crowns < amount) return;

    final newCrowns = _currentUser!.crowns - amount;
    await _firestore.collection('users').doc(_currentUser!.uid).update({
      'crowns': newCrowns,
    });

    _currentUser = _currentUser!.copyWith(crowns: newCrowns);
    notifyListeners();
  }

  Future<void> updateSubscription(bool isSubscribed, DateTime? expiryDate) async {
    if (_currentUser == null) return;

    await _firestore.collection('users').doc(_currentUser!.uid).update({
      'isSubscribed': isSubscribed,
      'subscriptionExpiryDate': expiryDate?.toIso8601String(),
    });

    _currentUser = _currentUser!.copyWith(
      isSubscribed: isSubscribed,
      subscriptionExpiryDate: expiryDate,
    );
    notifyListeners();
  }

  Future<void> incrementSoloPlays() async {
    if (_currentUser == null) return;

    final newPlays = _currentUser!.soloPlaysToday + 1;
    await _firestore.collection('users').doc(_currentUser!.uid).update({
      'soloPlaysToday': newPlays,
    });

    _currentUser = _currentUser!.copyWith(soloPlaysToday: newPlays);
    notifyListeners();
  }

  Future<void> updateGameStats({required bool won}) async {
    if (_currentUser == null) return;

    final newWins = won ? _currentUser!.totalWins + 1 : _currentUser!.totalWins;
    final newLosses = !won ? _currentUser!.totalLosses + 1 : _currentUser!.totalLosses;

    await _firestore.collection('users').doc(_currentUser!.uid).update({
      'totalWins': newWins,
      'totalLosses': newLosses,
    });

    _currentUser = _currentUser!.copyWith(
      totalWins: newWins,
      totalLosses: newLosses,
    );
    notifyListeners();
  }

  void clearUser() {
    _currentUser = null;
    notifyListeners();
  }
}
