CREATE PROC CapsPay.rp_exception_rpt_medicare_2
AS

		/*
		rp_medicare_2.sql
		Medicare 2 Taxes

	    */
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

		DECLARE @tempmed2 TABLE
		(
		Eor_Employee_Id	int ,    
		amount_calc	decimal	(38,2),    
		amount	decimal	(38,2)
		)

		INSERT INTO @tempmed2
		(
		    Eor_Employee_Id,
		    amount_calc,
		    amount
		)
		SELECT paysht.Eor_Employee_Id, 
               SUM(pstax.amount_calculated_on) amount_calc, 
               SUM(pstax.amount) amount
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
             INNER JOIN CapsPay.pr_tax_type prtax ON pstax.Tax_Type_Id = prtax.Tax_Type_Id
             INNER JOIN CapsPay.Aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
        WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND pstax.tax_type = '00-000-0000-MEDI2-000'
              AND pstax.amount != 0.00
        GROUP BY paysht.Eor_Employee_Id;
		

	   DECLARE @tempgross TABLE
		(
		Eor_Employee_Id	int ,    
		pay_amount	decimal	(38,2)
		)
			
		INSERT INTO @tempgross
		(
		    Eor_Employee_Id,
		    pay_amount
		)
        SELECT eor_employee_id, 
               pay_amount
        FROM
        (
            SELECT Eor_Employee_Id, 
                   SUM(gross) pay_amount
            FROM
            (
                SELECT paysht.Eor_Employee_Id, 
                       SUM(tcgross.G_Gross) AS gross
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
                     INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                     INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                     INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                     INNER JOIN @tempmed2 tempmed2 ON paysht.Eor_Employee_Id = tempmed2.Eor_Employee_Id
                     INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                      AND eor.Employee_Type_Id = 1
                      AND tcgross.Is_Taxable = 1
                GROUP BY paysht.Eor_Employee_Id
                UNION ALL
                SELECT paysht.Eor_Employee_Id, 
                       SUM(expense.Expense_Amount) AS Gross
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
                     INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                     INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                     INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                     INNER JOIN @tempmed2 tempmed2 ON paysht.Eor_Employee_Id = tempmed2.Eor_Employee_Id
                     INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                      AND eor.Employee_Type_Id = 1
                      AND expense.is_taxable = 1
                GROUP BY paysht.Eor_Employee_Id
                UNION ALL
                SELECT paysht.Eor_Employee_Id, 
                       SUM(other.Other_pay_Total_gross) AS gross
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
                     INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                     INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                     INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                     INNER JOIN @tempmed2 tempmed2 ON paysht.Eor_Employee_Id = tempmed2.Eor_Employee_Id
                     INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                      AND eor.Employee_Type_Id = 1
                      AND other.is_taxable = 1
                GROUP BY paysht.eor_employee_id
            ) zz
            GROUP BY eor_employee_id
        ) yy
        WHERE pay_amount < 200000
              AND eor_employee_id IN
        (
            SELECT DISTINCT 
                   eor_employee_id
            FROM @tempmed2
        );
		
        SELECT aa_eor.corp_code AS EOR, 
               CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN', 
               mast.last_name AS 'Last Name', 
               mast.first_name AS 'First Name', 
               empType.employee_type AS 'Employee Type', 
               mast.citizen_status AS 'Citizen Status', 
               tempgross.pay_amount AS 'Pay Amount', 
               ISNULL(tempmed2.amount_calc, 0) AS 'Medicare 2 Calculated on', 
               ISNULL(tempmed2.amount, 0) AS 'Medicare 2 Amount'
        FROM @tempgross tempgross
             INNER JOIN CapsPay.Eo_Eor_Employee eor ON tempgross.Eor_Employee_id = eor.Eor_Employee_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_Id = mast.eor_Employee_master_id
             INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_Id
             INNER JOIN CapsPay.Aa_eor ON eor.Eor_Id = aa_eor.Eor_Id
             INNER JOIN @tempmed2 tempmed2 ON tempgross.Eor_Employee_Id = tempmed2.Eor_Employee_Id
        WHERE RTRIM(LTRIM(LEN(mast.ssn))) = 9
              AND LEFT(mast.ssn, 3) != '000'
              AND LEFT(mast.ssn, 3) != '666'
              AND SUBSTRING(mast.ssn, 4, 2) != '00'
              AND RIGHT(mast.ssn, 4) != '0000'
              AND mast.ssn NOT LIKE '9%';
END