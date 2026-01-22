# GitHub Copilot Custom Instructions for Insight Engine

This workspace contains a mobile-focused application called **Insight Engine** - an AI-powered evaluation platform for Guimaras products and services.

## Project Overview

**Insight Engine** is a comprehensive system with:

- **Mobile App** (Flutter) - Cross-platform mobile application for iOS and Android
- **Backend API** (Node.js/Express) - RESTful API with MongoDB database
- **AI Engine** (Python) - NLP-based sentiment analysis and recommendations

## Development Guidelines

### When Working on Backend

- Follow Express.js best practices
- Use async/await for asynchronous operations
- Implement proper error handling and validation
- Add appropriate authentication/authorization
- Document API endpoints with clear request/response examples
- Use MongoDB indexes for query optimization

### When Working on Mobile App

- Follow Flutter best practices
- Use Material Design components
- Implement proper state management
- Handle network requests gracefully
- Test on both iOS and Android
- Optimize for performance and battery usage

### When Working on AI Engine

- Write clean, documented Python code
- Use established NLP libraries (spaCy, NLTK, TextBlob)
- Optimize for batch processing
- Include confidence scores in predictions
- Test models with diverse input

## Project Structure Knowledge

```
backend/          - Node.js API (port 5000)
mobile/           - Flutter app (iOS & Android)
ai-engine/        - Python Flask server (port 5001)
docs/             - Project documentation
```

## Key Technologies

- **Mobile**: Flutter, Dart, Provider for state management
- **Backend**: Node.js, Express.js, MongoDB, JWT
- **AI**: Python, Flask, TextBlob, spaCy, NLTK
- **Deployment**: Docker, Docker Compose, AWS/Google Cloud

## Environment Variables

Each service has `.env.example` files. Copy to `.env` and configure:

- **Backend**: PORT, MONGODB_URI, JWT_SECRET, CORS_ORIGIN, AI_ENGINE_URL
- **Mobile**: API_BASE_URL
- **AI Engine**: FLASK_ENV, AI_ENGINE_PORT

## Running the Project

### Development

```bash
# Terminal 1 - Backend
cd backend && npm run dev

# Terminal 2 - Mobile App
cd mobile && flutter run

# Terminal 3 - AI Engine
cd ai-engine && python app.py
```

### With Docker

```bash
docker-compose up -d
```

## Common Tasks

### Adding a New API Endpoint

1. Create model if needed in `backend/src/models/`
2. Create controller method in `backend/src/controllers/`
3. Add route in appropriate `backend/src/routes/` file
4. Call from mobile app using `api_service.dart`

### Adding a New Screen

1. Create screen in `mobile/lib/screens/`
2. Create models in `mobile/lib/models/` if needed
3. Add service calls in `mobile/lib/services/`
4. Update navigation in `mobile/lib/main.dart`

### Adding AI Analysis Feature

1. Add logic to `ai-engine/sentiment_analyzer.py` or `recommendation_engine.py`
2. Create Flask endpoint in `ai-engine/app.py`
3. Call from backend API endpoint in `backend/src/`

## Testing Requirements

- Write tests for critical business logic
- Ensure 80%+ code coverage for backend
- Test API endpoints with different inputs
- Validate AI model outputs
- Test mobile app on both iOS and Android

## Code Quality Standards

- Use ESLint for JavaScript
- Follow PEP 8 for Python
- Use Dart style guidelines for mobile
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions focused and modular

## Deployment Notes

- Use environment variables for sensitive data
- Database migrations should be tested
- Mobile app builds optimized for production
- AI models versioned and documented
- Monitoring and logging configured
- Test on both app stores before release

## Database

MongoDB with the following collections:

- **users** - User accounts and profiles
- **businesses** - Business listings
- **reviews** - Customer reviews and ratings
- **insights** - AI-generated insights

## Important Files

- [README.md](../README.md) - Full project documentation
- [DEVELOPMENT.md](../DEVELOPMENT.md) - Development setup guide
- [DEPLOYMENT.md](../DEPLOYMENT.md) - Deployment instructions
- [CONTRIBUTING.md](../CONTRIBUTING.md) - Contribution guidelines

## Quick Help

When the user asks to:

- **Add a feature**: Suggest the files to modify and provide code structure
- **Debug an issue**: Ask for error messages and check relevant logs
- **Deploy**: Reference DEPLOYMENT.md and provide step-by-step instructions
- **Set up**: Direct to DEVELOPMENT.md and help with environment variables

## Important Reminders

- Always test changes locally before deployment
- Keep dependencies up to date
- Document API changes
- Backup database before migrations
- Monitor application logs in production
- Test mobile app on target devices and emulators
