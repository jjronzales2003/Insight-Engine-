#!/bin/bash
# Firebase Setup Script for Insight Engine Backend

echo "🚀 Insight Engine Firebase Setup"
echo "=================================="
echo ""

# Check if backend directory exists
if [ ! -d "backend" ]; then
    echo "❌ Error: backend directory not found"
    echo "Please run this script from the project root"
    exit 1
fi

cd backend

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "📝 Creating .env file from .env.example..."
    cp .env.example .env
    echo "✅ .env created"
    echo ""
    echo "⚠️  IMPORTANT: Edit backend/.env and add:"
    echo "   GOOGLE_APPLICATION_CREDENTIALS=./firebase-service-account.json"
    echo "   FIREBASE_DATABASE_URL=https://insightengine-ef27e.firebaseio.com"
    echo ""
else
    echo "✅ .env file already exists"
fi

# Check if firebase service account exists
if [ ! -f "firebase-service-account.json" ]; then
    echo ""
    echo "⚠️  firebase-service-account.json NOT FOUND"
    echo ""
    echo "Steps to get it:"
    echo "1. Go to Firebase Console: https://console.firebase.google.com"
    echo "2. Select project: insightengine-ef27e"
    echo "3. Settings → Service Accounts → Node.js"
    echo "4. Click 'Generate New Private Key'"
    echo "5. Save the JSON as: backend/firebase-service-account.json"
    echo ""
else
    echo "✅ firebase-service-account.json found"
fi

# Install dependencies
echo ""
echo "📦 Installing dependencies..."
if npm install; then
    echo "✅ Dependencies installed"
else
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo ""
echo "=================================="
echo "✅ Setup Complete!"
echo ""
echo "Next steps:"
echo "1. Ensure firebase-service-account.json is in backend/"
echo "2. Update backend/.env with FIREBASE_DATABASE_URL"
echo "3. Run: npm run dev"
echo ""
echo "To test: curl http://localhost:5000/api/health"
