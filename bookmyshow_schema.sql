-- ============================================================================
-- BookMyShow Database Schema
-- ============================================================================
-- This script creates the complete database schema for the BookMyShow 
-- ticketing platform with all tables, constraints, indexes, and sample data.
-- ============================================================================

-- ============================================================================
-- PART 1: CREATE TABLES
-- ============================================================================

-- Create Theatre Table
CREATE TABLE Theatre (
    theatre_id INT PRIMARY KEY AUTO_INCREMENT,
    theatre_name VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    location VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    total_screens INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_city (city),
    INDEX idx_theatre_name (theatre_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create Movie Table
CREATE TABLE Movie (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_name VARCHAR(255) NOT NULL,
    genre VARCHAR(100),
    language VARCHAR(50) NOT NULL,
    duration_minutes INT NOT NULL,
    release_date DATE,
    rating DECIMAL(3,1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_movie_name (movie_name),
    INDEX idx_release_date (release_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create Screen Table
CREATE TABLE Screen (
    screen_id INT PRIMARY KEY AUTO_INCREMENT,
    theatre_id INT NOT NULL,
    screen_number VARCHAR(50) NOT NULL,
    screen_type VARCHAR(50),
    total_seats INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (theatre_id) REFERENCES Theatre(theatre_id) ON DELETE CASCADE,
    UNIQUE KEY unique_screen_per_theatre (theatre_id, screen_number),
    INDEX idx_theatre_id (theatre_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create Show Table
CREATE TABLE Show (
    show_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT NOT NULL,
    screen_id INT NOT NULL,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    ticket_price DECIMAL(10,2) NOT NULL,
    available_seats INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id) ON DELETE CASCADE,
    FOREIGN KEY (screen_id) REFERENCES Screen(screen_id) ON DELETE CASCADE,
    INDEX idx_show_date (show_date),
    INDEX idx_movie_id (movie_id),
    INDEX idx_screen_id (screen_id),
    UNIQUE KEY unique_show (screen_id, show_date, show_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create Seat Table
CREATE TABLE Seat (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    screen_id INT NOT NULL,
    seat_row VARCHAR(5) NOT NULL,
    seat_number INT NOT NULL,
    seat_type VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (screen_id) REFERENCES Screen(screen_id) ON DELETE CASCADE,
    UNIQUE KEY unique_seat (screen_id, seat_row, seat_number),
    INDEX idx_screen_id (screen_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create User Table
CREATE TABLE User (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    city VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_city (city)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create Booking Table
CREATE TABLE Booking (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    show_id INT NOT NULL,
    user_id INT NOT NULL,
    booking_date TIMESTAMP NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    booking_status ENUM('CONFIRMED', 'CANCELLED', 'PENDING') DEFAULT 'CONFIRMED',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (show_id) REFERENCES Show(show_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    INDEX idx_show_id (show_id),
    INDEX idx_user_id (user_id),
    INDEX idx_booking_date (booking_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create BookingDetail Table (Junction Table)
CREATE TABLE BookingDetail (
    booking_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    seat_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id) ON DELETE CASCADE,
    FOREIGN KEY (seat_id) REFERENCES Seat(seat_id) ON DELETE CASCADE,
    UNIQUE KEY unique_booking_seat (booking_id, seat_id),
    INDEX idx_booking_id (booking_id),
    INDEX idx_seat_id (seat_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- PART 2: INSERT SAMPLE DATA
-- ============================================================================

-- Insert Sample Theatres
INSERT INTO Theatre (theatre_name, city, location, phone, email, total_screens) VALUES
('PVR Nexus (For...', 'Bangalore', '123 MG Road, Bangalore', '080-12345678', 'pvr.bangalore@pvr.com', 5),
('INOX Entertainment', 'Mumbai', '456 Marine Drive, Mumbai', '022-87654321', 'inox.mumbai@inox.com', 4),
('Cinepolis', 'Delhi', '789 Connaught Place, Delhi', '011-22334455', 'cinepolis.delhi@cinepolis.com', 3);

-- Insert Sample Movies
INSERT INTO Movie (movie_name, genre, language, duration_minutes, release_date, rating) VALUES
('Dasara', 'Drama', 'Telugu', 152, '2026-01-25', 8.2),
('Kisi Ka Bhai Kisi Ki Jaan', 'Romance', 'Hindi', 165, '2026-02-10', 7.5),
('Tu Jhoothi Main Makkaar', 'Comedy', 'Hindi', 145, '2026-02-01', 7.9),
('Avatar: The Way of Water', 'Sci-Fi', 'English', 162, '2022-12-16', 7.9),
('The Great Adventure', 'Action', 'English', 148, '2026-02-15', 8.5);

-- Insert Sample Screens
INSERT INTO Screen (theatre_id, screen_number, screen_type, total_seats) VALUES
(1, 'Screen 1', 'IMAX', 180),
(1, 'Screen 2', '4DX', 120),
(1, 'Screen 3', 'Standard', 150),
(2, 'Screen 1', '3D', 140),
(2, 'Screen 2', 'IMAX', 200),
(3, 'Screen 1', 'Premium', 100);

-- Insert Sample Shows (for March 3, 2026)
INSERT INTO Show (movie_id, screen_id, show_date, show_time, ticket_price, available_seats) VALUES
-- PVR Cinemas, Bangalore - March 3, 2026 - Dasara (Screen 1)
(1, 1, '2026-03-03', '10:30:00', 250.00, 170),
(1, 1, '2026-03-03', '13:45:00', 300.00, 155),
(1, 1, '2026-03-03', '17:00:00', 350.00, 140),
(1, 1, '2026-03-03', '20:15:00', 350.00, 120),
-- PVR Cinemas, Bangalore - March 3, 2026 - Kisi Ka Bhai Kisi Ki Jaan (Screen 2)
(2, 2, '2026-03-03', '11:00:00', 280.00, 110),
(2, 2, '2026-03-03', '14:30:00', 320.00, 95),
(2, 2, '2026-03-03', '18:00:00', 350.00, 80),
(2, 2, '2026-03-03', '21:15:00', 380.00, 60),
-- PVR Cinemas, Bangalore - March 3, 2026 - Tu Jhoothi Main Makkaar (Screen 3)
(3, 3, '2026-03-03', '09:30:00', 200.00, 145),
(3, 3, '2026-03-03', '12:45:00', 250.00, 130),
(3, 3, '2026-03-03', '16:15:00', 300.00, 115),
(3, 3, '2026-03-03', '19:30:00', 350.00, 100),
-- INOX Entertainment, Mumbai - March 3, 2026 - Dasara (Screen 1)
(1, 4, '2026-03-03', '11:30:00', 280.00, 130),
(1, 4, '2026-03-03', '15:00:00', 320.00, 110),
(1, 4, '2026-03-03', '18:30:00', 350.00, 90),
-- INOX Entertainment, Mumbai - March 3, 2026 - Avatar (Screen 2)
(4, 5, '2026-03-03', '10:00:00', 300.00, 185),
(4, 5, '2026-03-03', '13:15:00', 340.00, 165),
(4, 5, '2026-03-03', '16:45:00', 380.00, 140),
-- March 4, 2026
(1, 1, '2026-03-04', '10:30:00', 250.00, 175),
(2, 2, '2026-03-04', '11:00:00', 280.00, 115),
(3, 3, '2026-03-04', '09:30:00', 200.00, 150);

-- Insert Sample Seats for Screen 1 (180 seats)
INSERT INTO Seat (screen_id, seat_row, seat_number, seat_type) VALUES
-- Row A (Standard)
(1, 'A', 1, 'Standard'), (1, 'A', 2, 'Standard'), (1, 'A', 3, 'Standard'), (1, 'A', 4, 'Standard'), (1, 'A', 5, 'Standard'),
-- Row B (Premium)
(1, 'B', 1, 'Standard'), (1, 'B', 2, 'Premium'), (1, 'B', 3, 'Premium'), (1, 'B', 4, 'Premium'), (1, 'B', 5, 'Standard'),
-- Row C (VIP)
(1, 'C', 1, 'VIP'), (1, 'C', 2, 'VIP'), (1, 'C', 3, 'VIP'), (1, 'C', 4, 'VIP'), (1, 'C', 5, 'VIP');

-- Insert Sample Users
INSERT INTO User (first_name, last_name, email, phone, city) VALUES
('Rajesh', 'Kumar', 'rajesh.kumar@email.com', '9876543210', 'Bangalore'),
('Priya', 'Singh', 'priya.singh@email.com', '9123456789', 'Mumbai'),
('Amit', 'Patel', 'amit.patel@email.com', '8765432109', 'Delhi'),
('Neha', 'Sharma', 'neha.sharma@email.com', '7654321098', 'Bangalore');

-- Insert Sample Bookings
INSERT INTO Booking (show_id, user_id, booking_date, total_price, booking_status) VALUES
(1, 1, '2026-03-01 14:30:00', 500.00, 'CONFIRMED'),
(1, 2, '2026-03-01 15:45:00', 750.00, 'CONFIRMED'),
(2, 3, '2026-03-01 16:20:00', 600.00, 'CONFIRMED'),
(5, 4, '2026-03-02 10:15:00', 560.00, 'CONFIRMED'),
(5, 1, '2026-03-02 11:00:00', 840.00, 'CONFIRMED');

-- Insert Sample Booking Details
INSERT INTO BookingDetail (booking_id, seat_id, price) VALUES
(1, 1, 250.00), (1, 2, 250.00),
(2, 6, 250.00), (2, 7, 300.00), (2, 8, 300.00),
(3, 11, 350.00), (3, 12, 350.00),
(4, 3, 280.00), (4, 4, 280.00),
(5, 9, 280.00), (5, 10, 280.00), (5, 15, 280.00);

-- ============================================================================
-- PART 3: P2 SOLUTION QUERIES
-- ============================================================================

-- ============================================================================
-- Query P2.1: List all shows on a given date at a given theatre with timings
-- ============================================================================
-- This query fetches all shows running at a specific theatre on a specific date
-- along with movie details, screen information, and timing details.
--
-- Usage: Replace 1 with desired theatre_id and '2026-03-03' with desired date
-- ============================================================================
SELECT 
    s.show_id,
    m.movie_name,
    m.genre,
    m.language,
    m.duration_minutes,
    sc.screen_number,
    sc.screen_type,
    s.show_date,
    s.show_time,
    TIME_FORMAT(ADDTIME(s.show_time, SEC_TO_TIME(m.duration_minutes * 60)), '%H:%i') AS show_end_time,
    s.ticket_price,
    s.available_seats,
    sc.total_seats,
    ROUND(((sc.total_seats - s.available_seats) / sc.total_seats * 100), 2) AS occupancy_percentage
FROM Show s
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
INNER JOIN Theatre t ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = 1 
  AND s.show_date = '2026-03-03'
ORDER BY s.show_time ASC;

-- ============================================================================
-- Query P2.2: Alternative - with Theatre Details
-- ============================================================================
SELECT 
    t.theatre_id,
    t.theatre_name,
    t.city,
    t.location,
    s.show_id,
    m.movie_name,
    m.genre,
    m.language,
    m.duration_minutes,
    m.rating,
    sc.screen_number,
    sc.screen_type,
    s.show_date,
    s.show_time,
    TIME_FORMAT(ADDTIME(s.show_time, SEC_TO_TIME(m.duration_minutes * 60)), '%H:%i') AS show_end_time,
    s.ticket_price,
    s.available_seats,
    sc.total_seats,
    ROUND(((sc.total_seats - s.available_seats) / sc.total_seats * 100), 2) AS occupancy_percentage
FROM Show s
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
INNER JOIN Theatre t ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = 1 
  AND s.show_date = '2026-03-03'
ORDER BY s.show_time ASC;

-- ============================================================================
-- Query P2.3: Group Shows by Movie at a Theatre on a Date
-- ============================================================================
SELECT 
    m.movie_id,
    m.movie_name,
    m.genre,
    m.language,
    m.duration_minutes,
    COUNT(DISTINCT s.show_id) AS total_shows,
    MIN(s.show_time) AS first_show,
    MAX(s.show_time) AS last_show,
    MIN(s.ticket_price) AS min_price,
    MAX(s.ticket_price) AS max_price
FROM Show s
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
INNER JOIN Theatre t ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = 1 
  AND s.show_date = '2026-03-03'
GROUP BY m.movie_id, m.movie_name, m.genre, m.language, m.duration_minutes
ORDER BY m.movie_name ASC;

-- ============================================================================
-- Additional Useful Queries
-- ============================================================================

-- ============================================================================
-- Get Next 7 Days Available Dates at a Theatre
-- ============================================================================
SELECT DISTINCT 
    s.show_date,
    COUNT(DISTINCT s.show_id) AS total_shows,
    COUNT(DISTINCT m.movie_id) AS total_movies
FROM Show s
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
INNER JOIN Movie m ON s.movie_id = m.movie_id
WHERE sc.theatre_id = 1
  AND s.show_date >= CURDATE()
GROUP BY s.show_date
ORDER BY s.show_date ASC
LIMIT 7;

-- ============================================================================
-- Get All Movies Running at a Theatre
-- ============================================================================
SELECT DISTINCT
    m.movie_id,
    m.movie_name,
    m.genre,
    m.language,
    m.duration_minutes,
    m.rating,
    COUNT(DISTINCT s.show_id) AS total_shows,
    DATE(MIN(s.show_date)) AS first_show_date,
    DATE(MAX(s.show_date)) AS last_show_date
FROM Movie m
INNER JOIN Show s ON m.movie_id = s.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
WHERE sc.theatre_id = 1
  AND s.show_date >= CURDATE()
GROUP BY m.movie_id, m.movie_name, m.genre, m.language, m.duration_minutes, m.rating
ORDER BY m.movie_name ASC;

-- ============================================================================
-- Get Show Occupancy Statistics for a Theatre on a Date
-- ============================================================================
SELECT 
    s.show_id,
    m.movie_name,
    s.show_date,
    s.show_time,
    sc.screen_number,
    s.available_seats,
    sc.total_seats,
    (sc.total_seats - s.available_seats) AS booked_seats,
    ROUND(((sc.total_seats - s.available_seats) / sc.total_seats * 100), 2) AS occupancy_percentage
FROM Show s
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
WHERE sc.theatre_id = 1
  AND s.show_date = '2026-03-03'
ORDER BY s.show_time ASC;

-- ============================================================================
-- Get User Booking History with Details
-- ============================================================================
SELECT 
    b.booking_id,
    CONCAT(u.first_name, ' ', u.last_name) AS customer_name,
    u.email,
    m.movie_name,
    t.theatre_name,
    s.show_date,
    s.show_time,
    b.total_price,
    b.booking_status,
    COUNT(bd.seat_id) AS seats_booked,
    GROUP_CONCAT(CONCAT(st.seat_row, st.seat_number) ORDER BY st.seat_row, st.seat_number SEPARATOR ', ') AS seat_numbers
FROM Booking b
INNER JOIN User u ON b.user_id = u.user_id
INNER JOIN Show s ON b.show_id = s.show_id
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
INNER JOIN Theatre t ON sc.theatre_id = t.theatre_id
LEFT JOIN BookingDetail bd ON b.booking_id = bd.booking_id
LEFT JOIN Seat st ON bd.seat_id = st.seat_id
WHERE b.booking_status = 'CONFIRMED'
GROUP BY b.booking_id
ORDER BY b.booking_date DESC;
