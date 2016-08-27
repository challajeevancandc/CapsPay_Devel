SELECT     -- emaster.Eor_Employee_Master_Id, eo.Eor_Employee_Id, eo.Eor_Id, eo.Employee_Type_Id, em.Employee_Id, em.*
em.employee_id
INTO #zz_client_employees
-- DISTINCT em.Employee_Id
FROM       Capspay.Em_Employee em
INNER JOIN Capspay.Eo_Eor_Employee_Master emaster ON em.first_name = emaster.first_name
                                                     AND em.last_name = emaster.last_name
                                                     AND emaster.ssn = em.ssn
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_master_id = emaster.eor_employee_master_id
                                         AND eo.status = 'A'
                                         AND ((eo.employee_type_id = 2
                                               AND EM.is_corp_ind = 1)
                                               OR (eo.employee_type_id != 2
                                                   AND em.is_corp_ind = 0))
INNER JOIN Capspay.Cl_Client cl ON cl.client_id = em.client_id
                                   AND cl.eor_id = eo.eor_id
WHERE      em.is_deleted = 0
           AND (em.eor_employee_id IS NULL
                 OR em.eor_employee_id = 0)
           AND emaster.is_deleted = 0
           AND eo.is_deleted = 0
           -- AND em.employee_id = 958811
-- AND emaster.ssn =  '059569702'
-- AND em.Is_Corp_Ind = 1
GROUP      BY
  em.employee_id
HAVING
  COUNT(em.employee_id) = 1
-- 144781
-- 144762


-- SELECT  -- emaster.Eor_Employee_Master_Id, eo.Eor_Employee_Id, eo.Eor_Id, eo.Employee_Type_Id, em.Employee_Id, em.*
UPDATE CapsPay.Em_Employee
SET Eor_Employee_Id = eo.Eor_Employee_Id
FROM       Capspay.Em_Employee em
INNER JOIN #zz_client_employees t1 ON t1.Employee_Id = em.Employee_Id
INNER JOIN Capspay.Eo_Eor_Employee_Master emaster ON em.first_name = emaster.first_name
                                                     AND em.last_name = emaster.last_name
                                                     AND emaster.ssn = em.ssn
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_master_id = emaster.eor_employee_master_id
                                         AND eo.status = 'A'
                                         AND ((eo.employee_type_id = 2
                                               AND EM.is_corp_ind = 1)
                                               OR (eo.employee_type_id != 2
                                                   AND em.is_corp_ind = 0))
INNER JOIN Capspay.Cl_Client cl ON cl.client_id = em.client_id
                                   AND cl.eor_id = eo.eor_id
WHERE      em.is_deleted = 0
           AND (em.eor_employee_id IS NULL
                 OR em.eor_employee_id = 0)
           AND emaster.is_deleted = 0
           AND eo.is_deleted = 0
		   
		   
UPDATE CapsPay.Tc_Timecard_Header
SET Eor_Employee_Id = em.Eor_Employee_Id
FROM CapsPay.Tc_Timecard_Header tch
INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = tch.Project_Employee_Id
INNER JOIN CapsPay.Em_Employee em ON em.Employee_Id = epe.Employee_Id
INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
WHERE tch.Is_Deleted = 0 AND pb.Is_Deleted = 0 AND pb.Batch_Status = 'Open' AND tch.Eor_Employee_Id IS NULL 
AND epe.Is_Deleted = 0 AND em.Is_Deleted = 0
AND (em.Eor_Employee_Id IS NOT NULL OR em.Eor_Employee_Id  != 0)		   