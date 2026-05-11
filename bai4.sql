DROP PROCEDURE IF EXISTS ProcessPayment;
DELIMITER //

CREATE PROCEDURE ProcessPayment(
    IN p_patient_id INT,
    IN p_amount DECIMAL(10,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_wallet_balance DECIMAL(10,2);
    DECLARE v_current_debt DECIMAL(10,2);
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi hệ thống khi thanh toán';
    END;
=
    START TRANSACTION;

    SELECT wallet_balance, debt
    INTO v_wallet_balance, v_current_debt
    FROM Patients
    WHERE patient_id = p_patient_id;
    IF p_amount <= 0 THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số tiền thanh toán không hợp lệ';
    ELSEIF v_wallet_balance < p_amount THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số dư ví không đủ';

    ELSE

        -- Trừ tiền ví
        UPDATE Patients
        SET wallet_balance = wallet_balance - p_amount
        WHERE patient_id = p_patient_id;

        -- Giảm công nợ
        UPDATE Patients
        SET debt = debt - p_amount
        WHERE patient_id = p_patient_id;

        -- Xác nhận giao dịch
        COMMIT;

        SET p_message = 'Thanh toán thành công';

    END IF;

END //

DELIMITER ;