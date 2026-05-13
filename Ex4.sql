CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO Patient_Invoices (patient_id, total_due) VALUES
(1, 1500000.00),
(2, 500000.00),
(3, 0);

-- =====================================================
-- PHẦN A: PHÂN TÍCH & ĐỀ XUẤT
-- =====================================================

-- Định nghĩa Input / Output
-- IN p_patient_id:
-- Nhận mã bệnh nhân cần tra cứu

-- IN p_phone:
-- Nhận số điện thoại bệnh nhân cần tra cứu

-- OUT p_total_due:
-- Trả về tổng nợ của bệnh nhân

-- OUT p_message:
-- Trả về thông báo trạng thái cho Frontend

-- =====================================================
-- GIẢI PHÁP 1:
-- Dùng IF...ELSEIF để kiểm tra từng trường hợp:
-- Nếu có ID thì tìm theo ID
-- Nếu không có ID nhưng có Phone thì tìm theo Phone
-- Nếu cả 2 đều NULL thì báo lỗi
-- =====================================================

-- Ưu điểm:
-- Dễ đọc
-- Dễ debug
-- Phù hợp cho người mới học Stored Procedure

-- Nhược điểm:
-- Code dài hơn
-- Khi thêm nhiều điều kiện sẽ khó bảo trì

-- =====================================================
-- GIẢI PHÁP 2:
-- Dùng WHERE linh hoạt với OR
-- Ví dụ:
-- WHERE patient_id = p_patient_id
-- OR phone = p_phone
-- =====================================================

-- Ưu điểm:
-- Code ngắn gọn
-- Truy vấn linh hoạt

-- Nhược điểm:
-- Khó kiểm soát logic hơn
-- Nếu cả 2 NULL có thể gây quét toàn bảng
-- Dễ phát sinh lỗi hiệu năng

-- =====================================================
-- LỰA CHỌN GIẢI PHÁP
-- =====================================================

-- Chọn Giải pháp 1 vì:
-- Logic rõ ràng
-- Dễ kiểm soát lỗi NULL
-- An toàn hơn cho hệ thống thực tế

-- =====================================================
-- PHẦN B: THIẾT KẾ LUỒNG XỬ LÝ
-- =====================================================

-- Bước 1:
-- Kiểm tra cả ID và Phone có cùng NULL không

-- Bước 2:
-- Nếu cả 2 NULL thì trả về lỗi và kết thúc

-- Bước 3:
-- Nếu có ID thì tìm theo ID

-- Bước 4:
-- Nếu không có ID nhưng có Phone thì tìm theo Phone

-- Bước 5:
-- Nếu tìm thấy thì trả về tổng nợ

-- Bước 6:
-- Nếu không tìm thấy thì trả về số nợ = 0
-- và thông báo không tìm thấy bệnh nhân

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(100)
)
BEGIN

    IF p_patient_id IS NULL AND p_phone IS NULL THEN

        SET p_total_due = 0;
        SET p_message = 'Lỗi: Phải nhập ID hoặc số điện thoại';

    ELSEIF p_patient_id IS NOT NULL THEN

        SELECT total_due
        INTO p_total_due
        FROM Patient_Invoices
        WHERE patient_id = p_patient_id;

        IF p_total_due IS NULL THEN

            SET p_total_due = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';

        ELSE

            SET p_message = 'Tra cứu thành công';

        END IF;

    ELSE

        SELECT pi.total_due
        INTO p_total_due
        FROM Patient_Invoices pi
        JOIN Patients p
            ON pi.patient_id = p.patient_id
        WHERE p.phone = p_phone;

        IF p_total_due IS NULL THEN

            SET p_total_due = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';

        ELSE

            SET p_message = 'Tra cứu thành công';

        END IF;

    END IF;

END //

DELIMITER ;

-- =====================================================
-- NGHIỆM THU
-- =====================================================

-- (1) Chỉ truyền ID
CALL GetPatientDebt(
    1,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;

-- (2) Chỉ truyền Phone
CALL GetPatientDebt(
    NULL,
    '0912222333',
    @total_due,
    @message
);

SELECT @total_due, @message;

-- (3) Truyền NULL cả 2
CALL GetPatientDebt(
    NULL,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;

-- (4) Truyền dữ liệu không tồn tại
CALL GetPatientDebt(
    999,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;