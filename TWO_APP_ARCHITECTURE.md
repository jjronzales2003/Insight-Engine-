# Insight Engine - Two-App Architecture

## Overview

The Insight Engine system has been separated into **two distinct applications**:

### 1. **User App** (mobile_user/) - Read-Only Access

- **Purpose**: Browse businesses, read reviews, view insights
- **Target Users**: Residents, tourists, general public
- **Permissions**: Read-only access to Firebase database
- **Features**:
  - Browse businesses by category and municipality
  - Search businesses
  - View business details
  - Read customer reviews
  - View sentiment analysis
  - Explore featured businesses

### 2. **Admin App** (mobile_admin/) - Full Management Access

- **Purpose**: Manage all data, analytics, and system operations
- **Target Users**: System administrators, business managers
- **Permissions**: Full read/write access to Firebase database
- **Features**:
  - Comprehensive admin dashboard
  - Manage businesses (create, edit, delete)
  - Moderate reviews (approve, reject)
  - View analytics and insights
  - Generate AI-powered recommendations
  - Monitor system performance

## Key Benefits of Two-App Architecture

✅ **Security**: Regular users can't accidentally modify data
✅ **Performance**: Each app optimized for specific use case
✅ **Clarity**: Simpler user interface for end-users
✅ **Maintenance**: Easier to update admin features separately
✅ **Scalability**: Independent deployment and versioning

---

## Shared Firebase Database

Both apps connect to the **same Firebase Firestore database** with these collections:

### Collections:

- `businesses` - Business listings and information
- `reviews` - Customer reviews and ratings
- `insights` - AI-generated sentiment analysis
- `users` - User accounts and profiles

### Firestore Security Rules:

```javascript
// User App: Read-only access
// Admin App: Full access with admin authentication
```

---

## User App (mobile_user/)

### Installation & Setup

1. **Navigate to user app directory**:

   ```bash
   cd "c:\Users\user\Insight Engine guimaras\mobile_user"
   ```

2. **Install dependencies**:

   ```bash
   flutter pub get
   ```

3. **Run on device**:
   ```bash
   flutter run
   ```

### App Structure

```
mobile_user/
├── lib/
│   ├── main.dart                  # App entry point
│   ├── firebase_options.dart      # Firebase configuration
│   ├── screens/
│   │   ├── home_screen.dart       # Main browse screen
│   │   ├── business_list_screen.dart
│   │   ├── business_detail_screen.dart
│   │   └── review_list_screen.dart
│   ├── services/
│   │   └── firebase_service.dart  # Read-only Firebase operations
│   └── models/
└── android/
    └── app/
        └── google-services.json    # Firebase config
```

### Features

#### 1. Home Screen

- Featured businesses carousel
- Category grid (Restaurants, Hotels, Tourism, etc.)
- Quick search functionality

#### 2. Business List

- Filter by category
- Filter by municipality
- Search businesses by name
- View ratings and review counts

#### 3. Business Details

- Business information (name, location, contact)
- Average rating and reviews
- Sentiment analysis
- Customer reviews with sentiment tags

#### 4. Reviews

- Read approved reviews
- View sentiment (Positive, Negative, Neutral)
- Sort by date

### Navigation

```
/ (Home) → Browse categories → Business list → Business details
```

---

## Admin App (mobile_admin/)

### Installation & Setup

1. **Navigate to admin app directory**:

   ```bash
   cd "c:\Users\user\Insight Engine guimaras\mobile_admin"
   ```

2. **Install dependencies**:

   ```bash
   flutter pub get
   ```

3. **Run on device**:
   ```bash
   flutter run
   ```

### App Structure

```
mobile_admin/
├── lib/
│   ├── main.dart                      # App entry point (admin-only)
│   ├── firebase_options.dart
│   ├── screens/
│   │   ├── admin_login_screen.dart    # Admin authentication
│   │   └── admin_dashboard_screen.dart # Main admin interface
│   ├── services/
│   │   ├── auth_service.dart          # Admin authentication
│   │   └── api_service.dart           # Full CRUD operations
│   └── models/
└── android/
    └── app/
        └── google-services.json
```

### Login Credentials

**Test Admin Account:**

- Email: `admin@insight.com`
- Password: `admin123`

### Dashboard Features

#### 1. Analytics Tab

- Total users, businesses, reviews
- Average rating
- User growth chart
- Platform health metrics

#### 2. Businesses Tab

- Search and filter businesses
- View top-rated businesses
- Add/Edit/Delete businesses
- Manage business verification

#### 3. Reviews Tab

- Review moderation queue
- Approve or reject reviews
- Sentiment analysis distribution
- Filter by sentiment

#### 4. Insights Tab

- Top review categories
- Trending topics
- Municipality performance comparison
- AI-generated insights

#### 5. Settings Tab

- Account management
- System preferences
- Support and documentation
- Logout

---

## Firebase Configuration

### Shared Setup

Both apps use the **same Firebase project** and configuration:

**Files to verify:**

- `mobile_user/android/app/google-services.json`
- `mobile_admin/android/app/google-services.json`
- `mobile_user/lib/firebase_options.dart`
- `mobile_admin/lib/firebase_options.dart`

### Firestore Collections Structure

#### businesses

```json
{
  "name": "string",
  "type": "string",
  "description": "string",
  "location": "string",
  "municipality": "string",
  "averageRating": "number",
  "totalReviews": "number",
  "verified": "boolean",
  "image": "string",
  "contact": "string",
  "email": "string"
}
```

#### reviews

```json
{
  "business": "string (business ID)",
  "authorName": "string",
  "rating": "number (1-5)",
  "title": "string",
  "content": "string",
  "sentiment": "string (positive/negative/neutral)",
  "sentimentScore": "number",
  "status": "string (pending/approved/rejected)",
  "createdAt": "timestamp"
}
```

---

## Development Workflow

### Running Both Apps Simultaneously

**Terminal 1 - User App:**

```bash
cd "c:\Users\user\Insight Engine guimaras\mobile_user"
flutter run
```

**Terminal 2 - Admin App:**

```bash
cd "c:\Users\user\Insight Engine guimaras\mobile_admin"
flutter run
```

### Testing Workflow

1. **Admin creates business** → Mobile_admin app
2. **Admin approves reviews** → Mobile_admin app
3. **User browses businesses** → Mobile_user app
4. **User reads reviews** → Mobile_user app

### Building for Production

**User App:**

```bash
cd mobile_user
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

**Admin App:**

```bash
cd mobile_admin
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## Security Considerations

### User App

- ✅ No authentication required for browsing
- ✅ Read-only Firebase access
- ✅ No create/update/delete operations
- ✅ Only displays approved content

### Admin App

- ✅ Admin authentication required
- ✅ Email: admin@insight.com
- ✅ Password protection
- ✅ Session management
- ✅ Role-based access control

### Firestore Rules (Recommended)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Public read access for users
    match /{document=**} {
      allow read: if true;
    }

    // Admin write access (implement proper auth)
    match /{document=**} {
      allow write: if request.auth != null
                   && request.auth.token.email == 'admin@insight.com';
    }
  }
}
```

---

## Troubleshooting

### Common Issues

#### 1. Firebase Not Initialized

**Solution**: Ensure `google-services.json` exists in both apps

#### 2. Build Errors

**Solution**: Run `flutter clean` then `flutter pub get`

#### 3. Can't Login to Admin

**Solution**: Use exact credentials: `admin@insight.com` / `admin123`

#### 4. No Data Showing

**Solution**: Check Firebase connection and Firestore data exists

### Clean Build

```bash
# User App
cd mobile_user
flutter clean
flutter pub get
flutter run

# Admin App
cd mobile_admin
flutter clean
flutter pub get
flutter run
```

---

## Deployment

### Google Play Store

**Two Separate Apps:**

1. **Insight Engine** - User app (com.guimaras.insight.mobile_user)
2. **Insight Engine Admin** - Admin app (com.guimaras.insight.mobile_admin)

### App Store Listings

**User App:**

- Name: "Insight Engine - Guimaras"
- Description: "Browse and discover businesses in Guimaras Province"
- Category: Travel & Local

**Admin App:**

- Name: "Insight Engine - Admin Panel"
- Description: "Management dashboard for Insight Engine administrators"
- Category: Business

---

## Future Enhancements

### User App

- [ ] Add user reviews submission (with moderation)
- [ ] Save favorite businesses
- [ ] Push notifications for new businesses
- [ ] Offline mode with caching
- [ ] Map view of businesses

### Admin App

- [ ] Bulk operations (approve multiple reviews)
- [ ] Advanced analytics dashboard
- [ ] Export data to CSV/PDF
- [ ] Multi-admin support with roles
- [ ] Real-time notifications
- [ ] Automated sentiment analysis triggers

---

## Support

### User App Issues

- Report via app store reviews
- Email: support@insightengine.com

### Admin App Issues

- Internal support ticket system
- Contact: admin@insightengine.com

---

## Quick Reference

| Feature             | User App  | Admin App   |
| ------------------- | --------- | ----------- |
| Browse businesses   | ✅        | ✅          |
| Search              | ✅        | ✅          |
| View reviews        | ✅        | ✅          |
| Add/Edit businesses | ❌        | ✅          |
| Moderate reviews    | ❌        | ✅          |
| Analytics dashboard | ❌        | ✅          |
| Authentication      | Optional  | Required    |
| Database access     | Read-only | Full access |

---

**Last Updated**: January 22, 2026
**Version**: 2.0.0 (Two-App Architecture)
