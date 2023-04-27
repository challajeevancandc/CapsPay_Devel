CREATE PROC CapsPay.rp_exception_rpt_medicare_taxes_not_equal_to_medicare_wages
AS
		/*
		rp_medicare_taxes_not_equal_to_medicare_wages.sql
		Medicare Taxes not equal to 1.45% of Medicare Wages
		*/

        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
        SELECT corp_code AS 'EOR', 
               last_name AS 'Last Name', 
               first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)) AS 'masked_SSN', 
               Employee_Type AS 'Employee Type', 
               citizen_status AS 'Citizen Status', 
               med_wages 'Medicare Wages', 
               med_amount 'Medicare Amount', 
               calculated_amount AS 'Calc Amount', 
               ABS(med_amount - calculated_amount) 'Calculations'
        FROM
        (
            SELECT aa_eor.corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.Employee_Type, 
                   mast.citizen_status, 
                   pstax.Tax_Type_Id, 
                   prtax.description, 
                   SUM(pstax.Amount_calculated_on) AS 'med_wages', 
                   SUM(pstax.amount) AS 'med_amount', 
                   ROUND(SUM(pstax.Amount_calculated_on) * .0145, 2) 'calculated_amount'
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.ps_eor_tax pstax ON tched.Timecard_Header_Id = pstax.Timecard_Header_Id
                                                        AND pstax.Is_Deleted = 0
                 INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
                 INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
                 INNER JOIN CapsPay.pr_tax_type prtax ON pstax.Tax_Type_Id = prtax.Tax_Type_Id
                 INNER JOIN CapsPay.Aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND pstax.Tax_Type_Id = 4530
                  AND eor.Employee_Type_Id = 1
            GROUP BY aa_eor.corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.Employee_Type, 
                     mast.citizen_status, 
                     pstax.Tax_Type_Id, 
                     prtax.description
        ) zz
        WHERE med_amount <> calculated_amount
              AND RTRIM(LTRIM(LEN(SSN))) = 9
              AND LEFT(SSN, 3) != '000'
              AND LEFT(SSN, 3) != '666'
              AND SUBSTRING(SSN, 4, 2) != '00'
              AND RIGHT(SSN, 4) != '0000'
              AND SSN NOT LIKE '9%'
        GROUP BY corp_code, 
                 last_name, 
                 first_name, 
                 ssn, 
                 citizen_status, 
                 Employee_Type, 
                 med_wages, 
                 med_amount, 
                 calculated_amount
        HAVING ABS(med_amount - calculated_amount) > 1;
END