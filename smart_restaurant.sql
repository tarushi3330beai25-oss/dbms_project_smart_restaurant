CREATE DATABASE IF NOT EXISTS smart_restaurant;
USE smart_restaurant;

CREATE TABLE CUSTOMER (
  Customer_ID        INT AUTO_INCREMENT PRIMARY KEY,
  First_Name         VARCHAR(50)  NOT NULL,
  Last_Name          VARCHAR(50)  NOT NULL,
  Email              VARCHAR(100) UNIQUE,
  Phone              VARCHAR(15)  NOT NULL UNIQUE,
  Registration_Date  DATE         NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE RESTAURANT_TABLE (
  Table_ID      INT AUTO_INCREMENT PRIMARY KEY,
  Table_Number  INT         NOT NULL UNIQUE,
  Capacity      INT         NOT NULL CHECK (Capacity > 0),
  Location      VARCHAR(50),
  Table_Status  VARCHAR(15) NOT NULL DEFAULT 'Available' CHECK (Table_Status IN ('Available','Reserved','Occupied','Maintenance'))
);

CREATE TABLE EMPLOYEE (
  Employee_ID        INT AUTO_INCREMENT PRIMARY KEY,
  First_Name         VARCHAR(50)  NOT NULL,
  Last_Name          VARCHAR(50)  NOT NULL,
  Phone              VARCHAR(15)  NOT NULL UNIQUE,
  Email              VARCHAR(100) UNIQUE,
  Role               VARCHAR(20)  NOT NULL CHECK (Role IN ('Manager','Server','Cashier','Chef','Kitchen Staff','Inventory Staff')),
  Hire_Date          DATE         NOT NULL,
  Employment_Status  VARCHAR(10)  NOT NULL DEFAULT 'Active' CHECK (Employment_Status IN ('Active','Inactive'))
);

CREATE TABLE MENU_CATEGORY (
  Category_ID    INT AUTO_INCREMENT PRIMARY KEY,
  Category_Name  VARCHAR(50) NOT NULL UNIQUE,
  Description    VARCHAR(255)
);

CREATE TABLE SUPPLIER (
  Supplier_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Supplier_Name   VARCHAR(100) NOT NULL,
  Contact_Person  VARCHAR(100),
  Phone           VARCHAR(15)  NOT NULL,
  Email           VARCHAR(100) UNIQUE,
  Street          VARCHAR(100),
  City            VARCHAR(50),
  State           VARCHAR(50),
  Postal_Code     VARCHAR(10)
);

CREATE TABLE INGREDIENT (
  Ingredient_ID      INT AUTO_INCREMENT PRIMARY KEY,
  Ingredient_Name    VARCHAR(100)  NOT NULL UNIQUE,
  Unit               VARCHAR(15)   NOT NULL,
  Quantity_In_Stock  DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Quantity_In_Stock >= 0),
  Reorder_Level      DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Reorder_Level >= 0),
  Unit_Cost          DECIMAL(10,2) NOT NULL CHECK (Unit_Cost >= 0)
);

CREATE TABLE MENU_ITEM (
  Item_ID              INT AUTO_INCREMENT PRIMARY KEY,
  Category_ID          INT          NOT NULL,
  Item_Name            VARCHAR(100) NOT NULL,
  Description          VARCHAR(255),
  Price                DECIMAL(8,2) NOT NULL CHECK (Price >= 0),
  Availability_Status  VARCHAR(15)  NOT NULL DEFAULT 'Available' CHECK (Availability_Status IN ('Available','Unavailable')),
  Preparation_Time     INT CHECK (Preparation_Time >= 0),
  FOREIGN KEY (Category_ID) REFERENCES MENU_CATEGORY(Category_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE RESERVATION (
  Reservation_ID      INT AUTO_INCREMENT PRIMARY KEY,
  Customer_ID         INT         NOT NULL,
  Table_ID            INT         NOT NULL,
  Reservation_Date    DATE        NOT NULL,
  Reservation_Time    TIME        NOT NULL,
  Number_of_Guests    INT         NOT NULL CHECK (Number_of_Guests > 0),
  Reservation_Status  VARCHAR(15) NOT NULL DEFAULT 'Pending' CHECK (Reservation_Status IN ('Pending','Confirmed','Completed','Cancelled')),
  Created_Date        DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (Table_ID) REFERENCES RESTAURANT_TABLE(Table_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE ORDERS (
  Order_ID          INT AUTO_INCREMENT PRIMARY KEY,
  Customer_ID       INT,
  Employee_ID       INT           NOT NULL,
  Order_Date        DATE          NOT NULL,
  Order_Time        TIME          NOT NULL,
  Order_Type        VARCHAR(10)   NOT NULL CHECK (Order_Type IN ('Dine-In','Takeaway')),
  Order_Status      VARCHAR(15)   NOT NULL DEFAULT 'Placed' CHECK (Order_Status IN ('Placed','Preparing','Ready','Served','Completed','Cancelled')),
  Number_of_Guests  INT CHECK (Number_of_Guests > 0),
  Special_Request   VARCHAR(255),
  Subtotal          DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Subtotal >= 0),
  Tax               DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Tax >= 0),
  Total_Amount      DECIMAL(10,2) GENERATED ALWAYS AS (Subtotal + Tax) STORED,
  FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (Employee_ID) REFERENCES EMPLOYEE(Employee_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE ORDER_ITEM (
  Order_Item_ID        INT AUTO_INCREMENT PRIMARY KEY,
  Order_ID             INT           NOT NULL,
  Item_ID              INT           NOT NULL,
  Quantity             INT           NOT NULL CHECK (Quantity > 0),
  Unit_Price           DECIMAL(8,2)  NOT NULL CHECK (Unit_Price >= 0),
  Item_Total           DECIMAL(10,2) GENERATED ALWAYS AS (Quantity * Unit_Price) STORED,
  Special_Instruction  VARCHAR(255),
  FOREIGN KEY (Order_ID) REFERENCES ORDERS(Order_ID) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (Item_ID) REFERENCES MENU_ITEM(Item_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE PAYMENT (
  Payment_ID             INT AUTO_INCREMENT PRIMARY KEY,
  Order_ID               INT           NOT NULL,
  Payment_Date           DATE          NOT NULL,
  Payment_Time           TIME          NOT NULL,
  Amount                 DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
  Payment_Method         VARCHAR(10)   NOT NULL CHECK (Payment_Method IN ('Cash','Card','UPI')),
  Payment_Status         VARCHAR(10)   NOT NULL DEFAULT 'Pending' CHECK (Payment_Status IN ('Pending','Completed','Failed','Refunded')),
  Transaction_Reference  VARCHAR(50)   UNIQUE,
  FOREIGN KEY (Order_ID) REFERENCES ORDERS(Order_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE SUPPLIER_INGREDIENT (
  Supplier_ID             INT           NOT NULL,
  Ingredient_ID           INT           NOT NULL,
  Supply_Price            DECIMAL(10,2) NOT NULL CHECK (Supply_Price >= 0),
  Delivery_Time           INT           NOT NULL CHECK (Delivery_Time >= 0),
  Minimum_Order_Quantity  DECIMAL(10,2) NOT NULL CHECK (Minimum_Order_Quantity > 0),
  PRIMARY KEY (Supplier_ID, Ingredient_ID),
  FOREIGN KEY (Supplier_ID) REFERENCES SUPPLIER(Supplier_ID) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (Ingredient_ID) REFERENCES INGREDIENT(Ingredient_ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE STOCK_TRANSACTION (
  Stock_Transaction_ID  INT AUTO_INCREMENT PRIMARY KEY,
  Ingredient_ID         INT           NOT NULL,
  Employee_ID           INT           NOT NULL,
  Transaction_Date      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Transaction_Type      VARCHAR(12)   NOT NULL CHECK (Transaction_Type IN ('Stock_In','Stock_Out','Adjustment')),
  Quantity              DECIMAL(10,2) NOT NULL CHECK (Quantity > 0),
  Reference_Number      VARCHAR(50),
  FOREIGN KEY (Ingredient_ID) REFERENCES INGREDIENT(Ingredient_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (Employee_ID) REFERENCES EMPLOYEE(Employee_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);


INSERT INTO CUSTOMER (Customer_ID, First_Name, Last_Name, Email, Phone, Registration_Date) VALUES
(1, 'Aarav',  'Sharma', 'aarav.sharma@example.com',  '9876500001', '2026-01-15'),
(2, 'Simran', 'Kaur',   'simran.kaur@example.com',    '9876500002', '2026-02-20'),
(3, 'Rohan',  'Verma',  'rohan.verma@example.com',    '9876500003', '2026-03-05'),
(4, 'Priya',  'Singh',  'priya.singh@example.com',    '9876500004', '2026-04-18'),
(5, 'Karan',  'Mehta',  NULL,                         '9876500005', '2026-05-30');
INSERT INTO RESTAURANT_TABLE (Table_ID, Table_Number, Capacity, Location, Table_Status) VALUES
(1, 1, 2, 'Indoor',  'Available'),
(2, 2, 4, 'Indoor',  'Reserved'),
(3, 3, 4, 'Patio',   'Available'),
(4, 4, 6, 'Indoor',  'Available'),
(5, 5, 8, 'Private', 'Maintenance');
INSERT INTO EMPLOYEE (Employee_ID, First_Name, Last_Name, Phone, Email, Role, Hire_Date, Employment_Status) VALUES
(1, 'Rajesh',   'Kumar', '9810000001', 'rajesh@smartrest.example',   'Manager',         '2024-01-10', 'Active'),
(2, 'Neha',     'Gupta', '9810000002', 'neha@smartrest.example',     'Server',          '2024-03-01', 'Active'),
(3, 'Amit',     'Joshi', '9810000003', 'amit@smartrest.example',     'Cashier',         '2024-06-15', 'Active'),
(4, 'Sunita',   'Devi',  '9810000004', 'sunita@smartrest.example',   'Chef',            '2023-11-20', 'Active'),
(5, 'Manpreet', 'Singh', '9810000005', NULL,                         'Kitchen Staff',   '2025-02-01', 'Active'),
(6, 'Deepak',   'Rana',  '9810000006', 'deepak@smartrest.example',   'Inventory Staff', '2025-05-12', 'Active');
INSERT INTO MENU_CATEGORY (Category_ID, Category_Name, Description) VALUES
(1, 'Starters',    'Appetisers and small plates'),
(2, 'Main Course', 'Curries, breads and rice'),
(3, 'Beverages',   'Hot and cold drinks'),
(4, 'Desserts',    'Sweet dishes');
INSERT INTO MENU_ITEM (Item_ID, Category_ID, Item_Name, Description, Price, Availability_Status, Preparation_Time) VALUES
(1, 1, 'Paneer Tikka',     'Grilled cottage cheese',      250.00, 'Available',   15),
(2, 1, 'Veg Spring Rolls', 'Crispy vegetable rolls',      180.00, 'Available',   12),
(3, 2, 'Butter Chicken',   'Chicken in tomato gravy',     380.00, 'Available',   20),
(4, 2, 'Dal Makhani',      'Slow-cooked black lentils',   280.00, 'Available',   18),
(5, 2, 'Garlic Naan',      'Tandoor bread with garlic',    60.00, 'Available',    8),
(6, 3, 'Masala Chai',      'Spiced milk tea',              50.00, 'Available',    5),
(7, 3, 'Fresh Lime Soda',  'Sweet or salted',              90.00, 'Unavailable',  5),
(8, 4, 'Gulab Jamun',      'Milk dumplings in syrup',     120.00, 'Available',    6);
INSERT INTO SUPPLIER (Supplier_ID, Supplier_Name, Contact_Person, Phone, Email, Street, City, State, Postal_Code) VALUES
(1, 'Punjab Fresh Produce',      'Harjeet Singh', '9815000001', 'sales@punjabfresh.example', '12 Mandi Road',      'Rajpura',    'Punjab', '140401'),
(2, 'Sharma Dairy and Poultry',  'Mukesh Sharma', '9815000002', 'orders@sharmadairy.example','45 Civil Lines',     'Patiala',    'Punjab', '147001'),
(3, 'Golden Grain Traders',      'Ravi Malhotra', '9815000003', NULL,                        '7 Sector 26 Market', 'Chandigarh', 'Chandigarh', '160019');
INSERT INTO INGREDIENT (Ingredient_ID, Ingredient_Name, Unit, Quantity_In_Stock, Reorder_Level, Unit_Cost) VALUES
(1, 'Paneer',       'kg',    17.00, 5.00,  320.00),
(2, 'Chicken',      'kg',    27.50, 10.00, 220.00),
(3, 'Tomato',       'kg',    23.50, 8.00,   40.00),
(4, 'Wheat Flour',  'kg',    50.00, 15.00,  35.00),
(5, 'Milk',         'litre', 15.00, 10.00,  60.00),
(6, 'Black Lentils','kg',    12.00, 5.00,  110.00);
INSERT INTO SUPPLIER_INGREDIENT (Supplier_ID, Ingredient_ID, Supply_Price, Delivery_Time, Minimum_Order_Quantity) VALUES
(1, 1, 335.00, 2, 5.00),
(1, 3,  38.00, 1, 10.00),
(1, 6, 115.00, 3, 5.00),
(2, 1, 320.00, 1, 5.00),
(2, 2, 215.00, 1, 10.00),
(2, 5,  58.00, 1, 20.00),
(3, 4,  34.00, 2, 25.00),
(3, 6, 108.00, 2, 10.00);
INSERT INTO RESERVATION (Reservation_ID, Customer_ID, Table_ID, Reservation_Date, Reservation_Time, Number_of_Guests, Reservation_Status, Created_Date) VALUES
(1, 1, 2, '2026-11-14', '20:00:00', 4, 'Confirmed', '2026-11-08 10:15:00'),
(2, 2, 3, '2026-11-14', '20:00:00', 4, 'Confirmed', '2026-11-09 12:30:00'),
(3, 3, 2, '2026-11-15', '19:30:00', 3, 'Pending',   '2026-11-10 09:00:00'),
(4, 4, 4, '2026-11-16', '13:00:00', 6, 'Confirmed', '2026-11-10 16:45:00'),
(5, 5, 1, '2026-11-10', '18:00:00', 2, 'Completed', '2026-11-05 11:20:00');
INSERT INTO ORDERS (Order_ID, Customer_ID, Employee_ID, Order_Date, Order_Time, Order_Type, Order_Status, Number_of_Guests, Special_Request, Subtotal, Tax) VALUES
(1, 1,    2, '2026-11-02', '19:10:00', 'Dine-In',  'Completed', 2,    NULL,            750.00,  37.50),
(2, 2,    2, '2026-11-02', '20:00:00', 'Dine-In',  'Completed', 4,    'Less spicy',    900.00,  45.00),
(3, NULL, 3, '2026-11-03', '13:30:00', 'Takeaway', 'Completed', NULL, NULL,            360.00,  18.00),
(4, 3,    2, '2026-11-04', '21:00:00', 'Dine-In',  'Preparing', 3,    NULL,           1300.00,  65.00),
(5, 4,    3, '2026-11-05', '12:15:00', 'Takeaway', 'Cancelled', NULL, NULL,             50.00,   2.50);
INSERT INTO ORDER_ITEM (Order_Item_ID, Order_ID, Item_ID, Quantity, Unit_Price, Special_Instruction) VALUES
(1,  1, 1, 1, 250.00, NULL),
(2,  1, 3, 1, 380.00, NULL),
(3,  1, 5, 2,  60.00, NULL),
(4,  2, 4, 2, 280.00, 'Extra butter'),
(5,  2, 5, 4,  60.00, NULL),
(6,  2, 6, 2,  50.00, 'No sugar'),
(7,  3, 2, 2, 180.00, NULL),
(8,  4, 3, 2, 380.00, NULL),
(9,  4, 5, 3,  60.00, NULL),
(10, 4, 8, 3, 120.00, NULL),
(11, 5, 6, 1,  50.00, NULL);
INSERT INTO PAYMENT (Payment_ID, Order_ID, Payment_Date, Payment_Time, Amount, Payment_Method, Payment_Status, Transaction_Reference) VALUES
(1, 1, '2026-11-02', '20:15:00', 787.50, 'Card', 'Completed', 'TXN1001'),
(2, 2, '2026-11-02', '21:05:00', 500.00, 'UPI',  'Completed', 'UPI2002'),
(3, 2, '2026-11-02', '21:06:00', 445.00, 'Cash', 'Completed', NULL),
(4, 3, '2026-11-03', '13:45:00', 378.00, 'UPI',  'Completed', 'UPI2003'),
(5, 5, '2026-11-05', '12:20:00',  52.50, 'Card', 'Refunded',  'TXN1005');
INSERT INTO STOCK_TRANSACTION (Stock_Transaction_ID, Ingredient_ID, Employee_ID, Transaction_Date, Transaction_Type, Quantity, Reference_Number) VALUES
(1, 1, 6, '2026-11-01 09:00:00', 'Stock_In',   20.00, 'INV-2201'),
(2, 2, 6, '2026-11-01 09:10:00', 'Stock_In',   30.00, 'INV-2202'),
(3, 3, 6, '2026-11-01 09:20:00', 'Stock_In',   25.00, 'INV-2203'),
(4, 1, 4, '2026-11-02 18:30:00', 'Stock_Out',   3.00, 'ORDER-1'),
(5, 2, 4, '2026-11-02 18:35:00', 'Stock_Out',   2.50, 'ORDER-1'),
(6, 4, 6, '2026-11-03 09:00:00', 'Stock_In',   50.00, 'INV-2204'),
(7, 3, 6, '2026-11-04 08:00:00', 'Adjustment',  1.50, NULL);

SHOW TABLES;

SELECT 'CUSTOMER' AS Table_Name, COUNT(*) AS Row_Count FROM CUSTOMER
UNION ALL SELECT 'RESTAURANT_TABLE', COUNT(*) FROM RESTAURANT_TABLE
UNION ALL SELECT 'RESERVATION', COUNT(*) FROM RESERVATION
UNION ALL SELECT 'MENU_CATEGORY', COUNT(*) FROM MENU_CATEGORY
UNION ALL SELECT 'MENU_ITEM', COUNT(*) FROM MENU_ITEM
UNION ALL SELECT 'EMPLOYEE', COUNT(*) FROM EMPLOYEE
UNION ALL SELECT 'ORDERS', COUNT(*) FROM ORDERS
UNION ALL SELECT 'ORDER_ITEM', COUNT(*) FROM ORDER_ITEM
UNION ALL SELECT 'PAYMENT', COUNT(*) FROM PAYMENT
UNION ALL SELECT 'SUPPLIER', COUNT(*) FROM SUPPLIER
UNION ALL SELECT 'INGREDIENT', COUNT(*) FROM INGREDIENT
UNION ALL SELECT 'SUPPLIER_INGREDIENT', COUNT(*) FROM SUPPLIER_INGREDIENT
UNION ALL SELECT 'STOCK_TRANSACTION', COUNT(*) FROM STOCK_TRANSACTION;

SELECT o.Order_ID, o.Order_Date, o.Order_Type,
       CASE WHEN c.Customer_ID IS NULL THEN 'Walk-in'
            ELSE CONCAT(c.First_Name, ' ', c.Last_Name) END AS Customer_Name,
       e.First_Name AS Handled_By, o.Order_Status,
       o.Subtotal, o.Tax, o.Total_Amount
FROM ORDERS o
LEFT JOIN CUSTOMER c ON c.Customer_ID = o.Customer_ID
JOIN EMPLOYEE e ON e.Employee_ID = o.Employee_ID
ORDER BY o.Order_ID;

SELECT oi.Order_ID, mi.Item_Name, mc.Category_Name,
       oi.Quantity, oi.Unit_Price, oi.Item_Total
FROM ORDER_ITEM oi
JOIN MENU_ITEM mi ON mi.Item_ID = oi.Item_ID
JOIN MENU_CATEGORY mc ON mc.Category_ID = mi.Category_ID
ORDER BY oi.Order_ID, oi.Order_Item_ID;

SELECT s.Supplier_Name, i.Ingredient_Name,
       si.Supply_Price, si.Delivery_Time, si.Minimum_Order_Quantity
FROM SUPPLIER_INGREDIENT si
JOIN SUPPLIER s ON s.Supplier_ID = si.Supplier_ID
JOIN INGREDIENT i ON i.Ingredient_ID = si.Ingredient_ID
ORDER BY i.Ingredient_Name, si.Supply_Price;

SELECT COUNT(*) AS Rebuilt_Rows,
       (SELECT COUNT(*) FROM ORDER_ITEM) AS Order_Item_Rows
FROM ORDER_ITEM oi
JOIN ORDERS o ON o.Order_ID = oi.Order_ID
LEFT JOIN CUSTOMER c ON c.Customer_ID = o.Customer_ID
JOIN EMPLOYEE e ON e.Employee_ID = o.Employee_ID
JOIN MENU_ITEM mi ON mi.Item_ID = oi.Item_ID
JOIN MENU_CATEGORY mc ON mc.Category_ID = mi.Category_ID;

SELECT o.Order_ID, o.Subtotal, SUM(oi.Item_Total) AS Items_Sum
FROM ORDERS o
JOIN ORDER_ITEM oi ON oi.Order_ID = o.Order_ID
GROUP BY o.Order_ID, o.Subtotal
HAVING o.Subtotal <> SUM(oi.Item_Total);

DROP PROCEDURE IF EXISTS cur_low_stock_reorder_report;
DELIMITER $$

CREATE PROCEDURE cur_low_stock_reorder_report()
BEGIN
    DECLARE v_ing_id INT;
    DECLARE v_ing_name VARCHAR(100);
    DECLARE v_unit VARCHAR(15);
    DECLARE v_stock DECIMAL(10,2);
    DECLARE v_reorder DECIMAL(10,2);
    DECLARE v_shortage DECIMAL(10,2);
    DECLARE v_best_supplier VARCHAR(100);
    DECLARE v_best_price DECIMAL(10,2);
    DECLARE v_done INT DEFAULT FALSE;

    DECLARE low_stock_cur CURSOR FOR
        SELECT Ingredient_ID, Ingredient_Name, Unit,
               Quantity_In_Stock, Reorder_Level
        FROM INGREDIENT
        WHERE Quantity_In_Stock <= Reorder_Level
        ORDER BY Ingredient_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_reorder_report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_reorder_report;
    CREATE TEMPORARY TABLE tmp_reorder_report (
        Ingredient_ID INT,
        Ingredient_Name VARCHAR(100),
        Unit VARCHAR(15),
        Quantity_In_Stock DECIMAL(10,2),
        Reorder_Level DECIMAL(10,2),
        Suggested_Reorder_Qty DECIMAL(10,2),
        Best_Supplier VARCHAR(100),
        Best_Supply_Price DECIMAL(10,2)
    );

    OPEN low_stock_cur;

    read_loop: LOOP
        FETCH low_stock_cur
        INTO v_ing_id, v_ing_name, v_unit, v_stock, v_reorder;

        IF v_done THEN
            LEAVE read_loop;
        END IF;

        SET v_shortage = GREATEST((v_reorder - v_stock) + v_reorder, 0.00);

        SELECT s.Supplier_Name, si.Supply_Price
        INTO v_best_supplier, v_best_price
        FROM SUPPLIER_INGREDIENT si
        JOIN SUPPLIER s ON s.Supplier_ID = si.Supplier_ID
        WHERE si.Ingredient_ID = v_ing_id
        ORDER BY si.Supply_Price ASC, si.Delivery_Time ASC
        LIMIT 1;

        INSERT INTO tmp_reorder_report VALUES (
            v_ing_id, v_ing_name, v_unit, v_stock, v_reorder,
            GREATEST(v_shortage, COALESCE((
                SELECT Minimum_Order_Quantity
                FROM SUPPLIER_INGREDIENT
                WHERE Ingredient_ID = v_ing_id
                ORDER BY Supply_Price ASC
                LIMIT 1
            ), 0.00)),
            COALESCE(v_best_supplier, 'No Supplier Mapped'),
            COALESCE(v_best_price, 0.00)
        );
    END LOOP;

    CLOSE low_stock_cur;
    SELECT * FROM tmp_reorder_report;
    DROP TEMPORARY TABLE IF EXISTS tmp_reorder_report;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS cur_recalculate_order_subtotals;
DELIMITER $$

CREATE PROCEDURE cur_recalculate_order_subtotals(
    IN p_tax_rate DECIMAL(5,4),
    OUT p_updated_orders INT
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_items_sum DECIMAL(10,2);
    DECLARE v_new_tax DECIMAL(10,2);
    DECLARE v_done INT DEFAULT FALSE;

    DECLARE order_cur CURSOR FOR
        SELECT Order_ID
        FROM ORDERS
        WHERE Order_Status <> 'Cancelled'
        ORDER BY Order_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_updated_orders = 0;
        RESIGNAL;
    END;

    IF p_tax_rate IS NULL OR p_tax_rate < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Tax rate cannot be null or negative.';
    END IF;

    SET p_updated_orders = 0;
    START TRANSACTION;
    OPEN order_cur;

    order_loop: LOOP
        FETCH order_cur INTO v_order_id;
        IF v_done THEN
            LEAVE order_loop;
        END IF;

        SELECT COALESCE(SUM(Item_Total), 0.00)
        INTO v_items_sum
        FROM ORDER_ITEM
        WHERE Order_ID = v_order_id;

        SET v_new_tax = ROUND(v_items_sum * p_tax_rate, 2);

        UPDATE ORDERS
        SET Subtotal = v_items_sum, Tax = v_new_tax
        WHERE Order_ID = v_order_id;

        SET p_updated_orders = p_updated_orders + 1;
    END LOOP;

    CLOSE order_cur;
    COMMIT;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_place_order_item;
DELIMITER $$

CREATE PROCEDURE sp_place_order_item(
    IN p_order_id INT,
    IN p_item_id INT,
    IN p_quantity INT,
    IN p_special_instruction VARCHAR(255),
    OUT p_new_order_total DECIMAL(10,2),
    OUT p_status_message VARCHAR(100)
)
BEGIN
    DECLARE v_item_price DECIMAL(8,2);
    DECLARE v_avail_status VARCHAR(15);
    DECLARE v_order_status VARCHAR(15);
    DECLARE v_new_subtotal DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_new_order_total = 0.00;
        SET p_status_message =
            'Error: Failed to add order item. Transaction rolled back.';
        RESIGNAL;
    END;

    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order item quantity must be greater than zero.';
    END IF;

    SELECT Order_Status INTO v_order_status
    FROM ORDERS
    WHERE Order_ID = p_order_id;

    IF v_order_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Specified Order_ID does not exist.';
    END IF;

    IF v_order_status IN ('Completed', 'Cancelled') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot add items to a Completed or Cancelled order.';
    END IF;

    SELECT Price, Availability_Status
    INTO v_item_price, v_avail_status
    FROM MENU_ITEM
    WHERE Item_ID = p_item_id;

    IF v_item_price IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Specified Item_ID does not exist.';
    END IF;

    IF v_avail_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Selected menu item is currently Unavailable.';
    END IF;

    START TRANSACTION;

    INSERT INTO ORDER_ITEM
        (Order_ID, Item_ID, Quantity, Unit_Price, Special_Instruction)
    VALUES
        (p_order_id, p_item_id, p_quantity, v_item_price, p_special_instruction);

    SELECT COALESCE(SUM(Item_Total), 0.00)
    INTO v_new_subtotal
    FROM ORDER_ITEM
    WHERE Order_ID = p_order_id;

    UPDATE ORDERS
    SET Subtotal = v_new_subtotal,
        Tax = ROUND(v_new_subtotal * 0.05, 2)
    WHERE Order_ID = p_order_id;

    SELECT Total_Amount INTO p_new_order_total
    FROM ORDERS
    WHERE Order_ID = p_order_id;

    SET p_status_message = 'Order item added and order total updated.';
    COMMIT;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_record_order_payment;
DELIMITER $$

CREATE PROCEDURE sp_record_order_payment(
    IN p_order_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_payment_method VARCHAR(10),
    IN p_txn_ref VARCHAR(50),
    OUT p_remaining_balance DECIMAL(10,2),
    OUT p_order_status VARCHAR(15)
)
BEGIN
    DECLARE v_order_total DECIMAL(10,2);
    DECLARE v_paid_so_far DECIMAL(10,2);
    DECLARE v_current_status VARCHAR(15);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be greater than zero.';
    END IF;

    IF p_payment_method NOT IN ('Cash', 'Card', 'UPI') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid payment method. Allowed: Cash, Card, UPI.';
    END IF;

    SELECT Total_Amount, Order_Status
    INTO v_order_total, v_current_status
    FROM ORDERS
    WHERE Order_ID = p_order_id;

    IF v_order_total IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order_ID not found.';
    END IF;

    IF v_current_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot record payment for a Cancelled order.';
    END IF;

    SELECT COALESCE(SUM(Amount), 0.00)
    INTO v_paid_so_far
    FROM PAYMENT
    WHERE Order_ID = p_order_id
      AND Payment_Status = 'Completed';

    IF (v_paid_so_far + p_amount) > v_order_total THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment exceeds remaining order balance.';
    END IF;

    START TRANSACTION;

    INSERT INTO PAYMENT (
        Order_ID, Payment_Date, Payment_Time, Amount,
        Payment_Method, Payment_Status, Transaction_Reference
    )
    VALUES (
        p_order_id, CURRENT_DATE(), CURRENT_TIME(), p_amount,
        p_payment_method, 'Completed', p_txn_ref
    );

    SET v_paid_so_far = v_paid_so_far + p_amount;
    SET p_remaining_balance = ROUND(v_order_total - v_paid_so_far, 2);

    IF p_remaining_balance = 0.00 THEN
        UPDATE ORDERS
        SET Order_Status = 'Completed'
        WHERE Order_ID = p_order_id;
        SET p_order_status = 'Completed';
    ELSE
        SET p_order_status = v_current_status;
    END IF;

    COMMIT;
END$$

DELIMITER ;

DROP FUNCTION IF EXISTS fn_calculate_order_total;
DELIMITER $$

CREATE FUNCTION fn_calculate_order_total(
    p_order_id INT,
    p_tax_rate DECIMAL(5,4)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_subtotal DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_order_exists INT DEFAULT 0;

    IF p_order_id IS NULL OR p_order_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Order_ID supplied to fn_calculate_order_total.';
    END IF;

    IF p_tax_rate IS NULL OR p_tax_rate < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Tax rate cannot be negative in fn_calculate_order_total.';
    END IF;

    SELECT COUNT(*) INTO v_order_exists
    FROM ORDERS
    WHERE Order_ID = p_order_id;

    IF v_order_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order_ID does not exist in ORDERS.';
    END IF;

    SELECT COALESCE(SUM(Item_Total), 0.00)
    INTO v_subtotal
    FROM ORDER_ITEM
    WHERE Order_ID = p_order_id;

    RETURN ROUND(v_subtotal + (v_subtotal * p_tax_rate), 2);
END$$

DELIMITER ;

DROP FUNCTION IF EXISTS fn_is_table_available;
DELIMITER $$

CREATE FUNCTION fn_is_table_available(
    p_table_id INT,
    p_res_date DATE,
    p_res_time TIME,
    p_guests INT
)
RETURNS TINYINT(1)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_capacity INT DEFAULT NULL;
    DECLARE v_table_status VARCHAR(15) DEFAULT NULL;
    DECLARE v_conflict_count INT DEFAULT 0;

    IF p_table_id IS NULL OR p_guests IS NULL OR p_guests <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Table_ID is required and guest count must be greater than zero.';
    END IF;

    SELECT Capacity, Table_Status
    INTO v_capacity, v_table_status
    FROM RESTAURANT_TABLE
    WHERE Table_ID = p_table_id;

    IF v_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Table_ID does not exist in RESTAURANT_TABLE.';
    END IF;

    IF v_table_status = 'Maintenance' OR v_capacity < p_guests THEN
        RETURN 0;
    END IF;

    SELECT COUNT(*)
    INTO v_conflict_count
    FROM RESERVATION
    WHERE Table_ID = p_table_id
      AND Reservation_Date = p_res_date
      AND Reservation_Status IN ('Pending', 'Confirmed')
      AND ABS(TIME_TO_SEC(TIMEDIFF(Reservation_Time, p_res_time))) < 7200;

    IF v_conflict_count > 0 THEN
        RETURN 0;
    END IF;

    RETURN 1;
END$$

DELIMITER ;

DROP TRIGGER IF EXISTS trg_before_order_item_insert;
DELIMITER $$

CREATE TRIGGER trg_before_order_item_insert
BEFORE INSERT ON ORDER_ITEM
FOR EACH ROW
BEGIN
    DECLARE v_avail_status VARCHAR(15);
    DECLARE v_order_status VARCHAR(15);

    IF NEW.Quantity IS NULL OR NEW.Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Quantity must be greater than zero.';
    END IF;

    SELECT Order_Status
    INTO v_order_status
    FROM ORDERS
    WHERE Order_ID = NEW.Order_ID;

    IF v_order_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Parent order does not exist.';
    END IF;

    IF v_order_status IN ('Completed', 'Cancelled') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Cannot insert items into a Completed or Cancelled order.';
    END IF;

    SELECT Availability_Status
    INTO v_avail_status
    FROM MENU_ITEM
    WHERE Item_ID = NEW.Item_ID;

    IF v_avail_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Referenced menu item does not exist.';
    END IF;

    IF v_avail_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Cannot order an Unavailable menu item.';
    END IF;
END$$

DELIMITER ;

DROP TRIGGER IF EXISTS trg_after_stock_transaction_insert;
DELIMITER $$

CREATE TRIGGER trg_after_stock_transaction_insert
AFTER INSERT ON STOCK_TRANSACTION
FOR EACH ROW
BEGIN
    DECLARE v_current_stock DECIMAL(10,2);
    DECLARE v_updated_stock DECIMAL(10,2);

    SELECT Quantity_In_Stock
    INTO v_current_stock
    FROM INGREDIENT
    WHERE Ingredient_ID = NEW.Ingredient_ID;

    IF NEW.Transaction_Type = 'Stock_In' THEN
        SET v_updated_stock = v_current_stock + NEW.Quantity;
    ELSEIF NEW.Transaction_Type = 'Stock_Out' THEN
        SET v_updated_stock = v_current_stock - NEW.Quantity;
    ELSEIF NEW.Transaction_Type = 'Adjustment' THEN
        SET v_updated_stock = v_current_stock + NEW.Quantity;
    ELSE
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Unsupported Transaction_Type.';
    END IF;

    IF v_updated_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Insufficient ingredient stock for Stock_Out.';
    END IF;

    UPDATE INGREDIENT
    SET Quantity_In_Stock = v_updated_stock
    WHERE Ingredient_ID = NEW.Ingredient_ID;
END$$

DELIMITER ;

SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = 'smart_restaurant';
SHOW FUNCTION STATUS WHERE Db = 'smart_restaurant';
SHOW TRIGGERS;
SHOW PROCEDURE STATUS
WHERE Db = 'smart_restaurant';

SHOW FUNCTION STATUS
WHERE Db = 'smart_restaurant';

SHOW TRIGGERS FROM smart_restaurant;
