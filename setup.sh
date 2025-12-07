#!/bin/bash

# E-Commerce Microservices Setup Script
# This script generates all microservices code structure

set -e

echo "========================================="
echo "E-Commerce Microservices Setup"
echo "========================================="

BASE_DIR="/home/hadoop/workspace/DemoShoping"
cd "$BASE_DIR"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Creating directory structure...${NC}"

# Create Config Server structure
mkdir -p config-server/src/main/java/com/demoshoping/config
mkdir -p config-server/src/main/resources/config

# Create API Gateway structure
mkdir -p api-gateway/src/main/java/com/demoshoping/gateway/{config,filter}
mkdir -p api-gateway/src/main/resources

# Create Auth Service structure
mkdir -p auth-service/src/main/java/com/demoshoping/auth/{controller,service,repository,model,dto,config,security,util}
mkdir -p auth-service/src/main/resources

# Create Shopping Service structure
mkdir -p shopping-service/src/main/java/com/demoshoping/shopping/{controller,service,repository,model,dto,config,exception}
mkdir -p shopping-service/src/main/resources

# Create Order Service structure
mkdir -p order-service/src/main/java/com/demoshoping/order/{controller,service,repository,model,dto,config,exception}
mkdir -p order-service/src/main/resources

echo -e "${GREEN}✓ Directory structure created${NC}"

echo -e "${BLUE}Setup complete!${NC}"
echo ""
echo "Next steps:"
echo "1. Run: ./generate-microservices.sh (to generate all code)"
echo "2. Run: mvn clean install (to build all services)"
echo "3. Run: docker-compose up -d (to start all services)"
echo ""
echo "========================================="
