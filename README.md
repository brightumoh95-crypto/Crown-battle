# Crown Battle - Skill-Based Gaming Platform

A cross-platform mobile gaming app featuring 6 competitive games with subscription-based access, virtual Crown currency, PvP matchmaking, tournaments, and instant airtime/data withdrawals.

## 🎮 Features

### Games
- **Whot** (Nigerian Rules)
- **Ludo**
- **Chess**
- **Draft/Checkers**
- **Trivia** (Battle Royale style)
- **Tic Tac Toe**

### Game Modes
- **Solo Mode**: Free AI matches (7 per day, capped at ₦300/month earnings)
- **1v1 PvP**: Stake Crowns, winner takes all (10% platform rake)
- **Tournaments**: Admin-hosted and user-hosted competitions
- **Friendly Matches**: Play with friends

### Core Systems
- **Subscription**: ₦1,000/month for PvP access
- **Crown Currency**: Earn, purchase, and stake (1 Crown = 1MB = ₦1)
- **Withdrawal**: Convert Crowns to Airtime/Data via VTpass API
- **Ambassador Program**: ₦200 commission per referral
- **Avatar Assist**: AI hints in games (Bronze/Silver/Gold/Legendary tiers)
- **Voice Chat**: Available in Whot, Draft, and Chess
- **Anti-Fraud**: Device fingerprinting, IP checks, collusion detection

### UI/UX
- Futuristic theme with neon gold (#FFD700) and royal purple (#7B3FF2)
- Smooth animations and transitions
- Immersive sound design
- Responsive design for all screen sizes

## 📱 Current Status

✅ **COMPLETED**
- Complete Flutter project structure
- All 6 game screens implemented with UI
- Home, Profile, Shop, Withdrawal, Subscription screens
- Authentication flow (Login, Register, Splash)
- Demo mode for testing without Firebase
- Navigation and routing system
- Crown economy structure
- Subscription system structure
- Referral program structure
- Beautiful neon gold & royal purple theme

⏳ **PENDING API KEYS** (User to provide)
- Firebase credentials (Auth, Firestore, Cloud Functions)
- Paystack/Flutterwave payment gateway
- VTpass API for telco payouts
- Apple/Google In-App Purchase setup

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart 3.0 or higher
- Android Studio (for Android development)
- Xcode (for iOS development, macOS only)

### Installation

1. **Clone and Install Dependencies**
```bash
cd crown_battle
flutter pub get
```

2. **Configure Firebase**

Replace placeholder values in `lib/firebase_options.dart`:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',
  appId: 'YOUR_ANDROID_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_STORAGE_BUCKET',
);

static const FirebaseOptions ios = FirebaseOptions(
  apiKey: 'YOUR_IOS_API_KEY',
  appId: 'YOUR_IOS_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_STORAGE_BUCKET',
  iosBundleId: 'com.crownbattle.crownBattle',
);
```

**How to get Firebase credentials:**
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select existing one
3. Add Android and iOS apps
4. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
5. Run `flutterfire configure` to generate `firebase_options.dart`

3. **Set up Firebase Services**

Enable in Firebase Console:
- **Authentication**: Email/Password, Google, Apple Sign-In
- **Firestore Database**: Create collections: `users`, `matches`, `tournaments`
- **Cloud Functions**: Deploy backend logic (Node.js)
- **Cloud Storage**: For avatar images and game assets

4. **Configure Payment Gateways**

See `API_INTEGRATION_GUIDE.md` for detailed integration steps.

5. **Configure VTpass API**

See `API_INTEGRATION_GUIDE.md` for detailed integration steps.

### Running the App

**Debug Mode:**
```bash
# Android
flutter run

# iOS
flutter run

# Web (for testing)
flutter run -d chrome
```

**Build for Production:**
```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release
```

## 🗂️ Project Structure

```
lib/
├── config/
│   ├── app_theme.dart          # Neon gold & purple theme
│   ├── app_routes.dart         # Navigation routes
│   └── app_constants.dart      # App-wide constants
├── models/
│   ├── user_model.dart         # User data model
│   └── game_match.dart         # Match data model
├── providers/
│   └── user_provider.dart      # State management
├── services/
│   └── auth_service.dart       # Firebase authentication
├── screens/
│   ├── auth/
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── games/
│   │   ├── game_menu_screen.dart
│   │   ├── whot_game_screen.dart
│   │   ├── ludo_game_screen.dart
│   │   ├── chess_game_screen.dart
│   │   ├── draft_game_screen.dart
│   │   ├── trivia_game_screen.dart
│   │   └── tictactoe_game_screen.dart
│   ├── profile/
│   │   └── profile_screen.dart
│   ├── shop/
│   │   └── shop_screen.dart
│   ├── subscription/
│   │   └── subscription_screen.dart
│   └── withdrawal/
│       └── withdrawal_screen.dart
└── main.dart                   # App entry point
```

## 🧪 Testing

**Current Demo Mode:**
The app currently runs in demo mode with a test user. To disable demo mode and use real Firebase:

1. Add your Firebase credentials to `lib/firebase_options.dart`
2. Remove demo user initialization from `lib/screens/auth/splash_screen.dart` (line 29)
3. Update `lib/screens/home/home_screen.dart` to remove demo user fallback (line 29)

**Run Tests:**
```bash
flutter test
```

**Analyze Code:**
```bash
flutter analyze
```

## 🎨 Theme Colors

- **Neon Gold**: #FFD700
- **Royal Purple**: #7B3FF2
- **Dark Purple**: #2D1B4E
- **Deep Purple**: #1A0B2E
- **Accent Gold**: #FFA500

## 📝 Next Steps

1. **Add Real Firebase Credentials**
2. **Integrate Payment Gateways** (Paystack/Flutterwave)
3. **Integrate VTpass API** for airtime/data
4. **Implement Full Game Logic** for all 6 games
5. **Add Matchmaking Backend** (Firebase Cloud Functions)
6. **Implement Avatar AI System**
7. **Add Voice Chat** (Agora/Twilio integration)
8. **Build Admin Dashboard**
9. **Add Sound Effects & Music**
10. **Implement Anti-Fraud System**
11. **Test on Real Devices**
12. **Submit to App Stores**

## 🔐 Security Notes

- Never commit API keys to version control
- Use environment variables for sensitive data
- Enable Firebase Security Rules
- Implement rate limiting on Cloud Functions
- Use device fingerprinting for fraud detection
- Validate all payments server-side

## 📞 Support

For questions or issues, contact the development team.

## 📄 License

Proprietary - All Rights Reserved
