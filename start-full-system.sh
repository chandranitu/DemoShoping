#!/bin/bash

# Master Startup Script
# Order: Database -> Backend -> Frontend

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=========================================${NC}"
echo -e "${BLUE}   Starting E-Commerce Platform   ${NC}"
echo -e "${BLUE}=========================================${NC}"

# 1. Start Database
echo -e "\n${GREEN}[1/3] Starting Database...${NC}"
docker compose up -d postgres
echo "Waiting for Database to initialize..."
sleep 10

# 2. Start Backend Services
echo -e "\n${GREEN}[2/3] Starting Backend Microservices...${NC}"
echo "Starting Eureka Server..."
docker compose up -d eureka-server
sleep 15

echo "Starting Config Server..."
docker compose up -d config-server
sleep 15

echo "Starting Business Services (Auth, Shopping, Order)..."
docker compose up -d auth-service shopping-service order-service
sleep 15

echo "Starting API Gateway..."
docker compose up -d api-gateway
sleep 10

echo -e "${GREEN}✓ Backend Services Started!${NC}"
docker compose ps

# 3. Start Frontend
echo -e "\n${GREEN}[3/3] Starting Frontend...${NC}"
echo "Installing frontend dependencies..."
cd frontend
npm install

echo -e "\n${BLUE}=========================================${NC}"
echo -e "${GREEN}   System Ready! Starting React App...   ${NC}"
echo -e "${BLUE}=========================================${NC}"
echo "The application will open at: http://localhost:3000"
echo "Use the following credentials to login:"
echo "Email: testuser@example.com"
echo "Password: Password123!"

# Start React App
npm start
