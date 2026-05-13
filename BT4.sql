
DROP TABLE IF EXISTS Medicines;
DROP TABLE IF EXISTS Patient_Invoices;
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT
);
CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(10,2)
);
INSERT INTO Medicines VALUES
(1, 'Paracetamol', 10000, 50),
(2, 'Amoxicillin', 20000, 5),
(3, 'Vitamin C', 15000, 100);
INSERT INTO Patient_Invoices VALUES
(101, 0),
(102, 50000),
(103, 100000);

DROP PROCEDURE IF EXISTS ProcessPrescription;
DELIMITER //
CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount DECIMAL(5,2)
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_final_total DECIMAL(10,2);
    SELECT price, stock
    INTO v_price, v_stock
    FROM Medicines
    WHERE medicine_id = p_medicine_id;
    IF p_quantity > v_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Thất bại: Kho không đủ thuốc';
    ELSE
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;
        SET v_total = p_quantity * v_price;
        IF p_discount IS NULL OR p_discount <> 10 THEN
            SET v_final_total = v_total;
        ELSE
            SET v_final_total = v_total * 0.9;
        END IF;
        UPDATE Patient_Invoices
        SET total_due = total_due + v_final_total
        WHERE patient_id = p_patient_id;
        SELECT 'Thành công: Đã xử lý đơn thuốc' AS message;
    END IF;
END //
DELIMITER ;
/*
INPUT:
- p_patient_id      -> IN
- p_medicine_id     -> IN
- p_quantity        -> IN
- p_discount        -> IN

OUTPUT:
- Thông báo trạng thái bằng SELECT/SIGNAL

Biến cục bộ:
- v_price
- v_stock
- v_total
- v_final_total
*/
CALL ProcessPrescription(101, 1, 2, NULL);
CALL ProcessPrescription(102, 3, 4, 10);
CALL ProcessPrescription(103, 2, 10, NULL);
SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;