DROP TABLE IF EXISTS #empdedsetup;
SELECT
        empded.Eor_Employee_Deduction_Id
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
        AND empded.Is_Active = 0
        AND empded.Inactive_Reason IS NULL
        AND empded.Updated_By = 53042
        AND CONVERT(DATE, empded.Updated_On) = CONVERT(DATE, GETDATE());




UPDATE
        empded
SET
        empded.Inactive_Reason = 'CANCELLED',
        empded.Updated_On = GETDATE(),
        empded.Updated_By = 53042

--SELECT empded.* 
FROM
        CapsPay.Eo_Eor_Employee_Deduction empded
    JOIN
        #empdedsetup                      t
            ON t.Eor_Employee_Deduction_Id = empded.Eor_Employee_Deduction_Id
               AND empded.Is_Deleted = 0;
