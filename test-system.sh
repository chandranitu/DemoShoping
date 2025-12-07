#!/bin/bash

# System Testing Script
# Tests the full flow: Register -> Login -> List Products -> Add to Cart -> Place Order

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

BASE_URL="http://localhost:8080"

echo -e "${BLUE}=========================================${NC}"
echo -e "${BLUE}Starting System Test${NC}"
echo -e "${BLUE}=========================================${NC}"

# 1. Register User
echo -e "\n${BLUE}[1/5] Registering User...${NC}"
REGISTER_RESPONSE=$(curl -s -X POST "$BASE_URL/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "testuser@example.com",
    "password": "Password123!",
    "firstName": "Test",
    "lastName": "User"
  }')

echo "Response: $REGISTER_RESPONSE"

# 2. Login
echo -e "\n${BLUE}[2/5] Logging in...${NC}"
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "testuser@example.com",
    "password": "Password123!"
  }')

echo "Response: $LOGIN_RESPONSE"

# Extract Token (using grep/sed as jq might not be installed)
TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
    echo -e "${RED}Failed to get token!${NC}"
    exit 1
fi

echo -e "${GREEN}Token received!${NC}"

# 3. List Products
echo -e "\n${BLUE}[3/5] Listing Products...${NC}"
PRODUCTS_RESPONSE=$(curl -s -X GET "$BASE_URL/api/shopping/products?page=0&size=5" \
  -H "Authorization: Bearer $TOKEN")

echo "Response: $PRODUCTS_RESPONSE"

# Extract a Product ID (assuming ID 1 exists from dummy data)
PRODUCT_ID=1

# 4. Add to Cart
echo -e "\n${BLUE}[4/5] Adding to Cart...${NC}"
CART_RESPONSE=$(curl -s -X POST "$BASE_URL/api/shopping/cart" \
  -H "Authorization: Bearer $TOKEN" \
  -H "X-User-Id: 1" \
  -H "Content-Type: application/json" \
  -d '{
    "productId": 1,
    "quantity": 2
  }')

echo "Response: $CART_RESPONSE"

# 5. Place Order
echo -e "\n${BLUE}[5/5] Placing Order...${NC}"
ORDER_RESPONSE=$(curl -s -X POST "$BASE_URL/api/orders" \
  -H "Authorization: Bearer $TOKEN" \
  -H "X-User-Id: 1" \
  -H "Content-Type: application/json" \
  -d '{
    "shippingAddress": {
      "street": "123 Test St",
      "city": "Test City",
      "state": "TS",
      "zipCode": "12345",
      "country": "Testland"
    },
    "paymentMethod": "CREDIT_CARD"
  }')

echo "Response: $ORDER_RESPONSE"

echo -e "\n${GREEN}=========================================${NC}"
echo -e "${GREEN}Test Complete!${NC}"
echo -e "${GREEN}=========================================${NC}"
