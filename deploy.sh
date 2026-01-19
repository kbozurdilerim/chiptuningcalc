#!/bin/bash

# Zorlu ECU Chiptuning Calculator Deployment Script
echo "🚗 Zorlu ECU Chiptuning Calculator Deployment"
echo "=============================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create data directory and copy database
print_status "Setting up data directory..."
mkdir -p data

# Copy chiptuning database if it exists in parent directory
if [ -f "../chiptuning-database.json" ]; then
    print_status "Copying chiptuning database..."
    cp ../chiptuning-database.json data/
    print_success "Database copied successfully"
else
    print_warning "Main database not found, using sample data"
fi

# Stop existing containers
print_status "Stopping existing containers..."
docker-compose down

# Build and start containers
print_status "Building and starting containers..."
docker-compose up --build -d

# Wait for services to be ready
print_status "Waiting for services to start..."
sleep 10

# Check if services are running
if docker-compose ps | grep -q "Up"; then
    print_success "Services are running!"
    
    # Display service status
    echo ""
    print_status "Service Status:"
    docker-compose ps
    
    echo ""
    print_success "🎉 Deployment completed successfully!"
    echo ""
    echo "📱 Access the application:"
    echo "   🌐 Web Interface: http://localhost"
    echo "   🔧 API Health: http://localhost/health"
    echo "   📊 API Stats: http://localhost/api/stats"
    echo ""
    echo "🐳 Docker Commands:"
    echo "   View logs: docker-compose logs -f"
    echo "   Stop: docker-compose down"
    echo "   Restart: docker-compose restart"
    echo ""
    
    # Show logs for a few seconds
    print_status "Recent logs:"
    docker-compose logs --tail=20
    
else
    print_error "Failed to start services"
    print_status "Checking logs..."
    docker-compose logs
    exit 1
fi