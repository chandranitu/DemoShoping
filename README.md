# E-Commerce Microservices Platform

A scalable, fault-tolerant e-commerce platform built with microservices architecture using Java 17, Spring Boot, React, and PostgreSQL 16.

## 🏗️ Architecture

### Microservices
1. **Auth Service** (Port: 8081)
   - OAuth2 authentication with Google & Facebook
   - JWT token generation and validation
   - User management
   - Database: auth_db

2. **Shopping Service** (Port: 8082)
   - Product catalog management
   - Shopping cart operations
   - Product search and filtering
   - Database: shopping_db

3. **Order Service** (Port: 8083)
   - Order placement and tracking
   - Order history
   - Database: order_db

4. **Payment Service** (Port: 8086)
   - Handles payment processing
   - Manages transaction records
   - Integrates with external payment gateways
   - Database: payment_db

5. **Checkout Service** (Port: 8085)
   - Orchestrates the checkout flow
   - Coordinates between Shopping, Order, and Payment services
   - Manages shipping and billing information
   - Database: checkout_db

### Infrastructure Components
- **API Gateway** (Port: 8080) - Single entry point, routing, load balancing
- **Eureka Service Discovery** (Port: 8761) - Service registration and discovery
- **Config Server** (Port: 8888) - Centralized configuration management
- **PostgreSQL 16** - Separate databases for each service
- **React Frontend** (Port: 3000) - Modern, responsive UI

## 🚀 Features

### Fault Tolerance
- Circuit Breaker pattern (Resilience4j)
- Retry mechanisms
- Fallback methods
- Health checks and monitoring
- Service discovery for dynamic scaling

### Scalability
- Horizontal scaling support
- Load balancing via API Gateway
- Database connection pooling
- Stateless service design
- Containerized deployment

### Security
- OAuth2 authentication
- JWT token-based authorization
- CORS configuration
- API rate limiting
- Secure password storage (BCrypt)

## 📋 Prerequisites

- Java 17
- Node.js 18+
- Docker & Docker Compose
- Maven 3.8+
- PostgreSQL 16 (via Docker)

## 🛠️ Technology Stack

### Backend
- Java 17
- Spring Boot 3.2.0
- Spring Cloud (Gateway, Eureka, Config)
- Spring Security with OAuth2
- Spring Data JPA
- PostgreSQL 16
- Resilience4j
- Lombok
- MapStruct

### Frontend
- React 18
- React Router
- Axios
- Material-UI
- Redux Toolkit
- React OAuth2

## 📁 Project Structure

```
DemoShoping/
├── auth-service/           # Authentication microservice
├── shopping-service/       # Shopping catalog microservice
├── order-service/          # Order management microservice
├── api-gateway/            # API Gateway
├── eureka-server/          # Service discovery
├── config-server/          # Configuration server
├── frontend/               # React application
├── docker-compose.yml      # Docker orchestration
├── docs/                   # Documentation
└── README.md
```

## 🚀 Quick Start

### 1. Clone the Repository
```bash
cd /home/hadoop/workspace/DemoShoping
```

### 2. Start Infrastructure Services
```bash
docker-compose up -d postgres eureka-server config-server
```

### 3. Build All Services
```bash
# Build all microservices
mvn clean install -DskipTests
```

### 4. Start Microservices
```bash
# Start in order
docker-compose up -d auth-service shopping-service order-service api-gateway
```

### 5. Start Frontend
```bash
cd frontend
npm install
npm start
```

### 6. Access Applications
- **Frontend**: http://localhost:3000
- **Order Service**: Manages order lifecycle (Port: 8083)
- **Payment Service**: Handles payment processing (Port: 8086)
- **Checkout Service**: Orchestrates the checkout flow (Port: 8085)
- **API Gateway**: Entry point for all requests (Port: 8080)
- **Eureka Dashboard**: http://localhost:8761
- **Auth Service**: http://localhost:8081
- **Shopping Service**: http://localhost:8082

## 🔧 Configuration

### OAuth2 Setup

#### Google OAuth2
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project
3. Enable Google+ API
4. Create OAuth2 credentials
5. Add authorized redirect URI: `http://localhost:8081/login/oauth2/code/google`
6. Update `auth-service/src/main/resources/application.yml`:
```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          google:
            client-id: YOUR_GOOGLE_CLIENT_ID
            client-secret: YOUR_GOOGLE_CLIENT_SECRET
```

#### Facebook OAuth2
1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Create a new app
3. Add Facebook Login product
4. Add redirect URI: `http://localhost:8081/login/oauth2/code/facebook`
5. Update `auth-service/src/main/resources/application.yml`:
```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          facebook:
            client-id: YOUR_FACEBOOK_APP_ID
            client-secret: YOUR_FACEBOOK_APP_SECRET
```

## 📊 Database Schema

### Auth Service (auth_db)
- **users**: User credentials and profile
- **roles**: User roles
- **user_roles**: User-role mapping
- **oauth2_authorized_client**: OAuth2 client data

### Shopping Service (shopping_db)
- **products**: Product catalog
- **categories**: Product categories
- **cart_items**: Shopping cart items

### Order Service (order_db)
- **orders**: Order information
- **order_items**: Order line items
- **payments**: Payment records

## 🧪 Testing

### Run Unit Tests
```bash
mvn test
```

### Run Integration Tests
```bash
mvn verify
```

### Test API Endpoints
```bash
# Health check
curl http://localhost:8080/actuator/health

# Get products (requires authentication)
curl -H "Authorization: Bearer <JWT_TOKEN>" http://localhost:8080/api/shopping/products
```

## 📈 Monitoring

### Health Endpoints
- Auth Service: http://localhost:8081/actuator/health
- Shopping Service: http://localhost:8082/actuator/health
- Order Service: http://localhost:8083/actuator/health
- API Gateway: http://localhost:8080/actuator/health

### Eureka Dashboard
- URL: http://localhost:8761
- View all registered services and their status

## 🔄 API Documentation

### Authentication APIs
```
POST   /api/auth/register          - Register new user
POST   /api/auth/login             - Login with credentials
GET    /oauth2/authorization/google - Login with Google
GET    /oauth2/authorization/facebook - Login with Facebook
POST   /api/auth/refresh           - Refresh JWT token
GET    /api/auth/user              - Get current user
```

### Shopping APIs
```
GET    /api/shopping/products      - Get all products
GET    /api/shopping/products/{id} - Get product by ID
GET    /api/shopping/categories    - Get all categories
POST   /api/shopping/cart          - Add to cart
GET    /api/shopping/cart          - Get cart items
DELETE /api/shopping/cart/{id}     - Remove from cart
```

### Order APIs
```
POST   /api/orders                 - Place order
GET    /api/orders                 - Get user orders
GET    /api/orders/{id}            - Get order by ID
PUT    /api/orders/{id}/cancel     - Cancel order
GET    /api/orders/{id}/status     - Get order status
```

### Payment APIs
```
POST   /api/payments               - Process payment
GET    /api/payments/order/{id}    - Get payment by Order ID
```

### Checkout APIs
```
POST   /api/checkout               - Process checkout (Order + Payment)
```

## 🐳 Docker Commands

```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f [service-name]

# Rebuild and restart
docker-compose up -d --build

# Scale a service
docker-compose up -d --scale shopping-service=3
```

## 🔐 Security Best Practices

1. **Never commit sensitive data** - Use environment variables
2. **Rotate JWT secrets** regularly
3. **Use HTTPS** in production
4. **Implement rate limiting** on API Gateway
5. **Regular security audits**
6. **Keep dependencies updated**

## 🚀 Deployment

### Production Checklist
- [ ] Update OAuth2 redirect URIs for production domain
- [ ] Configure production database credentials
- [ ] Set up SSL/TLS certificates
- [ ] Configure production logging
- [ ] Set up monitoring and alerting
- [ ] Configure backup strategy
- [ ] Implement CI/CD pipeline
- [ ] Load testing and performance tuning

## 📝 License

MIT License

## 👥 Contributors

- Your Name - Initial work

## 📞 Support

For issues and questions, please open an issue on GitHub.
