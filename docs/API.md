# API Documentation

## Base URL
```
http://localhost:8080/api
```

All requests go through the API Gateway.

## Authentication

Most endpoints require authentication via JWT token in the Authorization header:
```
Authorization: Bearer <JWT_TOKEN>
```

## Response Format

### Success Response
```json
{
  "success": true,
  "data": { ... },
  "message": "Operation successful"
}
```

### Error Response
```json
{
  "success": false,
  "error": "Error message",
  "timestamp": "2025-12-07T07:33:26Z",
  "path": "/api/endpoint"
}
```

---

## Auth Service APIs

### 1. Register User
**POST** `/api/auth/register`

Register a new user with email and password.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "SecurePass123!",
  "firstName": "John",
  "lastName": "Doe"
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "data": {
    "id": 1,
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "provider": "LOCAL",
    "roles": ["USER"]
  },
  "message": "User registered successfully"
}
```

**Error Responses:**
- `400 Bad Request` - Invalid input or email already exists
- `500 Internal Server Error` - Server error

---

### 2. Login
**POST** `/api/auth/login`

Authenticate user and receive JWT token.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "SecurePass123!"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "type": "Bearer",
    "expiresIn": 86400,
    "user": {
      "id": 1,
      "email": "user@example.com",
      "firstName": "John",
      "lastName": "Doe",
      "roles": ["USER"]
    }
  },
  "message": "Login successful"
}
```

**Error Responses:**
- `401 Unauthorized` - Invalid credentials
- `400 Bad Request` - Missing required fields

---

### 3. OAuth2 Login (Google)
**GET** `/oauth2/authorization/google`

Redirects to Google OAuth2 login page.

**Flow:**
1. User clicks "Login with Google"
2. Redirected to Google login
3. After successful authentication, redirected back to: `/login/oauth2/code/google`
4. JWT token returned in response

---

### 4. OAuth2 Login (Facebook)
**GET** `/oauth2/authorization/facebook`

Redirects to Facebook OAuth2 login page.

**Flow:**
1. User clicks "Login with Facebook"
2. Redirected to Facebook login
3. After successful authentication, redirected back to: `/login/oauth2/code/facebook`
4. JWT token returned in response

---

### 5. Get Current User
**GET** `/api/auth/user`

Get currently authenticated user details.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": 1,
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "provider": "LOCAL",
    "roles": ["USER"],
    "createdAt": "2025-12-01T10:00:00Z"
  }
}
```

**Error Responses:**
- `401 Unauthorized` - Invalid or expired token

---

### 6. Refresh Token
**POST** `/api/auth/refresh`

Refresh an expired JWT token.

**Request Body:**
```json
{
  "refreshToken": "refresh_token_here"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "token": "new_jwt_token",
    "type": "Bearer",
    "expiresIn": 86400
  }
}
```

---

### 7. Logout
**POST** `/api/auth/logout`

Logout current user (invalidate token).

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Logout successful"
}
```

---

## Shopping Service APIs

### 1. Get All Products
**GET** `/api/shopping/products`

Get list of all products with optional filtering and pagination.

**Query Parameters:**
- `page` (optional): Page number (default: 0)
- `size` (optional): Page size (default: 20)
- `category` (optional): Filter by category ID
- `search` (optional): Search in product name/description
- `minPrice` (optional): Minimum price filter
- `maxPrice` (optional): Maximum price filter
- `sort` (optional): Sort field (name, price, createdAt)
- `direction` (optional): Sort direction (asc, desc)

**Example:**
```
GET /api/shopping/products?page=0&size=10&category=1&minPrice=10&maxPrice=100&sort=price&direction=asc
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "content": [
      {
        "id": 1,
        "name": "Wireless Headphones",
        "description": "High-quality wireless headphones with noise cancellation",
        "price": 79.99,
        "stockQuantity": 50,
        "category": {
          "id": 1,
          "name": "Electronics"
        },
        "imageUrl": "https://example.com/images/headphones.jpg",
        "createdAt": "2025-12-01T10:00:00Z"
      }
    ],
    "totalElements": 100,
    "totalPages": 10,
    "currentPage": 0,
    "pageSize": 10
  }
}
```

---

### 2. Get Product by ID
**GET** `/api/shopping/products/{id}`

Get detailed information about a specific product.

**Path Parameters:**
- `id`: Product ID

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": 1,
    "name": "Wireless Headphones",
    "description": "High-quality wireless headphones with noise cancellation. Features include 30-hour battery life, Bluetooth 5.0, and premium sound quality.",
    "price": 79.99,
    "stockQuantity": 50,
    "category": {
      "id": 1,
      "name": "Electronics",
      "description": "Electronic devices and accessories"
    },
    "imageUrl": "https://example.com/images/headphones.jpg",
    "createdAt": "2025-12-01T10:00:00Z",
    "updatedAt": "2025-12-05T15:30:00Z"
  }
}
```

**Error Responses:**
- `404 Not Found` - Product not found

---

### 3. Get All Categories
**GET** `/api/shopping/categories`

Get list of all product categories.

**Response:** `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Electronics",
      "description": "Electronic devices and accessories",
      "productCount": 45
    },
    {
      "id": 2,
      "name": "Clothing",
      "description": "Men's and women's clothing",
      "productCount": 120
    }
  ]
}
```

---

### 4. Get Cart Items
**GET** `/api/shopping/cart`

Get current user's shopping cart items.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "product": {
          "id": 1,
          "name": "Wireless Headphones",
          "price": 79.99,
          "imageUrl": "https://example.com/images/headphones.jpg"
        },
        "quantity": 2,
        "subtotal": 159.98
      }
    ],
    "totalItems": 2,
    "totalAmount": 159.98
  }
}
```

---

### 5. Add to Cart
**POST** `/api/shopping/cart`

Add a product to the shopping cart.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Request Body:**
```json
{
  "productId": 1,
  "quantity": 2
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "data": {
    "id": 1,
    "product": {
      "id": 1,
      "name": "Wireless Headphones",
      "price": 79.99
    },
    "quantity": 2,
    "subtotal": 159.98
  },
  "message": "Product added to cart"
}
```

**Error Responses:**
- `400 Bad Request` - Invalid product ID or quantity
- `404 Not Found` - Product not found
- `409 Conflict` - Insufficient stock

---

### 6. Update Cart Item
**PUT** `/api/shopping/cart/{id}`

Update quantity of a cart item.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Path Parameters:**
- `id`: Cart item ID

**Request Body:**
```json
{
  "quantity": 3
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": 1,
    "product": {
      "id": 1,
      "name": "Wireless Headphones",
      "price": 79.99
    },
    "quantity": 3,
    "subtotal": 239.97
  },
  "message": "Cart updated"
}
```

---

### 7. Remove from Cart
**DELETE** `/api/shopping/cart/{id}`

Remove an item from the shopping cart.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Path Parameters:**
- `id`: Cart item ID

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Item removed from cart"
}
```

---

### 8. Clear Cart
**DELETE** `/api/shopping/cart`

Remove all items from the shopping cart.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Cart cleared"
}
```

---

## Order Service APIs

### 1. Place Order
**POST** `/api/orders`

Create a new order from cart items.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Request Body:**
```json
{
  "shippingAddress": {
    "street": "123 Main St",
    "city": "New York",
    "state": "NY",
    "zipCode": "10001",
    "country": "USA"
  },
  "paymentMethod": "CREDIT_CARD",
  "paymentDetails": {
    "cardNumber": "4111111111111111",
    "cardHolder": "John Doe",
    "expiryMonth": "12",
    "expiryYear": "2025",
    "cvv": "123"
  }
}
```

**Response:** `201 Created`
```json
{
  "success": true,
  "data": {
    "id": 1001,
    "orderNumber": "ORD-2025-1001",
    "userId": 1,
    "items": [
      {
        "id": 1,
        "productId": 1,
        "productName": "Wireless Headphones",
        "quantity": 2,
        "price": 79.99,
        "subtotal": 159.98
      }
    ],
    "totalAmount": 159.98,
    "status": "PENDING",
    "shippingAddress": "123 Main St, New York, NY 10001, USA",
    "paymentStatus": "PENDING",
    "createdAt": "2025-12-07T07:33:26Z"
  },
  "message": "Order placed successfully"
}
```

**Error Responses:**
- `400 Bad Request` - Invalid input or empty cart
- `409 Conflict` - Insufficient stock
- `402 Payment Required` - Payment failed

---

### 2. Get All Orders
**GET** `/api/orders`

Get list of current user's orders.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Query Parameters:**
- `page` (optional): Page number (default: 0)
- `size` (optional): Page size (default: 20)
- `status` (optional): Filter by status (PENDING, CONFIRMED, SHIPPED, DELIVERED, CANCELLED)

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "content": [
      {
        "id": 1001,
        "orderNumber": "ORD-2025-1001",
        "totalAmount": 159.98,
        "status": "CONFIRMED",
        "itemCount": 2,
        "createdAt": "2025-12-07T07:33:26Z"
      }
    ],
    "totalElements": 5,
    "totalPages": 1,
    "currentPage": 0
  }
}
```

---

### 3. Get Order by ID
**GET** `/api/orders/{id}`

Get detailed information about a specific order.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Path Parameters:**
- `id`: Order ID

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": 1001,
    "orderNumber": "ORD-2025-1001",
    "userId": 1,
    "items": [
      {
        "id": 1,
        "productId": 1,
        "productName": "Wireless Headphones",
        "quantity": 2,
        "price": 79.99,
        "subtotal": 159.98
      }
    ],
    "totalAmount": 159.98,
    "status": "CONFIRMED",
    "shippingAddress": "123 Main St, New York, NY 10001, USA",
    "payment": {
      "id": 1,
      "amount": 159.98,
      "paymentMethod": "CREDIT_CARD",
      "status": "COMPLETED",
      "transactionId": "TXN-123456789"
    },
    "createdAt": "2025-12-07T07:33:26Z",
    "updatedAt": "2025-12-07T08:00:00Z"
  }
}
```

**Error Responses:**
- `404 Not Found` - Order not found
- `403 Forbidden` - Not authorized to view this order

---

### 4. Get Order Status
**GET** `/api/orders/{id}/status`

Get current status of an order.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Path Parameters:**
- `id`: Order ID

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "orderId": 1001,
    "orderNumber": "ORD-2025-1001",
    "status": "SHIPPED",
    "statusHistory": [
      {
        "status": "PENDING",
        "timestamp": "2025-12-07T07:33:26Z"
      },
      {
        "status": "CONFIRMED",
        "timestamp": "2025-12-07T08:00:00Z"
      },
      {
        "status": "SHIPPED",
        "timestamp": "2025-12-07T10:00:00Z"
      }
    ],
    "estimatedDelivery": "2025-12-10T18:00:00Z"
  }
}
```

---

### 5. Cancel Order
**PUT** `/api/orders/{id}/cancel`

Cancel a pending or confirmed order.

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Path Parameters:**
- `id`: Order ID

**Request Body (optional):**
```json
{
  "reason": "Changed my mind"
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "id": 1001,
    "orderNumber": "ORD-2025-1001",
    "status": "CANCELLED",
    "cancelledAt": "2025-12-07T09:00:00Z"
  },
  "message": "Order cancelled successfully"
}
```

**Error Responses:**
- `400 Bad Request` - Order cannot be cancelled (already shipped/delivered)
- `404 Not Found` - Order not found

---

## Error Codes

| Code | Description |
|------|-------------|
| 400  | Bad Request - Invalid input |
| 401  | Unauthorized - Authentication required |
| 403  | Forbidden - Insufficient permissions |
| 404  | Not Found - Resource not found |
| 409  | Conflict - Resource conflict (e.g., duplicate email) |
| 429  | Too Many Requests - Rate limit exceeded |
| 500  | Internal Server Error - Server error |
| 503  | Service Unavailable - Service temporarily unavailable |

---

## Rate Limiting

API Gateway implements rate limiting:
- **Authenticated users**: 1000 requests per hour
- **Unauthenticated users**: 100 requests per hour

Rate limit headers in response:
```
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 999
X-RateLimit-Reset: 1638360000
```

---

## Pagination

All list endpoints support pagination with the following parameters:
- `page`: Page number (0-indexed)
- `size`: Number of items per page (max: 100)

Response includes pagination metadata:
```json
{
  "content": [...],
  "totalElements": 100,
  "totalPages": 10,
  "currentPage": 0,
  "pageSize": 10,
  "first": true,
  "last": false
}
```

---

## Testing with cURL

### Register a user
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Test123!",
    "firstName": "Test",
    "lastName": "User"
  }'
```

### Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Test123!"
  }'
```

### Get products (with auth)
```bash
curl -X GET http://localhost:8080/api/shopping/products \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Add to cart
```bash
curl -X POST http://localhost:8080/api/shopping/cart \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "productId": 1,
    "quantity": 2
  }'
```

### Place order
```bash
curl -X POST http://localhost:8080/api/orders \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "shippingAddress": {
      "street": "123 Main St",
      "city": "New York",
      "state": "NY",
      "zipCode": "10001",
      "country": "USA"
    },
    "paymentMethod": "CREDIT_CARD"
  }'
```
