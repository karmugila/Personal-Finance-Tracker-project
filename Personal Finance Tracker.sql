# Create Database and Use it
DROP DATABASE IF EXISTS PersonalFinance;
CREATE DATABASE PersonalFinance;
USE PersonalFinance;

# Create Tables
CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL,
    type ENUM('Income', 'Expense') NOT NULL
);

CREATE TABLE Income (
    income_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    income_date DATE NOT NULL,
    note VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Expenses (
    expense_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    expense_date DATE NOT NULL,
    note VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

# Insert Dummy Data
INSERT INTO Users (name, email) VALUES
('Mugila', 'mugi@example.com'),
('Jeni', 'jeni@example.com');

INSERT INTO Categories (category_name, type) VALUES
('Salary', 'Income'),
('Freelance', 'Income'),
('Food', 'Expense'),
('Rent', 'Expense'),
('Transport', 'Expense'),
('Entertainment', 'Expense');

INSERT INTO Income (user_id, category_id, amount, income_date, note) VALUES
(1, 1, 5000.00, '2025-10-01', 'Monthly Salary'),
(1, 2, 800.00, '2025-10-10', 'Freelance project'),
(2, 1, 4500.00, '2025-10-05', 'Monthly Salary');

INSERT INTO Expenses (user_id, category_id, amount, expense_date, note) VALUES
(1, 3, 200.00, '2025-10-02', 'Groceries'),
(1, 4, 1200.00, '2025-10-03', 'October Rent'),
(1, 5, 150.00, '2025-10-04', 'Bus pass'),
(1, 6, 100.00, '2025-10-05', 'Movie night'),
(2, 3, 180.00, '2025-10-02', 'Food'),
(2, 4, 1000.00, '2025-10-03', 'Rent');

# Create Views for Reporting
CREATE OR REPLACE VIEW MonthlyIncome AS
SELECT 
    user_id,
    DATE_FORMAT(income_date, '%Y-%m') AS month,
    SUM(amount) AS total_income
FROM Income
GROUP BY user_id, month;

CREATE OR REPLACE VIEW MonthlyExpenses AS
SELECT 
    user_id,
    DATE_FORMAT(expense_date, '%Y-%m') AS month,
    SUM(amount) AS total_expenses
FROM Expenses
GROUP BY user_id, month;

CREATE OR REPLACE VIEW MonthlyBalance AS
SELECT 
    u.user_id,
    u.name,
    i.month,
    i.total_income,
    IFNULL(e.total_expenses, 0) AS total_expenses,
    (i.total_income - IFNULL(e.total_expenses, 0)) AS balance
FROM MonthlyIncome i
JOIN Users u ON u.user_id = i.user_id
LEFT JOIN MonthlyExpenses e 
    ON i.user_id = e.user_id AND i.month = e.month;

# Reports and Summary Queries
#1. Monthly expense summary
SELECT 
    u.name,
    DATE_FORMAT(e.expense_date, '%Y-%m') AS month,
    SUM(e.amount) AS total_expenses
FROM Expenses e
JOIN Users u ON e.user_id = u.user_id
GROUP BY u.name, month
ORDER BY month;

#2. Category-wise spending
SELECT 
    u.name,
    c.category_name,
    SUM(e.amount) AS total_spent
FROM Expenses e
JOIN Users u ON e.user_id = u.user_id
JOIN Categories c ON e.category_id = c.category_id
GROUP BY u.name, c.category_name
ORDER BY total_spent DESC;

#3. Monthly balance view
SELECT * FROM MonthlyBalance;

# 4.Budget alert: users spending > 70% of income
SELECT 
    name,
    month,
    total_income,
    total_expenses,
    (total_expenses / total_income) * 100 AS spent_percentage
FROM MonthlyBalance
WHERE (total_expenses / total_income) * 100 > 70;
