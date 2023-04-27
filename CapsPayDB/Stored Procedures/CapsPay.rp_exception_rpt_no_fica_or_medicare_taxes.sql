CREATE PROC CapsPay.rp_exception_rpt_no_fica_or_medicare_taxes
AS

		/*
		rp_no_fica_or_medicare_taxes.sql
		No FICA or Medicare Taxes
		*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

		DECLARE @temptaxes TABLE
		(
		Eor_Employee_Id	int ,    
		Medicare	decimal	(38,2),    
		FICA	decimal	(38,2)
		)

		INSERT INTO @temptaxes
		(
		    Eor_Employee_Id,
		    Medicare,
		    FICA
		)

        SELECT Eor_Employee_Id, 
               SUM(med) AS Medicare, 
               SUM(fica) AS FICA
        FROM
        (
            SELECT paysht.Eor_Employee_Id,
                   CASE
                       WHEN tcbil.Tax_Type_Id IN(4530, 9071)
                       THEN tcbil.amount
                       ELSE 0
                   END AS med,
                   CASE
                       WHEN tcbil.Tax_Type_Id = 4528
                       THEN tcbil.amount
                       ELSE 0
                   END AS fica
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
                  AND eor.Employee_Type_Id = 1
        ) zz
        GROUP BY Eor_Employee_Id
        HAVING SUM(med) = 0
               OR SUM(fica) = 0 OPTION(LOOP JOIN);
			   
        SELECT corp_code AS EOR, 
               last_name AS 'Last Name', 
               first_Name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)) AS 'masked_SSN', 
               Employee_Type AS 'Employee Type', 
               citizen_status AS 'Citizen Status', 
               SUM(gross) AS 'Gross', 
               medicare AS 'Medicare', 
               FICA AS 'FICA'
        FROM
        (
            SELECT corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   SUM(tcGross.g_gross) AS Gross, 
                   medicare, 
                   fica
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Timecard_Gross tcgross ON tched.Timecard_Header_Id = tcgross.Timecard_Header_id
                                                                 AND tcgross.Is_Deleted = 0
                 INNER JOIN capspay.Pr_Pay_Type pty ON tcgross.Pay_Type_Id = pty.Pay_Type_Id
                                                       AND pty.Is_Taxable = 1
                 INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                 INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                 INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                 INNER JOIN @temptaxes temptaxes ON paysht.Eor_Employee_Id = temptaxes.Eor_Employee_Id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND eor.Employee_Type_Id = 1
            GROUP BY corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.employee_type, 
                     mast.citizen_status, 
                     medicare, 
                     fica
            UNION ALL
            SELECT corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   SUM(expense.expense_amount) AS Gross, 
                   medicare, 
                   fica
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Expense expense ON tched.Timecard_Header_Id = expense.Timecard_Header_id
                                                          AND expense.Is_Deleted = 0
                 INNER JOIN capspay.Pr_Pay_Type pty ON expense.Pay_Type_Id = pty.Pay_Type_Id
                                                       AND pty.Is_Taxable = 1
                 INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                 INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                 INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                 INNER JOIN @temptaxes temptaxes ON paysht.Eor_Employee_Id = temptaxes.Eor_Employee_Id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND eor.Employee_Type_Id = 1
            GROUP BY corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.employee_type, 
                     mast.citizen_status, 
                     medicare, 
                     fica
            UNION ALL
            SELECT corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   SUM(other.Other_Pay_Total_Gross) AS Gross, 
                   medicare, 
                   fica
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Other_Pay other ON tched.Timecard_Header_Id = other.Timecard_Header_id
                                                          AND other.Is_Deleted = 0
                 INNER JOIN capspay.Pr_Pay_Type pty ON other.Pay_Type_Id = pty.Pay_Type_Id
                                                       AND pty.Is_Taxable = 1
                 INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                 INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                 INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                 INNER JOIN @temptaxes temptaxes ON paysht.Eor_Employee_Id = temptaxes.Eor_Employee_Id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND eor.Employee_Type_Id = 1
            GROUP BY corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.employee_type, 
                     mast.citizen_status, 
                     medicare, 
                     fica
        ) zz
        WHERE RTRIM(LTRIM(LEN(SSN))) = 9
              AND LEFT(SSN, 3) != '000'
              AND LEFT(SSN, 3) != '666'
              AND SUBSTRING(SSN, 4, 2) != '00'
              AND RIGHT(SSN, 4) != '0000'
              AND SSN NOT LIKE '9%'
        GROUP BY corp_code, 
                 last_name, 
                 first_Name, 
                 ssn, 
                 Employee_Type, 
                 citizen_status, 
                 medicare, 
                 FICA
        HAVING SUM(gross) <> 0

END

