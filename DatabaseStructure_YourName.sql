-- ===========================================
-- 🏨 Hotel Rental Listing Database Structure
-- ===========================================

-- Create database
CREATE DATABASE hotel_rental_listing;
USE hotel_rental_listing;

-- ========================
-- 👤 USERS TABLE
-- ========================
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  address VARCHAR(255),
  role ENUM('user', 'owner', 'admin') DEFAULT 'user',
  profile_image VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========================
-- 🏠 PROPERTIES TABLE
-- ========================
CREATE TABLE properties (
  property_id INT AUTO_INCREMENT PRIMARY KEY,
  owner_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  type ENUM('Apartment', 'Villa', 'Office', 'House') NOT NULL,
  description TEXT,
  location VARCHAR(100),
  bedrooms INT,
  bathrooms INT,
  size VARCHAR(50),
  price_per_month DECIMAL(10,2),
  main_image VARCHAR(255),
  is_available BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (owner_id) REFERENCES users(user_id)
);

-- ========================
-- 🖼️ PROPERTY IMAGES TABLE
-- ========================
CREATE TABLE property_images (
  image_id INT AUTO_INCREMENT PRIMARY KEY,
  property_id INT NOT NULL,
  image_url VARCHAR(255),
  FOREIGN KEY (property_id) REFERENCES properties(property_id)
);

-- ========================
-- ⚙️ AMENITIES TABLE
-- ========================
CREATE TABLE amenities (
  amenity_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- ========================
-- 🏠 PROPERTY-AMENITIES LINK TABLE (Many-to-Many)
-- ========================
CREATE TABLE property_amenities (
  property_id INT NOT NULL,
  amenity_id INT NOT NULL,
  PRIMARY KEY (property_id, amenity_id),
  FOREIGN KEY (property_id) REFERENCES properties(property_id),
  FOREIGN KEY (amenity_id) REFERENCES amenities(amenity_id)
);

-- ========================
-- 📅 BOOKINGS TABLE
-- ========================
CREATE TABLE bookings (
  booking_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  property_id INT NOT NULL,
  check_in DATE,
  check_out DATE,
  total_price DECIMAL(10,2),
  status ENUM('pending', 'confirmed', 'cancelled', 'completed') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (property_id) REFERENCES properties(property_id)
);

-- ========================
-- 💰 DASHBOARD SUMMARY VIEW (Optional)
-- ========================
CREATE VIEW dashboard_summary AS
SELECT 
  COUNT(DISTINCT properties.property_id) AS total_properties,
  COUNT(DISTINCT bookings.booking_id) AS total_bookings,
  SUM(CASE WHEN bookings.status = 'pending' THEN 1 ELSE 0 END) AS pending_bookings,
  SUM(CASE WHEN bookings.status = 'confirmed' THEN 1 ELSE 0 END) AS confirmed_bookings,
  SUM(CASE WHEN bookings.status = 'completed' THEN 1 ELSE 0 END) AS completed_bookings
FROM properties
LEFT JOIN bookings ON properties.property_id = bookings.property_id;

-- ========================
-- ✅ SAMPLE DATA INSERTS
-- ========================
INSERT INTO users (name, email, password, role, phone, address)
VALUES ('John Doe', 'john.doe@example.com', 'hashed_password', 'owner', '+1 234 567 890', 'Los Angeles, CA');

INSERT INTO properties (owner_id, title, type, description, location, bedrooms, bathrooms, size, price_per_month, main_image)
VALUES 
(1, 'Luxury Apartment', 'Apartment', 'Spacious 3 BHK apartment in the heart of the city.', 'New York', 3, 2, '1500 sqft', 1200, 'property_image1.jpg'),
(1, 'Beachside Villa', 'Villa', 'Beautiful villa with private pool and ocean view.', 'Los Angeles', 4, 3, '3000 sqft', 2500, 'property_image2.jpg'),
(1, 'Modern Office Space', 'Office', 'Fully furnished office space suitable for startups.', 'Houston', 3, 2, '5000 sqft', 4000, 'property_image3.jpg'),
(1, 'Cozy Family House', 'House', 'Comfortable house in a peaceful neighborhood.', 'Chicago', 3, 2, '2000 sqft', 1800, 'property_image4.jpg');
