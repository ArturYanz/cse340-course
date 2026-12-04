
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

-- Insert data: Organizations
INSERT INTO organization (name, description, contact_email, logo_filename)
VALUES
('BrightFuture Builders', 'A nonprofit focused on improving community infrastructure through sustainable construction projects.', 'info@brightfuturebuilders.org', 'brightfuture-logo.png'),
('GreenHarvest Growers', 'An urban farming collective promoting food sustainability and education in local neighborhoods.', 'contact@greenharvest.org', 'greenharvest-logo.png'),
('UnityServe Volunteers', 'A volunteer coordination group supporting local charities and service initiatives.', 'hello@unityserve.org', 'unityserve-logo.png');


 -- SELECT * FROM organization;
 
 -- SELECT * FROM projects;



-- Project Table

CREATE TABLE projects (
	project_id SERIAL PRIMARY KEY,
	organization_id INTEGER NOT NULL REFERENCES organization(organization_id),
	title VARCHAR(150) NOT NULL,
	description TEXT NOT NULL,
	location VARCHAR(100) NOT NULL,
	date DATE NOT NULL
);



INSERT INTO projects(organization_id, title, description, location, date)
VALUES

-- BrightFuture Builders (ID: 1)
(1,
'Community Park Renovation',
'A project focused on renovating a public park.',
'Santiago',
'2026-12-15'),

(1,
'School Playground Restoration',
'Restoring a school playground to provide children with a safe place for recreation.',
'Buin',
'2026-12-30'),

(1,
'Community Center Construction',
'Building a community center to support local activities and neighborhood gatherings.',
'Maipu',
'2027-01-10'),

(1,
'Public Library Improvement',
'Improving a public library by renovating its facilities and creating better reading spaces.',
'Rancagua',
'2027-01-18'),

(1,
'Sustainable Housing Project',
'Supporting the construction of affordable and environmentally friendly housing.',
'Puente Alto',
'2027-02-05'),

-- GreenHarvest Growers (ID: 2)
(2,
'Urban Community Garden',
'Creating a shared urban garden where residents can grow fresh vegetables and fruits.',
'Valparaiso',
'2026-12-12'),

(2,
'School Gardening Program',
'Teaching students how to grow plants and understand sustainable food production.',
'Buin',
'2026-12-22'),

(2,
'Organic Food Workshop',
'Organizing workshops to educate families about organic food and healthy eating habits.',
'Santiago',
'2027-01-08'),

(2,
'Neighborhood Tree Planting',
'Planting trees in residential areas to improve green spaces and environmental health.',
'Temuco',
'2027-01-25'),

(2,
'Sustainable Farming Education',
'Providing educational activities about sustainable farming and responsible agriculture.',
'Concepcion',
'2027-02-12'),

-- UnityServe Volunteers (ID: 3)
(3,
'Food Donation Campaign',
'Collecting and distributing food donations to families experiencing financial difficulties.',
'Santiago',
'2026-12-18'),

(3,
'Elderly Assistance Program',
'Organizing volunteers to assist elderly residents with daily activities and companionship.',
'San Fernando',
'2027-01-05'),

(3,
'Community Clothing Drive',
'Collecting clothes and distributing them to individuals and families in need.',
'Vina del Mar',
'2027-01-15'),

(3,
'Children Charity Event',
'Hosting a charity event to provide recreational activities and support for children.',
'Talcahuano',
'2027-02-02'),

(3,
'Homeless Support Initiative',
'Providing essential supplies and assistance to people experiencing homelessness.',
'La Florida',
'2027-02-20');

-- SELECT * FROM projects;

-- SELECT
--     p.project_id,
--     p.title,
--     o.name AS organization_name,
--     p.location,
--     p.date
-- FROM projects p
-- JOIN organization o
-- ON p.organization_id = o.organization_id;


CREATE TABLE categories (
category_id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE project_categories (
project_id INTEGER NOT NULL
	REFERENCES projects(project_id) ON DELETE CASCADE,
category_id INTEGER NOT NULL
	REFERENCES categories(category_id) ON DELETE CASCADE,

PRIMARY KEY (project_id, category_id)
	
	
);


INSERT INTO categories(name)
VALUES 
('Environmental'),
('Educational'),
('Community Service'),
('Health and Wellness');

INSERT INTO project_categories (project_id, category_id)
SELECT p.project_id, c.category_id
FROM projects p
JOIN categories c ON
    (p.title = 'Community Park Renovation'
        AND c.name IN ('Environmental', 'Community Service'))
    OR
    (p.title = 'School Playground Restoration'
        AND c.name = 'Community Service')
    OR
    (p.title = 'Community Center Construction'
        AND c.name = 'Community Service')
    OR
    (p.title = 'Public Library Improvement'
        AND c.name IN ('Educational', 'Community Service'))
    OR
    (p.title = 'Sustainable Housing Project'
        AND c.name IN ('Community Service', 'Health and Wellness'))
    OR
    (p.title = 'Urban Community Garden'
        AND c.name IN ('Environmental', 'Educational'))
    OR
    (p.title = 'School Gardening Program'
        AND c.name IN ('Environmental', 'Educational'))
    OR
    (p.title = 'Organic Food Workshop'
        AND c.name IN ('Educational', 'Health and Wellness'))
    OR
    (p.title = 'Neighborhood Tree Planting'
        AND c.name IN ('Environmental', 'Community Service'))
    OR
    (p.title = 'Sustainable Farming Education'
        AND c.name IN ('Environmental', 'Educational'))
    OR
    (p.title = 'Food Donation Campaign'
        AND c.name IN ('Community Service', 'Health and Wellness'))
    OR
    (p.title = 'Elderly Assistance Program'
        AND c.name IN ('Community Service', 'Health and Wellness'))
    OR
    (p.title = 'Community Clothing Drive'
        AND c.name = 'Community Service')
    OR
    (p.title = 'Children Charity Event'
        AND c.name IN ('Community Service', 'Health and Wellness'))
    OR
    (p.title = 'Homeless Support Initiative'
        AND c.name IN ('Community Service', 'Health and Wellness'));



-- SELECT
--     p.title AS project,
--     c.name AS category
-- FROM project_categories pc
-- JOIN projects p
--     ON pc.project_id = p.project_id
-- JOIN categories c
--     ON pc.category_id = c.category_id
-- ORDER BY p.project_id, c.category_id;

ALTER TABLE categories
ADD COLUMN image_filename VARCHAR(255);


UPDATE categories
SET image_filename = 'icono_hoja.png'
WHERE name = 'Environmental';

UPDATE categories
SET image_filename = 'icono_educacion.png'
WHERE name = 'Educational';

UPDATE categories
SET image_filename = 'icono_comunidad.png'
WHERE name = 'Community Service';

UPDATE categories
SET image_filename = 'icono_salud.png'
WHERE name = 'Health and Wellness';


-- SELECT * FROM categories;

-----------------------
-- ROLES AND USERS ! --
-----------------------


CREATE TABLE roles (
	role_id SERIAL PRIMARY KEY,
	role_name VARCHAR(50) UNIQUE NOT NULL,
	role_description TEXT
);




INSERT INTO roles (role_name, role_description)
VALUES
	('user', 'Standard user with basic access'),
	('admin', 'Administrator with full system access');

-- SELECT * FROM roles;


CREATE TABLE users (
user_id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) UNIQUE NOT NULL,
password_hash  VARCHAR(255) NOT NULL,
role_id INTEGER REFERENCES roles(role_id),
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- SELECT
--     tc.constraint_name,
--     kcu.column_name,
--     ccu.table_name AS foreign_table,
--     ccu.column_name AS foreign_column
-- FROM information_schema.table_constraints AS tc
-- JOIN information_schema.key_column_usage AS kcu
--     ON tc.constraint_name = kcu.constraint_name
-- JOIN information_schema.constraint_column_usage AS ccu
--     ON ccu.constraint_name = tc.constraint_name
-- WHERE tc.table_name = 'users'
-- AND tc.constraint_type = 'FOREIGN KEY';


INSERT INTO users (name, email, password_hash, role_id)
VALUES ('testuser', 'test@example.com', 'placeholder_hash', 1);

SELECT 
	u.user_id,
	u.name,
	u.email,
	r.role_name,
	r.role_description
FROM users u
JOIN roles r ON u.role_id = r.role_id;

DELETE FROM users
WHERE email = 'test@example.com';

-- SELECT *  FROM roles;

-- SELECT *
-- FROM users;

UPDATE users
SET role_id = (
	SELECT role_id
	FROM roles
	WHERE role_name = 'admin'
)
WHERE email = 'admin@example.com';

-- SELECT
--     users.user_id,
--     users.email,
--     roles.role_name
-- FROM users
-- JOIN roles ON users.role_id = roles.role_id;

----------------------
-- Volunteers Table --
 -- -- -- -- -- -- --

CREATE TABLE project_volunteers (
	user_id INTEGER NOT NULL
		REFERENCES users(user_id) ON DELETE CASCADE,

	project_id INTEGER NOT NULL 
		REFERENCES projects(project_id) ON DELETE CASCADE,

	PRIMARY KEY (user_id, project_id)
);

UPDATE users
SET password_hash = '$2b$10$PI6InOVBTly.rYCgxLAPWeuwvSMVN4HA.0jSlwFALywQtSTTn4Np2'
WHERE email = 'admin@example.com';

