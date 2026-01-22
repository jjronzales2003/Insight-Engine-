# Insight Engine - Development Guide

## Quick Start

### Prerequisites

- Node.js v18+
- Python 3.9+
- Firebase account with Firestore database
- Flutter SDK (for mobile development)
- Android Studio & SDK (for Android development)
- Xcode (for iOS development on macOS)

### Running All Services

#### Option 1: Separate Terminals

**Terminal 1 - Backend:**

```bash
cd backend
npm install
npm run dev
```

**Terminal 2 - Mobile App:**

```bash
cd mobile
flutter pub get
flutter run
```

**Terminal 3 - AI Engine:**

```bash
cd ai-engine
python -m venv venv
source venv/Scripts/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

#### Option 2: Docker (Recommended)

```bash
docker-compose up -d
```

Access:

Access:

- Backend: http://localhost:5000
- AI Engine: http://localhost:5001

## Development Workflow

### Backend Development

1. Create new model in `backend/src/models/`
2. Create controller in `backend/src/controllers/`
3. Add routes in `backend/src/routes/`
4. Import Firebase config in your model

Example:

```javascript
// 1. Model
const { db } = require("../config/firebase");
class MyModel {
  static async create(data) {
    const ref = db.collection("mycollection").doc();
    await ref.set(data);
    return { ...data, _id: ref.id };
  }
}
module.exports = MyModel;

// 2. Controller
exports.create = async (req, res) => {
  /* logic */
};

// 3. Routes
router.post("/", controller.create);
```

### Mobile App Development (Flutter)

1. Create screen in `lib/screens/`
2. Create models in `lib/models/`
3. Add service calls in `lib/services/`
4. Update routes in `lib/main.dart`

Example:

```dart
// 1. Service
class MyService {
  Future<List<T>> getData() async { /* api call */ }
}

// 2. Screen/Widget
class MyScreen extends StatefulWidget {
  @override
  State<MyScreen> createState() => _MyScreenState();
}

// 3. Navigation
Navigator.push(context, MaterialPageRoute(builder: (_) => MyScreen()));
```

### AI Engine Development

1. Add analysis logic to `sentiment_analyzer.py`
2. Update recommendations in `recommendation_engine.py`
3. Add new endpoints to `app.py`

Example:

```python
@app.route('/api/new-endpoint', methods=['POST'])
def new_endpoint():
    data = request.json
    result = analyze(data)
    return jsonify(result)
```

## Testing

### Backend

```bash
cd backend
npm test
```

### Mobile App

```bash
cd mobile
flutter test
```

### AI Engine

```bash
cd ai-engine
pytest
```

## Debugging

### Backend (Node.js)

```bash
node --inspect src/index.js
```

Then open chrome://inspect

### Frontend (React)

Use React Developer Tools browser extension

### AI Engine (Python)

```bash
python -m pdb app.py
```

## Database Management

### MongoDB Connection

Local: `mongodb://localhost:27017/insight-engine`
Atlas: Update MONGODB_URI in .env

### Creating Indexes

```javascript
// In MongoDB shell
db.reviews.createIndex({ business: 1, createdAt: -1 });
db.businesses.createIndex({ location: 1, type: 1 });
```

## API Testing

### Using cURL

```bash
# Create review
curl -X POST http://localhost:5000/api/reviews \
  -H "Content-Type: application/json" \
  -d '{"business":"...","rating":5,"title":"Great!",...}'
```

### Using Postman

Import and test all endpoints with provided configurations

### Using Insomnia

REST client with environment variables support

## Performance Monitoring

### Backend Monitoring

```javascript
// Add in app.js
const morgan = require("morgan");
app.use(morgan("combined"));
```

### Frontend Performance

```javascript
import { measureWebVitals } from "web-vitals";
measureWebVitals(console.log);
```

### Database Monitoring

Use MongoDB Atlas Dashboard or Compass

## Common Issues

### Port Already in Use

```bash
# Find and kill process
lsof -i :5000  # macOS/Linux
netstat -ano | findstr :5000  # Windows
```

### MongoDB Connection Error

- Ensure MongoDB is running
- Check MONGODB_URI in .env
- Verify network access if using Atlas

### CORS Error

- Check CORS_ORIGIN in backend .env
- Verify frontend URL matches

### Token Expiration

- Refresh token endpoint implemented
- Check JWT_EXPIRE in .env

## Deployment Checklist

- [ ] Update environment variables
- [ ] Build frontend: `npm run build`
- [ ] Test all APIs
- [ ] Set up MongoDB Atlas
- [ ] Configure cloud hosting
- [ ] Set up CI/CD pipeline
- [ ] Enable HTTPS
- [ ] Set up monitoring
- [ ] Plan backup strategy

## Resources

- [Express.js Docs](https://expressjs.com/)
- [React Documentation](https://react.dev/)
- [Flutter Guide](https://flutter.dev/docs)
- [MongoDB Manual](https://docs.mongodb.com/manual/)
- [Flask Documentation](https://flask.palletsprojects.com/)

## Support

For questions or issues, refer to documentation or create a GitHub issue.
