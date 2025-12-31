-- Populate Faculty for All Departments
-- Each department gets 3 faculty: 1 HOD + 2 regular faculty
-- Employee IDs follow MRIT000X format

-- First, add missing columns to faculty table
ALTER TABLE faculty ADD COLUMN IF NOT EXISTS employee_id VARCHAR(10) UNIQUE;
ALTER TABLE faculty ADD COLUMN IF NOT EXISTS dept_id INTEGER REFERENCES department(id);
ALTER TABLE faculty ADD COLUMN IF NOT EXISTS is_hod BOOLEAN DEFAULT FALSE;
ALTER TABLE faculty ADD COLUMN IF NOT EXISTS designation VARCHAR(50) DEFAULT 'Assistant Professor';

-- Update existing faculty with employee IDs and department assignments
UPDATE faculty SET 
    employee_id = 'MRIT0001',
    dept_id = 6, -- CSE
    is_hod = TRUE,
    designation = 'Professor & HOD'
WHERE id = 1;

UPDATE faculty SET 
    employee_id = 'MRIT0002',
    dept_id = 7, -- ECE  
    is_hod = TRUE,
    designation = 'Professor & HOD'
WHERE id = 2;

UPDATE faculty SET 
    employee_id = 'MRIT0003',
    dept_id = 8, -- ME
    is_hod = TRUE,
    designation = 'Professor & HOD'
WHERE id = 3;

-- Insert new faculty for all departments
INSERT INTO faculty (faculty_name, employee_id, dept_id, is_hod, designation, email_org, phone, short_name, active) VALUES

-- Chemistry Department (CHE) - 3 faculty
('Dr. Rajesh Kumar', 'MRIT0004', 1, TRUE, 'Professor & HOD', 'rajesh.kumar@mysururoyal.org', 9876543210, 'RK', TRUE),
('Dr. Priya Sharma', 'MRIT0005', 1, FALSE, 'Associate Professor', 'priya.sharma@mysururoyal.org', 9876543211, 'PS', TRUE),
('Mr. Arun Reddy', 'MRIT0006', 1, FALSE, 'Assistant Professor', 'arun.reddy@mysururoyal.org', 9876543212, 'AR', TRUE),

-- Physics Department (PHY) - 3 faculty  
('Dr. Sunita Rao', 'MRIT0007', 2, TRUE, 'Professor & HOD', 'sunita.rao@mysururoyal.org', 9876543213, 'SR', TRUE),
('Dr. Vikram Singh', 'MRIT0008', 2, FALSE, 'Associate Professor', 'vikram.singh@mysururoyal.org', 9876543214, 'VS', TRUE),
('Ms. Kavya Nair', 'MRIT0009', 2, FALSE, 'Assistant Professor', 'kavya.nair@mysururoyal.org', 9876543215, 'KN', TRUE),

-- Mathematics Department (MAT) - 3 faculty
('Dr. Ramesh Gupta', 'MRIT0010', 3, TRUE, 'Professor & HOD', 'ramesh.gupta@mysururoyal.org', 9876543216, 'RG', TRUE),
('Dr. Meera Joshi', 'MRIT0011', 3, FALSE, 'Associate Professor', 'meera.joshi@mysururoyal.org', 9876543217, 'MJ', TRUE),
('Mr. Suresh Babu', 'MRIT0012', 3, FALSE, 'Assistant Professor', 'suresh.babu@mysururoyal.org', 9876543218, 'SB', TRUE),

-- Humanities Department (HSM) - 3 faculty
('Dr. Lakshmi Devi', 'MRIT0013', 4, TRUE, 'Professor & HOD', 'lakshmi.devi@mysururoyal.org', 9876543219, 'LD', TRUE),
('Ms. Anita Kumari', 'MRIT0014', 4, FALSE, 'Associate Professor', 'anita.kumari@mysururoyal.org', 9876543220, 'AK', TRUE),
('Mr. Ravi Kumar', 'MRIT0015', 4, FALSE, 'Assistant Professor', 'ravi.kumar@mysururoyal.org', 9876543221, 'RV', TRUE),

-- Civil Engineering Department (CV) - 3 faculty
('Dr. Manjunath Reddy', 'MRIT0016', 5, TRUE, 'Professor & HOD', 'manjunath.reddy@mysururoyal.org', 9876543222, 'MR', TRUE),
('Dr. Sowmya Rani', 'MRIT0017', 5, FALSE, 'Associate Professor', 'sowmya.rani@mysururoyal.org', 9876543223, 'SW', TRUE),
('Mr. Kiran Kumar', 'MRIT0018', 5, FALSE, 'Assistant Professor', 'kiran.kumar@mysururoyal.org', 9876543224, 'KK', TRUE),

-- Computer Science & Engineering (CSE) - 2 additional faculty (already has HOD)
('Dr. Deepika Sharma', 'MRIT0019', 6, FALSE, 'Associate Professor', 'deepika.sharma@mysururoyal.org', 9876543225, 'DS', TRUE),
('Mr. Naveen Kumar', 'MRIT0020', 6, FALSE, 'Assistant Professor', 'naveen.kumar@mysururoyal.org', 9876543226, 'NK', TRUE),

-- Electronics & Communications Engineering (ECE) - 2 additional faculty (already has HOD)
('Dr. Srinivas Rao', 'MRIT0021', 7, FALSE, 'Associate Professor', 'srinivas.rao@mysururoyal.org', 9876543227, 'SN', TRUE),
('Ms. Pooja Reddy', 'MRIT0022', 7, FALSE, 'Assistant Professor', 'pooja.reddy@mysururoyal.org', 9876543228, 'PR', TRUE),

-- Mechanical Engineering (ME) - 2 additional faculty (already has HOD)
('Dr. Venkatesh Murthy', 'MRIT0023', 8, FALSE, 'Associate Professor', 'venkatesh.murthy@mysururoyal.org', 9876543229, 'VM', TRUE),
('Mr. Harish Gowda', 'MRIT0024', 8, FALSE, 'Assistant Professor', 'harish.gowda@mysururoyal.org', 9876543230, 'HG', TRUE),

-- Electrical & Electronics Engineering (EEE) - 3 faculty
('Dr. Geetha Rani', 'MRIT0025', 9, TRUE, 'Professor & HOD', 'geetha.rani@mysururoyal.org', 9876543231, 'GR', TRUE),
('Dr. Sunil Kumar', 'MRIT0026', 9, FALSE, 'Associate Professor', 'sunil.kumar@mysururoyal.org', 9876543232, 'SK', TRUE),
('Ms. Divya Sree', 'MRIT0027', 9, FALSE, 'Assistant Professor', 'divya.sree@mysururoyal.org', 9876543233, 'DV', TRUE),

-- Information Science & Engineering (ISE) - 3 faculty
('Dr. Prasad Reddy', 'MRIT0028', 10, TRUE, 'Professor & HOD', 'prasad.reddy@mysururoyal.org', 9876543234, 'PD', TRUE),
('Dr. Shweta Kumari', 'MRIT0029', 10, FALSE, 'Associate Professor', 'shweta.kumari@mysururoyal.org', 9876543235, 'SH', TRUE),
('Mr. Rohit Sharma', 'MRIT0030', 10, FALSE, 'Assistant Professor', 'rohit.sharma@mysururoyal.org', 9876543236, 'RS', TRUE);

-- Create corresponding user accounts for all faculty
INSERT INTO users (email, password_hash, role, email_verified, faculty_id, created_at) 
SELECT 
    f.email_org,
    '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', -- password123
    'FACULTY',
    TRUE,
    f.id,
    NOW()
FROM faculty f 
WHERE f.email_org IS NOT NULL 
AND f.email_org NOT IN (SELECT email FROM users);

-- Verify the results
SELECT 
    d.dept_name,
    d.code,
    COUNT(f.id) as total_faculty,
    COUNT(CASE WHEN f.is_hod = TRUE THEN 1 END) as hod_count,
    STRING_AGG(
        CASE WHEN f.is_hod = TRUE THEN f.faculty_name || ' (HOD)' ELSE f.faculty_name END, 
        ', ' ORDER BY f.is_hod DESC, f.faculty_name
    ) as faculty_list
FROM department d
LEFT JOIN faculty f ON d.id = f.dept_id
GROUP BY d.id, d.dept_name, d.code
ORDER BY d.id;