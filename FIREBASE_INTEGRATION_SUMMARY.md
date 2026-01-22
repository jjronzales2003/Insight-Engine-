# Firebase Integration Summary

## ✅ What's Been Changed

### 1. Updated `api_service.dart`

**Old**: Mock authentication with SharedPreferences only  
**New**: Real Firebase Authentication + Firestore

#### Key Methods:

```dart
// REGISTER - Creates user in Firebase Auth + Firestore
register(name, email, password, role)
  → Firebase user created
  → User document in Firestore/users/{uid}
  → Returns ID token + user data

// LOGIN - Authenticates with Firebase + fetches Firestore data
login(email, password)
  → Firebase authentication
  → Fetches user data from Firestore
  → Returns ID token + user data

// LOGOUT - Clears Firebase session + local storage
logout()
  → Firebase sign out
  → Clears SharedPreferences

// GET_CURRENT_USER - Fetches current Firebase user from Firestore
getCurrentUser()
  → Returns authenticated user data
  → Falls back to local storage if offline

// VERIFY_TOKEN - Checks Firebase session validity
verifyToken()
  → Verifies ID token is still valid
```

### 2. Firestore User Document Structure

When user signs up/logs in, this document is created:

```
Firestore Collection: users
├── Document ID: {firebase-uid}
│   ├── uid: "firebase-user-id"
│   ├── name: "John Doe"
│   ├── email: "john@example.com"
│   ├── role: "consumer" (or "business_owner", "lgu_officer")
│   ├── createdAt: timestamp
│   ├── updatedAt: timestamp
│   ├── profileImage: null
│   ├── phone: null
│   ├── location: null
│   └── isVerified: false
```

### 3. Error Handling

Firebase errors are now properly handled:

- `user-not-found` → "Email not registered"
- `wrong-password` → "Invalid password"
- `email-already-in-use` → "Email already registered"
- `weak-password` → "Password is too weak"
- etc.

---

## 🔧 How to Set Up Firebase

### Quick Start (5 Steps)

1. **Create Firebase Project**
   - Go: https://console.firebase.google.com
   - Create new project

2. **Register Android App**
   - Add Android app to project
   - Download `google-services.json`
   - Place in: `android/app/google-services.json`

3. **Enable Authentication**
   - Firebase Console → Authentication
   - Enable "Email/Password"

4. **Create Firestore Database**
   - Firebase Console → Firestore
   - Create database (production mode with rules below)

5. **Set Firestore Security Rules**
   ```firestore
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth.uid == userId;
       }
       match /businesses/{document=**} {
         allow read: if true;
       }
       match /reviews/{document=**} {
         allow read: if true;
         allow create: if request.auth != null;
       }
     }
   }
   ```

---

## 📱 Testing the Integration

### Test Sign Up

1. Open app on device
2. Click "Sign Up"
3. Enter: name, email, password, role
4. Click "Sign Up"
5. Check Firebase Console → Authentication (user should appear)
6. Check Firebase Console → Firestore → users collection (document should appear)

### Test Login

1. Go back to login
2. Enter email and password from signup
3. Click "Login"
4. Should navigate to dashboard
5. Check app logs for "✅ Login successful"

### Test Logout

1. In dashboard, find logout button
2. Click logout
3. Should return to login screen
4. Verify SharedPreferences cleared

---

## 🛠️ Architecture

```
Mobile App
    ↓
api_service.dart (Authentication methods)
    ↓
Firebase Auth (Validates credentials)
    ↓
Firestore (Stores/retrieves user data)
    ↓
SharedPreferences (Local caching)
```

## 🔐 Security Features

1. **Firebase Auth**: Industry-standard password hashing
2. **ID Tokens**: Secure token-based sessions
3. **Firestore Rules**: User can only read/write their own documents
4. **Password Requirements**: Minimum 6 characters
5. **Email Verification**: Available but optional

---

## 📊 Data Flow

### Sign Up Flow

```
User enters name, email, password
         ↓
    validate input
         ↓
Firebase.createUserWithEmailAndPassword()
         ↓
Create Firestore document at /users/{uid}
         ↓
Get ID token
         ↓
Store locally in SharedPreferences
         ↓
Return to app with user data
         ↓
Navigate to dashboard
```

### Login Flow

```
User enters email, password
         ↓
Firebase.signInWithEmailAndPassword()
         ↓
Fetch user document from Firestore
         ↓
Get ID token
         ↓
Store locally in SharedPreferences
         ↓
Return to app with user data
         ↓
Navigate to dashboard
```

### Offline Access

```
If no internet connection:
         ↓
Use SharedPreferences cached data
         ↓
Show cached user info
         ↓
Sync when online again
```

---

## 🚨 Important Notes

1. **First Time Setup Required**:
   - Must complete Firebase setup BEFORE users can sign up
   - App will fail gracefully if Firebase not initialized

2. **google-services.json Required**:
   - Must be in `android/app/google-services.json`
   - Contains Firebase project configuration
   - Unique per Firebase project

3. **Package Name Match**:
   - Flutter package name must match Firebase console registration
   - Current: `com.example.insight_engine_mobile`

4. **SHA-1 Certificate**:
   - Required for Firebase Android app registration
   - Different per machine/keystore
   - Debug vs Release keystores are different

---

## ✨ Benefits of This Integration

✅ **Real user accounts** - Users stored in Firebase  
✅ **Secure authentication** - Firebase handles password security  
✅ **Scalable** - Firestore automatically scales  
✅ **Real-time** - Listen to data changes in real-time  
✅ **Offline support** - SharedPreferences caching  
✅ **Error handling** - User-friendly error messages  
✅ **Token-based** - Secure API access with ID tokens  
✅ **Role-based access** - Can enforce rules by user role

---

## 📚 See Also

- [FIREBASE_SETUP_GUIDE.md](FIREBASE_SETUP_GUIDE.md) - Detailed setup instructions
- [api_service.dart](mobile/lib/services/api_service.dart) - Implementation details
- [main.dart](mobile/lib/main.dart) - Firebase initialization
