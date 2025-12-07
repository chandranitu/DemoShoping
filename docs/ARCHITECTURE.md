# System Architecture Documentation

## Overview

This document describes the architecture of the E-Commerce Microservices Platform, including design decisions, fault tolerance mechanisms, and scalability strategies.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         React Frontend                           │
│                      (Port: 3000)                                │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                       API Gateway                                │
│                      (Port: 8080)                                │
│  - Routing          - Load Balancing    - Rate Limiting         │
│  - Circuit Breaker  - Authentication    - CORS                  │
└──────┬──────────────┬──────────────┬────────────────────────────┘
       │              │              │
       ▼              ▼              ▼
┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│Auth Service │ │Shopping Svc │ │Order Service│
│ (Port 8081) │ │ (Port 8082) │ │ (Port 8083) │
│             │ │             │ │             │
│ - OAuth2    │ │ - Products  │ │ - Orders    │
│ - JWT       │ │ - Cart      │ │ - Payment   │
│ - Users     │ │ - Search    │ │ - Tracking  │
└──────┬──────┘ └──────┬──────┘ └──────┬──────┘
       │              │              │
       ▼              ▼              ▼
┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│  auth_db    │ │shopping_db  │ │  order_db   │
│(PostgreSQL) │ │(PostgreSQL) │ │(PostgreSQL) │
└─────────────┘ └─────────────┘ └─────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                    Eureka Service Discovery                      │
│                         (Port: 8761)                             │
│  All services register here for dynamic discovery               │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                    Config Server                                 │
│                         (Port: 8888)                             │
│  Centralized configuration management                            │
└─────────────────────────────────────────────────────────────────┘
```

## Design Principles

### 1. Microservices Architecture
- **Single Responsibility**: Each service handles one business domain
- **Loose Coupling**: Services communicate via REST APIs
- **Independent Deployment**: Services can be deployed independently
- **Technology Diversity**: Each service can use different tech stacks if needed

### 2. Database Per Service Pattern
- Each microservice has its own PostgreSQL database
- Data isolation and independence
- Schema evolution without affecting other services
- Optimized for specific service needs

### 3. API Gateway Pattern
- Single entry point for all client requests
- Centralized cross-cutting concerns (auth, logging, rate limiting)
- Protocol translation and request routing
- Load balancing across service instances

### 4. Service Discovery Pattern
- Dynamic service registration with Eureka
- Client-side load balancing
- Health monitoring
- Automatic failover

## Fault Tolerance Mechanisms

### 1. Circuit Breaker (Resilience4j)
```java
@CircuitBreaker(name = "shoppingService", fallbackMethod = "fallbackGetProducts")
public List<Product> getProducts() {
    // Call to shopping service
}

public List<Product> fallbackGetProducts(Exception e) {
    // Return cached data or empty list
    return Collections.emptyList();
}
```

**Configuration**:
- Failure Rate Threshold: 50%
- Wait Duration in Open State: 60s
- Sliding Window Size: 10 requests
- Minimum Number of Calls: 5

### 2. Retry Mechanism
```java
@Retry(name = "shoppingService", fallbackMethod = "fallbackGetProducts")
public List<Product> getProducts() {
    // Call to shopping service
}
```

**Configuration**:
- Max Attempts: 3
- Wait Duration: 1s
- Exponential Backoff: 2x multiplier

### 3. Timeout
```java
@TimeLimiter(name = "shoppingService")
public CompletableFuture<List<Product>> getProducts() {
    // Call to shopping service
}
```

**Configuration**:
- Timeout Duration: 5s

### 4. Bulkhead
- Limits concurrent calls to prevent resource exhaustion
- Max Concurrent Calls: 10
- Max Wait Duration: 500ms

### 5. Health Checks
All services expose health endpoints:
```
GET /actuator/health
GET /actuator/health/liveness
GET /actuator/health/readiness
```

## Scalability Strategies

### 1. Horizontal Scaling
```bash
# Scale shopping service to 3 instances
docker-compose up -d --scale shopping-service=3
```

**Benefits**:
- Handle increased load
- High availability
- No single point of failure

### 2. Database Connection Pooling
```yaml
spring:
  datasource:
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
      connection-timeout: 30000
      idle-timeout: 600000
      max-lifetime: 1800000
```

### 3. Caching Strategy
- **Application Level**: Spring Cache with Caffeine
- **Database Level**: PostgreSQL query caching
- **API Gateway**: Response caching for GET requests

```java
@Cacheable(value = "products", key = "#id")
public Product getProductById(Long id) {
    return productRepository.findById(id).orElseThrow();
}
```

### 4. Asynchronous Processing
- Non-blocking I/O with Spring WebFlux (optional)
- Async method execution with @Async
- Message queues for long-running tasks (future enhancement)

### 5. Load Balancing
- **Client-Side**: Spring Cloud LoadBalancer
- **Server-Side**: API Gateway routing
- **Database**: Read replicas (production setup)

## Security Architecture

### 1. Authentication Flow

```
┌──────────┐                                    ┌──────────────┐
│  Client  │                                    │ Auth Service │
└─────┬────┘                                    └──────┬───────┘
      │                                                │
      │  1. Login Request (email/password)            │
      │───────────────────────────────────────────────>│
      │                                                │
      │  2. Validate Credentials                      │
      │                                                │
      │  3. Generate JWT Token                        │
      │<───────────────────────────────────────────────│
      │                                                │
      │  4. Request with JWT in Header                │
      │───────────────────────────────────────────────>│
      │                                                │
      │  5. Validate JWT & Return Data                │
      │<───────────────────────────────────────────────│
```

### 2. OAuth2 Flow (Google/Facebook)

```
┌──────────┐  ┌─────────────┐  ┌──────────────┐  ┌──────────┐
│  Client  │  │ Auth Service│  │ OAuth Provider│  │   User   │
└─────┬────┘  └──────┬──────┘  └──────┬───────┘  └────┬─────┘
      │              │                │               │
      │ 1. Login with Google/Facebook │               │
      │─────────────>│                │               │
      │              │ 2. Redirect to OAuth Provider  │
      │<─────────────┤                │               │
      │──────────────┼───────────────>│               │
      │              │                │ 3. User Login │
      │              │                │<──────────────│
      │              │                │ 4. Consent    │
      │              │                │<──────────────│
      │              │ 5. Auth Code   │               │
      │<─────────────┼────────────────┤               │
      │ 6. Exchange Code for Token    │               │
      │─────────────>│───────────────>│               │
      │              │ 7. Access Token│               │
      │              │<───────────────┤               │
      │ 8. JWT Token │                │               │
      │<─────────────┤                │               │
```

### 3. JWT Token Structure
```json
{
  "header": {
    "alg": "HS256",
    "typ": "JWT"
  },
  "payload": {
    "sub": "user@example.com",
    "userId": 123,
    "roles": ["USER"],
    "iat": 1638360000,
    "exp": 1638446400
  },
  "signature": "..."
}
```

## Data Flow

### 1. User Registration
```
Frontend → API Gateway → Auth Service → PostgreSQL (auth_db)
                                     ↓
                              BCrypt Password
                              Generate User ID
                              Create User Record
```

### 2. Product Browsing
```
Frontend → API Gateway → Shopping Service → PostgreSQL (shopping_db)
                      ↓
              Validate JWT Token
              Apply Filters/Search
              Return Product List
```

### 3. Order Placement
```
Frontend → API Gateway → Order Service → PostgreSQL (order_db)
                      ↓                ↓
              Validate JWT      Verify Cart Items
              Check Inventory   Create Order
              Process Payment   Update Inventory
              Send Confirmation
```

## Database Schema

### Auth Service Database (auth_db)

```sql
-- Users table
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    provider VARCHAR(50), -- LOCAL, GOOGLE, FACEBOOK
    provider_id VARCHAR(255),
    enabled BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Roles table
CREATE TABLE roles (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

-- User roles mapping
CREATE TABLE user_roles (
    user_id BIGINT REFERENCES users(id),
    role_id BIGINT REFERENCES roles(id),
    PRIMARY KEY (user_id, role_id)
);
```

### Shopping Service Database (shopping_db)

```sql
-- Categories table
CREATE TABLE categories (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Products table
CREATE TABLE products (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL,
    category_id BIGINT REFERENCES categories(id),
    image_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Cart items table
CREATE TABLE cart_items (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    product_id BIGINT REFERENCES products(id),
    quantity INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id)
);
```

### Order Service Database (order_db)

```sql
-- Orders table
CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) NOT NULL, -- PENDING, CONFIRMED, SHIPPED, DELIVERED, CANCELLED
    shipping_address TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Order items table
CREATE TABLE order_items (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id),
    product_id BIGINT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    quantity INTEGER NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL
);

-- Payments table
CREATE TABLE payments (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id),
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL, -- PENDING, COMPLETED, FAILED
    transaction_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Performance Optimization

### 1. Database Indexing
```sql
-- Auth Service
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_provider ON users(provider, provider_id);

-- Shopping Service
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_cart_user ON cart_items(user_id);

-- Order Service
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_order_items_order ON order_items(order_id);
```

### 2. Query Optimization
- Use pagination for large result sets
- Implement lazy loading for relationships
- Use projection for specific fields
- Avoid N+1 query problems with JOIN FETCH

### 3. Connection Pooling
- HikariCP for efficient database connections
- Proper pool sizing based on load
- Connection leak detection

## Monitoring and Observability

### 1. Health Checks
- Liveness probes: Is the service running?
- Readiness probes: Can the service handle requests?
- Database connectivity checks

### 2. Metrics (Spring Boot Actuator)
- HTTP request metrics
- JVM metrics (memory, threads, GC)
- Database connection pool metrics
- Custom business metrics

### 3. Logging Strategy
- Structured logging (JSON format)
- Correlation IDs for request tracing
- Log levels: ERROR, WARN, INFO, DEBUG
- Centralized log aggregation (ELK stack - future)

### 4. Distributed Tracing (Future Enhancement)
- Spring Cloud Sleuth
- Zipkin for trace visualization
- Request flow across services

## Deployment Strategy

### 1. Docker Containerization
Each service is containerized with:
- Multi-stage builds for optimization
- Health checks
- Resource limits
- Environment-based configuration

### 2. Docker Compose Orchestration
- Service dependencies
- Network isolation
- Volume management
- Environment variables

### 3. Production Deployment (Kubernetes - Future)
- Horizontal Pod Autoscaling
- Rolling updates
- Service mesh (Istio)
- Ingress controllers

## Disaster Recovery

### 1. Database Backups
- Automated daily backups
- Point-in-time recovery
- Backup retention policy
- Regular restore testing

### 2. Service Recovery
- Automatic restart on failure
- Health-based recovery
- Data consistency checks
- Graceful degradation

## Future Enhancements

1. **Message Queue Integration** (RabbitMQ/Kafka)
   - Asynchronous order processing
   - Event-driven architecture
   - Email notifications

2. **Caching Layer** (Redis)
   - Distributed caching
   - Session management
   - Rate limiting

3. **API Rate Limiting**
   - Token bucket algorithm
   - Per-user limits
   - DDoS protection

4. **Advanced Monitoring**
   - Prometheus + Grafana
   - ELK Stack (Elasticsearch, Logstash, Kibana)
   - APM tools (New Relic, Datadog)

5. **CI/CD Pipeline**
   - Jenkins/GitLab CI
   - Automated testing
   - Automated deployment
   - Blue-green deployment

6. **Service Mesh** (Istio)
   - Advanced traffic management
   - Security policies
   - Observability

## Conclusion

This architecture provides a solid foundation for a scalable, fault-tolerant e-commerce platform. The microservices design allows for independent scaling and deployment, while the fault tolerance mechanisms ensure high availability and reliability.
