-- Insert sample designations
INSERT INTO designations (designation_name) VALUES
('Software Engineer'),
('Project Manager'),
('HR Manager'),
('Accountant');

-- Insert sample departments
INSERT INTO departments (department_name) VALUES
('Engineering'),
('Human Resources'),
('Accounts'),
('Management');

-- Insert sample locations
INSERT INTO locations (location_name) VALUES
('Mumbai'),
('Delhi'),
('Bangalore'),
('Hyderabad');

-- Insert sample projects
INSERT INTO projects (project_code, project_name) VALUES
('PRJ001', 'E-Commerce Platform'),
('PRJ002', 'Mobile Banking App'),
('PRJ003', 'Healthcare System');

-- Insert sample employees (without user accounts)
INSERT INTO employees (
    emp_code, username, first_name, last_name, 
    email, mobile_number, designation_id, department_id, location_id
) VALUES 
-- Employee 1
('EMP001', 
'john.doe',
'John',
'Doe',
'john.doe@example.com',
'Sedl@2024567890',
1, -- Software Engineer
1, -- Engineering
1  -- Mumbai
),
-- Employee 2
('EMP002', 
'jane.smith',
'Jane',
'Smith',
'jane.smith@example.com',
'9876543210',
2, -- Project Manager
1, -- Engineering
2  -- Delhi
),
-- Employee 3
('EMP003', 
'mike.wilson',
'Mike',
'Wilson',
'mike.wilson@example.com',
'8765432109',
3, -- HR Manager
2, -- Human Resources
3  -- Bangalore
),
-- Employee 4
('EMP004', 
'sarah.brown',
'Sarah',
'Brown',
'sarah.brown@example.com',
'7654321098',
4, -- Accountant
3, -- Accounts
4  -- Hyderabad
);

-- Create admin user for testing
INSERT INTO users (emp_id, username, email, password, role, status)
SELECT 
    e.emp_id,
    e.username,
    e.email,
    '$2a$10$6jM7G6HXcJGFjGKGI6aCm.sBDDEGJj9RXbS9YWWJwwJqYcK1DmK6W', -- hashed "password123"
    'admin',
    'active'
FROM employees e
WHERE e.emp_code = 'EMP001';
