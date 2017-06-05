UPDATE dbo.project
SET title = REPLACE(title, CHAR(9), '');

UPDATE dbo.project
SET address_line_1 = REPLACE(address_line_1, CHAR(9), '');

UPDATE dbo.project
SET address_line_2 = REPLACE(address_line_2, CHAR(9), '');


UPDATE dbo.employee
SET address_line_1 = REPLACE(address_line_1, CHAR(9), '');

UPDATE dbo.employee
SET address_line_2 = REPLACE(address_line_2, CHAR(9), '');


UPDATE dbo.batch
SET description = REPLACE(description, CHAR(9), '');

UPDATE dbo.batch
SET tc_description = REPLACE(tc_description, CHAR(9), '');

UPDATE dbo.dealmemo
SET job_description = REPLACE(job_description, CHAR(10), ' ')

UPDATE dbo.batch
SET description = REPLACE(description, CHAR(10), ' ')

UPDATE dbo.batch
SET tc_description = REPLACE(tc_description, CHAR(10), ' ')
