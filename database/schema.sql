CREATE DATABASE IF NOT EXISTS pricenova_db;
USE pricenova_db;

CREATE TABLE IF NOT EXISTS roles (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(30) NOT NULL UNIQUE,
  description VARCHAR(150),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS users (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role_id BIGINT NOT NULL,
  status VARCHAR(20) DEFAULT 'ACTIVE',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE IF NOT EXISTS categories (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS brands (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  country_of_origin VARCHAR(80),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS platforms (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  base_url VARCHAR(255),
  source_type VARCHAR(50) DEFAULT 'AUTHORIZED_FEED',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS products (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(60) NOT NULL UNIQUE,
  name VARCHAR(180) NOT NULL,
  description TEXT,
  category_id BIGINT,
  brand_id BIGINT,
  seller_id BIGINT,
  purchase_cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  current_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  target_margin_pct DECIMAL(5,2) DEFAULT 25.00,
  specifications TEXT,
  image_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id),
  FOREIGN KEY (brand_id) REFERENCES brands(id),
  FOREIGN KEY (seller_id) REFERENCES users(id),
  INDEX idx_product_name (name)
);

CREATE TABLE IF NOT EXISTS product_prices (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT NOT NULL,
  platform_id BIGINT NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  availability VARCHAR(40) DEFAULT 'IN_STOCK',
  listing_url VARCHAR(500),
  data_origin VARCHAR(30) DEFAULT 'OBSERVED',
  source_label VARCHAR(120) DEFAULT 'CSV_IMPORT',
  collected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  FOREIGN KEY (platform_id) REFERENCES platforms(id),
  INDEX idx_pp_product (product_id)
);

CREATE TABLE IF NOT EXISTS competitor_prices (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT NOT NULL,
  competitor_name VARCHAR(120) NOT NULL,
  platform_name VARCHAR(100),
  price DECIMAL(12,2) NOT NULL,
  previous_price DECIMAL(12,2),
  data_origin VARCHAR(30) DEFAULT 'OBSERVED',
  source_label VARCHAR(120),
  observed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  INDEX idx_comp_product (product_id)
);

CREATE TABLE IF NOT EXISTS price_history (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT NOT NULL,
  platform_id BIGINT,
  price DECIMAL(12,2) NOT NULL,
  season_tag VARCHAR(40),
  demand_index DECIMAL(5,2) DEFAULT 1.00,
  data_origin VARCHAR(30) DEFAULT 'OBSERVED',
  recorded_at DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  FOREIGN KEY (platform_id) REFERENCES platforms(id),
  INDEX idx_ph_date (recorded_at)
);

CREATE TABLE IF NOT EXISTS predictions (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT NOT NULL,
  model_name VARCHAR(100) NOT NULL,
  horizon_days INT DEFAULT 7,
  predicted_price DECIMAL(12,2) NOT NULL,
  expected_movement VARCHAR(20),
  confidence_score DECIMAL(5,2),
  mae_estimate DECIMAL(10,2),
  rmse_estimate DECIMAL(10,2),
  r2_score DECIMAL(6,4),
  limitations_note VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS pricing_recommendations (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT NOT NULL,
  recommended_price DECIMAL(12,2) NOT NULL,
  expected_profit DECIMAL(12,2) NOT NULL,
  rationale TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS notifications (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT,
  product_id BIGINT,
  alert_type VARCHAR(50) NOT NULL,
  message VARCHAR(500) NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS watchlists (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  product_id BIGINT NOT NULL,
  target_price DECIMAL(12,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_product (user_id, product_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS sales_data (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT NOT NULL,
  units_sold INT NOT NULL DEFAULT 0,
  selling_price DECIMAL(12,2) NOT NULL,
  sale_date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS inventory (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT NOT NULL UNIQUE,
  stock_quantity INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 10,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

INSERT IGNORE INTO roles (id, name, description) VALUES
  (1, 'ADMIN', 'Platform Administrator'),
  (2, 'SELLER', 'Business / Seller'),
  (3, 'CUSTOMER', 'Customer');

INSERT IGNORE INTO categories (id, name, description) VALUES
  (1, 'Audio & Electronics', 'Headphones, speakers, and accessories'),
  (2, 'Smart Home', 'Connected appliances and sensors');

INSERT IGNORE INTO brands (id, name, country_of_origin) VALUES
  (1, 'SoundPulse', 'India'),
  (2, 'HomeGrid', 'India');

INSERT IGNORE INTO platforms (id, name, base_url, source_type) VALUES
  (1, 'Amazon', 'https://www.amazon.in', 'PUBLIC_DATASET'),
  (2, 'Flipkart', 'https://www.flipkart.com', 'PUBLIC_DATASET'),
  (3, 'Other Seller', 'https://example.com/store', 'SELLER_FEED');

INSERT IGNORE INTO users (id, full_name, email, password_hash, role_id) VALUES
  (1, 'Admin User', 'admin@pricenova.ai', '$2a$10$demoHashForAdminUserOnly', 1),
  (2, 'Seller Partner', 'seller@pricenova.ai', '$2a$10$demoHashForSellerUserOnly', 2),
  (3, 'Demo Customer', 'customer@pricenova.ai', '$2a$10$demoHashForCustomerOnly', 3);

INSERT IGNORE INTO products (id, sku, name, description, category_id, brand_id, seller_id, purchase_cost, current_price, target_margin_pct, specifications) VALUES
  (1, 'PN-WH-101', 'Wireless Headphones', 'Active noise-cancelling over-ear wireless headphones', 1, 1, 2, 1000.00, 1499.00, 30.00, 'Bluetooth 5.3, 40h battery');

INSERT IGNORE INTO product_prices (product_id, platform_id, price, availability, listing_url, data_origin, source_label) VALUES
  (1, 1, 1499.00, 'IN_STOCK', 'https://www.amazon.in', 'OBSERVED', 'AUTHORIZED_FEED'),
  (1, 2, 1549.00, 'IN_STOCK', 'https://www.flipkart.com', 'OBSERVED', 'AUTHORIZED_FEED'),
  (1, 3, 1479.00, 'IN_STOCK', 'https://example.com', 'OBSERVED', 'SELLER_FEED');

INSERT IGNORE INTO competitor_prices (product_id, competitor_name, platform_name, price, previous_price, data_origin, source_label) VALUES
  (1, 'Amazon Storefront', 'Amazon', 1499.00, 1599.00, 'OBSERVED', 'PUBLIC_DATASET'),
  (1, 'Flipkart Retail', 'Flipkart', 1549.00, 1549.00, 'OBSERVED', 'PUBLIC_DATASET'),
  (1, 'Other Seller', 'Other Seller', 1479.00, 1529.00, 'OBSERVED', 'SELLER_FEED');

INSERT IGNORE INTO price_history (product_id, platform_id, price, season_tag, demand_index, data_origin, recorded_at) VALUES
  (1, 1, 1599.00, 'FESTIVE', 1.25, 'OBSERVED', '2026-11-15'),
  (1, 1, 1549.00, 'NORMAL', 1.05, 'OBSERVED', '2026-11-25'),
  (1, 1, 1499.00, 'WINTER', 1.10, 'OBSERVED', '2026-12-05');

INSERT IGNORE INTO inventory (product_id, stock_quantity, reorder_level) VALUES (1, 45, 10);
INSERT IGNORE INTO sales_data (product_id, units_sold, selling_price, sale_date) VALUES (1, 120, 1449.00, '2026-12-05');
