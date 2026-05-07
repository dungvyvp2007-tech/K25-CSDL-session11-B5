-- Kiến trúc: Sử dụng Module hóa. Master Procedure đóng vai trò điều phối dòng dữ liệu, Sub-Procedure (usp_FindAvailableBed) chuyên biệt hóa việc truy vấn trạng thái giường.
-- Cơ chế trao đổi: Master gọi Sub và dùng tham số OUT để nhận ID giường. Nếu ID là NULL, hệ thống dừng ngay lập tức.
-- Bẫy lỗi: Sử dụng SIGNAL SQLSTATE để ném lỗi nghiệp vụ và TRANSACTION (Rollback) để đảm bảo nếu không cấp được giường mới thì giường cũ của bệnh nhân không bị giải phóng.


DELIMITER //

CREATE PROCEDURE usp_FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN
    SELECT bed_id INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id AND status = 'Available'
    LIMIT 1;
END //

CREATE PROCEDURE usp_MasterTransferPatient(
    IN p_patient_id INT,
    IN p_target_dept_id INT
)
BEGIN
    DECLARE v_found_bed_id INT DEFAULT NULL;
    DECLARE v_current_status VARCHAR(20);
    DECLARE v_dept_name VARCHAR(100);
    DECLARE v_dept_exists INT;

    SELECT COUNT(*) INTO v_dept_exists FROM Departments WHERE dept_id = p_target_dept_id;
    IF v_dept_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Target Department ID does not exist';
    END IF;

    SELECT status INTO v_current_status FROM PatientRecords WHERE patient_id = p_patient_id;
    IF v_current_status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Patient already discharged (Completed)';
    END IF;

    CALL usp_FindAvailableBed(p_target_dept_id, v_found_bed_id);

    IF v_found_bed_id IS NULL THEN
        SELECT dept_name INTO v_dept_name FROM Departments WHERE dept_id = p_target_dept_id;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Từ chối: Khoa đã hết giường';
    ELSE
        START TRANSACTION;
            UPDATE Beds SET status = 'Available' 
            WHERE bed_id = (SELECT bed_id FROM PatientRecords WHERE patient_id = p_patient_id);
            
            UPDATE PatientRecords 
            SET bed_id = v_found_bed_id, dept_id = p_target_dept_id 
            WHERE patient_id = p_patient_id;
            
            UPDATE Beds SET status = 'Occupied' WHERE bed_id = v_found_bed_id;
        COMMIT;
    END IF;
END //

DELIMITER ;

CALL usp_MasterTransferPatient(1, 10);
CALL usp_MasterTransferPatient(2, 20);
CALL usp_MasterTransferPatient(3, 5);
CALL usp_MasterTransferPatient(1, 999);
