# Firebase & Firestore Setup Guide for Insight Engine

## Overview

The Insight Engine mobile app is now **fully integrated with Firebase Authentication and Firestore** for secure user management and data storage.

---

## 🔥 Firebase Architecture

### Authentication Flow

```
1. User registers/logs in via Mobile App
   ↓
2. Firebase Authentication validates credentials
   ↓
3. User profile created in Firestore 'users' collection
   ↓
4. ID token returned to app
   ↓
5. Token stored in SharedPreferences for offline access
```

### Database Structure

#### Firestore Collection: `users`

```javascript
{
  uid: "firebase-user-id",
  name: "John Doe",
  email: "john@example.com",
  role: "consumer",  // or "business_owner", "lgu_officer"
  createdAt: Timestamp,
  updatedAt: Timestamp,
  profileImage: null,
  phone: null,
  location: null,
  isVerified: false
}
```

---

## 📋 Prerequisites

1. **Google Account** - For Firebase Console access
2. **Firebase Project** - Created in Firebase Console
3. **Android Debug Keystore** - Already configured in Flutter
4. **Google Play Services** - Updated on test device

---

## 🚀 Step 1: Create Firebase Project

### 1.1 Go to Firebase Console

- Visit: https://console.firebase.google.com
- Click **"Create a project"**
- Project name: `insight-engine-guimaras` (or your choice)
- Enable Google Analytics: **Optional**
- Click **"Create project"**

### 1.2 Wait for Project Setup

- Firebase will provision resources (2-3 minutes)
- Once ready, click **"Continue"**

---

## 📱 Step 2: Register Android App

### 2.1 Add Android App to Project

1. In Firebase Console, click **"Add app"** → Select **Android**
2. Fill in:
   - **Android Package Name**: `com.example.insight_engine_mobile`
   - **App nickname**: `Insight Engine Mobile`
   - **SHA-1 certificate**: See below
3. Click **"Register app"**

### 2.2 Get SHA-1 Certificate

Run in PowerShell (Windows):

```powershell
cd "c:\Users\user\Insight Engine guimaras\mobile"
flutter doctor -v | Select-String "SHA1"
```

Or manually:

```powershell
# Windows
keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Copy the **SHA1** value and paste in Firebase Console.

### 2.3 Download google-services.json

1. Click **"Download google-services.json"** in Firebase Console
2. Move to Flutter project:
   ```powershell
   Move-Item "google-services.json" "c:\Users\user\Insight Engine guimaras\mobile\android\app\"
   ```

---

## 🔐 Step 3: Enable Authentication Methods

### 3.1 In Firebase Console

1. Go to **Authentication** → **Sign-in method**
2. Click **"Email/Password"**
3. Enable **Email/Password** and **Email link sign-in**
4. Click **"Save"**

### 3.2 (Optional) Enable Additional Providers

- Google Sign-In
- Phone Authentication
- Facebook Login

---

## 💾 Step 4: Create Firestore Database

### 4.1 Initialize Firestore

1. Go to **Firestore Database** in Firebase Console
2. Click **"Create database"**
3. Choose region: **Asia-southeast1** (Philippines recommended)
4. Choose security rules: **Start in production mode** or **test mode**
   - **Test mode** (simpler, less secure): Auto-approve all reads/writes for 30 days
   - **Production mode** (secure): Use custom rules below

### 4.2 Set Security Rules (Production Mode)

Paste these rules in **Firestore Rules** editor:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - only authenticated users can read/write their own
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      allow read: if request.auth != null && resource.data.role == 'public';
    }

    // Businesses collection - public read, authenticated write
    match /businesses/{document=**} {
      allow read: if true;
      allow write: if request.auth != null &&
                       (request.auth.token.role == 'business_owner' ||
                        request.auth.token.role == 'admin');
    }

    // Reviews collection
    match /reviews/{document=**} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.authorId;
    }

    // Insights collection - read only
    match /insights/{document=**} {
      allow read: if request.auth != null;
      allow write: if request.auth.token.role == 'admin';
    }
  }
}
```

---

## 📲 Step 5: Configure Flutter App

### 5.1 Update pubspec.yaml (Already Done)

```yaml
dependencies:
  firebase_core: ^2.24.0
  cloud_firestore: ^4.13.0
  firebase_auth: ^4.10.0
```

### 5.2 Update main.dart (Already Done)

Firebase initialization is already in `main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 5.3 API Service Updated (Already Done)

Authentication methods now use Firebase:

- `register()` - Creates Firebase user + Firestore document
- `login()` - Firebase authentication + Firestore user fetch
- `logout()` - Firebase sign out + local cleanup
- `getCurrentUser()` - Fetches from Firestore

---

## 🧪 Step 6: Test Authentication

### 6.1 Create Test User in Firebase Console

1. Go to **Authentication** → **Users**
2. Click **"Add user"**
3. Email: `test@example.com`
4. Password: `Test@123`
5. Click **"Add user"**

### 6.2 Test on Mobile App

1. Run app on device: `flutter run`
2. **Sign Up**: Use unique email with strong password
3. **Login**: Use registered credentials
4. **Verify**: Check Firestore for user document

### 6.3 Check Firestore Data

1. Go to **Firestore Database** in Firebase Console
2. Check `users` collection
3. Verify user document exists with correct data

---

## 📊 Step 7: Set Up Firestore Collections

### 7.1 Create Collections (Optional - Can be auto-created)

In Firestore Console, create these collections:

**1. businesses**

```javascript
{
  id: "doc-id",
  name: "Business Name",
  type: "Restaurant",
  municipality: "Jordan",
  owner: "user-uid",
  rating: 4.5,
  reviews: 28,
  createdAt: Timestamp,
  verified: false
}
```

**2. reviews**

```javascript
{
  id: "doc-id",
  businessId: "business-doc-id",
  authorId: "user-uid",
  authorName: "John Doe",
  rating: 5,
  title: "Great service!",
  content: "Very satisfied with the service",
  sentiment: "positive",
  createdAt: Timestamp,
  helpful: 10,
  unhelpful: 2
}
```

**3. insights**

```javascript
{
  id: "doc-id",
  businessId: "business-doc-id",
  totalReviews: 28,
  averageRating: 4.5,
  sentimentDistribution: {
    positive: 20,
    neutral: 5,
    negative: 3
  },
  createdAt: Timestamp,
  updatedAt: Timestamp
}
```

---

## 🔧 Environment Configuration

### Create `.env` file (Optional but Recommended)

```
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
FIREBASE_APP_ID=your-app-id
```

Then access in app:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

String projectId = dotenv.env['FIREBASE_PROJECT_ID']!;
```

---

## ✅ Verification Checklist

- [ ] Firebase project created
- [ ] Android app registered with SHA-1
- [ ] `google-services.json` placed in `android/app/`
- [ ] Email/Password authentication enabled
- [ ] Firestore Database created
- [ ] Security rules configured (if production mode)
- [ ] Test user created
- [ ] Flutter app compiled and run
- [ ] Can sign up new users
- [ ] User documents appear in Firestore
- [ ] Can login with existing user
- [ ] Dashboard loads correctly after login

---

## 🆘 Troubleshooting

### Issue: `google-services.json` not found

**Solution**: Download from Firebase Console and place in `android/app/`

### Issue: "Firebase not initialized" error

**Solution**: Ensure `Firebase.initializeApp()` is called in `main()` before `runApp()`

### Issue: Authentication fails but no error message

**Solution**:

1. Check Firebase Console → Authentication → Settings
2. Ensure email/password provider is enabled
3. Check firestore rules aren't blocking access

### Issue: User document not created in Firestore

**Solution**:

1. Check Firebase rules allow writes to `/users/{userId}`
2. Verify Firestore Database is created
3. Check app console logs for errors

### Issue: SHA-1 mismatch

**Solution**:

1. Get correct SHA-1: `keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore`
2. Update in Firebase Console
3. Re-download `google-services.json`

---

## 📚 Additional Resources

- **Firebase Console**: https://console.firebase.google.com
- **Flutter Firebase Docs**: https://firebase.flutter.dev
- **Firestore Documentation**: https://firebase.google.com/docs/firestore
- **Firebase Security Rules**: https://firebase.google.com/docs/rules

---

## 🎯 Next Steps

1. **Set up backend API** (Optional):
   - Create Node.js API endpoints that use Firestore
   - See `BACKEND_CONFIG.md`

2. **Enable additional authentication**:
   - Google Sign-In
   - Phone authentication
   - Social login

3. **Configure real-time listeners**:
   - Watch Firestore changes
   - Update UI on document changes

4. **Set up Cloud Functions** (Optional):
   - Trigger functions on authentication events
   - Process data automatically

---

**Last Updated**: January 20, 2026  
**Status**: Ready for Production
