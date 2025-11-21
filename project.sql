USE jobs;

-- ======
DROP TABLE IF EXISTS job_skill;
DROP TABLE IF EXISTS job;
DROP TABLE IF EXISTS skill;
DROP TABLE IF EXISTS education;
DROP TABLE IF EXISTS company;
DROP TABLE IF EXISTS industries;
-- ======

CREATE TABLE industries (
  industry_id INT AUTO_INCREMENT PRIMARY KEY,
  industry_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE company (
  company_id INT AUTO_INCREMENT PRIMARY KEY,
  company_name VARCHAR(100),
  company_location VARCHAR(50),
  company_size VARCHAR(1),
  industry_id INT,
  FOREIGN KEY (industry_id) REFERENCES industries(industry_id)
);

CREATE TABLE skill (
  skill_id INT AUTO_INCREMENT PRIMARY KEY,
  skill_name VARCHAR(100) UNIQUE
);

CREATE TABLE education (
  education_id INT AUTO_INCREMENT PRIMARY KEY,
  education_requirement VARCHAR(100) UNIQUE
);

CREATE TABLE job (
  job_id INT PRIMARY KEY,
  job_title VARCHAR(50),
  salary INT,
  salary_currency VARCHAR(10),
  experience_level VARCHAR(5),
  industry_id INT,
  posting_date DATE,
  application_date DATE,
  application_deadline DATETIME,
  job_description VARCHAR(50),
  benefits_score FLOAT(5),
  years_experience INT,
  remote_ratio INT,
  company_location VARCHAR(50),
  company_id INT,
  education_id INT,
  FOREIGN KEY (industry_id) REFERENCES industries(industry_id),
  FOREIGN KEY (company_id) REFERENCES company(company_id),
  FOREIGN KEY (education_id) REFERENCES education(education_id)
);

CREATE TABLE job_skill (
  skill_id INT,
  job_id INT,
  FOREIGN KEY (job_id) REFERENCES job(job_id),
  FOREIGN KEY (skill_id) REFERENCES skill(skill_id)
);
-- ======

INSERT INTO industries (industry_name)
SELECT DISTINCT industry
FROM ai_job_dataset
WHERE industry IS NOT NULL;

INSERT INTO company (company_name, company_location, company_size, industry_id)
SELECT DISTINCT 
    a.company_name,
    a.company_location,
    a.company_size,
    i.industry_id
FROM ai_job_dataset a
LEFT JOIN industries i ON a.industry = i.industry_name
WHERE a.company_name IS NOT NULL;
-- ======

SELECT @sql := (
  SELECT GROUP_CONCAT(CONCAT('ALTER TABLE ai_job_dataset DROP COLUMN ', COLUMN_NAME, ';') SEPARATOR ' ')
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA = 'jobs'
  AND TABLE_NAME = 'ai_job_dataset'
  AND COLUMN_NAME IN ('company_id','industry_id','education_id')
);

SELECT @sql;
-- Si el resultado es NULL, no hay columnas que eliminar.
-- Si muestra sentencias ALTER TABLE, cópialas y ejecútalas manualmente.
-- -------

ALTER TABLE ai_job_dataset
ADD COLUMN company_id INT,
ADD COLUMN industry_id INT,
ADD COLUMN education_id INT;
-- -------

ALTER TABLE ai_job_dataset ADD INDEX idx_company_name (company_name(100));
ALTER TABLE ai_job_dataset ADD INDEX idx_industry (industry(100));
ALTER TABLE ai_job_dataset ADD INDEX idx_education_required (education_required(100));

ALTER TABLE company ADD INDEX idx_company_name (company_name(100));
ALTER TABLE industries ADD INDEX idx_industry_name (industry_name(100));
ALTER TABLE education ADD INDEX idx_education_requirement (education_requirement(100));
-- -------

UPDATE ai_job_dataset a
JOIN company c ON a.company_name = c.company_name
SET a.company_id = c.company_id;

UPDATE ai_job_dataset a
LEFT JOIN industries i ON a.industry = i.industry_name
SET a.industry_id = i.industry_id;

UPDATE ai_job_dataset a
JOIN education e ON a.education_required = e.education_requirement
SET a.education_id = e.education_id;
-- ======

INSERT INTO job (
  job_id,
  job_title,
  salary,
  salary_currency,
  experience_level,
  industry_id,
  posting_date,
  application_date,
  application_deadline,
  job_description,
  benefits_score,
  years_experience,
  remote_ratio,
  company_location,
  company_id,
  education_id
)
SELECT
  job_id,
  job_title,
  salary_usd,
  salary_currency,
  experience_level,
  industry_id,
  posting_date,
  NULL,
  application_deadline,
  job_description_length,
  benefits_score,
  years_experience,
  remote_ratio,
  company_location,
  company_id,
  education_id
FROM ai_job_dataset
WHERE company_id IS NOT NULL 
  AND industry_id IS NOT NULL 
  AND education_id IS NOT NULL;
-- ======

SELECT * FROM job LIMIT 10;
