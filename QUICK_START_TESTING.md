# 🚀 QUICK START - Testing Insight Engine App

## Device Connection

```bash
# Verify device is connected
flutter devices

# Expected output: RMX3910 device listed as available
```

## Running the App

```bash
cd "c:\Users\user\Insight Engine guimaras\mobile"
flutter run
```

## Test Accounts (Create via Signup)

### Consumer Account

- **Email**: consumer@example.com
- **Password**: Password123!
- **Role**: Consumer
- **Dashboard**: Blue interface with Browse, Review, Search, Insights

### Business Owner Account

- **Email**: owner@example.com
- **Password**: Password123!
- **Role**: Business Owner
- **Dashboard**: Green interface with analytics and management tools

### LGU Officer Account

- **Email**: lgu@example.com
- **Password**: Password123!
- **Role**: LGU Officer
- **Dashboard**: Purple interface with administrative tools

## Key Features to Test

### 1. Authentication Flow

- [ ] Launch app → shows Login screen
- [ ] Click "Sign up here" → Registration form
- [ ] Fill form with email, password, name, role
- [ ] Click Register → Redirects to appropriate dashboard
- [ ] Logout and login → Same dashboard appears

### 2. Consumer Dashboard

- [ ] Welcome message displays user name
- [ ] 4 quick action cards visible
- [ ] Click "Browse Providers" → Goes to Providers list
- [ ] Click "Write Review" → Goes to write review screen
- [ ] FAB button → Opens write review screen
- [ ] Profile icon → Opens user profile

### 3. Business Owner Dashboard

- [ ] Business name displays
- [ ] 4 analytics cards show metrics:
  - Total Reviews
  - Average Rating
  - Positive count
  - Negative count
- [ ] 4 management options available
- [ ] Refresh button updates data
- [ ] Profile icon → Opens user profile

### 4. LGU Officer Dashboard

- [ ] Municipality dropdown shows all 5 municipalities
- [ ] Selecting municipality changes displayed stats
- [ ] 4 statistics cards update
- [ ] 6 administrative tools available
- [ ] Download FAB visible

### 5. Providers Screen

- [ ] All providers display in list
- [ ] Tap provider → Shows details
- [ ] Municipality filter works
- [ ] Type filter works
- [ ] Search functionality works

### 6. Reviews System

- [ ] View reviews for a provider
- [ ] Submit new review with rating
- [ ] Review displays with sentiment
- [ ] User can see own reviews

### 7. Navigation

- [ ] All navigation buttons work
- [ ] Back button returns to previous screen
- [ ] Profile screen accessible from all dashboards
- [ ] Logout functionality works

## Hot Reload Testing

```bash
# While app is running, press:
# 'r' - Hot reload (updates code without restarting)
# 'R' - Hot restart (full app restart)
# 'q' - Quit
```

## Debugging

```bash
# View logs
flutter logs

# Run with debug info
flutter run --verbose

# Run release build (optimized)
flutter run --release
```

## Build Outputs

```
Debug APK: mobile/build/app/outputs/flutter-apk/app-debug.apk
Release APK: mobile/build/app/outputs/flutter-apk/app-release.apk
```

## App Architecture Summary

```
Main Entry → Flutter Initializes Firebase
    ↓
GoRouter Redirect Check
    ├─ Not Logged In → LoginScreen
    │
    └─ Logged In → Fetch User Role
        ├─ 'consumer' → ConsumerDashboard
        ├─ 'business_owner' → BusinessOwnerDashboard
        └─ 'lgu_officer' → LGUDashboard
```

## Backend APIs (Must be running)

```
Backend Server: http://192.168.1.32:5000/api
AI Engine: http://192.168.1.32:5001
```

## File Locations

- **Main app**: `mobile/lib/main.dart`
- **Dashboards**: `mobile/lib/screens/`
  - `consumer_dashboard.dart`
  - `business_owner_dashboard.dart`
  - `lgu_dashboard.dart`
- **API Service**: `mobile/lib/services/api_service.dart`
- **Models**: `mobile/lib/models/`

## Expected UI Colors

- **Consumer**: Blue (#1976D2)
- **Business Owner**: Green (#388E3C)
- **LGU Officer**: Purple (#7B1FA2)

## Troubleshooting

### App won't launch

- Check `flutter doctor` output
- Verify device is connected: `flutter devices`
- Try `flutter clean` then `flutter run`

### Firebase errors

- Check `firebase_options.dart` is generated
- Verify Firebase project ID: insightengine-ef27e-4c2eb
- Check internet connection

### API connection errors

- Verify backend is running on http://192.168.1.32:5000
- Check backend IP in `api_service.dart`
- Ensure mobile device and backend are on same network

### setState errors

- All async operations have mounted checks
- Should not see "setState called after dispose" errors

## Performance Tips

- App uses hot reload for fast development iteration
- Provider lists are paginated to prevent lag
- Images are cached locally
- API calls include error handling

## Next Development Steps

1. Test all role-based features
2. Verify API endpoints work correctly
3. Test sentiment analysis on reviews
4. Optimize UI for smaller screens
5. Add offline functionality
6. Prepare for app store submission

---

**Status**: ✅ **Ready for Testing**
**Device**: RMX3910
**Framework**: Flutter 3.0+
**Architecture**: Complete 3-tier (Mobile/Backend/AI)
