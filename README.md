# Insight Engine - AI-Powered Evaluation Platform for Guimaras

A comprehensive mobile application for collecting, analyzing, and visualizing customer feedback on products and service providers in Guimaras Province.

## 📋 Project Overview

The Insight Engine is designed to address the lack of a centralized evaluation system for Guimaras businesses. It integrates:

- **Mobile Application** (Flutter) - Cross-platform accessibility for Android and iOS
- **Backend API** (Node.js/Express) - Robust server infrastructure and REST APIs
- **AI Engine** (Python) - Natural Language Processing for sentiment analysis
- **Database** (MongoDB) - Flexible storage for reviews, ratings, and user data

## 🎯 Key Features

### For Consumers/Tourists

- Browse businesses by category and location
- Read verified reviews and ratings
- Filter by municipality (Buenavista, Jordan, Nueva Valencia, San Lorenzo, Sibunag)
- View AI-generated insights and sentiment analysis

### For Business Owners

- Create and manage business listings
- View comprehensive analytics of customer feedback
- Monitor sentiment trends
- Receive AI-driven recommendations for improvement
- Access business performance insights

### For Local Government Units (LGUs)

- Access consolidated insights for tourism planning
- Monitor service quality across provinces
- View municipal-level analytics
- Support policy formulation with data-driven insights

## 🏗️ Project Structure

```
Insight Engine guimaras/
├── backend/                    # Node.js/Express API
│   ├── src/
│   │   ├── models/            # MongoDB schemas
│   │   ├── routes/            # API endpoints
│   │   ├── controllers/       # Business logic
│   │   ├── middleware/        # Auth, validation
│   │   ├── config/            # Database config
│   │   └── index.js           # Express app
│   ├── package.json
│   └── .env.example
│
├── mobile/                     # Flutter Mobile Application (iOS & Android)
│   ├── lib/
│   │   ├── screens/           # Mobile screens
│   │   ├── models/            # Data models
│   │   ├── services/          # API services
│   │   ├── config/            # Configuration
│   │   └── main.dart
│   ├── android/               # Android configuration
│   ├── ios/                   # iOS configuration
│   ├── pubspec.yaml
│   └── .env.example
│
├── ai-engine/                 # Python NLP & Analytics
│   ├── sentiment_analyzer.py  # Sentiment analysis
│   ├── recommendation_engine.py
│   ├── app.py                # Flask server
│   ├── requirements.txt
│   └── .env.example
│
└── docs/                      # Documentation
```

## 🛠️ Technology Stack

Mobile-first approach using Flutter and Material Design

- **Flutter** (v3.0+) - Cross-platform mobile app for iOS and Android
- Native Material Design UI optimized for mobile devices
- Responsive layouts for various phone screen sizes

### Backend

- **Node.js** (v18+) with **Express.js** (v4.18)
- **Firebase Firestore** - NoSQL document database
- **JWT** - Authentication
- **bcryptjs** - Password hashing

### AI/ML

- **Python** (3.9+) with **Flask**
- **spaCy** - NLP
- **NLTK** - Natural Language Processing
- **TextBlob** - Sentiment Analysis
- **scikit-learn** - Machine Learning

### Deployment

- **AWS** or **Google Cloud** - Cloud hosting
- **Docker** - Containerization
- **GitHub Actions** - CI/CD

## 📦 Installation & Setup

### Prerequisites

- Node.js (v18+)
- Python (v3.9+)
- Flutter SDK (v3.0+)
- Firebase account with Firestore database
- Git

### Backend Setup

1. Navigate to backend directory:

```bash
cd backend
```

2. Install dependencies:

```bash
npm install
```

3. Create `.env` file from `.env.example`:

```bash
cp .env.example .env
```

4. Update `.env` with your Firebase configuration:

```
PORT=5000
JWT_SECRET=your_secret_key
FIREBASE_SERVICE_ACCOUNT_KEY={...your-service-account-json...}
FIREBASE_DATABASE_URL=https://your-project.firebaseio.com
```

5. Start the server:

```bash
npm run dev
```

Backend runs on `http://localhost:5000`

### Web Frontend Setup

1. Navigate to web-frontend directory:

```bash
cd web-frontend
```

2. Install dependencies:

```bash
npm install
```

3. Create `.env` file:

```bash
cp .env.example .env
```

4. Start development server:

```bash
npm start
```

Web app runs on `http://localhost:3000`

### Mobile App Setup

1. Navigate to mobile-app directory:

```bash
cd mobile-app
```

2. Get Flutter dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

### AI Engine Setup

1. Navigate to ai-engine directory:

```bash
cd ai-engine
```

2. Create virtual environment:

```bash
python -m venv venv
source venv/Scripts/activate  # On Windows
```

3. Install dependencies:

```bash
pip install -r requirements.txt
```

4. Start Flask server:

```bash
python app.py
```

AI Engine runs on `http://localhost:5001`

## 📡 API Endpoints

### Authentication

- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login
- `POST /api/auth/logout` - User logout

### Businesses

- `GET /api/businesses` - Get all businesses
- `POST /api/businesses` - Create business
- `GET /api/businesses/:id` - Get business details
- `PUT /api/businesses/:id` - Update business
- `DELETE /api/businesses/:id` - Delete business
- `GET /api/businesses/:id/reviews` - Get business reviews

### Reviews

- `POST /api/reviews` - Create review
- `GET /api/reviews` - Get all reviews
- `GET /api/reviews/:id` - Get review details
- `PUT /api/reviews/:id` - Update review
- `DELETE /api/reviews/:id` - Delete review
- `POST /api/reviews/:id/helpful` - Mark as helpful

### Insights

- `GET /api/insights/:businessId` - Get business insights
- `GET /api/insights/municipality/:municipality` - Get municipal insights
- `POST /api/insights/:businessId/analyze` - Trigger sentiment analysis

### AI Engine

- `POST /api/analyze-sentiment` - Analyze sentiment of reviews
- `POST /api/get-recommendations` - Get AI recommendations
- `POST /api/analyze-business-reviews` - Comprehensive business analysis

## 🔐 Authentication

The system uses JWT (JSON Web Tokens) for authentication:

1. User logs in with email and password
2. Backend returns JWT token
3. Token stored in localStorage (web) or secure storage (mobile)
4. Token included in Authorization header for protected endpoints

## 📊 Database Schema

### User

```javascript
{
  (name,
    email,
    password(hashed),
    role,
    phone,
    location,
    businessName,
    businessType,
    profilePicture,
    createdAt,
    updatedAt);
}
```

### Business

```javascript
{
  (name,
    type,
    description,
    location,
    municipality,
    owner,
    contact,
    email,
    website,
    averageRating,
    totalReviews,
    verified,
    image,
    createdAt,
    updatedAt);
}
```

### Review

```javascript
{
  (business,
    author,
    rating,
    title,
    content,
    sentiment,
    sentimentScore,
    categories,
    helpful,
    unhelpful,
    verified,
    status,
    createdAt,
    updatedAt);
}
```

### Insight

```javascript
{
  (business,
    analysisDate,
    totalReviews,
    averageRating,
    sentimentDistribution,
    commonThemes,
    recommendationScore,
    keyInsights,
    suggestedImprovements,
    createdAt,
    updatedAt);
}
```

## 🤖 AI/ML Features

### Sentiment Analysis

- Classifies reviews as positive, negative, or neutral
- Provides confidence scores
- Uses TextBlob and spaCy for NLP

### Recommendation Engine

- Analyzes review content for patterns
- Generates actionable recommendations
- Identifies improvement opportunities
- Highlights business strengths

### Theme Extraction

- Identifies common topics in reviews
- Extracts keywords and themes
- Tracks sentiment by topic

## 🧪 Testing

### Backend Tests

```bash
cd backend
npm test
```

### Frontend Tests

```bash
cd web-frontend
npm test
```

### Mobile Tests

```bash
cd mobile-app
flutter test
```

## 📈 Performance Optimization

- Frontend: React lazy loading, code splitting
- Backend: Database indexing, caching
- Mobile: Efficient data fetching, offline support
- AI: Batch processing, model optimization

## 🚀 Deployment

### Docker Deployment

Build containers:

```bash
docker-compose up -d
```

### Cloud Deployment

1. **Backend** - Deploy to AWS EC2, Heroku, or Google Cloud Run
2. **Frontend** - Deploy to Vercel, Netlify, or AWS S3 + CloudFront
3. **Mobile** - Deploy to Google Play Store and Apple App Store
4. **AI Engine** - Deploy to AWS Lambda or Google Cloud Functions

## 📝 Environment Variables

Copy `.env.example` to `.env` in each directory and update values:

**Backend (.env)**

```
PORT=5000
MONGODB_URI=mongodb://...
JWT_SECRET=your_secret
CORS_ORIGIN=http://localhost:3000
AI_ENGINE_URL=http://localhost:5001
```

**Web Frontend (.env)**

```
REACT_APP_API_URL=http://localhost:5000/api
```

**AI Engine (.env)**

```
AI_ENGINE_PORT=5001
FLASK_ENV=development
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see LICENSE file for details.

## 👥 Team

Developed for Guimaras Province to enhance tourism and local business evaluation.

## 📞 Support

For issues, questions, or suggestions:

- Create an issue on GitHub
- Contact the development team
- Visit the documentation

## 🙏 Acknowledgments

- Guimaras Provincial Government
- Tourism Office of Guimaras
- Local Business Communities
- Technology Partners

---

**Last Updated**: January 2026
**Version**: 1.0.0
