-- ============================================================================
-- PHASE 3: DATABASE, TABLES, AND SAMPLE DATA
-- ============================================================================

CREATE DATABASE IF NOT EXISTS FoodSupplyChain;
USE FoodSupplyChain;

CREATE TABLE Supplier (
    Supplier_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Contact_Person VARCHAR(100),
    Phone VARCHAR(20),
    Email VARCHAR(254) UNIQUE,
    Address VARCHAR(255),
    Supplier_Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT chk_supplier_status CHECK (Supplier_Status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED'))
);

CREATE TABLE Food_Product (
    Product_ID INT AUTO_INCREMENT PRIMARY KEY,
    Product_Name VARCHAR(120) NOT NULL,
    Category VARCHAR(60) NOT NULL,
    Unit VARCHAR(20) NOT NULL,
    Shelf_Life_Days INT NOT NULL CHECK (Shelf_Life_Days > 0),
    Storage_Requirement VARCHAR(80),
    Product_Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT chk_product_status CHECK (Product_Status IN ('ACTIVE', 'DISCONTINUED'))
);

CREATE TABLE Warehouse (
    Warehouse_ID INT AUTO_INCREMENT PRIMARY KEY,
    Warehouse_Name VARCHAR(120) NOT NULL,
    Location VARCHAR(255) NOT NULL,
    Capacity DECIMAL(12,2) NOT NULL CHECK (Capacity >= 0),
    Storage_Type VARCHAR(50),
    Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT chk_wh_status CHECK (Status IN ('ACTIVE', 'INACTIVE', 'MAINTENANCE'))
);

CREATE TABLE Purchase_Order (
    Purchase_Order_ID INT AUTO_INCREMENT PRIMARY KEY,
    Supplier_ID INT NOT NULL,
    Order_Date DATE NOT NULL,
    Expected_Date DATE,
    Order_Status VARCHAR(20) NOT NULL DEFAULT 'CREATED',
    Total_Quantity INT NOT NULL DEFAULT 0 CHECK (Total_Quantity >= 0),
    CONSTRAINT fk_po_supplier FOREIGN KEY (Supplier_ID) REFERENCES Supplier (Supplier_ID),
    CONSTRAINT chk_po_dates CHECK (Expected_Date IS NULL OR Expected_Date >= Order_Date),
    CONSTRAINT chk_po_status CHECK (Order_Status IN ('CREATED', 'APPROVED', 'RECEIVED', 'CANCELLED'))
);

CREATE TABLE Purchase_Order_Item (
    Order_Item_ID INT AUTO_INCREMENT PRIMARY KEY,
    Purchase_Order_ID INT NOT NULL,
    Product_ID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    Unit_Price DECIMAL(10,2) NOT NULL CHECK (Unit_Price >= 0),
    Batch_Requirement VARCHAR(100),
    CONSTRAINT fk_poi_order FOREIGN KEY (Purchase_Order_ID) REFERENCES Purchase_Order (Purchase_Order_ID),
    CONSTRAINT fk_poi_product FOREIGN KEY (Product_ID) REFERENCES Food_Product (Product_ID)
);

CREATE TABLE Inventory_Batch (
    Batch_ID INT AUTO_INCREMENT PRIMARY KEY,
    Product_ID INT NOT NULL,
    Warehouse_ID INT NOT NULL,
    Batch_Number VARCHAR(80) NOT NULL,
    Received_Date DATE NOT NULL,
    Expiry_Date DATE NOT NULL,
    Quantity_Received INT NOT NULL CHECK (Quantity_Received > 0),
    Quantity_Available INT NOT NULL,
    CONSTRAINT fk_batch_product FOREIGN KEY (Product_ID) REFERENCES Food_Product (Product_ID),
    CONSTRAINT fk_batch_warehouse FOREIGN KEY (Warehouse_ID) REFERENCES Warehouse (Warehouse_ID),
    CONSTRAINT chk_batch_dates CHECK (Expiry_Date >= Received_Date),
    CONSTRAINT chk_batch_qty CHECK (Quantity_Available >= 0 AND Quantity_Available <= Quantity_Received)
);

CREATE TABLE Quality_Inspection (
    Inspection_ID INT AUTO_INCREMENT PRIMARY KEY,
    Batch_ID INT NOT NULL,
    Inspection_Date DATE NOT NULL,
    Inspector_Name VARCHAR(100) NOT NULL,
    Inspection_Status VARCHAR(20) NOT NULL,
    Remarks VARCHAR(500),
    CONSTRAINT fk_qi_batch FOREIGN KEY (Batch_ID) REFERENCES Inventory_Batch (Batch_ID),
    CONSTRAINT chk_qi_status CHECK (Inspection_Status IN ('PENDING', 'PASSED', 'FAILED'))
);

CREATE TABLE Shipment (
    Shipment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Warehouse_ID INT NOT NULL,
    Shipment_Date DATE NOT NULL,
    Destination VARCHAR(255) NOT NULL,
    Shipment_Status VARCHAR(20) NOT NULL DEFAULT 'CREATED',
    Transport_Mode VARCHAR(40),
    CONSTRAINT fk_ship_wh FOREIGN KEY (Warehouse_ID) REFERENCES Warehouse (Warehouse_ID),
    CONSTRAINT chk_ship_status CHECK (Shipment_Status IN ('CREATED', 'DISPATCHED', 'IN_TRANSIT', 'DELIVERED', 'CANCELLED'))
);

CREATE TABLE Shipment_Item (
    Shipment_Item_ID INT AUTO_INCREMENT PRIMARY KEY,
    Shipment_ID INT NOT NULL,
    Batch_ID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    CONSTRAINT fk_si_ship FOREIGN KEY (Shipment_ID) REFERENCES Shipment (Shipment_ID),
    CONSTRAINT fk_si_batch FOREIGN KEY (Batch_ID) REFERENCES Inventory_Batch (Batch_ID)
);

CREATE TABLE Delivery (
    Delivery_ID INT AUTO_INCREMENT PRIMARY KEY,
    Shipment_ID INT NOT NULL UNIQUE,
    Delivery_DateTime DATETIME,
    Receiver_Name VARCHAR(100),
    Delivery_Status VARCHAR(20) NOT NULL,
    Delivery_Remarks VARCHAR(500),
    CONSTRAINT fk_del_ship FOREIGN KEY (Shipment_ID) REFERENCES Shipment (Shipment_ID),
    CONSTRAINT chk_del_status CHECK (Delivery_Status IN ('PENDING', 'DELIVERED', 'FAILED'))
);

-- Sample Data (Phase 3, Section 8)
INSERT INTO Supplier VALUES
(1, 'Punjab Fresh Farms', 'Ravi Kumar', '9876500001', 'ravi@pff.in', 'Bathinda, Punjab', 'ACTIVE'),
(2, 'Green Valley Dairy', 'Anita Sharma', '9876500002', 'anita@gvd.in', 'Ludhiana, Punjab', 'ACTIVE'),
(3, 'Sunrise Grains', 'Manpreet Singh', '9876500003', NULL, 'Amritsar, Punjab', 'ACTIVE');

INSERT INTO Food_Product VALUES
(1, 'Basmati Rice', 'Grains', 'kg', 365, 'Dry, cool place', 'ACTIVE'),
(2, 'Full Cream Milk', 'Dairy', 'litre', 7, 'Refrigerated 2-4 C', 'ACTIVE'),
(3, 'Paneer', 'Dairy', 'kg', 15, 'Refrigerated 2-4 C', 'ACTIVE');

INSERT INTO Warehouse VALUES
(1, 'Central Dry Store', 'Ludhiana', 5000.00, 'AMBIENT', 'ACTIVE'),
(2, 'Cold Hub North', 'Amritsar', 2000.00, 'COLD', 'ACTIVE');

INSERT INTO Purchase_Order VALUES
(1, 1, '2026-10-01', '2026-10-08', 'RECEIVED', 500),
(2, 2, '2026-10-05', '2026-10-07', 'RECEIVED', 300);

INSERT INTO Purchase_Order_Item VALUES
(1, 1, 1, 500, 78.50, 'Lot-wise expiry required'),
(2, 2, 2, 200, 52.00, 'Cold chain'),
(3, 2, 3, 100, 320.00, 'Cold chain');

INSERT INTO Inventory_Batch VALUES
(1, 1, 1, 'RICE-2610-A', '2026-10-09', '2027-10-09', 500, 450),
(2, 2, 2, 'MILK-2610-A', '2026-10-08', '2026-10-15', 200, 200),
(3, 3, 2, 'PNR-2610-A', '2026-10-08', '2026-10-23', 100, 90);

INSERT INTO Quality_Inspection VALUES
(1, 1, '2026-10-10', 'Inspector Kaur', 'PASSED', 'Moisture within limit'),
(2, 2, '2026-10-09', 'Inspector Gill', 'PASSED', NULL),
(3, 3, '2026-10-09', 'Inspector Gill', 'PASSED', 'Temperature OK'),
(4, 1, '2026-10-12', 'Inspector Kaur', 'PASSED', 'Re-check before dispatch');

INSERT INTO Shipment VALUES
(1, 1, '2026-10-14', 'Retail Outlet Jalandhar', 'DELIVERED', 'ROAD'),
(2, 2, '2026-10-15', 'Retail Outlet Chandigarh', 'IN_TRANSIT', 'ROAD');

INSERT INTO Shipment_Item VALUES
(1, 1, 1, 50),
(2, 2, 3, 10);

INSERT INTO Delivery VALUES
(1, 1, '2026-10-15 11:30:00', 'Sunil Verma', 'DELIVERED', 'Received in good condition');

-- Phase 3 Verification Queries (Section 9.1, 9.3, 9.4, 9.5)
SHOW TABLES;
DESCRIBE Inventory_Batch;

SELECT 'Supplier' AS t, COUNT(*) AS cnt FROM Supplier
UNION ALL SELECT 'Food_Product', COUNT(*) FROM Food_Product
UNION ALL SELECT 'Warehouse', COUNT(*) FROM Warehouse
UNION ALL SELECT 'Purchase_Order', COUNT(*) FROM Purchase_Order
UNION ALL SELECT 'Purchase_Order_Item', COUNT(*) FROM Purchase_Order_Item
UNION ALL SELECT 'Inventory_Batch', COUNT(*) FROM Inventory_Batch
UNION ALL SELECT 'Quality_Inspection', COUNT(*) FROM Quality_Inspection
UNION ALL SELECT 'Shipment', COUNT(*) FROM Shipment
UNION ALL SELECT 'Shipment_Item', COUNT(*) FROM Shipment_Item
UNION ALL SELECT 'Delivery', COUNT(*) FROM Delivery;

-- (a) Procurement join
SELECT s.Name AS Supplier, po.Purchase_Order_ID, p.Product_Name,
       poi.Quantity, poi.Unit_Price, poi.Quantity * poi.Unit_Price AS Line_Value
FROM Supplier s
JOIN Purchase_Order po ON po.Supplier_ID = s.Supplier_ID
JOIN Purchase_Order_Item poi ON poi.Purchase_Order_ID = po.Purchase_Order_ID
JOIN Food_Product p ON p.Product_ID = poi.Product_ID
ORDER BY po.Purchase_Order_ID;

-- (b) Traceability join
SELECT sh.Shipment_ID, sh.Destination, p.Product_Name, b.Batch_Number,
       si.Quantity, w.Warehouse_Name AS Origin, d.Delivery_Status, d.Receiver_Name
FROM Shipment sh
JOIN Shipment_Item si ON si.Shipment_ID = sh.Shipment_ID
JOIN Inventory_Batch b ON b.Batch_ID = si.Batch_ID
JOIN Food_Product p ON p.Product_ID = b.Product_ID
JOIN Warehouse w ON w.Warehouse_ID = sh.Warehouse_ID
LEFT JOIN Delivery d ON d.Shipment_ID = sh.Shipment_ID;

-- (c) Batches with inspection history
SELECT b.Batch_Number, p.Product_Name, q.Inspection_Date, q.Inspector_Name, q.Inspection_Status
FROM Inventory_Batch b
JOIN Food_Product p ON p.Product_ID = b.Product_ID
LEFT JOIN Quality_Inspection q ON q.Batch_ID = b.Batch_ID
ORDER BY b.Batch_ID, q.Inspection_Date;

-- (d) Dispatch-eligible batches
SELECT b.Batch_ID, b.Batch_Number, b.Quantity_Available
FROM Inventory_Batch b
WHERE b.Expiry_Date >= CURDATE()
  AND b.Quantity_Available > 0
  AND (
      SELECT q.Inspection_Status
      FROM Quality_Inspection q
      WHERE q.Batch_ID = b.Batch_ID
      ORDER BY q.Inspection_Date DESC, q.Inspection_ID DESC
      LIMIT 1
  ) = 'PASSED';

-- Lossless join checks
SELECT COUNT(*) AS rebuilt_rows, (SELECT COUNT(*) FROM Shipment_Item) AS original_rows
FROM Shipment_Item si
JOIN Shipment sh ON sh.Shipment_ID = si.Shipment_ID
JOIN Inventory_Batch b ON b.Batch_ID = si.Batch_ID
JOIN Food_Product p ON p.Product_ID = b.Product_ID
JOIN Warehouse w ON w.Warehouse_ID = b.Warehouse_ID
LEFT JOIN Delivery d ON d.Shipment_ID = sh.Shipment_ID;

SELECT COUNT(*) AS rebuilt_rows, (SELECT COUNT(*) FROM Purchase_Order_Item) AS original_rows
FROM Purchase_Order_Item poi
JOIN Purchase_Order po ON po.Purchase_Order_ID = poi.Purchase_Order_ID
JOIN Supplier s ON s.Supplier_ID = po.Supplier_ID;

-- Dependency preservation check (FD2)
SELECT Email, COUNT(DISTINCT Supplier_ID)
FROM Supplier
WHERE Email IS NOT NULL
GROUP BY Email
HAVING COUNT(DISTINCT Supplier_ID) > 1;

-- Phase 3 Constraint Failure Tests (Section 9.2 - run individually to verify errors)
-- INSERT INTO Purchase_Order (Supplier_ID, Order_Date) VALUES (99, '2026-11-01');
-- INSERT INTO Supplier (Supplier_ID, Name) VALUES (1, 'Duplicate');
-- INSERT INTO Delivery (Shipment_ID, Delivery_Status) VALUES (1, 'PENDING');
-- INSERT INTO Supplier (Name, Email) VALUES ('Clone', 'ravi@pff.in');
-- INSERT INTO Shipment_Item (Shipment_ID, Batch_ID, Quantity) VALUES (1, 1, -5);
-- UPDATE Inventory_Batch SET Quantity_Available = 600 WHERE Batch_ID = 1;
-- INSERT INTO Inventory_Batch (Product_ID, Warehouse_ID, Batch_Number, Received_Date, Expiry_Date, Quantity_Received, Quantity_Available)
--     VALUES (1, 1, 'BAD', '2026-10-10', '2026-10-01', 10, 10);
-- DELETE FROM Supplier WHERE Supplier_ID = 1;


-- ============================================================================
-- PHASE 4: AUDIT TABLE, FUNCTIONS, TRIGGERS, PROCEDURES & CURSORS
-- ============================================================================

USE FoodSupplyChain;

CREATE TABLE IF NOT EXISTS Audit_Log (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Table_Name VARCHAR(50) NOT NULL,
    Record_ID INT NOT NULL,
    Action VARCHAR(50) NOT NULL,
    Details VARCHAR(255),
    Logged_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 1. FUNCTIONS
DELIMITER $$

CREATE FUNCTION fn_batch_eligibility(p_batch_id INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_expiry DATE;
    DECLARE v_avail INT;
    DECLARE v_insp VARCHAR(20);
    DECLARE EXIT HANDLER FOR NOT FOUND RETURN 'BATCH_NOT_FOUND';

    IF p_batch_id IS NULL THEN
        RETURN 'BATCH_NOT_FOUND';
    END IF;

    SELECT Expiry_Date, Quantity_Available INTO v_expiry, v_avail
    FROM Inventory_Batch WHERE Batch_ID = p_batch_id;

    SET v_insp = (
        SELECT Inspection_Status
        FROM Quality_Inspection
        WHERE Batch_ID = p_batch_id
        ORDER BY Inspection_Date DESC, Inspection_ID DESC
        LIMIT 1
    );

    IF v_expiry < CURDATE() THEN RETURN 'EXPIRED';
    ELSEIF v_insp IS NULL THEN RETURN 'NOT_INSPECTED';
    ELSEIF v_insp = 'FAILED' THEN RETURN 'FAILED_INSPECTION';
    ELSEIF v_insp = 'PENDING' THEN RETURN 'PENDING_INSPECTION';
    ELSEIF v_avail <= 0 THEN RETURN 'NO_STOCK';
    ELSE RETURN 'ELIGIBLE';
    END IF;
END$$

CREATE FUNCTION fn_po_value(p_po_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2);

    IF p_po_id IS NULL OR NOT EXISTS (
        SELECT 1 FROM Purchase_Order WHERE Purchase_Order_ID = p_po_id
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid purchase order ID';
    END IF;

    SELECT COALESCE(SUM(Quantity * Unit_Price), 0) INTO v_total
    FROM Purchase_Order_Item WHERE Purchase_Order_ID = p_po_id;

    RETURN v_total;
END$$

DELIMITER ;

-- 2. TRIGGERS
DELIMITER $$

CREATE TRIGGER trg_si_before_insert
BEFORE INSERT ON Shipment_Item
FOR EACH ROW
BEGIN
    DECLARE v_state VARCHAR(30);
    DECLARE v_avail INT DEFAULT 0;

    SET v_state = fn_batch_eligibility(NEW.Batch_ID);
    IF v_state <> 'ELIGIBLE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dispatch blocked: batch is not eligible (see state)';
    END IF;

    SELECT Quantity_Available INTO v_avail
    FROM Inventory_Batch WHERE Batch_ID = NEW.Batch_ID;

    IF NEW.Quantity > v_avail THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dispatch blocked: quantity exceeds available stock';
    END IF;
END$$

CREATE TRIGGER trg_shipment_before_update
BEFORE UPDATE ON Shipment
FOR EACH ROW
BEGIN
    IF OLD.Shipment_Status IN ('DELIVERED', 'CANCELLED')
       AND NEW.Shipment_Status <> OLD.Shipment_Status THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A delivered or cancelled shipment cannot change status';
    END IF;

    IF NEW.Shipment_Status = 'DELIVERED'
       AND OLD.Shipment_Status <> 'DELIVERED'
       AND NOT EXISTS (SELECT 1 FROM Delivery WHERE Shipment_ID = NEW.Shipment_ID) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot mark DELIVERED: no delivery record exists';
    END IF;
END$$

DELIMITER ;

-- 3. STORED PROCEDURES
DELIMITER $$

CREATE PROCEDURE sp_dispatch_batch(
    IN p_shipment_id INT,
    IN p_batch_id INT,
    IN p_qty INT,
    OUT p_result VARCHAR(150)
)
proc: BEGIN
    DECLARE v_state VARCHAR(30);
    DECLARE v_avail INT;

    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        ROLLBACK;
        SET p_result = 'REJECTED: batch not found';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: database error, transaction rolled back';
    END;

    START TRANSACTION;

    SELECT Quantity_Available INTO v_avail
    FROM Inventory_Batch WHERE Batch_ID = p_batch_id FOR UPDATE;

    SET v_state = fn_batch_eligibility(p_batch_id);

    IF p_qty IS NULL OR p_qty <= 0 THEN
        ROLLBACK;
        SET p_result = 'REJECTED: quantity must be positive';
    ELSEIF v_state <> 'ELIGIBLE' THEN
        ROLLBACK;
        SET p_result = CONCAT('REJECTED: batch is ', v_state);
    ELSEIF p_qty > v_avail THEN
        ROLLBACK;
        SET p_result = 'REJECTED: quantity exceeds available stock';
    ELSE
        INSERT INTO Shipment_Item (Shipment_ID, Batch_ID, Quantity)
        VALUES (p_shipment_id, p_batch_id, p_qty);

        UPDATE Inventory_Batch
        SET Quantity_Available = Quantity_Available - p_qty
        WHERE Batch_ID = p_batch_id;

        COMMIT;
        SET p_result = CONCAT('SUCCESS: ', p_qty, ' units dispatched');
    END IF;
END$$

CREATE PROCEDURE sp_register_delivery(
    IN p_shipment_id INT,
    IN p_receiver VARCHAR(100),
    IN p_remarks VARCHAR(500),
    OUT p_result VARCHAR(150)
)
BEGIN
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        ROLLBACK;
        SET p_result = 'REJECTED: shipment not found';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: database error, transaction rolled back';
    END;

    START TRANSACTION;

    SELECT Shipment_Status INTO v_status
    FROM Shipment WHERE Shipment_ID = p_shipment_id FOR UPDATE;

    IF v_status = 'DELIVERED' THEN
        ROLLBACK;
        SET p_result = 'REJECTED: shipment already delivered';
    ELSEIF v_status = 'CANCELLED' THEN
        ROLLBACK;
        SET p_result = 'REJECTED: shipment was cancelled';
    ELSEIF p_receiver IS NULL OR TRIM(p_receiver) = '' THEN
        ROLLBACK;
        SET p_result = 'REJECTED: receiver name is required';
    ELSE
        INSERT INTO Delivery
            (Shipment_ID, Delivery_DateTime, Receiver_Name, Delivery_Status, Delivery_Remarks)
        VALUES
            (p_shipment_id, NOW(), p_receiver, 'DELIVERED', p_remarks);

        UPDATE Shipment
        SET Shipment_Status = 'DELIVERED'
        WHERE Shipment_ID = p_shipment_id;

        COMMIT;
        SET p_result = 'SUCCESS: delivery recorded';
    END IF;
END$$

-- 4. CURSOR PROGRAMS
CREATE PROCEDURE sp_writeoff_expired_batches(
    OUT p_batches INT,
    OUT p_units INT
)
BEGIN
    DECLARE v_done TINYINT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_num VARCHAR(80);
    DECLARE v_qty INT;

    DECLARE cur_expired CURSOR FOR
        SELECT Batch_ID, Batch_Number, Quantity_Available
        FROM Inventory_Batch
        WHERE Expiry_Date < CURDATE() AND Quantity_Available > 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_batches = -1;
        SET p_units = -1;
    END;

    SET p_batches = 0;
    SET p_units = 0;

    START TRANSACTION;
    OPEN cur_expired;

    read_loop: LOOP
        FETCH cur_expired INTO v_id, v_num, v_qty;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        UPDATE Inventory_Batch
        SET Quantity_Available = 0
        WHERE Batch_ID = v_id;

        INSERT INTO Audit_Log (Table_Name, Record_ID, Action, Details)
        VALUES (
            'Inventory_Batch',
            v_id,
            'EXPIRY_WRITE_OFF',
            CONCAT('Batch ', v_num, ' expired; ', v_qty, ' units written off')
        );

        SET p_batches = p_batches + 1;
        SET p_units = p_units + v_qty;
    END LOOP;

    CLOSE cur_expired;
    COMMIT;
END$$

CREATE PROCEDURE sp_sync_po_totals(
    OUT p_checked INT,
    OUT p_fixed INT
)
BEGIN
    DECLARE v_done TINYINT DEFAULT 0;
    DECLARE v_po INT;
    DECLARE v_stored INT;
    DECLARE v_calc INT;

    DECLARE cur_po CURSOR FOR
        SELECT Purchase_Order_ID, Total_Quantity FROM Purchase_Order;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_checked = -1;
        SET p_fixed = -1;
    END;

    SET p_checked = 0;
    SET p_fixed = 0;

    START TRANSACTION;
    OPEN cur_po;

    po_loop: LOOP
        FETCH cur_po INTO v_po, v_stored;
        IF v_done = 1 THEN
            LEAVE po_loop;
        END IF;

        SELECT COALESCE(SUM(Quantity), 0) INTO v_calc
        FROM Purchase_Order_Item WHERE Purchase_Order_ID = v_po;

        SET p_checked = p_checked + 1;

        IF v_calc <> v_stored THEN
            UPDATE Purchase_Order
            SET Total_Quantity = v_calc
            WHERE Purchase_Order_ID = v_po;

            INSERT INTO Audit_Log (Table_Name, Record_ID, Action, Details)
            VALUES (
                'Purchase_Order',
                v_po,
                'TOTAL_CORRECTED',
                CONCAT('Total changed from ', v_stored, ' to ', v_calc)
            );

            SET p_fixed = p_fixed + 1;
        END IF;
    END LOOP;

    CLOSE cur_po;
    COMMIT;
END$$

DELIMITER ;

-- ============================================================================
-- PHASE 4 EXECUTION & DEMONSTRATION QUERIES
-- ============================================================================

-- Functions
SELECT Batch_ID, Batch_Number, fn_batch_eligibility(Batch_ID) AS Eligibility
FROM Inventory_Batch;
SELECT fn_batch_eligibility(99);

SELECT Purchase_Order_ID, fn_po_value(Purchase_Order_ID) AS Order_Value
FROM Purchase_Order;
-- SELECT fn_po_value(99); -- Raises error 1644

-- Triggers (run failing statements individually to verify errors)
-- INSERT INTO Shipment_Item (Shipment_ID, Batch_ID, Quantity) VALUES (1, 2, 5);
-- INSERT INTO Shipment_Item (Shipment_ID, Batch_ID, Quantity) VALUES (1, 1, 9999);
INSERT INTO Shipment_Item (Shipment_ID, Batch_ID, Quantity) VALUES (1, 1, 5);

-- UPDATE Shipment SET Shipment_Status = 'DELIVERED' WHERE Shipment_ID = 2;
-- UPDATE Shipment SET Shipment_Status = 'IN_TRANSIT' WHERE Shipment_ID = 1;

-- Procedure 1: sp_dispatch_batch
CALL sp_dispatch_batch(1, 1, 20, @r); SELECT @r;
CALL sp_dispatch_batch(1, 2, 5, @r);  SELECT @r;
CALL sp_dispatch_batch(1, 1, 9999, @r); SELECT @r;
CALL sp_dispatch_batch(1, 77, 5, @r); SELECT @r;
SELECT Batch_ID, Quantity_Available FROM Inventory_Batch WHERE Batch_ID = 1;

-- Procedure 2: sp_register_delivery
CALL sp_register_delivery(2, 'Harpreet Singh', 'Delivered on time', @r); SELECT @r;
CALL sp_register_delivery(2, 'Harpreet Singh', NULL, @r); SELECT @r;
CALL sp_register_delivery(99, 'X', NULL, @r); SELECT @r;
SELECT Shipment_ID, Shipment_Status FROM Shipment;

-- Cursor 1: sp_writeoff_expired_batches
CALL sp_writeoff_expired_batches(@b, @u);
SELECT @b AS batches_processed, @u AS units_written_off;
SELECT Batch_ID, Quantity_Available FROM Inventory_Batch;
SELECT * FROM Audit_Log;

-- Cursor 2: sp_sync_po_totals
UPDATE Purchase_Order SET Total_Quantity = 0 WHERE Purchase_Order_ID = 1;
CALL sp_sync_po_totals(@c, @f);
SELECT @c AS orders_checked, @f AS orders_fixed;
SELECT Purchase_Order_ID, Total_Quantity FROM Purchase_Order;
SELECT * FROM Audit_Log;