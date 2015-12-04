USE caps_pay_payroll_Dev_Redesign
GO

CREATE TABLE Cl_Department
(Cl_Department_Id SMALLINT IDENTITY PRIMARY KEY,
 Am_Dept VARCHAR(15) NOT NULL,
 Is_Deleted BIT,
 Created_By INT,
 Updated_By INT,
 Created_On DATETIME,
 Updated_On DATETIME)

INSERT INTO dbo.Cl_Department
SELECT DISTINCT
     a.Am_Dept , -- Am_Dept - varchar(15)
           0 , -- Is_Deleted - bit
           214 , -- Created_By - int
           214 , -- Updated_By - int
           GETDATE() , -- Created_On - datetime
           GETDATE()  -- Updated_On - datetime
FROM (
SELECT DISTINCT Am_Dept FROM dbo.cl_client WHERE am_dept IS NOT NULL AND am_dept <> ''
UNION
SELECT DISTINCT Am_Dept FROM dbo.cl_project WHERE am_dept IS NOT NULL AND am_dept <> ''
UNION
SELECT DISTINCT Am_Dept FROM dbo.em_project_employee WHERE am_dept IS NOT NULL AND am_dept <> '') AS a


ALTER TABLE dbo.cl_client ADD cl_department_id SMALLINT
ALTER TABLE dbo.cl_project ADD cl_department_id SMALLINT
ALTER TABLE dbo.em_project_employee ADD cl_department_id SMALLINT


UPDATE dbo.cl_client
SET cl_department_id = d.Cl_Department_Id
FROM dbo.cl_client cl JOIN dbo.Cl_Department d ON cl.am_dept = d.Am_Dept
UPDATE dbo.cl_project
SET cl_department_id = d.Cl_Department_Id
FROM dbo.cl_project cl JOIN dbo.Cl_Department d ON cl.am_dept = d.Am_Dept
UPDATE dbo.em_project_employee
SET cl_department_id = d.Cl_Department_Id
FROM dbo.em_project_employee cl JOIN dbo.Cl_Department d ON cl.am_dept = d.Am_Dept


--ALTER TABLE dbo.cl_client DROP COLUMN am_dept
--ALTER TABLE dbo.cl_project DROP COLUMN am_dept
--ALTER TABLE dbo.em_project_employee DROP COLUMN am_dept