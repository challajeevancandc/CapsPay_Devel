DROP TABLE IF EXISTS #empdedsetup;
SELECT  DISTINCT
        SSN,
        CASE
            WHEN emp.Eor_Id = 1
                THEN
                'CAPS'
            ELSE
                'PAI'
        END                AS EOR,
        RIGHT(empm.SSN, 4) AS last4ssn,
        empded.Eor_Employee_Deduction_Id,
        empm.First_Name,
        empm.Last_Name,
        emp.Eor_Employee_Id,
        emp.Employee_Type_Id,
        dedtype.Deduction_Type_Id,
        dedtype.Description,
        dedtype.Short_Description,
        CASE
            WHEN empded.Is_Active = 1
                THEN
                'Active'
            ELSE
                'Inactive'
        END                AS employeeDeductionStatus
INTO    #empdedsetup
FROM
        CapsPay.Pr_Deduction_Type         dedtype
    JOIN
        CapsPay.Eo_Eor_Employee_Deduction empded
            ON empded.Deduction_Type_Id = dedtype.Deduction_Type_Id
               AND empded.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee           emp
            ON emp.Eor_Employee_Id = empded.Eor_Employee_Id
               AND emp.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master    empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
WHERE
        dedtype.Is_Deleted = 0
        AND dedtype.Short_Description LIKE '%catch%'
        AND dedtype.Deduction_Type_Id != 853
ORDER BY
        EOR,
        last4ssn,
        empm.Last_Name,
        empm.First_Name;

/*
SELECT
*
FROM
#empdedsetup;
*/

UPDATE
        empded
SET
        empded.Is_Active = 0,
        empded.Updated_On = GETDATE(),
        empded.Updated_By = 53042
--SELECT empded.* 
FROM
        CapsPay.Eo_Eor_Employee_Deduction empded
    JOIN
        #empdedsetup                      t
            ON t.Eor_Employee_Deduction_Id = empded.Eor_Employee_Deduction_Id
               AND empded.Is_Deleted = 0
WHERE
        empded.Is_Active = 1;