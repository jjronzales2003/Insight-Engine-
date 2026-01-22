# Insight Engine Authentication Architecture

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────┐
│              INSIGHT ENGINE MOBILE APP                  │
│  (Flutter - iOS & Android)                              │
└──────────────────────────┬──────────────────────────────┘
                           │
                ┌──────────▼──────────┐
                │   API SERVICE       │
                │  (api_service.dart) │
                └──────────┬──────────┘
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
   ┌────▼────┐        ┌────▼────┐      ┌────▼────┐
   │FIREBASE │        │FIRESTORE│      │SHARED   │
   │  AUTH   │        │ DATABASE│      │PREFS    │
   └─────────┘        └─────────┘      │(Offline)│
        │                  │            └────────┘
        │                  │
   ┌────▼──────────────────▼────┐
   │  GOOGLE FIREBASE CLOUD     │
   │  (Cloud Authentication +   │
   │   Cloud Database)          │
   └────────────────────────────┘
```

---

## 🔄 Authentication Flow

### Sign Up Flow

```
User Input
│ (name, email, password, role)
│
▼
┌──────────────────────────────┐
│ VALIDATION                   │
│ - Check fields not empty     │
│ - Validate email format      │
│ - Check password >= 6 chars  │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ FIREBASE AUTH                │
│ - Create user account        │
│ - Hash password securely     │
│ - Generate user UID          │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ FIRESTORE                    │
│ - Create /users/{uid}        │
│ - Store user metadata        │
│ - Set timestamps             │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ TOKEN GENERATION             │
│ - Get Firebase ID Token      │
│ - Store in SharedPreferences │
│ - Cache user data locally    │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ RETURN TO APP                │
│ - Success message            │
│ - Navigate to dashboard      │
│ - Set user context           │
└──────────────────────────────┘
```

### Login Flow

```
User Input
│ (email, password)
│
▼
┌──────────────────────────────┐
│ VALIDATION                   │
│ - Check fields not empty     │
│ - Validate format            │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ FIREBASE AUTH                │
│ - Verify credentials         │
│ - Compare password hash      │
│ - Generate user session      │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ FIRESTORE LOOKUP             │
│ - Fetch /users/{uid}         │
│ - Get user role              │
│ - Get user metadata          │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ TOKEN GENERATION             │
│ - Get Firebase ID Token      │
│ - Store in SharedPreferences │
│ - Cache user data locally    │
└──────────┬───────────────────┘
           │
           ▼
┌──────────────────────────────┐
│ ROLE-BASED ROUTING           │
│ - Check user role            │
│ - Navigate to dashboard      │
│ - Load role-specific UI      │
└──────────────────────────────┘
```

---

## 📊 User Document Structure in Firestore

### Collection: `users`

```
Collection Path: /users
├── Document ID: "firebase-user-uid-12345"
│   ├── uid: "firebase-user-uid-12345" (String)
│   ├── name: "John Doe" (String)
│   ├── email: "john@example.com" (String)
│   ├── role: "consumer" (String)
│   │   ├── "consumer" - Regular user
│   │   ├── "business_owner" - Business listing owner
│   │   └── "lgu_officer" - Local government unit officer
│   ├── createdAt: 2026-01-20 (Timestamp)
│   ├── updatedAt: 2026-01-20 (Timestamp)
│   ├── profileImage: null (String or null)
│   ├── phone: null (String or null)
│   ├── location: null (String or null)
│   └── isVerified: false (Boolean)
│
├── Document ID: "firebase-user-uid-67890"
│   └── ... (same structure for another user)
│
└── ... (more user documents)
```

---

## 🔐 Security Model

### Authentication Security

1. **Firebase Authentication**
   - Industry-standard password hashing (bcrypt)
   - SSL/TLS encryption for all communications
   - Two-factor authentication available
   - Rate limiting on login attempts
   - Automatic session management

2. **Token Management**
   - ID Tokens: Short-lived (1 hour)
   - Refresh Tokens: Managed automatically by Firebase
   - Tokens used for API calls
   - Token invalidation on logout

3. **Password Requirements**
   - Minimum 6 characters
   - Firebase enforces strong passwords
   - Cannot reuse recent passwords
   - Automatic expiration policies

### Data Security (Firestore Rules)

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Users can only read/write their own documents
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }

    // Businesses - public read, authenticated write
    match /businesses/{docId} {
      allow read: if true;
      allow create, update: if request.auth != null;
      allow delete: if request.auth.uid == resource.data.ownerId;
    }

    // Reviews - public read, authenticated create
    match /reviews/{docId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.authorId;
    }
  }
}
```

---

## 🌐 Role-Based Access Control (RBAC)

### User Roles

| Role               | Dashboard          | Permissions                                      | Features                             |
| ------------------ | ------------------ | ------------------------------------------------ | ------------------------------------ |
| **consumer**       | Consumer View      | Read reviews, Write reviews, Rate businesses     | Browse, Search, Review, Rating       |
| **business_owner** | Business Dashboard | Manage listings, View analytics, Respond reviews | Create business, Analytics, Insights |
| **lgu_officer**    | LGU Dashboard      | View municipal data, Generate reports            | Municipality insights, Reporting     |

### Role Assignment Logic

```dart
String determineRole(String email) {
  if (email.contains('business')) return 'business_owner';
  if (email.contains('lgu')) return 'lgu_officer';
  return 'consumer'; // default
}
```

---

## 💾 Data Persistence

### Offline Support

The app uses a hybrid approach:

1. **Real-time Firestore Data**
   - Live user documents
   - Real-time business data
   - Instant reviews and ratings

2. **Local SharedPreferences Cache**
   - User basic info
   - Authentication token
   - Role information
   - Last login data

### Sync Strategy

```
Online Mode (Default):
├── Read from Firestore
├── Write to Firestore
├── Cache locally
└── Listen for real-time updates

Offline Mode (Automatic):
├── Read from SharedPreferences
├── Queue writes locally
└── Sync when online
```

---

## 🔧 API Service Implementation

### Main Methods

#### 1. Register

```dart
register(
  name: "John Doe",
  email: "john@example.com",
  password: "Password123",
  role: "consumer"
)
```

**Does**:

- Creates Firebase user
- Creates Firestore document
- Generates ID token
- Caches locally

**Returns**: `{token, user: {uid, name, email, role}}`

#### 2. Login

```dart
login(
  email: "john@example.com",
  password: "Password123"
)
```

**Does**:

- Authenticates with Firebase
- Fetches user from Firestore
- Determines role
- Generates ID token
- Caches locally

**Returns**: `{token, user: {uid, name, email, role}}`

#### 3. Logout

```dart
logout()
```

**Does**:

- Signs out from Firebase
- Clears local cache
- Invalidates token

#### 4. getCurrentUser

```dart
getCurrentUser()
```

**Does**:

- Checks Firebase session
- Fetches from Firestore if online
- Falls back to cache if offline

**Returns**: `{uid, name, email, role, profileImage}`

#### 5. VerifyToken

```dart
verifyToken()
```

**Does**:

- Validates current token
- Checks Firebase session

**Returns**: `true/false`

---

## 🚨 Error Handling

### Firebase Auth Errors

| Error Code           | Message                        | Cause               |
| -------------------- | ------------------------------ | ------------------- |
| user-not-found       | Email not registered           | User doesn't exist  |
| wrong-password       | Invalid password               | Password incorrect  |
| email-already-in-use | Email already registered       | User already exists |
| weak-password        | Password is too weak           | < 6 characters      |
| invalid-email        | Invalid email address          | Format incorrect    |
| user-disabled        | User account has been disabled | Admin action        |

### App-Level Errors

- Field validation errors
- Network connectivity errors
- Firestore access denied
- Token expiration
- User profile not found

---

## 🔄 Integration with UI

### Login Screen

- Calls `ApiService.login()`
- Shows error messages for auth failures
- Stores token in app state
- Navigates to dashboard on success

### Sign Up Screen

- Calls `ApiService.register()`
- Validates input before submission
- Shows loading state during auth
- Redirects to login or dashboard

### Dashboard Screens

- Call `ApiService.getCurrentUser()`
- Display different UI based on role
- Use token for API calls
- Listen for user changes

### Logout

- Calls `ApiService.logout()`
- Clears app state
- Returns to login screen

---

## 🧪 Testing Scenarios

### Scenario 1: New User Registration

```
1. Open app → Sign Up
2. Enter: name, email, password, role
3. Click Sign Up
4. ✅ User created in Firebase Auth
5. ✅ Document created in Firestore
6. ✅ Navigate to dashboard
```

### Scenario 2: Existing User Login

```
1. Open app → Login
2. Enter: email, password
3. Click Login
4. ✅ Authenticated with Firebase
5. ✅ Fetched from Firestore
6. ✅ Role determined
7. ✅ Navigate to role-specific dashboard
```

### Scenario 3: Invalid Credentials

```
1. Open app → Login
2. Enter: wrong email/password
3. Click Login
4. ✅ Show error message
5. ✅ Stay on login screen
```

### Scenario 4: Offline Login

```
1. Turn off internet
2. Open app → Login
3. ✅ Use cached credentials
4. ✅ Show cached dashboard
5. ✅ Queue sync for when online
```

---

## 📈 Scalability

Firebase automatically handles:

- ✅ Thousands of concurrent users
- ✅ Global geographic distribution
- ✅ Automatic backups
- ✅ Database replication
- ✅ Load balancing
- ✅ Zero downtime scaling

---

## 🔄 Migration from Mock Auth

### What Changed

| Component    | Before      | After         |
| ------------ | ----------- | ------------- |
| Storage      | Local only  | Cloud + Local |
| Auth         | Fake tokens | Real Firebase |
| Multi-device | ❌ No       | ✅ Yes        |
| Data sync    | Manual      | Automatic     |
| Security     | Basic       | Enterprise    |

### Backward Compatibility

- Existing mock tokens no longer work
- Users need to register/login again
- Local cache cleared on update
- No data migration needed

---

## 🎯 Benefits

✅ **Secure**: Industry-standard authentication  
✅ **Scalable**: Handles millions of users  
✅ **Real-time**: Instant data updates  
✅ **Offline**: Works without internet  
✅ **Automatic**: No manual backend setup  
✅ **Mobile-first**: Optimized for Flutter  
✅ **Enterprise**: Production-ready  
✅ **Cost-effective**: Free tier available

---

## 📚 See Also

- [FIREBASE_SETUP_GUIDE.md](FIREBASE_SETUP_GUIDE.md) - Detailed setup
- [FIREBASE_SETUP_CHECKLIST.md](FIREBASE_SETUP_CHECKLIST.md) - Setup checklist
- [api_service.dart](mobile/lib/services/api_service.dart) - Implementation
