CREATE DATABASE hackathon; 

USE hackathon;

-- Phần 1:
-- Tạo bảng courses 
CREATE TABLE courses (
	course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
	course_code VARCHAR(10) NOT NULL UNIQUE, 
    department TEXT NOT NULL, 
    creation_date DATE 
);

-- Tạo bảng students 
CREATE TABLE students (
	student_id INT PRIMARY KEY AUTO_INCREMENT, 
    full_name VARCHAR(100) NOT NULL, 
    major VARCHAR(50) NOT NULL, 
    phone_number VARCHAR(10) NOT NULL UNIQUE,
	gpa DECIMAL(10, 2) CHECK(gpa > 0)
);

-- Tạo bảng enrollments 
CREATE TABLE enrollments (
	enrollment_id VARCHAR(5) PRIMARY KEY, 
    course_id INT NOT NULL,
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    student_id INT NOT NULL, 
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    enroll_time DATETIME NOT NULL,
    credits INT CHECK(credits > 0), 
    status ENUM('Pending', 'Completed', 'Dropped') 
);

-- Tạo bảng enrollment_details
CREATE TABLE enrollment_details (
	detail_id VARCHAR(5) PRIMARY KEY,
    enrollment_id VARCHAR(5) NOT NULL, 
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id),
    attendance_check VARCHAR(50) NOT NULL,
    detail_date DATE DEFAULT CURRENT_TIMESTAMP
);

-- Tạo bảng academic_logs
CREATE TABLE academic_logs (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    detail_id VARCHAR(5) NOT NULL, 
    FOREIGN KEY (detail_id) REFERENCES enrollment_details(detail_id),
    student_id INT NOT NULL, 
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    log_time DATETIME NOT NULL, 
    note TEXT 
);

-- Phần 2:
-- 1
-- Thêm dữ liệu vào bảng courses
INSERT INTO courses (course_name, course_code, department, creation_date)
VALUES 
('Lập trình Java', 'JAVA01', 'CNTT', '2023-12-03'),
('Cấu trúc dữ liệu', 'DSA02', 'Khoa học máy tính', '1996-11-25'),
('Cơ sở dữ liệu', 'SQL03', 'CNTT', '2001-07-08'),
('Mạng máy tính', 'NET04', 'Truyền thông', '1998-01-19'),
('Trí tuệ nhân tạo', 'AI05', 'Khoa học máy tính', '2000-09-30');

-- Thêm dữ liệu vào bảng students 
INSERT INTO students (full_name, major, phone_number, gpa) 
VALUES
('Nguyễn Văn Hải', 'Hệ thống TT', 0931112223, 3.8),
('Trần Thu Hà', 'Kỹ thuật PM', 0931112224, 4.0),
('Lê Quốc Tuấn', 'An toàn TT', 0931112225, 3.6),
('Phạm Minh Châu', 'Dữ liệu lớn', 0931112226, 3.9),
('Hoàng Gia Bảo', 'Kỹ thuật PM', 0931112227, 3.7);

-- Thêm dữ liệu vào bảng enrollments 
INSERT INTO enrollments (enrollment_id, course_id, student_id, enroll_time, credits, status)
VALUES
('7001', 1, 1, '2024-05-20 08:00', 3, 'Pending'),
('7002', 2, 2, '2024-05-20 09:30', 4, 'Completed'),
('7003', 3, 3, '2024-05-20 10:15', 3, 'Pending'),
('7004', 4, 5, '2024-05-21 07:00', 3, 'Completed'),
('7005', 5, 4, '2024-05-21 08:45', 4, 'Dropped');

-- Thêm dữ liệu vào bảng enrollment_details 
INSERT INTO enrollment_details (detail_id, enrollment_id, attendance_check, detail_date)
VALUES
(8001, 7002, 'Đủ điều kiện thi', '2024-05-20 10:00'),
(8002, 7004, 'Vắng 1 buổi', '2024-05-21 08:00'),
(8003, 7001, 'Đang học', '2024-05-20 09:00'),
(8004, 7003, 'Nghỉ phép', '2024-05-20 11:00'),
(8005, 7005, 'Không đi học', '2024-05-21 09:00');

-- Thêm dữ liệu vào bảng academic_logs
INSERT INTO academic_logs (detail_id, student_id, log_time, note)
VALUES
(8003 ,1 , '2024-05-20 09:05', 'Bắt đầu lớp học'),
(8001 ,2 , '2024-05-20 10:05', 'Hoàn tất môn học'),
(8004 ,3 , '2024-05-20 11:10', 'Đang sắp xếp lịch bù'),
(8002 ,5 , '2024-05-21 08:10', 'Chờ phê duyệt điểm'),
(8005 ,4 , '2024-05-21 09:05', 'Hủy do vắng quá số buổi');

-- 2
UPDATE enrollments
SET credits = credits + 1
WHERE status = 'Completed' AND YEAR(enroll_time) < 2000;

DELETE FROM academic_logs 
WHERE log_time < '2024-05-20';

-- Phẩn 3: 
-- 1
SELECT 
	full_name,
    major ,
    gpa 
FROM students
WHERE gpa > 3.8 OR major = 'Kỹ thuật PM';
-- 2
SELECT 
	course_name ,
    course_code 
FROM courses
WHERE (creation_date BETWEEN '1998-01-01' AND '2001-12-31') AND course_code LIKE 'A%';

-- 3
SELECT 
	enrollment_id, 
    enroll_time ,
    credits
FROM enrollments
ORDER BY credits DESC
LIMIT 2
OFFSET 2;

-- Phần 4: 
-- 1
SELECT 
	c.course_name,
    s.full_name,
    s.major,
    e.credits,
    e.enroll_time
FROM enrollments e
LEFT JOIN students s ON e.student_id = s.student_id
LEFT JOIN courses c ON e.course_id = c.course_id;

-- 2
SELECT
    s.full_name,
    SUM(e.credits) AS total_credits
FROM students s
INNER JOIN enrollments e ON s.student_id = e.student_id
WHERE e.status = 'Completed'
GROUP BY s.student_id, s.full_name
HAVING SUM(e.credits) > 120;

-- 3
SELECT 
	student_id,
    full_name ,
    MAX(gpa)
FROM students;

-- Phần 5: 
-- 1
CREATE INDEX idx_enrollment ON enrollments (credits, status);

-- 2
CREATE VIEW student_academic_summary AS
SELECT
    s.full_name,
    COUNT(e.enrollment_id) AS total_enrolled_courses, 
    SUM(e.credits) AS total_accumulated_credits 
FROM students s
INNER JOIN enrollments e ON s.student_id = e.student_id
WHERE e.status != 'Dropped' 
GROUP BY s.student_id, s.full_name;

-- Phần 6: 
-- 1
DELIMITER //
CREATE TRIGGER trg_enrollment_completed_log

AFTER UPDATE ON enrollments

FOR EACH ROW

BEGIN
    IF OLD.status <> 'Completed' AND NEW.status = 'Completed' THEN
        SET detail_id_log = (
			SELECT detail_id 
            FROM enrollment_details 
            WHERE enrollment_id = NEW.enrollment_id 
            LIMIT 1
		);
        
        INSERT INTO academic_logs (detail_id, student_id, log_time, note)
        VALUES (detail_id_log, NEW.student_id, NOW(), 'Course completed');
    END IF;
END //
DELIMITER ;

-- 2
DELIMITER //
CREATE TRIGGER trg_gpa_update_on_insert

AFTER INSERT ON enrollments

FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' THEN
        UPDATE students
        SET gpa = LEAST(gpa + 0.1, 4.0) 
        WHERE student_id = NEW.student_id;
    END IF;
END //
DELIMITER ;

-- Phần 7:
-- 1
DELIMITER //
CREATE PROCEDURE check_student_progress (
    IN p_student_id INT,
    OUT p_progress_message VARCHAR(50)
)
BEGIN
    DECLARE total_credits INT DEFAULT 0;
    
    SELECT SUM(credits) INTO total_credits
    FROM enrollments
    WHERE student_id = p_student_id AND status = 'Completed';
    
    IF total_credits IS NULL THEN
        SET total_credits = 0;
    END IF;
    
    IF total_credits > 100 THEN
        SET p_progress_message = 'Excellent progress';
    ELSEIF total_credits = 100 THEN
        SET p_progress_message = 'Target met';
    ELSE
        SET p_progress_message = 'Normal progress';
    END IF;
    
    SELECT p_progress_message AS Result;
END //
DELIMITER ;


