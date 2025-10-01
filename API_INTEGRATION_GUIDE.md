# Crown Battle - API Integration Guide

This guide provides step-by-step instructions for integrating all required APIs after you receive your credentials.

## 📋 Required API Keys Checklist

- [ ] Firebase Project (with Android & iOS apps)
- [ ] Paystack Public & Secret Keys
- [ ] Flutterwave Public & Secret Keys  
- [ ] VTpass API Key, Public Key, Secret Key
- [ ] Apple Developer Account (for iOS IAP)
- [ ] Google Play Developer Account (for Android IAP)

---

## 🔥 Firebase Setup

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: "Crown Battle"
4. Enable Google Analytics (recommended)
5. Create project

### Step 2: Add Android App

1. Click "Add App" → Android
2. Package name: `com.crownbattle.crown_battle`
3. Download `google-services.json`
4. Place file in `android/app/`

### Step 3: Add iOS App

1. Click "Add App" → iOS
2. Bundle ID: `com.crownbattle.crownBattle`
3. Download `GoogleService-Info.plist`
4. Place file in `ios/Runner/`

### Step 4: Generate Firebase Options

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for your project
flutterfire configure
```

This will generate `lib/firebase_options.dart` with your real credentials.

### Step 5: Enable Firebase Services

**Authentication:**
1. Go to Firebase Console → Authentication
2. Click "Get Started"
3. Enable sign-in methods:
   - Email/Password ✓
   - Google ✓
   - Apple ✓ (iOS only)

**Firestore Database:**
1. Go to Firestore Database
2. Create database in production mode
3. Set up collections:
   ```
   users/
   ├── {userId}/
   │   ├── email: string
   │   ├── username: string
   │   ├── crowns: number
   │   ├── isSubscribed: boolean
   │   ├── subscriptionExpiryDate: timestamp
   │   ├── referralCode: string
   │   └── referredBy: string
   
   matches/
   ├── {matchId}/
   │   ├── gameType: string
   │   ├── player1: string
   │   ├── player2: string
   │   ├── stake: number
   │   ├── winner: string
   │   └── timestamp: timestamp
   
   transactions/
   ├── {transactionId}/
   │   ├── userId: string
   │   ├── type: string (purchase/withdrawal/stake)
   │   ├── amount: number
   │   └── timestamp: timestamp
   ```

4. Set up Security Rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    match /matches/{matchId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    match /transactions/{transactionId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
  }
}
```

**Cloud Functions:**
1. Install Firebase CLI: `npm install -g firebase-tools`
2. Login: `firebase login`
3. Initialize: `firebase init functions`
4. Deploy: `firebase deploy --only functions`

---

## 💳 Payment Gateway Integration

### Paystack Setup

1. Sign up at [Paystack](https://dashboard.paystack.com/)
2. Get API keys from Settings → API Keys & Webhooks
3. Create `lib/services/payment_service.dart`:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class PaymentService {
  static const String _paystackPublicKey = 'pk_live_YOUR_PUBLIC_KEY';
  static const String _paystackSecretKey = 'sk_live_YOUR_SECRET_KEY';
  static const String _baseUrl = 'https://api.paystack.co';

  Future<Map<String, dynamic>> initializePayment({
    required String email,
    required int amount,
    required String reference,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/transaction/initialize'),
      headers: {
        'Authorization': 'Bearer $_paystackSecretKey',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'email': email,
        'amount': amount * 100,
        'reference': reference,
        'callback_url': 'https://your-app.com/payment-callback',
      }),
    );

    return json.decode(response.body);
  }

  Future<bool> verifyPayment(String reference) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/transaction/verify/$reference'),
      headers: {
        'Authorization': 'Bearer $_paystackSecretKey',
      },
    );

    final data = json.decode(response.body);
    return data['data']['status'] == 'success';
  }
}
```

4. Integrate in subscription screen:
```dart
// In subscription_screen.dart
final paymentService = PaymentService();
final reference = 'SUB_${DateTime.now().millisecondsSinceEpoch}';

final result = await paymentService.initializePayment(
  email: user.email,
  amount: 1000,
  reference: reference,
);

// Open payment URL in webview
```

### Flutterwave Setup

1. Sign up at [Flutterwave](https://dashboard.flutterwave.com/)
2. Get API keys from Settings → API
3. Similar integration as Paystack above

---

## 📱 VTpass API Integration

### Step 1: Get VTpass Credentials

1. Register at [VTpass](https://vtpass.com/)
2. Verify your account
3. Get credentials from Settings:
   - API Key
   - Public Key
   - Secret Key

### Step 2: Create VTpass Service

Create `lib/services/vtpass_service.dart`:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:crypto/crypto.dart';

class VTpassService {
  static const String _apiKey = 'YOUR_API_KEY';
  static const String _publicKey = 'YOUR_PUBLIC_KEY';
  static const String _secretKey = 'YOUR_SECRET_KEY';
  static const String _baseUrl = 'https://sandbox.vtpass.com/api'; // Change to live URL in production

  Future<Map<String, dynamic>> purchaseAirtime({
    required String network,
    required String phoneNumber,
    required int amount,
  }) async {
    final requestId = DateTime.now().millisecondsSinceEpoch.toString();
    
    final response = await http.post(
      Uri.parse('$_baseUrl/pay'),
      headers: {
        'api-key': _apiKey,
        'public-key': _publicKey,
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'request_id': requestId,
        'serviceID': network, // 'mtn', 'airtel', 'glo', '9mobile'
        'amount': amount,
        'phone': phoneNumber,
      }),
    );

    return json.decode(response.body);
  }

  Future<Map<String, dynamic>> purchaseData({
    required String network,
    required String phoneNumber,
    required String variationCode,
  }) async {
    final requestId = DateTime.now().millisecondsSinceEpoch.toString();
    
    final response = await http.post(
      Uri.parse('$_baseUrl/pay'),
      headers: {
        'api-key': _apiKey,
        'public-key': _publicKey,
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'request_id': requestId,
        'serviceID': '$network-data', // 'mtn-data', 'airtel-data', etc.
        'billersCode': phoneNumber,
        'variation_code': variationCode,
        'phone': phoneNumber,
      }),
    );

    return json.decode(response.body);
  }

  Future<List<Map<String, dynamic>>> getDataPlans(String network) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/service-variations?serviceID=$network-data'),
      headers: {
        'api-key': _apiKey,
        'public-key': _publicKey,
      },
    );

    final data = json.decode(response.body);
    return List<Map<String, dynamic>>.from(data['content']['variations']);
  }
}
```

### Step 3: Update Withdrawal Screen

In `lib/screens/withdrawal/withdrawal_screen.dart`, add:

```dart
final vtpassService = VTpassService();

Future<void> _processWithdrawal() async {
  try {
    Map<String, dynamic> result;
    
    if (_selectedType == 'Airtime') {
      result = await vtpassService.purchaseAirtime(
        network: _selectedNetwork.toLowerCase(),
        phoneNumber: _phoneController.text,
        amount: _amountController.text,
      );
    } else {
      // Get variation code from data plan selection
      result = await vtpassService.purchaseData(
        network: _selectedNetwork.toLowerCase(),
        phoneNumber: _phoneController.text,
        variationCode: selectedDataPlan,
      );
    }

    if (result['code'] == '000') {
      // Success - deduct crowns from user
      await Provider.of<UserProvider>(context, listen: false)
          .deductCrowns(int.parse(_amountController.text));
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Withdrawal successful!')),
      );
      Navigator.pop(context);
    } else {
      throw Exception(result['response_description']);
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
}
```

---

## 🍎 Apple In-App Purchase (iOS)

1. Enroll in Apple Developer Program ($99/year)
2. Create In-App Purchases in App Store Connect:
   - Consumable: Crown packages
   - Auto-renewable subscription: Monthly subscription
3. Add `in_app_purchase` package dependency
4. Implement in `lib/services/iap_service.dart`

---

## 🤖 Google In-App Purchase (Android)

1. Create Google Play Developer account ($25 one-time)
2. Set up In-App Products in Google Play Console
3. Add billing permissions in `android/app/src/main/AndroidManifest.xml`
4. Use same `in_app_purchase` package

---

## 🧪 Testing

### Sandbox Testing

**Paystack:**
- Use test cards from [Paystack docs](https://paystack.com/docs/payments/test-payments)

**VTpass:**
- Use sandbox URL: `https://sandbox.vtpass.com/api`
- Test with provided sandbox credentials

**Apple IAP:**
- Use Sandbox tester accounts from App Store Connect

**Google IAP:**
- Use test track deployment
- Add test users in Google Play Console

---

## 🚀 Going Live

1. Replace all sandbox URLs with production URLs
2. Use live API keys (not test keys)
3. Enable Firebase production mode
4. Test thoroughly on real devices
5. Submit to App Store & Play Store

---

## 🔐 Security Best Practices

1. **Never commit API keys to Git**
   - Use environment variables
   - Add `.env` to `.gitignore`

2. **Validate payments server-side**
   - Never trust client-side payment verification
   - Use webhooks for payment confirmation

3. **Rate limiting**
   - Implement in Firebase Cloud Functions
   - Prevent abuse and fraud

4. **Encrypt sensitive data**
   - Use Firebase Security Rules
   - Encrypt user data at rest

---

## 📞 Support Contacts

- **Firebase**: https://firebase.google.com/support
- **Paystack**: support@paystack.com
- **Flutterwave**: hi@flutterwavego.com
- **VTpass**: support@vtpass.com
