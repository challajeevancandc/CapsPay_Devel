CREATE PROC CapsPay.rp_exception_rpt_ss_fica_taxes_not_equal_to_ss_wages
AS 
		/*
		rp_ss_fica_taxes_not_equal_to_ss_wages.sql
		FICA Taxes Withheld Not Equal to FICA Tax Calculation
		FICA Taxes NEqual to FICA Tax Calculation
		*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
BEGIN
		SELECT corp_code AS 'EOR', 
               CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)) AS 'masked_SSN', 
               employee_type AS 'Employee Type', 
               citizen_status AS 'Citizen Status', 
               last_name AS 'Last Name', 
               first_name AS 'First Name', 
               fica_wages AS 'FICA Wages', 
               fica_amount AS 'FICA Amount', 
               calculated_amount AS 'Calculated On', 
               ABS(fica_amount - calculated_amount) 'Calculation'
        FROM
        (
            SELECT aa_eor.corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   tcbil.Tax_Type_id, 
                   prtax.description, 
                   SUM(tcbil.Amount_calculated_on) AS 'fica_wages', 
                   SUM(tcbil.amount) AS 'fica_amount', 
                   ROUND(SUM(tcbil.Amount_calculated_on) * .062, 2) 'calculated_amount'
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.ps_eor_tax tcbil ON tched.Timecard_Header_Id = tcbil.Timecard_Header_Id
                                                        AND tcbil.Is_Deleted = 0
                 INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
                 INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
                 INNER JOIN CapsPay.pr_tax_type prtax ON tcbil.Tax_Type_Id = prtax.Tax_Type_Id
                 INNER JOIN CapsPay.Aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND tcbil.Tax_Type_Id = 4528
                  AND eor.Employee_Type_Id = 1
            GROUP BY aa_eor.corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.employee_type, 
                     mast.citizen_status, 
                     tcbil.Tax_Type_Id, 
                     prtax.description
        ) zz
        WHERE fica_amount <> calculated_amount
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
                 employee_type, 
                 citizen_status, 
                 fica_wages, 
                 fica_amount, 
                 calculated_amount
        HAVING ABS(fica_amount - calculated_amount) > 1;
END