-- Create Tables
DROP TABLE IF EXISTS Books;
CREATE TABLE Books (
    Book_ID SERIAL PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price NUMERIC(10, 2),
    Stock INT
);
-- for creating customers  table
DROP TABLE IF EXISTS customers;
CREATE TABLE Customers (
    Customer_ID SERIAL PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    Country VARCHAR(150)
);
-- for creating order table and joining with customers and books table 
-- common column called customer id and book id 
DROP TABLE IF EXISTS orders;
CREATE TABLE Orders (
    Order_ID SERIAL PRIMARY KEY,
    Customer_ID INT REFERENCES Customers(Customer_ID),
    Book_ID INT REFERENCES Books(Book_ID),
    Order_Date DATE,
    Quantity INT,
    Total_Amount NUMERIC(10, 2)
);


SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Orders;

-- 1) Retrieve all books in the "Fiction" genre:
SELECT * FROM Books
where genre='Fiction';


-- 2) Find books published after the year 1950:
SELECT * FROM Books
where published_year>1950
order by published_year asc;

-- 3) List all customers from the Canada:
SELECT * FROM Customers
where country ='Canada';

-- 4) Show orders placed in November 2023:
SELECT * 
FROM Orders
WHERE order_date >= '2023-11-01'
AND order_date < '2023-12-01'
order by order_date;
-- alternate way 
SELECT *
FROM Orders
WHERE EXTRACT(MONTH FROM order_date) = 11
AND EXTRACT(YEAR FROM order_date) = 2023
order by order_date;
-- 5) Retrieve the total stock of books available:
SELECT SUM(stock) AS total_stock
FROM Books;

-- 6) Find the details of the most expensive book:
Select * from Books 
where price = (Select max(price) from Books);


-- 7) Show all customers who ordered more than 1 quantity of a book:
Select * from Customers c
join Orders o
on c.customer_id=o.customer_id
where o.quantity > 1
order by c.customer_id asc; 

-- 8) Retrieve all orders where the total amount exceeds $20:

SELECT * FROM Orders
where total_amount>20;

-- 9) List all genres available in the Books table:
Select genre from Books
group by genre;

-- 10) Find the book with the lowest stock:
Select * from Books
where stock = (select min(stock) from Books);

-- 11) Calculate the total revenue generated from all orders:
Select sum(total_amount) as total_revenue  from Orders;

-- Advance Questions : 

-- 1) Retrieve the total number of books sold for each genre:
SELECT * FROM Books

SELECT * FROM Books limit 5;
SELECT * FROM Customers limit 5;
SELECT * FROM Orders limit 5;

SELECT b.genre, sum(o.quantity) as total_book_sold
FROM Books b
JOIN Orders o
ON b.book_id = o.book_id
group by b.genre;

-- 2) Find the average price of books in the "Fantasy" genre:
SELECT avg(price)
FROM Books 
where genre = 'Fantasy';


-- 3) List customers who have placed at least 2 orders:

select customer_id,count(order_id) as order_count
from Orders 
group by customer_id
having count(order_id)>=2;

-- 4) Find the most frequently ordered book:
select b.title,o.book_id,count(o.order_id) as order_count
from Orders o
join Books b
on o.book_id = b.book_id
group by o.book_id,b.title
order by count(o.order_id) desc;

-- 5) Show the top 3 most expensive books of 'Fantasy' Genre :
select * from Books
where genre = 'Fantasy'
order by price desc limit 3;


-- 6) Retrieve the total quantity of books sold by each author:

SELECT b.author, sum(o.quantity) as total_book_sold
FROM Books b
JOIN Orders o
ON b.book_id = o.book_id
group by b.author
order by total_book_sold desc;

-- 7) List the cities where customers who spent over $30 are located:
Select distinct c.city from Customers c
join Orders o
on o.customer_id=c.customer_id
where o.total_amount > 30;


SELECT DISTINCT c.city
FROM Orders o
JOIN Customers c
ON o.customer_id = c.customer_id
WHERE o.total_amount > 30;

-- 8) Find the customer who spent the most on orders:
SELECT c.name,sum(o.total_amount)
FROM Orders o
JOIN Customers c
ON o.customer_id = c.customer_id
group by c.name 
order by sum(o.total_amount) desc limit 1;

--9) Calculate the stock remaining after fulfilling all orders:

SELECT b.book_id, b.title, b.stock,
       COALESCE(SUM(o.quantity),0) AS Order_quantity,
       b.stock - COALESCE(SUM(o.quantity),0) AS Remaining_Quantity
FROM books b
LEFT JOIN orders o ON b.book_id = o.book_id
GROUP BY b.book_id;