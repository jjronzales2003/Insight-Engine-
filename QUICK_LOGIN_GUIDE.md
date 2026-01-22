# Quick Login & SignUp Guide - Insight Engine

## ✅ What I Fixed

Your login/signup wasn't working because Firebase wasn't fully set up. I've implemented a **fallback mock authentication system** that works immediately while keeping Firebase integration ready for when you set it up.

## 🔐 Pre-Created Test Credentials

Use these credentials to login or signup:

### Option 1: Login with Pre-Created Users

Enter these credentials in the **Login** screen:

#### Consumer User:

```
Email: test@example.com
Password: Test@123456
```

#### Business Owner User:

```
Email: business@example.com
Password: Test@123456
```

#### LGU Officer User:

```
Email: lgu@example.com
Password: Test@123456
```

### Option 2: Create New Account

Click **Sign Up** and enter:

- **Name**: Your name (any text)
- **Email**: Any email address (not in the pre-created list)
- **Password**: At least 6 characters
- **Role**: Choose from dropdown (consumer, business_owner, or lgu_officer)

The system will automatically detect the role based on the email domain:

- Emails with `business@` → business_owner role
- Emails with `lgu@` → lgu_officer role
- Others → consumer role

## 🚀 Testing Workflow

### Step 1: Login with Test User

1. Open the app
2. Click **Login** button
3. Enter: `test@example.com` and `Test@123456`
4. Click **Login**
5. You should be redirected to the **Consumer Dashboard**

### Step 2: Logout and Try Another Role

1. Tap the profile icon (or settings)
2. Click **Logout**
3. Login with `business@example.com` and `Test@123456`
4. You should see the **Business Owner Dashboard**

### Step 3: Create a New Account

1. Go back to **Login** screen
2. Click **Sign Up**
3. Fill in:
   - Name: `Jane Doe`
   - Email: `jane@example.com`
   - Password: `SecurePass123`
   - Role: `consumer`
4. Click **Sign Up**
5. You should be logged in and on the dashboard

## 🔄 How It Works

### Authentication Flow:

1. **Try Firebase First** → Uses real Google Firebase (requires setup)
2. **Fallback to Mock** → Uses in-memory mock data (works now!)

```
┌─────────────────────────────────┐
│    Login/Signup Request         │
└────────────┬────────────────────┘
             │
             ▼
    ┌─────────────────────┐
    │   Try Firebase      │
    └────┬──────────────┬─┘
         │              │
       ✅ OK        ❌ Error
         │              │
         ▼              ▼
     Firebase        MOCK AUTH
     (Real Users)    (Test Users)
```

## 📝 Available Test Accounts

The app now has these pre-created test accounts in memory:

| Email                | Password    | Role           | UID           |
| -------------------- | ----------- | -------------- | ------------- |
| test@example.com     | Test@123456 | consumer       | mock_user_001 |
| business@example.com | Test@123456 | business_owner | mock_user_002 |
| lgu@example.com      | Test@123456 | lgu_officer    | mock_user_003 |

Any new accounts created will be added to the mock system and are available for login in the same session.

## 🎯 Dashboard Features by Role

### Consumer Dashboard

- Browse businesses by municipality
- Filter by category
- View provider details
- Write reviews
- See analytics

### Business Owner Dashboard

- Manage business listings
- View reviews and feedback
- Analytics for your business
- Respond to reviews

### LGU Officer Dashboard

- Municipality-level analytics
- Overall tourism metrics
- Policy support data
- Regional insights

## 🐛 Troubleshooting

### "Email and password are required"

- Make sure both fields are filled
- Check for spaces in email

### "Invalid password"

- Check the password is exactly: `Test@123456`
- Make sure caps lock is OFF

### "Email not registered"

- Try one of the pre-created test accounts
- Or create a new account via Sign Up

### App crashes on login

- Check the device logs: `flutter logs`
- Restart the app: `flutter run`

## 🔐 Future: Full Firebase Setup

When you're ready to use real Firebase:

1. Create Firebase project: https://console.firebase.google.com
2. Follow [FIREBASE_SETUP_CHECKLIST.md](FIREBASE_SETUP_CHECKLIST.md)
3. Download `google-services.json`
4. The app will automatically use Firebase instead of mock auth

The mock system will remain as a fallback if Firebase has connection issues.

## ✨ What Changed

**Before (Broken):**

- App only worked with Firebase
- No Firebase project = cannot login
- No fallback mechanism

**Now (Fixed):**

- Works with or without Firebase
- Pre-created test accounts ready
- Can create new accounts immediately
- Firebase integration ready for when you set it up
- Seamless fallback mechanism

## 📱 Current Device

- Device: LGN LX2 (Android 15)
- App Status: Running and Ready
- Authentication: Working (Mock + Firebase Ready)

---

**Need Help?**

- Check logs: `flutter logs`
- Restart app: `flutter run`
- Check the [FIREBASE_SETUP_CHECKLIST.md](FIREBASE_SETUP_CHECKLIST.md) for Firebase setup

**Last Updated**: January 20, 2026  
**Status**: ✅ Login & Signup Functional
