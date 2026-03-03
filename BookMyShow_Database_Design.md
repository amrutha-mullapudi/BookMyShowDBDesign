# BookMyShow Database Design & Implementation

## Overview
This document contains the complete database design for the BookMyShow ticketing platform, including entity-relationship modeling, normalization details, SQL table creation scripts, and sample queries.

---

## Part 1: Database Schema Design

### 1. Entities and Attributes

#### **1.1 Movie**
| Attribute | Type | Description |
|-----------|------|-------------|
| movie_id | INT (PK) | Unique identifier for each movie |
| movie_name | VARCHAR(255) | Name of the movie |
| genre | VARCHAR(100) | Genre of the movie (e.g., Drama, Action, Comedy) |
| language | VARCHAR(50) | Language of the movie (e.g., English, Hindi, Telugu) |
| duration_minutes | INT | Duration of the movie in minutes |
| release_date | DATE | Release date of the movie |
| rating | DECIMAL(3,1) | IMDb/Rating score (e.g., 8.5) |
| created_at | TIMESTAMP | Record creation timestamp |

#### **1.2 Theatre**
| Attribute | Type | Description |
|-----------|------|-------------|
| theatre_id | INT (PK) | Unique identifier for each theatre |
| theatre_name | VARCHAR(255) | Name of the theatre |
| city | VARCHAR(100) | City where theatre is located |
| location | VARCHAR(255) | Specific address/location |
| phone | VARCHAR(20) | Theatre contact number |
| email | VARCHAR(100) | Theatre email |
| total_screens | INT | Total number of screens in theatre |
| created_at | TIMESTAMP | Record creation timestamp |

#### **1.3 Screen**
| Attribute | Type | Description |
|-----------|------|-------------|
| screen_id | INT (PK) | Unique identifier for each screen |
| theatre_id | INT (FK) | Foreign key to Theatre |
| screen_number | VARCHAR(50) | Screen identifier (e.g., Screen 1, Screen A) |
| screen_type | VARCHAR(50) | Type of screen (e.g., IMAX, 4DX, Standard, 3D) |
| total_seats | INT | Total number of seats in the screen |
| created_at | TIMESTAMP | Record creation timestamp |

#### **1.4 Show**
| Attribute | Type | Description |
|-----------|------|-------------|
| show_id | INT (PK) | Unique identifier for each show |
| movie_id | INT (FK) | Foreign key to Movie |
| screen_id | INT (FK) | Foreign key to Screen |
| show_date | DATE | Date of the show |
| show_time | TIME | Start time of the show |
| ticket_price | DECIMAL(10,2) | Price per ticket for this show |
| available_seats | INT | Current number of available seats |
| created_at | TIMESTAMP | Record creation timestamp |

#### **1.5 Seat**
| Attribute | Type | Description |
|-----------|------|-------------|
| seat_id | INT (PK) | Unique identifier for each seat |
| screen_id | INT (FK) | Foreign key to Screen |
| seat_row | VARCHAR(5) | Row letter/identifier (e.g., A, B, C) |
| seat_number | INT | Seat number within the row (e.g., 1, 2, 3) |
| seat_type | VARCHAR(50) | Type of seat (e.g., Standard, Premium, Recliner, VIP) |
| created_at | TIMESTAMP | Record creation timestamp |

#### **1.6 Booking**
| Attribute | Type | Description |
|-----------|------|-------------|
| booking_id | INT (PK) | Unique identifier for each booking |
| show_id | INT (FK) | Foreign key to Show |
| user_id | INT (FK) | Foreign key to User |
| booking_date | TIMESTAMP | Date and time of booking |
| total_price | DECIMAL(10,2) | Total price of the booking |
| booking_status | ENUM | Status (CONFIRMED, CANCELLED, PENDING) |
| created_at | TIMESTAMP | Record creation timestamp |

#### **1.7 BookingDetail** (Junction Table)
| Attribute | Type | Description |
|-----------|------|-------------|
| booking_detail_id | INT (PK) | Unique identifier |
| booking_id | INT (FK) | Foreign key to Booking |
| seat_id | INT (FK) | Foreign key to Seat |
| price | DECIMAL(10,2) | Price for this specific seat |
| created_at | TIMESTAMP | Record creation timestamp |

#### **1.8 User**
| Attribute | Type | Description |
|-----------|------|-------------|
| user_id | INT (PK) | Unique identifier for each user |
| first_name | VARCHAR(100) | User's first name |
| last_name | VARCHAR(100) | User's last name |
| email | VARCHAR(100) UNIQUE | User's email (unique) |
| phone | VARCHAR(20) | User's phone number |
| city | VARCHAR(100) | User's city |
| created_at | TIMESTAMP | Account creation timestamp |

---

### 2. Normalization Rules Compliance

#### **1NF (First Normal Form) - Atomic Values**
- ✅ All attributes contain only atomic (indivisible) values
- ✅ No repeating groups or arrays
- ✅ Each table has a primary key (movie_id, theatre_id, screen_id, show_id, etc.)

**Example**: Movie table has individual columns for movie_name, genre, language, duration - not a single combined column

#### **2NF (Second Normal Form) - Remove Partial Dependencies**
- ✅ All tables are in 1NF
- ✅ All non-key attributes depend on the entire primary key
- ✅ No partial dependencies on composite keys

**Example**: In Booking table, total_price depends on the entire booking_id, not just part of it. Seat-specific details are separated in BookingDetail table.

#### **3NF (Third Normal Form) - Remove Transitive Dependencies**
- ✅ All tables are in 2NF
- ✅ No non-key attribute depends on another non-key attribute
- ✅ All columns depend directly on the primary key

**Example**: In Theatre table, city and location are independent attributes depending on theatre_id, not transitively dependent on each other

#### **BCNF (Boyce-Codd Normal Form)**
- ✅ Every determinant is a candidate key
- ✅ Eliminates all anomalies related to functional dependencies

**Example**: Screen table - screen_id is the primary key, and theatre_id is a non-key attribute that depends on screen_id

---

## Part 2: SQL Implementation

### 3. Create Table Statements

```sql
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
);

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
);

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
);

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
);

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
);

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
);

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
);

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
);
```

---

### 4. Sample Data

```sql
-- Insert Sample Theatres
INSERT INTO Theatre (theatre_name, city, location, phone, email, total_screens) VALUES
('PVR Cinemas', 'Bangalore', '123 MG Road, Bangalore', '080-12345678', 'pvr.bangalore@pvr.com', 5),
('INOX Entertainment', 'Mumbai', '456 Marine Drive, Mumbai', '022-87654321', 'inox.mumbai@inox.com', 4),
('Cinepolis', 'Delhi', '789 Connaught Place, Delhi', '011-22334455', 'cinepolis.delhi@cinepolis.com', 3);

-- Insert Sample Movies
INSERT INTO Movie (movie_name, genre, language, duration_minutes, release_date, rating) VALUES
('The Great Adventure', 'Action', 'English', 148, '2026-02-15', 8.5),
('Dil Aur Jaan', 'Romance', 'Hindi', 135, '2026-02-20', 7.8),
('Dasara', 'Drama', 'Telugu', 152, '2026-01-25', 8.2),
('Avatar: The Way of Water', 'Sci-Fi', 'English', 162, '2022-12-16', 7.9);

-- Insert Sample Screens
INSERT INTO Screen (theatre_id, screen_number, screen_type, total_seats) VALUES
(1, 'Screen 1', 'IMAX', 180),
(1, 'Screen 2', '4DX', 120),
(1, 'Screen 3', 'Standard', 150),
(2, 'Screen 1', '3D', 140),
(2, 'Screen 2', 'IMAX', 200),
(3, 'Screen 1', 'Premium', 100);

-- Insert Sample Shows (for March 3, 2026 and March 4, 2026)
INSERT INTO Show (movie_id, screen_id, show_date, show_time, ticket_price, available_seats) VALUES
-- PVR Cinemas, Bangalore - March 3, 2026
(1, 1, '2026-03-03', '10:30:00', 250.00, 170),
(1, 1, '2026-03-03', '13:45:00', 300.00, 155),
(1, 1, '2026-03-03', '17:00:00', 350.00, 140),
(1, 1, '2026-03-03', '20:15:00', 350.00, 120),
(2, 2, '2026-03-03', '11:00:00', 280.00, 110),
(2, 2, '2026-03-03', '14:30:00', 320.00, 95),
(2, 2, '2026-03-03', '18:00:00', 350.00, 80),
(3, 3, '2026-03-03', '09:30:00', 200.00, 145),
(3, 3, '2026-03-03', '12:45:00', 250.00, 130),
(3, 3, '2026-03-03', '16:15:00', 300.00, 115),
(4, 3, '2026-03-03', '19:30:00', 350.00, 100),

-- INOX Entertainment, Mumbai - March 3, 2026
(1, 4, '2026-03-03', '11:30:00', 280.00, 130),
(1, 4, '2026-03-03', '15:00:00', 320.00, 110),
(1, 4, '2026-03-03', '18:30:00', 350.00, 90),
(2, 5, '2026-03-03', '10:00:00', 300.00, 185),
(2, 5, '2026-03-03', '13:15:00', 340.00, 165),
(2, 5, '2026-03-03', '16:45:00', 380.00, 140),

-- March 4, 2026
(1, 1, '2026-03-04', '10:30:00', 250.00, 175),
(2, 2, '2026-03-04', '11:00:00', 280.00, 115),
(3, 3, '2026-03-04', '09:30:00', 200.00, 150);

-- Insert Sample Seats (for Screen 1 - PVR Cinemas)
INSERT INTO Seat (screen_id, seat_row, seat_number, seat_type) VALUES
(1, 'A', 1, 'Standard'),
(1, 'A', 2, 'Standard'),
(1, 'A', 3, 'Standard'),
(1, 'A', 4, 'Standard'),
(1, 'A', 5, 'Standard'),
(1, 'B', 1, 'Standard'),
(1, 'B', 2, 'Premium'),
(1, 'B', 3, 'Premium'),
(1, 'B', 4, 'Premium'),
(1, 'B', 5, 'Standard'),
(1, 'C', 1, 'VIP'),
(1, 'C', 2, 'VIP'),
(1, 'C', 3, 'VIP'),
(1, 'C', 4, 'VIP'),
(1, 'C', 5, 'VIP');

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
(1, 1, 250.00),
(1, 2, 250.00),
(2, 6, 250.00),
(2, 7, 300.00),
(2, 8, 300.00),
(3, 11, 350.00),
(3, 12, 350.00),
(4, 3, 280.00),
(4, 4, 280.00),
(5, 9, 280.00),
(5, 10, 280.00),
(5, 15, 280.00);
```

---

## Part 3: Query Solutions

### P2 Solution: List all shows on a given date at a given theatre with their timings

#### **Query**
```sql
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
    CONCAT(TIME_FORMAT(s.show_time, '%H:%i'), ' - ', TIME_FORMAT(ADDTIME(s.show_time, SEC_TO_TIME(m.duration_minutes * 60)), '%H:%i')) AS show_timing,
    s.ticket_price,
    s.available_seats,
    sc.total_seats
FROM Show s
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
INNER JOIN Theatre t ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = 1 
  AND s.show_date = '2026-03-03'
ORDER BY s.show_time ASC;
```

#### **Alternative Query (with Theatre Name)**
```sql
SELECT 
    t.theatre_name,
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
    ROUND((s.available_seats / sc.total_seats * 100), 2) AS occupancy_percentage
FROM Show s
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
INNER JOIN Theatre t ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = ? 
  AND s.show_date = ?
ORDER BY s.show_time ASC;
```

#### **Parameterized Query (Recommended for PHP/Python/Java)**
```sql
SELECT 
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
WHERE t.theatre_id = :theatre_id 
  AND s.show_date = :show_date
ORDER BY s.show_time ASC;
```

#### **Expected Output (Sample)**
For Theatre ID = 1 and Date = 2026-03-03:

| theatre_name | show_id | movie_name | genre | language | duration_minutes | screen_number | screen_type | show_date | show_time | show_end_time | ticket_price | available_seats | total_seats | occupancy_percentage |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PVR Cinemas | 1 | The Great Adventure | Action | English | 148 | Screen 1 | IMAX | 2026-03-03 | 10:30:00 | 12:58 | 250.00 | 170 | 180 | 5.56 |
| PVR Cinemas | 2 | The Great Adventure | Action | English | 148 | Screen 1 | IMAX | 2026-03-03 | 13:45:00 | 16:13 | 300.00 | 155 | 180 | 13.89 |
| PVR Cinemas | 3 | The Great Adventure | Action | English | 148 | Screen 1 | IMAX | 2026-03-03 | 17:00:00 | 19:28 | 350.00 | 140 | 180 | 22.22 |
| PVR Cinemas | 4 | The Great Adventure | Action | English | 148 | Screen 1 | IMAX | 2026-03-03 | 20:15:00 | 22:43 | 350.00 | 120 | 180 | 33.33 |
| PVR Cinemas | 5 | Dil Aur Jaan | Romance | Hindi | 135 | Screen 2 | 4DX | 2026-03-03 | 11:00:00 | 13:15 | 280.00 | 110 | 120 | 8.33 |
| PVR Cinemas | 6 | Dil Aur Jaan | Romance | Hindi | 135 | Screen 2 | 4DX | 2026-03-03 | 14:30:00 | 16:45 | 320.00 | 95 | 120 | 20.83 |
| PVR Cinemas | 7 | Dil Aur Jaan | Romance | Hindi | 135 | Screen 2 | 4DX | 2026-03-03 | 18:00:00 | 20:15 | 350.00 | 80 | 120 | 33.33 |

---

## Additional Useful Queries

### Get Next 7 Days of Shows at a Theatre
```sql
SELECT DISTINCT 
    s.show_date
FROM Show s
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
WHERE sc.theatre_id = 1
  AND s.show_date >= CURDATE()
ORDER BY s.show_date ASC
LIMIT 7;
```

### Get All Movies Running at a Theatre on a Date Range
```sql
SELECT DISTINCT
    m.movie_id,
    m.movie_name,
    m.genre,
    m.language,
    m.duration_minutes,
    m.rating
FROM Movie m
INNER JOIN Show s ON m.movie_id = s.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
WHERE sc.theatre_id = 1
  AND s.show_date BETWEEN '2026-03-03' AND '2026-03-09'
ORDER BY m.movie_name ASC;
```

### Get Show Occupancy Statistics
```sql
SELECT 
    s.show_id,
    m.movie_name,
    s.show_date,
    s.show_time,
    s.available_seats,
    sc.total_seats,
    (sc.total_seats - s.available_seats) AS booked_seats,
    ROUND(((sc.total_seats - s.available_seats) / sc.total_seats * 100), 2) AS occupancy_percentage
FROM Show s
INNER JOIN Movie m ON s.movie_id = m.movie_id
INNER JOIN Screen sc ON s.screen_id = sc.screen_id
WHERE sc.theatre_id = 1
  AND s.show_date = '2026-03-03'
ORDER BY occupancy_percentage DESC;
```

---

## Summary

### Tables Created
1. **Theatre** - Stores theatre information
2. **Movie** - Stores movie details
3. **Screen** - Stores screen information per theatre
4. **Show** - Stores show timings and availability
5. **Seat** - Stores seat details per screen
6. **User** - Stores user/customer information
7. **Booking** - Stores booking transactions
8. **BookingDetail** - Junction table linking bookings to seats

### Normalization Compliance
- ✅ **1NF**: All attributes are atomic
- ✅ **2NF**: No partial dependencies
- ✅ **3NF**: No transitive dependencies
- ✅ **BCNF**: All determinants are candidate keys

### Key Features
- Foreign key constraints ensure referential integrity
- Unique constraints prevent duplicate data
- Indexes for performance optimization
- Timestamps for audit trails
- ENUM for status values
- Proper handling of many-to-many relationships
