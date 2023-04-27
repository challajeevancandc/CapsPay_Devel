CREATE PROC CapsPay.rp_exception_rpt_new_jersey_paid_family_leave
AS
		/*
		rp_new_jersey_paid_family_leave.sql
		NJ PFL Exceeds 386.96
		*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
		DECLARE @tax_limit DECIMAL(18, 2) = 386.96;
        SELECT CONCAT('NJ Family Leave Exceeds ', @tax_limit) AS Report_Name, 
               mast.Last_Name, 
               mast.First_Name, 
               CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN',
               tax.description AS Tax_Decription, 
               SUM(pstax.amount_calculated_on) AS Tax_Wages, 
               SUM(pstax.amount) Tax_Amount
        FROM CapsPay.Pr_Invoice_Group prgroup
             INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND prgroup.is_deleted = 0
                                                       AND paysht.is_deleted = 0
                                                       AND prgroup.Is_Error = 0
                                                       AND prgroup.Is_Sent_To_Accounting = 1
             INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                            AND tched.is_deleted = 0
             INNER JOIN CapsPay.Ps_Eor_Tax pstax ON tched.Timecard_Header_Id = pstax.Timecard_Header_Id
                                                    AND pstax.is_deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.Eor_Employee_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Pr_Tax_type tax ON pstax.Tax_Type_Id = tax.Tax_Type_Id
        WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND tax.Description = 'New Jersey Family Leave Insurance'
              AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
              AND LEFT(mast.ssn, 3) != '000'
              AND LEFT(mast.ssn, 3) != '666'
              AND SUBSTRING(mast.ssn, 4, 2) != '00'
              AND RIGHT(mast.ssn, 4) != '0000'
              AND mast.ssn NOT LIKE '9%'
        GROUP BY mast.last_name, 
                 mast.first_name, 
                 mast.ssn, 
                 tax.description
        HAVING SUM(pstax.amount) > @tax_limit;
END