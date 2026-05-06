-- Tham số đầu vào (IN):
-- p_id (INT)
-- p_phone (VARCHAR)

-- Tham số đầu ra (OUT):
-- p_debt (DECIMAL)
-- p_message (VARCHAR)

-- Giải pháp 1: Sử dụng cấu trúc rẽ nhánh (IF...ELSE) 
-- Giải pháp 2: Sử dụng mệnh đề truy vấn gộp (WHERE ... OR ...)

-- Ưu điểm :
-- Giải pháp 1 : Rõ ràng ,dễ debug từng nhánh
-- Giải pháp 2 : Ngắn gọn nhưng logic OR xử lý trường hợp NULL rất phức tạp.  

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_id INT,
    IN p_phone VARCHAR(20),
    OUT p_debt DECIMAL(15,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    IF p_id IS NULL AND p_phone IS NULL THEN
        SET p_debt = 0;
        SET p_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu.';
    ELSE
        IF p_id IS NOT NULL THEN
            SELECT debt INTO p_debt 
            FROM patients 
            WHERE id = p_id LIMIT 1;
        ELSE
            SELECT debt INTO p_debt 
            FROM patients 
            WHERE phone = p_phone LIMIT 1;
        END IF;

        IF p_debt IS NULL THEN
            SET p_debt = 0;
            SET p_message = 'Thông báo: Không tìm thấy bệnh nhân trong hệ thống.';
        ELSE
            SET p_message = 'Thành công: Đã tìm thấy dữ liệu.';
        END IF;
    END IF;
END //

DELIMITER ;

CALL GetPatientDebt(100, NULL, @debt, @msg);
SELECT @debt AS KetQua_No, @msg AS TrangThai;

CALL GetPatientDebt(NULL, '0987654321', @debt, @msg);
SELECT @debt AS KetQua_No, @msg AS TrangThai;

CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS KetQua_No, @msg AS TrangThai;

CALL GetPatientDebt(99999, NULL, @debt, @msg);
SELECT @debt AS KetQua_No, @msg AS TrangThai;

