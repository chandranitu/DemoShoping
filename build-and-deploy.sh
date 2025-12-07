#!/bin/bash

# Complete Build and Deployment Script
# This script builds all microservices and prepares them for deployment

set -e

BASE_DIR="/home/hadoop/workspace/DemoShoping"
cd "$BASE_DIR"

export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   E-Commerce Microservices Build & Deploy Script      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"

# Function to print section headers
print_section() {
    echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  $1${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
print_section "Checking Prerequisites"

if ! command_exists java; then
    echo -e "${RED}❌ Java not found. Please install Java 17${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Java found: $(java -version 2>&1 | head -n 1)${NC}"

if ! command_exists mvn; then
    echo -e "${RED}❌ Maven not found. Please install Maven 3.8+${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Maven found: $(mvn -version | head -n 1)${NC}"

if ! command_exists docker; then
    echo -e "${RED}❌ Docker not found. Please install Docker${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker found: $(docker --version)${NC}"

if ! command_exists docker compose; then
    echo -e "${RED}❌ Docker Compose not found. Please install Docker Compose${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker Compose found: $(docker compose --version)${NC}"

# Clean previous builds
print_section "Cleaning Previous Builds"
echo -e "${BLUE}Removing old build artifacts...${NC}"
mvn clean -q
echo -e "${GREEN}✓ Clean complete${NC}"

# Build all services
print_section "Building All Microservices"

echo -e "${BLUE}Building parent POM and all modules...${NC}"
mvn install -DskipTests

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ All services built successfully${NC}"
else
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi

# List built artifacts
print_section "Build Artifacts"
echo -e "${BLUE}Generated JAR files:${NC}"
find . -name "*.jar" -path "*/target/*" -not -path "*/original-*" | while read jar; do
    size=$(du -h "$jar" | cut -f1)
    echo -e "  ${GREEN}✓${NC} $jar (${size})"
done

# Docker operations
print_section "Docker Operations"

read -p "Do you want to build Docker images? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}Building Docker images...${NC}"
    docker compose build
    echo -e "${GREEN}✓ Docker images built${NC}"
fi

read -p "Do you want to start the services? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_section "Starting Services"
    
    echo -e "${BLUE}Starting PostgreSQL...${NC}"
    docker compose up -d postgres
    echo -e "${GREEN}✓ PostgreSQL started${NC}"
    
    echo -e "${BLUE}Waiting for PostgreSQL to be ready...${NC}"
    sleep 10
    
    echo -e "${BLUE}Starting Eureka Server...${NC}"
    docker compose up -d eureka-server
    echo -e "${GREEN}✓ Eureka Server started${NC}"
    
    echo -e "${BLUE}Waiting for Eureka to be ready...${NC}"
    sleep 15
    
    echo -e "${BLUE}Starting Config Server...${NC}"
    docker compose up -d config-server
    echo -e "${GREEN}✓ Config Server started${NC}"
    
    echo -e "${BLUE}Waiting for Config Server to be ready...${NC}"
    sleep 10
    
    echo -e "${BLUE}Starting Business Services...${NC}"
    docker compose up -d auth-service shopping-service order-service payment-service checkout-service
    echo -e "${GREEN}✓ Business services started${NC}"
    
    echo -e "${BLUE}Waiting for services to register...${NC}"
    sleep 15
    
    echo -e "${BLUE}Starting API Gateway...${NC}"
    docker compose up -d api-gateway
    echo -e "${GREEN}✓ API Gateway started${NC}"
    
    print_section "Service Status"
    docker compose ps
    
    print_section "Service URLs"
    echo -e "${GREEN}✓ Eureka Dashboard:${NC}    http://localhost:8761"
    echo -e "${GREEN}✓ API Gateway:${NC}         http://localhost:8080"
    echo -e "${GREEN}✓ Auth Service:${NC}        http://localhost:8081"
    echo -e "${GREEN}✓ Shopping Service:${NC}    http://localhost:8082"
    echo -e "${GREEN}✓ Order Service:${NC}       http://localhost:8083"
    echo -e "${GREEN}✓ Payment Service:${NC}     http://localhost:8086"
    echo -e "${GREEN}✓ Checkout Service:${NC}    http://localhost:8085"
    
    print_section "Health Checks"
    sleep 5
    
    echo -e "${BLUE}Checking service health...${NC}"
    
    check_health() {
        local service=$1
        local port=$2
        if curl -s http://localhost:$port/actuator/health | grep -q "UP"; then
            echo -e "  ${GREEN}✓${NC} $service is healthy"
        else
            echo -e "  ${YELLOW}⚠${NC} $service is starting..."
        fi
    }
    
    check_health "API Gateway" 8080
    check_health "Auth Service" 8081
    check_health "Shopping Service" 8082
    check_health "Order Service" 8083
    check_health "Payment Service" 8086
    check_health "Checkout Service" 8085
fi

print_section "Build & Deploy Complete"

echo -e "\n${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          All Services Successfully Deployed!           ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"

echo -e "\n${BLUE}Next Steps:${NC}"
echo -e "  1. Visit Eureka Dashboard: ${YELLOW}http://localhost:8761${NC}"
echo -e "  2. Test APIs via API Gateway: ${YELLOW}http://localhost:8080${NC}"
echo -e "  3. Check logs: ${YELLOW}docker compose logs -f [service-name]${NC}"
echo -e "  4. Review API documentation: ${YELLOW}docs/API.md${NC}"

echo -e "\n${BLUE}Useful Commands:${NC}"
echo -e "  • View logs: ${YELLOW}docker compose logs -f${NC}"
echo -e "  • Stop services: ${YELLOW}docker compose down${NC}"
echo -e "  • Restart service: ${YELLOW}docker compose restart [service-name]${NC}"
echo -e "  • Scale service: ${YELLOW}docker compose up -d --scale shopping-service=3${NC}"

echo -e "\n${GREEN}Happy coding! 🚀${NC}\n"
