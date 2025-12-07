-- Create databases for each microservice
CREATE DATABASE auth_db;
CREATE DATABASE shopping_db;
CREATE DATABASE order_db;
CREATE DATABASE payment_db;

-- Connect to auth_db and create schema
\c auth_db;

-- Users table
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    provider VARCHAR(50) DEFAULT 'LOCAL',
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
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    role_id BIGINT REFERENCES roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- Create indexes for auth_db
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_provider ON users(provider, provider_id);

-- Insert default roles
INSERT INTO roles (name) VALUES ('USER'), ('ADMIN');

-- Insert dummy users (password is 'password123' hashed with BCrypt)
INSERT INTO users (email, password, first_name, last_name, provider, enabled) VALUES
('admin@example.com', '$2a$10$slYQmyNdGzTn7ZLBXBChFOC9f6kFjAqPhccnP6DxlWXx2lPk1C3G6', 'Admin', 'User', 'LOCAL', true),
('john.doe@example.com', '$2a$10$slYQmyNdGzTn7ZLBXBChFOC9f6kFjAqPhccnP6DxlWXx2lPk1C3G6', 'John', 'Doe', 'LOCAL', true),
('jane.smith@example.com', '$2a$10$slYQmyNdGzTn7ZLBXBChFOC9f6kFjAqPhccnP6DxlWXx2lPk1C3G6', 'Jane', 'Smith', 'LOCAL', true);

-- Assign roles to users
INSERT INTO user_roles (user_id, role_id) VALUES
(1, 1), (1, 2), -- Admin has both USER and ADMIN roles
(2, 1),         -- John has USER role
(3, 1);         -- Jane has USER role

-- Connect to shopping_db and create schema
\c shopping_db;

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
    stock_quantity INTEGER NOT NULL DEFAULT 0,
    category_id BIGINT REFERENCES categories(id),
    image_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Cart items table
CREATE TABLE cart_items (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id)
);

-- Create indexes for shopping_db
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_cart_user ON cart_items(user_id);
CREATE INDEX idx_cart_product ON cart_items(product_id);

-- Insert dummy categories
INSERT INTO categories (name, description) VALUES
('Electronics', 'Electronic devices and accessories'),
('Clothing', 'Men''s and women''s clothing and accessories'),
('Books', 'Books, magazines, and e-books'),
('Home & Kitchen', 'Home appliances and kitchen essentials'),
('Sports & Outdoors', 'Sports equipment and outdoor gear'),
('Toys & Games', 'Toys, games, and hobbies');

-- Insert dummy products
INSERT INTO products (name, description, price, stock_quantity, category_id, image_url) VALUES
-- Electronics
('Wireless Headphones', 'Premium wireless headphones with active noise cancellation and 30-hour battery life', 79.99, 50, 1, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400'),
('Smartphone Pro', 'Latest flagship smartphone with 6.7" OLED display and 5G connectivity', 899.99, 30, 1, 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400'),
('Laptop Ultra', 'Thin and light laptop with 16GB RAM and 512GB SSD', 1299.99, 20, 1, 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=400'),
('Smart Watch', 'Fitness tracker with heart rate monitor and GPS', 249.99, 75, 1, 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400'),
('Wireless Mouse', 'Ergonomic wireless mouse with precision tracking', 29.99, 100, 1, 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=400'),
('4K Monitor', '27-inch 4K UHD monitor with HDR support', 399.99, 40, 1, 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=400'),
('Bluetooth Speaker', 'Portable waterproof speaker with 360° sound', 59.99, 80, 1, 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=400'),
('Gaming Console', 'Next-gen gaming console with 4K gaming support', 499.99, 25, 1, 'https://images.unsplash.com/photo-1486401899868-0e435ed85128?w=400'),

-- Clothing
('Men''s T-Shirt', 'Premium cotton t-shirt in various colors', 24.99, 200, 2, 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400'),
('Women''s Dress', 'Elegant summer dress in floral pattern', 49.99, 150, 2, 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=400'),
('Denim Jeans', 'Classic fit denim jeans for men', 59.99, 120, 2, 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=400'),
('Leather Jacket', 'Genuine leather jacket with modern design', 199.99, 50, 2, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=400'),
('Running Shoes', 'Lightweight running shoes with cushioned sole', 89.99, 100, 2, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400'),
('Winter Coat', 'Warm winter coat with hood', 149.99, 60, 2, 'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=400'),

-- Books
('The Great Novel', 'Bestselling fiction novel of the year', 14.99, 300, 3, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=400'),
('Cooking Mastery', 'Complete guide to professional cooking', 29.99, 150, 3, 'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=400'),
('Programming Guide', 'Learn modern programming from scratch', 39.99, 200, 3, 'https://images.unsplash.com/photo-1532012197267-da84d127e765?w=400'),
('History Chronicles', 'Comprehensive world history book', 34.99, 100, 3, 'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?w=400'),

-- Home & Kitchen
('Coffee Maker', 'Programmable coffee maker with thermal carafe', 79.99, 70, 4, 'https://images.unsplash.com/photo-1517668808822-9ebb02f2a0e6?w=400'),
('Blender Pro', 'High-power blender for smoothies and more', 99.99, 60, 4, 'https://images.unsplash.com/photo-1585515320310-259814833e62?w=400'),
('Air Fryer', 'Digital air fryer with 8 preset programs', 129.99, 50, 4, 'https://images.unsplash.com/photo-1585515320310-259814833e62?w=400'),
('Vacuum Cleaner', 'Cordless stick vacuum with HEPA filter', 199.99, 40, 4, 'https://images.unsplash.com/photo-1558317374-067fb5f30001?w=400'),
('Cookware Set', '10-piece non-stick cookware set', 149.99, 45, 4, 'https://images.unsplash.com/photo-1556911220-bff31c812dba?w=400'),

-- Sports & Outdoors
('Yoga Mat', 'Extra thick yoga mat with carrying strap', 29.99, 150, 5, 'https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?w=400'),
('Camping Tent', '4-person waterproof camping tent', 159.99, 35, 5, 'https://images.unsplash.com/photo-1478131143081-80f7f84ca84d?w=400'),
('Bicycle', 'Mountain bike with 21-speed gears', 399.99, 25, 5, 'https://images.unsplash.com/photo-1576435728678-68d0fbf94e91?w=400'),
('Dumbbells Set', 'Adjustable dumbbells 5-50 lbs', 199.99, 40, 5, 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400'),
('Hiking Backpack', '50L hiking backpack with rain cover', 89.99, 60, 5, 'https://images.unsplash.com/photo-1622260614153-03223fb72052?w=400'),

-- Toys & Games
('LEGO Building Set', 'Creative building blocks set - 1000 pieces', 49.99, 100, 6, 'https://images.unsplash.com/photo-1587654780291-39c9404d746b?w=400'),
('Board Game Classic', 'Family board game for 2-6 players', 34.99, 80, 6, 'https://images.unsplash.com/photo-1610890716171-6b1bb98ffd09?w=400'),
('RC Car', 'Remote control racing car with rechargeable battery', 79.99, 50, 6, 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400'),
('Puzzle 1000 Pieces', 'Beautiful landscape jigsaw puzzle', 19.99, 120, 6, 'https://images.unsplash.com/photo-1587654780291-39c9404d746b?w=400'),
('Action Figure Set', 'Collectible action figures - set of 5', 59.99, 70, 6, 'https://images.unsplash.com/photo-1531525645387-7f14be1bdbbd?w=400');

-- Connect to order_db and create schema
\c order_db;

-- Orders table
CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    user_id BIGINT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    shipping_address TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Order items table
CREATE TABLE order_items (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    quantity INTEGER NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL
);

-- Payments table
CREATE TABLE payments (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    transaction_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Order status history table
CREATE TABLE order_status_history (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for order_db
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_number ON orders(order_number);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_payments_order ON payments(order_id);
CREATE INDEX idx_order_status_history_order ON order_status_history(order_id);

-- Insert dummy orders
INSERT INTO orders (order_number, user_id, total_amount, status, shipping_address) VALUES
('ORD-2025-1001', 2, 159.98, 'DELIVERED', '123 Main St, New York, NY 10001, USA'),
('ORD-2025-1002', 2, 899.99, 'SHIPPED', '123 Main St, New York, NY 10001, USA'),
('ORD-2025-1003', 3, 249.97, 'CONFIRMED', '456 Oak Ave, Los Angeles, CA 90001, USA'),
('ORD-2025-1004', 3, 1299.99, 'PENDING', '456 Oak Ave, Los Angeles, CA 90001, USA');

-- Insert dummy order items
INSERT INTO order_items (order_id, product_id, product_name, quantity, price, subtotal) VALUES
(1, 1, 'Wireless Headphones', 2, 79.99, 159.98),
(2, 2, 'Smartphone Pro', 1, 899.99, 899.99),
(3, 4, 'Smart Watch', 1, 249.99, 249.99),
(4, 3, 'Laptop Ultra', 1, 1299.99, 1299.99);

-- Insert dummy payments
INSERT INTO payments (order_id, amount, payment_method, status, transaction_id) VALUES
(1, 159.98, 'CREDIT_CARD', 'COMPLETED', 'TXN-1001-ABC123'),
(2, 899.99, 'CREDIT_CARD', 'COMPLETED', 'TXN-1002-DEF456'),
(3, 249.97, 'PAYPAL', 'COMPLETED', 'TXN-1003-GHI789'),
(4, 1299.99, 'CREDIT_CARD', 'PENDING', NULL);

-- Insert order status history
INSERT INTO order_status_history (order_id, status) VALUES
(1, 'PENDING'), (1, 'CONFIRMED'), (1, 'SHIPPED'), (1, 'DELIVERED'),
(2, 'PENDING'), (2, 'CONFIRMED'), (2, 'SHIPPED'),
(3, 'PENDING'), (3, 'CONFIRMED'),
(4, 'PENDING');

-- Grant permissions
\c auth_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin;

\c shopping_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin;

\c order_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin;

-- Connect to payment_db and create schema
\c payment_db;

-- Payments table
CREATE TABLE payments (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    card_number VARCHAR(20),
    card_holder_name VARCHAR(100),
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    transaction_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payments_order ON payments(order_id);

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin;

-- Insert dummy payments into payment_db
INSERT INTO payments (order_id, amount, payment_method, card_number, card_holder_name, status, transaction_id) VALUES
(1, 159.98, 'CREDIT_CARD', '**** **** **** 1234', 'John Doe', 'COMPLETED', 'TXN-PAY-1001'),
(2, 899.99, 'PAYPAL', NULL, NULL, 'COMPLETED', 'TXN-PAY-1002'),
(3, 249.97, 'CREDIT_CARD', '**** **** **** 5678', 'Jane Smith', 'PENDING', 'TXN-PAY-1003'),
(4, 1299.99, 'DEBIT_CARD', '**** **** **** 9012', 'Alice Johnson', 'FAILED', 'TXN-PAY-1004'),
(5, 59.99, 'CREDIT_CARD', '**** **** **** 3456', 'Bob Wilson', 'COMPLETED', 'TXN-PAY-1005');
