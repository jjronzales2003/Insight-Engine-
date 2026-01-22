# Firebase + Firestore Implementation Checklist

## ✅ Code Changes Completed

- [x] Updated `api_service.dart` with Firebase Authentication
- [x] Implemented Firebase user registration
- [x] Implemented Firebase login
- [x] Integrated Firestore for user document storage
- [x] Added proper error handling with Firebase error codes
- [x] Fixed null safety issues
- [x] Tests passing (flutter test: ✅ All tests passed!)
- [x] No compilation errors (flutter analyze: ✅ Clean)

---

## 🔧 Required Setup Steps (Do These!)

### Step 1: Create Firebase Project

- [ ] Go to https://console.firebase.google.com
- [ ] Click "Create a project"
- [ ] Name: `insight-engine-guimaras`
- [ ] Disable Google Analytics (optional)
- [ ] Click "Create project"

### Step 2: Register Android App

- [ ] In Firebase Console, click "Add app" → Android
- [ ] Package name: `com.example.insight_engine_mobile`
- [ ] App nickname: `Insight Engine Mobile`
- [ ] Get SHA-1 certificate:
  ```powershell
  keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
  ```
- [ ] Paste SHA-1 in Firebase Console
- [ ] Download `google-services.json`
- [ ] Save to: `android/app/google-services.json`

### Step 3: Enable Authentication

- [ ] Firebase Console → Authentication
- [ ] Click "Sign-in method"
- [ ] Enable "Email/Password"
- [ ] Save

### Step 4: Create Firestore Database

- [ ] Firebase Console → Firestore Database
- [ ] Click "Create database"
- [ ] Choose region: `asia-southeast1` (or nearest)
- [ ] Start in "test mode" for testing (30 days)
- [ ] Or use "production mode" with rules below

### Step 5: Set Firestore Security Rules

- [ ] Firebase Console → Firestore → Rules
- [ ] Replace with:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users - only authenticated users can read/write their own
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }

    // Businesses - public read, authenticated write
    match /businesses/{document=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }

    // Reviews - public read, authenticated create
    match /reviews/{document=**} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.authorId;
    }

    // Insights - read only
    match /insights/{document=**} {
      allow read: if request.auth != null;
    }
  }
}
```

- [ ] Publish rules

---

## 📱 Test the Integration

### Create Test User (Firebase Console Method)

1. [ ] Firebase Console → Authentication
2. [ ] Click "Add user"
3. [ ] Email: `test@example.com`
4. [ ] Password: `Test@123456`
5. [ ] Add user

### Test in Mobile App

**Test Sign Up:**

1. [ ] Run app: `flutter run`
2. [ ] Click "Sign Up"
3. [ ] Enter:
   - Name: `John Doe`
   - Email: `john@example.com`
   - Password: `Test@123456`
   - Role: `consumer`
4. [ ] Click "Sign Up"
5. [ ] Should navigate to dashboard
6. [ ] Check Firebase Console → Authentication (user appears)
7. [ ] Check Firebase Console → Firestore → users collection (document exists)

**Test Login:**

1. [ ] Click profile → logout
2. [ ] Click "Login"
3. [ ] Enter email: `john@example.com`, password: `Test@123456`
4. [ ] Click "Login"
5. [ ] Should navigate to dashboard
6. [ ] Verify role-based dashboard appears

**Test Different Roles:**

1. [ ] Sign up with `business@example.com` → Should get business_owner role
2. [ ] Sign up with `lgu@example.com` → Should get lgu_officer role
3. [ ] Verify different dashboards load for each role

**Test Error Handling:**

1. [ ] Try sign up with weak password (< 6 chars)
   - [ ] Should show: "Password must be at least 6 characters"
2. [ ] Try login with wrong password
   - [ ] Should show: "Invalid password"
3. [ ] Try sign up with existing email
   - [ ] Should show: "Email already registered"

---

## 🔍 Verification Points

### After Setup

- [ ] `google-services.json` exists in `android/app/`
- [ ] Firebase Console shows Android app registered
- [ ] Authentication enabled (Email/Password)
- [ ] Firestore Database created
- [ ] Security rules deployed

### After First Test

- [ ] New user appears in Firebase Authentication
- [ ] User document appears in Firestore `users` collection
- [ ] Document contains all fields (uid, name, email, role, etc.)
- [ ] User can login with correct password
- [ ] User cannot login with wrong password
- [ ] Role-based dashboard appears after login

---

## 🆘 Troubleshooting

### "Firebase not initialized"

- [ ] Verify `google-services.json` in `android/app/`
- [ ] Run: `flutter clean`
- [ ] Run: `flutter pub get`
- [ ] Rebuild: `flutter run`

### "google-services.json not found"

- [ ] Download from Firebase Console
- [ ] Place in: `android/app/google-services.json`
- [ ] Make sure file path is correct

### "SHA-1 mismatch error"

- [ ] Get correct SHA-1: `keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android`
- [ ] Update in Firebase Console
- [ ] Re-download `google-services.json`

### "Permission denied" when writing to Firestore

- [ ] Check Firestore security rules
- [ ] Ensure rules allow authenticated users to write to `/users/{uid}`
- [ ] If in test mode, rules allow all access (default)

### "User profile not found" on login

- [ ] User document not created during signup
- [ ] Check Firestore `users` collection
- [ ] Try signing up again

### App crashes on signup

- [ ] Check logcat: `flutter logs`
- [ ] Verify email format is valid
- [ ] Verify password is at least 6 characters
- [ ] Check Firebase quota limits

---

## 📊 Expected Firestore Structure

After running the app, you should see:

```
Firestore Database
└── users (collection)
    └── {firebase-uid} (document)
        ├── uid: "firebase-uid"
        ├── name: "John Doe"
        ├── email: "john@example.com"
        ├── role: "consumer"
        ├── createdAt: Timestamp
        ├── updatedAt: Timestamp
        ├── profileImage: null
        ├── phone: null
        ├── location: null
        └── isVerified: false
```

---

## 🚀 Next Steps After Setup

1. **Test thoroughly** - Verify all sign up/login scenarios work
2. **Add more collections** - Create `businesses`, `reviews`, `insights`
3. **Set up Firestore listeners** - Real-time data updates
4. **Configure cloud functions** - Auto-generate insights, send notifications
5. **Deploy to production** - Use production security rules

---

## 📚 Documentation

- **Setup Guide**: [FIREBASE_SETUP_GUIDE.md](FIREBASE_SETUP_GUIDE.md)
- **Implementation Summary**: [FIREBASE_INTEGRATION_SUMMARY.md](FIREBASE_INTEGRATION_SUMMARY.md)
- **Code**: [mobile/lib/services/api_service.dart](mobile/lib/services/api_service.dart)

---

## ✨ What Changed From Before

| Feature           | Before (Mock)           | After (Firebase)     |
| ----------------- | ----------------------- | -------------------- |
| User Storage      | Local SharedPreferences | Firebase + Firestore |
| Authentication    | Fake token              | Real Firebase Auth   |
| User Data         | Not persistent          | Cloud stored         |
| Multi-device      | ❌ Not synced           | ✅ Auto-synced       |
| Scalability       | Limited                 | Unlimited            |
| Security          | Basic                   | Enterprise-grade     |
| Real-time updates | ❌ No                   | ✅ Yes               |

---

**Status**: ✅ Ready for Firebase Setup  
**Last Updated**: January 20, 2026  
**Tests**: All passing
