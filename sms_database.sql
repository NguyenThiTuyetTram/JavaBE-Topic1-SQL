
CREATE DATABASE sms;
USE sms;
DROP DATABASE sms;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(255) NOT NULL
);


CREATE TABLE Employee (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_name VARCHAR(255) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    supervisor_id INT,
    FOREIGN KEY (supervisor_id) REFERENCES Employee(employee_id)
);


CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    list_price DECIMAL(10, 2) NOT NULL
);


CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    order_date DATETIME NOT NULL,
    customer_id INT NOT NULL,
    employee_id INT NOT NULL,
    total DECIMAL(10, 2),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);


CREATE TABLE LineItem (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer (customer_name) VALUES ('Nobi'), ('Sinzu'), ('Dore');
INSERT INTO Employee (employee_name, salary) VALUES ('Ester', 5000), ('Mary', 6000);
INSERT INTO Product (product_name, list_price) VALUES 
('Laptop', 1200.0), ('Phone', 800.0), ('Tablet', 500.0);

INSERT INTO Orders (order_date, customer_id, employee_id, total)
VALUES (NOW(), 1, 1, 0);

INSERT INTO LineItem (order_id, product_id, quantity, price)
VALUES (1, 1, 1, 1200.0);



-- 1
SELECT DISTINCT c.customer_id, c.customer_name
FROM Customer c
JOIN Orders o ON c.customer_id = o.customer_id;

-- 2
SELECT o.order_id, o.order_date, o.customer_id, o.employee_id, o.total
FROM Orders o
WHERE o.customer_id = 1; -- customer_id

-- 3

SELECT l.order_id, l.product_id, l.quantity, l.price
FROM LineItem l
WHERE l.order_id = 1; -- order id

-- 4

DELIMITER //
CREATE FUNCTION GetOrderTotal(p_order_id INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10, 2);
    SELECT SUM(quantity * price) INTO total
    FROM LineItem
    WHERE order_id = p_order_id;
    RETURN IFNULL(total, 0);
END//
DELIMITER ;

SELECT GetOrderTotal(1) AS total_order_1;

-- 5

DELIMITER //
CREATE PROCEDURE AddCustomer(
    IN p_customer_name VARCHAR(255)
)
BEGIN
    INSERT INTO Customer (customer_name)
    VALUES (p_customer_name);
END//
DELIMITER ;
CALL AddCustomer('David');
SELECT * FROM Customer;
-- 6

DELIMITER //
CREATE PROCEDURE DeleteCustomer(
    IN p_customer_id INT
)
BEGIN
    DELETE FROM LineItem 
    WHERE order_id IN (SELECT order_id FROM Orders WHERE customer_id = p_customer_id);

    DELETE FROM Orders 
    WHERE customer_id = p_customer_id;

    DELETE FROM Customer 
    WHERE customer_id = p_customer_id;
END//
DELIMITER ;
CALL DeleteCustomer(1);
SELECT * FROM Customer;
-- 7

DELIMITER //
CREATE PROCEDURE UpdateCustomer(
    IN p_customer_id INT,
    IN p_customer_name VARCHAR(255)
)
BEGIN
    UPDATE Customer
    SET customer_name = p_customer_name
    WHERE customer_id = p_customer_id;
END//
DELIMITER ;

CALL UpdateCustomer(2, 'Updated');
SELECT * FROM Customer;
-- 8

DELIMITER //
CREATE PROCEDURE CreateOrder(
    IN p_customer_id INT,
    IN p_employee_id INT
)
BEGIN
    INSERT INTO Orders (order_date, customer_id, employee_id, total)
    VALUES (NOW(), p_customer_id, p_employee_id, 0);
END//
DELIMITER ;

CALL CreateOrder(2, 2);
SELECT * FROM Orders;
-- 9

DELIMITER //
CREATE PROCEDURE CreateLineItem(
    IN p_order_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_price DECIMAL(10, 2)
)
BEGIN
    INSERT INTO LineItem (order_id, product_id, quantity, price)
    VALUES (p_order_id, p_product_id, p_quantity, p_price);
END//
DELIMITER ;

CALL CreateLineItem(2, 3, 1, 500.0);
SELECT * FROM LineItem WHERE order_id = 2;
-- 10

DELIMITER //
CREATE PROCEDURE UpdateOrderTotal(
    IN p_order_id INT
)
BEGIN
    UPDATE Orders
    SET total = GetOrderTotal(p_order_id)
    WHERE order_id = p_order_id;
END//
DELIMITER ;

CALL UpdateOrderTotal(2);
SELECT * FROM Orders WHERE order_id = 2;