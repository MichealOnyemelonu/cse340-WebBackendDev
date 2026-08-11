-- wk 1
-- ========================================
-- Organization Table
-- ========================================

CREATE TABLE organization (
	organization_id SERIAL PRIMARY KEY,
	name VARCHAR(150) NOT NULL,
	description TEXT NOT NULL,
	contact_email VARCHAR(255) NOT NULL,
	logo_filename VARCHAR(255) NOT NULL
);

SELECT * FROM organization;

-- ========================================
-- Insert sample data: Organizations
-- ========================================
INSERT INTO organization (name, description, contact_email, logo_filename)
VALUES
('BrightFuture Builders', 'A nonprofit focused on improving community infrastructure through sustainable construction projects.', 'info@brightfuturebuilders.org', 'brightfuture-logo.png'),
('GreenHarvest Growers', 'An urban farming collective promoting food sustainability and education in local neighborhoods.', 'contact@greenharvest.org', 'greenharvest-logo.png'),
('UnityServe Volunteers', 'A volunteer coordination group supporting local charities and service initiatives.', 'hello@unityserve.org', 'unityserve-logo.png');

SELECT * FROM organization;

-- == wk1 team activity
-- ==============================
-- Creating a service project table
-- ==============================

CREATE TABLE service_project (
    project_id INT PRIMARY KEY,
    organization_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    location VARCHAR(255),
    project_date DATE,

	FOREIGN KEY (organization_id)
		REFERENCES organization(organization_id)
        
);



INSERT INTO service_project
(project_id, organization_id, title, description, location, project_date)
VALUES
-- Organization 1
(1, 1, 'Community Clean-Up', 'Neighborhood waste collection and recycling initiative', 'New York', '2025-01-15'),
(2, 1, 'Food Bank Support', 'Distribution of food packages to low-income families', 'Chicago', '2025-02-10'),
(3, 1, 'Tree Planting Drive', 'Planting trees in public parks and schools', 'Seattle', '2025-03-22'),
(4, 1, 'School Renovation', 'Refurbishment of classrooms and facilities', 'Boston', '2025-04-05'),
(5, 1, 'Health Awareness Campaign', 'Community outreach on preventive healthcare', 'Atlanta', '2025-05-18'),

-- Organization 2
(6, 2, 'Youth Mentorship Program', 'Career and academic mentoring for students', 'Los Angeles', '2025-01-20'),
(7, 2, 'Digital Literacy Workshop', 'Basic computer training for seniors', 'San Francisco', '2025-02-14'),
(8, 2, 'Homeless Shelter Assistance', 'Providing resources and volunteer support', 'Denver', '2025-03-12'),
(9, 2, 'Blood Donation Drive', 'Organized blood donation event', 'Houston', '2025-04-08'),
(10, 2, 'Beach Restoration Project', 'Coastal cleanup and preservation activities', 'Miami', '2025-05-25'),

-- Organization 3
(11, 3, 'Community Garden Initiative', 'Development of shared urban gardens', 'Portland', '2025-01-28'),
(12, 3, 'Literacy Outreach Program', 'Reading and writing support for children', 'Philadelphia', '2025-02-19'),
(13, 3, 'Senior Care Visits', 'Volunteer visits and assistance for elderly residents', 'Detroit', '2025-03-30'),
(14, 3, 'Sports for All', 'Free sports activities for underserved youth', 'Dallas', '2025-04-17'),
(15, 3, 'Water Conservation Campaign', 'Awareness campaign promoting water-saving practices', 'Phoenix', '2025-06-02');

SELECt * FROM service_project;

CREATE TABLE category (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

SELECt * FROM category;

CREATE TABLE project_category (
    project_id INT NOT NULL,
    category_id INT NOT NULL,

    PRIMARY KEY (project_id, category_id),

    FOREIGN KEY (project_id)
        REFERENCES service_project(project_id),

    FOREIGN KEY (category_id)
        REFERENCES category(category_id)
);
SELECt * FROM project_category;

INSERT INTO category (category_id, category_name)
VALUES
(1, 'Environment'),
(2, 'Education'),
(3, 'Community Service')
(4, 'Health and Wellness');

SELECT project_id, title, project_date FROM service_project ORDER BY project_date;
-- ======================================
-- Update my seed data so at least 5 rows have dates in the future relative to the system
-- ======================================
UPDATE service_project SET project_date = '2026-08-05' WHERE project_id = 1;
UPDATE service_project SET project_date = '2026-08-12' WHERE project_id = 6;
UPDATE service_project SET project_date = '2026-08-20' WHERE project_id = 11;
UPDATE service_project SET project_date = '2026-09-01' WHERE project_id = 2;
UPDATE service_project SET project_date = '2026-09-10' WHERE project_id = 7;

ALTER TABLE service_project
ALTER COLUMN project_id ADD GENERATED ALWAYS AS IDENTITY;

INSERT INTO service_project (title, description, location, project_date, organization_id)
VALUES ('Test', 'Test', 'Test', '2026-08-08', 1)
RETURNING project_id;

SELECT pg_get_serial_sequence('service_project', 'project_id');



SELECT setval(
  'service_project_project_id_seq',
  (SELECT MAX(project_id) FROM service_project)
);

SELECT setval(
  'service_project_project_id_seq',
  (SELECT MAX(project_id) FROM service_project) + 1,
  false
);

SELECT pg_get_serial_sequence('service_project', 'project_id');

SELECT setval(
  'service_project_project_id_seq',
  (SELECT MAX(project_id) FROM service_project) + 1,
  false
);

-- ======================
-- I fixed the database so that the category_id column 
-- automatically generates a new unique number for each new 
-- category instead of being null. I also reset the sequence 
-- so it continues from the correct next value, preventing 
-- duplicate key errors. Now when I submit the form, the 
-- database correctly assigns IDs and inserts the category without crashing.
ALTER TABLE category
ALTER COLUMN category_id ADD GENERATED ALWAYS AS IDENTITY;

SELECT setval(
  'category_category_id_seq',
  (SELECT MAX(category_id) FROM category) + 1,  
  false
 );

SELECT MAX(category_id) FROM category;

SELECT nextval('category_category_id_seq');
-- =================

-- =================
-- Week 5 activities

CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    role_description TEXT
);

INSERT INTO roles (role_name, role_description) VALUES 
    ('user', 'Standard user with basic access'),
    ('admin', 'Administrator with full system access');

-- Verify the data was inserted
SELECT * FROM roles;

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role_id INTEGER REFERENCES roles(role_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert a test user
INSERT INTO users (name, email, password_hash, role_id) 
VALUES ('testuser', 'test@example.com', 'placeholder_hash', 1);

-- Join users and roles to see complete information
SELECT u.user_id, u.name, u.email, r.role_name, r.role_description
FROM users u
JOIN roles r ON u.role_id = r.role_id;

-- Delete the test user
DELETE FROM users WHERE email = 'test@example.com';

-- View all users and roles
SELECT * FROM users;
SELECT * FROM roles;

-- Update the dedicated admin testing account to have admin role
UPDATE users SET role_id = (SELECT role_id FROM roles WHERE role_name = 'admin') WHERE email = 'admin@example.com';

-- Verify the update by listing all users and their roles
SELECT users.user_id, users.email, roles.role_name FROM users JOIN roles ON users.role_id = roles.role_id;


-- verifying admin is created in the database table
-- ===============================
SELECT
    u.user_id,
    u.name,
    u.email,
    r.role_name
FROM users u
JOIN roles r
    ON u.role_id = r.role_id;

UPDATE users
SET role_id =
(
  SELECT role_id
  FROM roles
  WHERE role_name = 'admin'
)
WHERE email = 'admin@example.com';


-- Run that query and then verify:


SELECT
    u.email,
    r.role_name
FROM users u
JOIN roles r
    ON u.role_id = r.role_id
WHERE u.email = 'admin@example.com';



CREATE TABLE project_volunteer (
    user_id INTEGER NOT NULL,
    project_id INTEGER NOT NULL,

    PRIMARY KEY (user_id, project_id),

    FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    FOREIGN KEY (project_id)
        REFERENCES service_project(project_id)
        ON DELETE CASCADE
);


