DROP VIEW [CapsPay].[vw_employee_keys]

Go

CREATE VIEW [CapsPay].[vw_employee_keys]
AS
  SELECT     emp_m.eor_employee_master_id,
             emp.eor_employee_id,
             cl_emp.employee_id,
             proj_emp.project_employee_id,
             emp_m.ssn AS eor_SSN,
             emp_m.last_name AS eor_Last_Name,
             emp_m.first_name AS eor_First_Name,
             cl_emp.ssn AS cl_ssn,
             cl_emp.last_name AS cl_last_name,
             cl_emp.first_name AS cl_first_name
  FROM       Capspay.Eo_Eor_Employee_Master emp_m
  INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_master_id = emp_m.eor_employee_master_id
                                            AND emp.is_deleted = 0
  INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                           AND cl_emp.is_deleted = 0
  INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                     AND proj_emp.is_deleted = 0

Go 
