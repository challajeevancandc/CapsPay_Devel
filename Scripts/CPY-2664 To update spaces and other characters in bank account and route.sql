/*
SELECT  DISTINCT
        emppp.Eor_Employee_Payment_Id,
		ee.eor_id,
        empm.Last_Name,
        empm.First_Name,
        empm.SSN,
        CASE
            WHEN emppp.Bank_Acct != CapsPay.ufn_return_numbers(emppp.Bank_Acct)
                THEN
                'Bank_Acct'
            WHEN emppp.Bank_Route != CapsPay.ufn_return_numbers(emppp.Bank_Route)
                THEN
                'Bank_Route'
        END  AS InvalidField,
        emppp.Bank_Acct,
        emppp.Bank_Route
FROM
        CapsPay.Eo_Eor_Employee_Payment emppp
    JOIN
        CapsPay.Eo_Eor_Employee         ee
            ON ee.Eor_Employee_Id = emppp.Eor_Employee_Id
               AND ee.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master  empm
            ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
WHERE emppp.Is_Deleted=0 and 

        (
            ISNULL(emppp.Bank_Acct, '') != ''
            AND emppp.Bank_Acct != CapsPay.ufn_return_numbers(emppp.Bank_Acct)
        )
        OR
            (
                ISNULL(emppp.Bank_Route, '') != ''
                AND emppp.Bank_Route != CapsPay.ufn_return_numbers(emppp.Bank_Route)
            );


SELECT  DISTINCT
        empm.Last_Name,
        empm.First_Name,
        empm.SSN,
        CASE
            WHEN emppp.Bank_Acct != CapsPay.ufn_return_numbers(emppp.Bank_Acct)
                THEN
                'Bank_Acct'
            WHEN emppp.Bank_Route != CapsPay.ufn_return_numbers(emppp.Bank_Route)
                THEN
                'Bank_Route'
        END  AS InvalidField,
        emppp.Bank_Acct,
        emppp.Bank_Route
FROM
        CapsPay.Ps_Payment emppp
		JOIN CapsPay.Ps_Pay_Sheet ps 
	ON ps.Pay_Sheet_Id = emppp.Pay_Sheet_Id
	AND ps.Is_Deleted=0
    JOIN
        CapsPay.Eo_Eor_Employee         ee
            ON ee.Eor_Employee_Id = ps.Eor_Employee_Id
               AND ee.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master  empm
            ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
WHERE emppp.Is_Deleted=0 AND 
        (
            ISNULL(emppp.Bank_Acct, '') != ''
            AND emppp.Bank_Acct != CapsPay.ufn_return_numbers(emppp.Bank_Acct)
        )
        OR
            (
                ISNULL(emppp.Bank_Route, '') != ''
                AND emppp.Bank_Route != CapsPay.ufn_return_numbers(emppp.Bank_Route)
            );
            */

UPDATE
    emppp
SET
    emppp.Bank_Acct = CapsPay.ufn_return_numbers(emppp.Bank_Acct),
    emppp.Bank_Route = CapsPay.ufn_return_numbers(emppp.Bank_Route),
	emppp.Updated_On=GETDATE(),
	emppp.Updated_By=53042
FROM
    CapsPay.Eo_Eor_Employee_Payment emppp
 WHERE emppp.Is_Deleted=0 AND 
    (
        ISNULL(emppp.Bank_Acct, '') != ''
        AND emppp.Bank_Acct != CapsPay.ufn_return_numbers(emppp.Bank_Acct)
    )
    OR
        (
            ISNULL(emppp.Bank_Route, '') != ''
            AND emppp.Bank_Route != CapsPay.ufn_return_numbers(emppp.Bank_Route)
        )



