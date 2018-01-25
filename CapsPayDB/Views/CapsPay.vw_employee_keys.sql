SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [CapsPay].[vw_employee_keys]
AS
  SELECT           emp_m.eor_employee_master_id AS Eor_Employee_Master_Id,
                   emp.eor_employee_id AS Eor_Employee_Id,
                   emp.eor_id AS Eor_Id,
                   emp.employee_type_id AS Employee_Type_Id,
                   cl_emp.employee_id AS Employee_Id,
                   proj_emp.project_employee_id AS Project_Employee_Id,
                   emp_m.ssn AS Eor_Ssn,
                   'xxx-xx-' + RIGHT(emp_m.ssn, 4) AS Eor_Ssn_Masked,
                   emp_m.last_name AS Eor_Last_Name,
                   emp_m.first_name AS Eor_First_Name,
                   emp_m.middle_initial AS Eor_Middle_Initial,
                   cl_emp.ssn AS Cl_Ssn,
                   'xxx-xx-' + RIGHT(cl_emp.ssn, 4) AS Cl_Ssn_Masked,
                   cl_emp.last_name AS Cl_Last_Name,
                   cl_emp.first_name AS Cl_First_Name,
                   cl_emp.am_employee_num AS Am_Employee_Num
  FROM             Capspay.Eo_Eor_Employee_Master emp_m
  INNER JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_master_id = emp_m.eor_employee_master_id
                                                  AND emp.is_deleted = 0
  RIGHT OUTER JOIN Capspay.Em_Employee cl_emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                 AND cl_emp.is_deleted = 0
  INNER JOIN       Capspay.Em_Project_Employee proj_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                           AND proj_emp.is_deleted = 0






GO
