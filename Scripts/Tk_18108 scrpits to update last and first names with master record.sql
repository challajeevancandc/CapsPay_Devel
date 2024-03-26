UPDATE em
SET em.Last_Name = emp.Last_Name,
    em.First_Name = emp.First_Name,
    em.Updated_By = 10347,
    em.Updated_On = GETDATE()
FROM CapsPay.Em_Employee em
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = em.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master emp
        ON emp.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND emp.Is_Deleted = 0
WHERE em.Is_Deleted = 0
      AND ISNULL(em.Last_Name, '') = ''
      AND ISNULL(em.First_Name, '') = ''
      AND em.Eor_Employee_Id IS NOT NULL;



UPDATE em
SET em.Eor_Employee_Id = ee.Eor_Employee_Id,
    em.Last_Name = emp.Last_Name,
    em.First_Name = emp.First_Name,
    em.Updated_By = 10347,
    em.Updated_On = GETDATE()
FROM CapsPay.Em_Employee em
    JOIN CapsPay.Eo_Eor_Employee_Master emp
        ON emp.SSN = em.Ssn
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND ee.Is_Deleted = 0
WHERE em.Is_Deleted = 0
      AND
      (
          ISNULL(em.Last_Name, '') = ''
          OR ISNULL(em.First_Name, '') = ''
      )
      AND em.Ssn IS NOT NULL
      AND em.Eor_Employee_Id IS NULL
      AND LEN(em.Ssn) = 9;


UPDATE em
SET em.Eor_Employee_Id = ee.Eor_Employee_Id,
    em.Last_Name = emp.Last_Name,
    em.First_Name = emp.First_Name,
    em.Updated_By = 10347,
    em.Updated_On = GETDATE()
FROM CapsPay.Em_Employee em
    JOIN CapsPay.Em_Project_Employee proemp
        ON proemp.Employee_Id = em.Employee_Id
           AND proemp.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Project_Employee_Id = proemp.Project_Employee_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = ps.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master emp
        ON emp.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND emp.Is_Deleted = 0
WHERE em.Is_Deleted = 0
      AND
      (
          ISNULL(em.Last_Name, '') = ''
          OR ISNULL(em.First_Name, '') = ''
      );