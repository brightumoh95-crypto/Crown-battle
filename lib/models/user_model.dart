class UserModel {
  final String uid;
  final String email;
  final String? phoneNumber;
  final String username;
  final int crowns;
  final bool isSubscribed;
  final DateTime? subscriptionExpiryDate;
  final int soloPlaysToday;
  final int soloEarningsThisMonth;
  final String? avatarUrl;
  final String selectedAvatarTier;
  final List<String> linkedSIMs;
  final int totalWins;
  final int totalLosses;
  final int eloRating;
  final String? referralCode;
  final String? referredBy;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    this.phoneNumber,
    required this.username,
    this.crowns = 0,
    this.isSubscribed = false,
    this.subscriptionExpiryDate,
    this.soloPlaysToday = 0,
    this.soloEarningsThisMonth = 0,
    this.avatarUrl,
    this.selectedAvatarTier = 'Bronze',
    this.linkedSIMs = const [],
    this.totalWins = 0,
    this.totalLosses = 0,
    this.eloRating = 1000,
    this.referralCode,
    this.referredBy,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'],
      username: json['username'] ?? '',
      crowns: json['crowns'] ?? 0,
      isSubscribed: json['isSubscribed'] ?? false,
      subscriptionExpiryDate: json['subscriptionExpiryDate'] != null
          ? DateTime.parse(json['subscriptionExpiryDate'])
          : null,
      soloPlaysToday: json['soloPlaysToday'] ?? 0,
      soloEarningsThisMonth: json['soloEarningsThisMonth'] ?? 0,
      avatarUrl: json['avatarUrl'],
      selectedAvatarTier: json['selectedAvatarTier'] ?? 'Bronze',
      linkedSIMs: List<String>.from(json['linkedSIMs'] ?? []),
      totalWins: json['totalWins'] ?? 0,
      totalLosses: json['totalLosses'] ?? 0,
      eloRating: json['eloRating'] ?? 1000,
      referralCode: json['referralCode'],
      referredBy: json['referredBy'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'phoneNumber': phoneNumber,
      'username': username,
      'crowns': crowns,
      'isSubscribed': isSubscribed,
      'subscriptionExpiryDate': subscriptionExpiryDate?.toIso8601String(),
      'soloPlaysToday': soloPlaysToday,
      'soloEarningsThisMonth': soloEarningsThisMonth,
      'avatarUrl': avatarUrl,
      'selectedAvatarTier': selectedAvatarTier,
      'linkedSIMs': linkedSIMs,
      'totalWins': totalWins,
      'totalLosses': totalLosses,
      'eloRating': eloRating,
      'referralCode': referralCode,
      'referredBy': referredBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? phoneNumber,
    String? username,
    int? crowns,
    bool? isSubscribed,
    DateTime? subscriptionExpiryDate,
    int? soloPlaysToday,
    int? soloEarningsThisMonth,
    String? avatarUrl,
    String? selectedAvatarTier,
    List<String>? linkedSIMs,
    int? totalWins,
    int? totalLosses,
    int? eloRating,
    String? referralCode,
    String? referredBy,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      username: username ?? this.username,
      crowns: crowns ?? this.crowns,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      subscriptionExpiryDate: subscriptionExpiryDate ?? this.subscriptionExpiryDate,
      soloPlaysToday: soloPlaysToday ?? this.soloPlaysToday,
      soloEarningsThisMonth: soloEarningsThisMonth ?? this.soloEarningsThisMonth,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      selectedAvatarTier: selectedAvatarTier ?? this.selectedAvatarTier,
      linkedSIMs: linkedSIMs ?? this.linkedSIMs,
      totalWins: totalWins ?? this.totalWins,
      totalLosses: totalLosses ?? this.totalLosses,
      eloRating: eloRating ?? this.eloRating,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      createdAt: createdAt,
    );
  }
}
