
CREATE PROC Capspay.rp_exception_rpt_401k_deductions_exceed_annual_limit
AS
/*
rp_401k_deductions_exceed_annual_limit.sql
401K Deduction exceeds annual limit
*/
-- 401K ANNUAL LIMIT 2021: 20500
-- 401K CATCH-UP 2021 : 6500
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
SELECT last_name AS 'Last Name', 
        first_name AS 'First Name', 
        CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)) AS 'masked_SSN', 
        employee_type AS 'Employee Type', 
        citizen_status AS 'Citizen Status', 
        description AS 'Description', 
        age AS 'AGE', 
        SUM(amount) AS '401k Amount'
FROM
(
    SELECT mast.last_name, 
            mast.first_name, 
            mast.ssn, 
            empType.employee_type, 
            mast.citizen_status, 
            prd.description, 
            tcded.Timecard_Header_Id, 
            FLOOR(DATEDIFF(d, birth_date, GETDATE()) / 365) AS age, 
            SUM(tcded.amount) AS amount
    FROM CapsPay.pr_invoice_group prgroup
            INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                    AND prgroup.Is_deleted = 0
                                                    AND paysht.Is_deleted = 0
                                                    AND prgroup.is_error = 0
                                                    AND prgroup.is_sent_to_accounting = 1
            INNER JOIN CapsPay.tc_timecard_header tched ON paysht.Pay_sheet_id = tched.Pay_sheet_id
                                                        AND tched.Is_deleted = 0
            INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_employee_id = eor.Eor_employee_id
            INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.eor_employee_master_id = mast.eor_employee_master_id
            INNER JOIN CapsPay.aa_employee_type empType ON eor.Employee_type_id = empType.Employee_type_Id
            INNER JOIN Capspay.tc_timecard_deduction tcded ON tched.Timecard_Header_id = tcded.Timecard_Header_id
                                                            AND tcded.Is_deleted = 0
            INNER JOIN CapsPay.pr_deduction_type prd ON tcded.Deduction_type_id = prd.Deduction_type_id
    WHERE prd.description = '401K CATCH-UP'
            AND YEAR(prgroup.pay_date) = DATEPART(YYYY, GETDATE())
			AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
        	AND LEFT(mast.ssn,3) != '000' 
        	AND LEFT(mast.ssn,3) != '666'
        	AND SUBSTRING(mast.ssn,4,2) != '00'
        	AND RIGHT(mast.ssn,4) != '0000'
        	AND mast.ssn NOT LIKE '9%'
    GROUP BY mast.last_name, 
                mast.first_name, 
                mast.ssn, 
                empType.employee_type, 
                mast.citizen_status, 
                prd.description, 
                tcded.Timecard_Header_Id, 
                FLOOR(DATEDIFF(d, birth_date, GETDATE()) / 365)
) zz
GROUP BY last_name, 
            first_name, 
            ssn, 
            employee_type, 
            citizen_status, 
            description, 
            age

UNION ALL

SELECT last_name AS 'Last Name', 
        first_name AS 'First Name', 
        ssn AS 'SSN', 
        employee_type AS 'Employee Type', 
        citizen_status AS 'Citizen Status', 
        description AS 'Description', 
        age AS 'AGE', 
        SUM(amount) AS '401k Amount'
FROM
(
    SELECT mast.last_name, 
            mast.first_name, 
            mast.ssn, 
            empType.employee_type, 
            mast.citizen_status, 
            prd.description, 
            tcded.Timecard_Header_Id, 
            FLOOR(DATEDIFF(d, birth_date, GETDATE()) / 365) AS age, 
            SUM(tcded.amount) AS amount
    FROM CapsPay.pr_invoice_group prgroup
            INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                    AND prgroup.Is_deleted = 0
                                                    AND paysht.Is_deleted = 0
                                                    AND prgroup.is_error = 0
                                                    AND prgroup.is_sent_to_accounting = 1
            INNER JOIN CapsPay.tc_timecard_header tched ON paysht.Pay_sheet_id = tched.Pay_sheet_id
                                                        AND tched.Is_deleted = 0
            INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_employee_id = eor.Eor_employee_id
            INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.eor_employee_master_id = mast.eor_employee_master_id
            INNER JOIN CapsPay.aa_employee_type empType ON eor.Employee_type_id = empType.Employee_type_Id
            INNER JOIN Capspay.tc_timecard_deduction tcded ON tched.Timecard_Header_id = tcded.Timecard_Header_id
                                                            AND tcded.Is_deleted = 0
            INNER JOIN CapsPay.pr_deduction_type prd ON tcded.Deduction_type_id = prd.Deduction_type_id
    WHERE(prd.description LIKE '401K%'
            AND prd.Description != '401K CATCH-UP'
            AND prd.description NOT LIKE '%loan%')
            AND YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
        	AND LEFT(mast.ssn,3) != '000' 
        	AND LEFT(mast.ssn,3) != '666'
        	AND SUBSTRING(mast.ssn,4,2) != '00'
        	AND RIGHT(mast.ssn,4) != '0000'
        	AND mast.ssn NOT LIKE '9%'
    GROUP BY mast.last_name, 
                mast.first_name, 
                mast.ssn, 
                empType.employee_type, 
                mast.citizen_status, 
                prd.description, 
                tcded.Timecard_Header_Id, 
                FLOOR(DATEDIFF(d, birth_date, GETDATE()) / 365)
) zz
GROUP BY last_name, 
            first_name, 
            ssn, 
            employee_type, 
            citizen_status, 
            description, 
            age
HAVING SUM(amount) > 20500
ORDER BY last_name, 
            first_name, 
            CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)), 
            employee_type, 
            citizen_status, 
            description, 
            age;
END