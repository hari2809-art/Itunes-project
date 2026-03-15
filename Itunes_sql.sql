-- =====================================================
-- iTunes Apple Music Store Analysis
-- Complete SQL Project
-- Student: Harinath Gurram
-- =====================================================


-- =====================================================
-- 1. CREATE DATABASE
-- =====================================================

DROP DATABASE IF EXISTS itunes_analysis;
CREATE DATABASE itunes_analysis;
USE itunes_analysis;


-- =====================================================
-- 2. CREATE TABLES
-- =====================================================

CREATE TABLE artists (
    ArtistId INT PRIMARY KEY,
    Name VARCHAR(255)
);

CREATE TABLE albums (
    AlbumId INT PRIMARY KEY,
    Title VARCHAR(255),
    ArtistId INT,
    FOREIGN KEY (ArtistId) REFERENCES artists(ArtistId)
);

CREATE TABLE genres (
    GenreId INT PRIMARY KEY,
    Name VARCHAR(120)
);

CREATE TABLE media_types (
    MediaTypeId INT PRIMARY KEY,
    Name VARCHAR(120)
);

CREATE TABLE tracks (
    TrackId INT PRIMARY KEY,
    Name VARCHAR(255),
    AlbumId INT,
    MediaTypeId INT,
    GenreId INT,
    Composer VARCHAR(255),
    Milliseconds INT,
    Bytes INT,
    UnitPrice DECIMAL(10,2),
    FOREIGN KEY (AlbumId) REFERENCES albums(AlbumId),
    FOREIGN KEY (MediaTypeId) REFERENCES media_types(MediaTypeId),
    FOREIGN KEY (GenreId) REFERENCES genres(GenreId)
);

CREATE TABLE employees (
    EmployeeId INT PRIMARY KEY,
    LastName VARCHAR(50),
    FirstName VARCHAR(50),
    Title VARCHAR(100),
    ReportsTo INT,
    Levels VARCHAR(10),
    BirthDate DATETIME,
    HireDate DATETIME,
    Address VARCHAR(200),
    City VARCHAR(50),
    State VARCHAR(50),
    Country VARCHAR(50),
    PostalCode VARCHAR(20),
    Phone VARCHAR(30),
    Fax VARCHAR(30),
    Email VARCHAR(100)
);

CREATE TABLE customers (
    CustomerId INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Company VARCHAR(100),
    Address VARCHAR(200),
    City VARCHAR(50),
    State VARCHAR(50),
    Country VARCHAR(50),
    PostalCode VARCHAR(20),
    Phone VARCHAR(30),
    Fax VARCHAR(30),
    Email VARCHAR(100),
    SupportRepId INT,
    FOREIGN KEY (SupportRepId) REFERENCES employees(EmployeeId)
);

CREATE TABLE invoices (
    InvoiceId INT PRIMARY KEY,
    CustomerId INT,
    InvoiceDate DATETIME,
    BillingAddress VARCHAR(200),
    BillingCity VARCHAR(50),
    BillingState VARCHAR(50),
    BillingCountry VARCHAR(50),
    BillingPostalCode VARCHAR(20),
    Total DECIMAL(10,2),
    FOREIGN KEY (CustomerId) REFERENCES customers(CustomerId)
);

CREATE TABLE invoice_items (
    InvoiceLineId INT PRIMARY KEY,
    InvoiceId INT,
    TrackId INT,
    UnitPrice DECIMAL(10,2),
    Quantity INT,
    FOREIGN KEY (InvoiceId) REFERENCES invoices(InvoiceId),
    FOREIGN KEY (TrackId) REFERENCES tracks(TrackId)
);


-- =====================================================
-- 3. LOAD DATA INTO TABLES
-- =====================================================

LOAD DATA INFILE 'artists.csv'
INTO TABLE artists
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'albums.csv'
INTO TABLE albums
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'genres.csv'
INTO TABLE genres
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'media_types.csv'
INTO TABLE media_types
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'tracks.csv'
INTO TABLE tracks
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'employees.csv'
INTO TABLE employees
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'invoices.csv'
INTO TABLE invoices
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;

LOAD DATA INFILE 'invoice_items.csv'
INTO TABLE invoice_items
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;


-- =====================================================
-- 4. BUSINESS QUESTIONS
-- =====================================================


-- Q1. Who is the senior most employee based on job title?

SELECT *
FROM employees
ORDER BY Levels DESC
LIMIT 1;


-- Q2. Which countries have the most invoices?

SELECT BillingCountry, COUNT(*) AS Invoice_Count
FROM invoices
GROUP BY BillingCountry
ORDER BY Invoice_Count DESC;


-- Q3. What are the top 3 values of total invoice?

SELECT Total
FROM invoices
ORDER BY Total DESC
LIMIT 3;


-- Q4. Which city has the best customers?

SELECT BillingCity, SUM(Total) AS Total_Revenue
FROM invoices
GROUP BY BillingCity
ORDER BY Total_Revenue DESC
LIMIT 1;


-- Q5. Who is the best customer?

SELECT c.CustomerId, c.FirstName, c.LastName,
SUM(i.Total) AS Total_Spent
FROM customers c
JOIN invoices i
ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId
ORDER BY Total_Spent DESC
LIMIT 1;


-- Q6. Rock music listeners

SELECT DISTINCT c.Email, c.FirstName, c.LastName
FROM customers c
JOIN invoices i ON c.CustomerId = i.CustomerId
JOIN invoice_items il ON i.InvoiceId = il.InvoiceId
JOIN tracks t ON il.TrackId = t.TrackId
JOIN genres g ON t.GenreId = g.GenreId
WHERE g.Name = 'Rock'
ORDER BY Email;


-- Q7. Top 10 artists who have written the most rock music

SELECT ar.Name AS Artist,
COUNT(t.TrackId) AS Rock_Tracks
FROM artists ar
JOIN albums al ON ar.ArtistId = al.ArtistId
JOIN tracks t ON al.AlbumId = t.AlbumId
JOIN genres g ON t.GenreId = g.GenreId
WHERE g.Name = 'Rock'
GROUP BY ar.ArtistId
ORDER BY Rock_Tracks DESC
LIMIT 10;


-- Q8. Tracks longer than average song length

SELECT Name, Milliseconds
FROM tracks
WHERE Milliseconds > (
    SELECT AVG(Milliseconds) FROM tracks
)
ORDER BY Milliseconds DESC;


-- Q9. Amount spent by each customer on artists

SELECT c.FirstName, c.LastName,
ar.Name AS Artist,
SUM(il.UnitPrice * il.Quantity) AS Total_Spent
FROM customers c
JOIN invoices i ON c.CustomerId = i.CustomerId
JOIN invoice_items il ON i.InvoiceId = il.InvoiceId
JOIN tracks t ON il.TrackId = t.TrackId
JOIN albums al ON t.AlbumId = al.AlbumId
JOIN artists ar ON al.ArtistId = ar.ArtistId
GROUP BY c.CustomerId, ar.ArtistId
ORDER BY Total_Spent DESC;


-- Q10. Most popular genre for each country

SELECT Country, Genre, Purchases
FROM (
    SELECT i.BillingCountry AS Country,
    g.Name AS Genre,
    COUNT(il.Quantity) AS Purchases,
    RANK() OVER(PARTITION BY i.BillingCountry ORDER BY COUNT(il.Quantity) DESC) AS RankNum
    FROM invoices i
    JOIN invoice_items il ON i.InvoiceId = il.InvoiceId
    JOIN tracks t ON il.TrackId = t.TrackId
    JOIN genres g ON t.GenreId = g.GenreId
    GROUP BY Country, Genre
) AS RankedGenres
WHERE RankNum = 1;


-- Q11. Customer who spent the most for each country

SELECT Country, FirstName, LastName, Total_Spent
FROM (
    SELECT c.FirstName, c.LastName,
    i.BillingCountry AS Country,
    SUM(i.Total) AS Total_Spent,
    RANK() OVER(PARTITION BY i.BillingCountry ORDER BY SUM(i.Total) DESC) AS RankNum
    FROM customers c
    JOIN invoices i ON c.CustomerId = i.CustomerId
    GROUP BY c.CustomerId, Country
) AS RankedCustomers
WHERE RankNum = 1;


-- Q12. Most popular artists

SELECT ar.Name AS Artist,
COUNT(il.Quantity) AS Sales
FROM artists ar
JOIN albums al ON ar.ArtistId = al.ArtistId
JOIN tracks t ON al.AlbumId = t.AlbumId
JOIN invoice_items il ON t.TrackId = il.TrackId
GROUP BY ar.ArtistId
ORDER BY Sales DESC
LIMIT 10;


-- Q13. Most popular song

SELECT t.Name AS Song,
COUNT(il.Quantity) AS Purchases
FROM tracks t
JOIN invoice_items il ON t.TrackId = il.TrackId
GROUP BY t.TrackId
ORDER BY Purchases DESC
LIMIT 1;


-- Q14. Average price of tracks by genre

SELECT g.Name AS Genre,
AVG(t.UnitPrice) AS Average_Price
FROM tracks t
JOIN genres g ON t.GenreId = g.GenreId
GROUP BY g.Name
ORDER BY Average_Price DESC;


-- Q15. Most popular countries for music purchases

SELECT BillingCountry,
COUNT(InvoiceId) AS Total_Purchases
FROM invoices
GROUP BY BillingCountry
ORDER BY Total_Purchases DESC;


-- =====================================================
-- END OF PROJECT
-- =====================================================