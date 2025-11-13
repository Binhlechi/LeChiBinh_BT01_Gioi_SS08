CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    emp_name VARCHAR(100),
    job_level INT,
    salary NUMERIC
);

-- Insert dữ liệu mẫu
INSERT INTO employees (emp_name, job_level, salary) VALUES
('Nguyễn Văn A', 1, 10000000),
('Trần Thị B', 2, 15000000),
('Lê Văn C', 3, 20000000),
('Phạm Thị D', 1, 12000000),
('Hoàng Văn E', 2, 18000000);

Create or replace procedure adjust_salary(
	p_emp_id int,
	out p_new_salary numeric
)
Language plpgsql
as $$
DECLARE
    v_job_level INT;
    v_current_salary NUMERIC;
    v_increase_rate NUMERIC;
BEGIN
    -- Lấy thông tin nhân viên
    SELECT job_level, salary 
    INTO v_job_level, v_current_salary
    FROM employees 
    WHERE emp_id = p_emp_id;
    
    -- Kiểm tra nhân viên có tồn tại không
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Nhân viên ID % không tồn tại!', p_emp_id;
    END IF;
    
    -- Xác định tỷ lệ tăng lương theo job_level
    CASE v_job_level
        WHEN 1 THEN v_increase_rate := 0.05;  -- 5%
        WHEN 2 THEN v_increase_rate := 0.10;  -- 10%
        WHEN 3 THEN v_increase_rate := 0.15;  -- 15%
        ELSE v_increase_rate := 0;
    END CASE;
    
    -- Tính lương mới
    p_new_salary := v_current_salary * (1 + v_increase_rate);
    
    -- Cập nhật lương trong database
    UPDATE employees 
    SET salary = p_new_salary 
    WHERE emp_id = p_emp_id;
    
    RAISE NOTICE 'Lương cũ: %, Lương mới: % (tăng %)', 
                 v_current_salary, p_new_salary, (v_increase_rate * 100) || '%';
END;
$$;

-- Test procedure
DO $$
DECLARE
    v_new_salary NUMERIC;
BEGIN
    CALL adjust_salary(3, v_new_salary);
    RAISE NOTICE 'Lương sau điều chỉnh: %', v_new_salary;
END $$;

-- Xem kết quả
SELECT * FROM employees WHERE emp_id = 3;