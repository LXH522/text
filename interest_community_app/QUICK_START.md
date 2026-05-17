# Quick Start Guide

## Prerequisites

Before starting, ensure you have the following installed:
- Node.js 18+ 
- Flutter SDK 3.0+
- PostgreSQL 15+
- Docker (optional)

## Option 1: Manual Setup

### Step 1: Start PostgreSQL

```bash
docker run -d \
  --name interest_community_db \
  -e POSTGRES_DB=interest_community \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -p 5432:5432 \
  postgres:15
```

### Step 2: Setup Backend

```bash
cd backend
npm install
npm run dev
```

The backend will start on http://localhost:3000

### Step 3: Setup Frontend

```bash
cd frontend
flutter pub get
flutter run
```

## Option 2: Docker Compose

```bash
docker-compose up -d
```

This will start both PostgreSQL and the backend automatically.

## Database Initialization

The database tables are automatically created when the backend starts. If you need to manually initialize:

```bash
cd backend
node src/scripts/initDb.js
```

## Verify Installation

### Backend Health Check
```bash
curl http://localhost:3000/
```

Expected response:
```json
{"message":"Interest Community API is running"}
```

### Test Registration
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"password123"}'
```

## Common Issues

### Database Connection Error
- Ensure PostgreSQL is running
- Check .env file has correct database credentials
- Verify database "interest_community" exists

### Port Already in Use
- Change PORT in backend/.env
- Update the corresponding port in Flutter's API service

### Flutter Dependencies Error
```bash
cd frontend
flutter clean
flutter pub get
flutter pub upgrade
```

## Project Structure Overview

```
interest_community_app/
├── backend/          # Node.js + Express API
├── frontend/         # Flutter mobile app
├── docker-compose.yml
├── setup.sh         # Quick setup script
└── README.md        # Full documentation
```

## Next Steps

1. ✅ Review the complete README.md
2. ✅ Run the setup script: `bash setup.sh`
3. ✅ Start exploring the codebase
4. ✅ Test all API endpoints
5. ✅ Build your Flutter app

Happy coding! 🚀
