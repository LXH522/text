#!/bin/bash

echo "================================"
echo "Interest Community App Setup"
echo "================================"

# Check for required tools
command -v node >/dev/null 2>&1 || { echo "Node.js is required but not installed. Aborting." >&2; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "npm is required but not installed. Aborting." >&2; exit 1; }

# Setup Backend
echo ""
echo "Setting up Backend..."
cd backend

if [ ! -d "node_modules" ]; then
    echo "Installing backend dependencies..."
    npm install
else
    echo "Backend dependencies already installed."
fi

# Create .env if not exists
if [ ! -f ".env" ]; then
    echo "Creating .env file from template..."
    cat > .env << EOF
PORT=3000
NODE_ENV=development
DB_HOST=localhost
DB_PORT=5432
DB_NAME=interest_community
DB_USER=postgres
DB_PASSWORD=postgres
JWT_SECRET=dev-secret-key-change-in-production
JWT_EXPIRES_IN=7d
EOF
    echo ".env file created."
else
    echo ".env file already exists."
fi

cd ..

# Setup Frontend
echo ""
echo "Setting up Frontend..."
cd frontend

if [ ! -f "pubspec.lock" ]; then
    echo "Flutter dependencies will be installed when you run 'flutter pub get'"
else
    echo "Flutter dependencies already installed."
fi

cd ..

echo ""
echo "================================"
echo "Setup Complete!"
echo "================================"
echo ""
echo "Next steps:"
echo ""
echo "1. Start PostgreSQL database:"
echo "   docker run -d --name interest_community_db \\"
echo "     -e POSTGRES_DB=interest_community \\"
echo "     -e POSTGRES_USER=postgres \\"
echo "     -e POSTGRES_PASSWORD=postgres \\"
echo "     -p 5432:5432 \\"
echo "     postgres:15"
echo ""
echo "2. Initialize database:"
echo "   cd backend && node src/scripts/initDb.js"
echo ""
echo "3. Start backend server:"
echo "   cd backend && npm run dev"
echo ""
echo "4. Start Flutter app:"
echo "   cd frontend && flutter pub get && flutter run"
echo ""
echo "Or use Docker Compose to start everything:"
echo "   docker-compose up -d"
echo ""
