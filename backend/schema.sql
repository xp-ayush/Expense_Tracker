-- 1. Create Database
CREATE DATABASE IF NOT EXISTS expense_tracker;

USE expense_tracker;


-- 3. Create tables
CREATE TABLE IF NOT EXISTS departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(255) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS designations (
    designation_id INT AUTO_INCREMENT PRIMARY KEY,
    designation_name VARCHAR(255) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    location_name VARCHAR(255) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_code VARCHAR(100) NOT NULL UNIQUE,
    username VARCHAR(100) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    last_name VARCHAR(100) NOT NULL,
    full_name VARCHAR(255),
    email VARCHAR(255) NOT NULL UNIQUE,
    mobile_number VARCHAR(20),
    designation_id INT,
    department_id INT,
    location_id INT,
    last_employment_date DATE,
    date_of_joining DATE,
    category ENUM('Staff','Worker'),
    gender ENUM('Male','Female'),
    birth_of_date DATE,
    first_reporting_manager_emp_code VARCHAR(100),
    second_reporting_manager_emp_code VARCHAR(100),
    profile_image_path VARCHAR(255), -- new field for profile image
    FOREIGN KEY (first_reporting_manager_emp_code) REFERENCES employees(emp_code) ON DELETE SET NULL,
    FOREIGN KEY (second_reporting_manager_emp_code) REFERENCES employees(emp_code) ON DELETE SET NULL,
    FOREIGN KEY (designation_id) REFERENCES designations(designation_id) ON DELETE SET NULL,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE SET NULL
) ENGINE=InnoDB;


CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT NOT NULL UNIQUE,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'hr', 'accounts', 'user', 'coordinator') NOT NULL,
    status ENUM('active', 'inactive') DEFAULT 'active',
    inactive_reason ENUM('terminated', 'reassigned', 'deceased') DEFAULT NULL,
    tab_permissions TEXT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS projects (
    project_id INT AUTO_INCREMENT PRIMARY KEY,
    project_code VARCHAR(100) NOT NULL UNIQUE,
    project_name VARCHAR(255) NOT NULL UNIQUE,
    site_location VARCHAR(255),
    site_incharge_emp_code VARCHAR(100),
    FOREIGN KEY (site_incharge_emp_code) REFERENCES employees(emp_code) ON DELETE SET NULL
) ENGINE=InnoDB;


CREATE TABLE IF NOT EXISTS expense_form (
    expense_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT NOT NULL,
    project_id INT NOT NULL,
    claim_amount DECIMAL(10, 2) DEFAULT 0,
    travel_receipt_path VARCHAR(255),
    status ENUM('pending', 'coordinator_approved', 'coordinator_rejected', 'hr_approved', 'hr_rejected', 'accounts_approved', 'accounts_rejected') DEFAULT 'pending',
    coordinator_comment TEXT,
    hr_comment TEXT,
    accounts_comment TEXT,
    coordinator_reviewed_by INT,
    hr_reviewed_by INT,
    accounts_reviewed_by INT,
    coordinator_reviewed_at TIMESTAMP NULL,
    hr_reviewed_at TIMESTAMP NULL,
    accounts_reviewed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE,
    FOREIGN KEY (project_id) REFERENCES projects(project_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS travel_data (
    travel_id INT AUTO_INCREMENT PRIMARY KEY,
    expense_id INT NOT NULL,
    emp_id INT NOT NULL,
    travel_date DATE NOT NULL,
    from_location VARCHAR(255) NOT NULL,
    to_location VARCHAR(255) NOT NULL,
    mode_of_transport VARCHAR(100) NOT NULL,
    fare_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (expense_id) REFERENCES expense_form(expense_id) ON DELETE CASCADE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS coordinator_departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    coordinator_emp_id INT NOT NULL,
    department_id INT NOT NULL,
    FOREIGN KEY (coordinator_emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE CASCADE,
    UNIQUE KEY unique_coordinator_department (coordinator_emp_id, department_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_activation_tokens (
    id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT NOT NULL,
    token VARCHAR(255) NOT NULL,
    expires_at DATETIME NOT NULL,
    used BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS journey_allowance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    expense_id INT NOT NULL,
    emp_id INT NOT NULL,
    from_date DATE NOT NULL,
    to_date DATE NOT NULL,
    scope ENUM('Fixed Allowance', 'Full Day DA', 'Half Day DA') NOT NULL,
    no_of_days INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (expense_id) REFERENCES expense_form(expense_id) ON DELETE CASCADE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS return_allowance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    expense_id INT NOT NULL,
    emp_id INT NOT NULL,
    from_date DATE NOT NULL,
    to_date DATE NOT NULL,
    scope ENUM('Fixed Allowance', 'Full Day DA', 'Half Day DA') NOT NULL,
    no_of_days INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (expense_id) REFERENCES expense_form(expense_id) ON DELETE CASCADE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stay_allowance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    expense_id INT NOT NULL,
    emp_id INT NOT NULL,
    from_date DATE NOT NULL,
    to_date DATE NOT NULL,
    scope ENUM('Fixed Allowance', 'Full Day DA', 'Half Day DA') NOT NULL,
    no_of_days INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (expense_id) REFERENCES expense_form(expense_id) ON DELETE CASCADE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS expense_projects (
    expense_project_id INT AUTO_INCREMENT PRIMARY KEY,
    expense_id INT NOT NULL,
    project_id INT NOT NULL,
    site_location VARCHAR(255),
    site_incharge_emp_code VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (expense_id) REFERENCES expense_form(expense_id) ON DELETE CASCADE,
    FOREIGN KEY (project_id) REFERENCES projects(project_id) ON DELETE CASCADE,
    FOREIGN KEY (site_incharge_emp_code) REFERENCES employees(emp_code) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Add indexes for reporting (optional, improves performance)
ALTER TABLE journey_allowance ADD INDEX idx_scope (scope), ADD INDEX idx_expense_id (expense_id);
ALTER TABLE return_allowance ADD INDEX idx_scope (scope), ADD INDEX idx_expense_id (expense_id);
ALTER TABLE stay_allowance ADD INDEX idx_scope (scope), ADD INDEX idx_expense_id (expense_id);

-- Insert sample data
INSERT INTO departments (department_name) VALUES 
('Human Resources'),
('IT'),
('Engineering'),
('Project'),
('Accounts'),
('Operations');

INSERT INTO designations (designation_name) VALUES 
('GET'),
('Associate'),
('OFFICER'),
('Team Leader'),
('Head'),
('Management');

INSERT INTO locations (location_name) VALUES 
('Baddi'),
('Delhi'),
('Bangalore'),
('Mohali'),
('Chennai'),
('Pune');

-- Insert initial HR admin

 $2b$10$blEseyNCAc77FY2x2xAMHOkYV7Fmjupe04ANj8t4nGRp4bSnRV.sG.
 
 
 select  * from users
 



  select  * from employees  
 
 
 
  select  * from users
 select  * from  reporting_managers
 

 
  select  * from employees  
   select  * from  expense_form
 
 
  select  * from employees  
   select  * from  expense_form
 
 
 

INSERT INTO employees (emp_code, username, first_name, last_name, email, mobile_number, designation_id, department_id, location_id, last_employment_date)
VALUES
('EMP001', 'johndoe', 'John', 'Doe', 'johndoe@example.com', '123-456-7890', 1, 1, 1, NULL),
('EMP002', 'janedoe', 'Jane', 'Doe', 'janedoe@example.com', '987-654-3210', 2, 2, 2, NULL),
('EMP003', 'alicew', 'Alice', 'Williams', 'alicew@example.com', '555-555-5555', 1, 3, 3, NULL),
('EMP004', 'bobm', 'Bob', 'Martin', 'bobm@example.com', '333-444-5555', 2, 1, 3, NULL),
('EMP005', 'sarahp', 'Sarah', 'Parker', 'sarahp@example.com', '666-777-8888', 1, 2, 3, NULL);
 INSERT INTO users (emp_id, username, email, password, role, status)
VALUES
(1, 'johndoe', 'johndoe@example.com', '$2b$10$blEseyNCAc77FY2x2xAMHOkYV7Fmjupe04ANj8t4nGRp4bSnRV.sG', 'admin', 'active'),
(2, 'janedoe', 'janedoe@example.com', '$2b$10$blEseyNCAc77FY2x2xAMHOkYV7Fmjupe04ANj8t4nGRp4bSnRV.sG', 'hr', 'active'),
(3, 'alicew', 'alicew@example.com', '$2b$10$blEseyNCAc77FY2x2xAMHOkYV7Fmjupe04ANj8t4nGRp4bSnRV.sG', 'accounts', 'active'),
(4, 'bobm', 'bobm@example.com', '$2b$10$blEseyNCAc77FY2x2xAMHOkYV7Fmjupe04ANj8t4nGRp4bSnRV.sG', 'user', 'active'),
(5, 'sarahp', 'sarahp@example.com', '$2b$10$blEseyNCAc77FY2x2xAMHOkYV7Fmjupe04ANj8t4nGRp4bSnRV.sG', 'coordinator', 'active');

-- Example: Assign Sarah (emp_id 5) as coordinator for departments 2 and 4
INSERT INTO coordinator_departments (coordinator_emp_id, department_id) VALUES (5, 2), (5, 4);

-- Sample insert values for user_activation_tokens
INSERT INTO user_activation_tokens (emp_id, token, expires_at, used) VALUES
(1, 'sampletokenSedl@2024567890abcdef', '2025-07-31 12:00:00', FALSE),
(2, 'sampletokenabcdefSedl@2024567890', '2025-07-31 12:00:00', TRUE);

ALTER TABLE expense_form
  DROP COLUMN site_name,
  DROP COLUMN site_incharge_name;

ALTER TABLE expense_form
  DROP COLUMN IF EXISTS food_scope,
  DROP COLUMN IF EXISTS period_of_stay_from,
  DROP COLUMN IF EXISTS period_of_stay_to,
  DROP COLUMN IF EXISTS date_of_journey_going_from,
  DROP COLUMN IF EXISTS date_of_journey_going_to,
  DROP COLUMN IF EXISTS date_of_return_journey_from,
  DROP COLUMN IF EXISTS date_of_return_journey_to;

-- Remove hotel and food columns from expense_form if they exist
ALTER TABLE expense_form
  DROP COLUMN IF EXISTS hotel_bill,
  DROP COLUMN IF EXISTS food_bill,
  DROP COLUMN IF EXISTS hotel_receipt_path,
  DROP COLUMN IF EXISTS food_receipt_path;

-- Get all projects with new fields
SELECT project_id, project_code, project_name, site_location, site_incharge_emp_code FROM projects;
