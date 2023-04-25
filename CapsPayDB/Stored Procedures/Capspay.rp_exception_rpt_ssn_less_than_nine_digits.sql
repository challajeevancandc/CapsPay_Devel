CREATE PROC Capspay.rp_exception_rpt_ssn_less_than_nine_digits
AS 
		/*
		rp_ssn_less_than_nine_digits.sql
		SSN Is Not Nine Digits
		*/
		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
		SELECT CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN', 
				LEN(mast.ssn) AS Length_of_SSN
		FROM CapsPay.Pr_Invoice_Group prgroup
        INNER JOIN capspay.Ps_Pay_Sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                AND paysht.is_deleted = 0
                                                AND prgroup.Is_Deleted = 0
                                                AND prgroup.Is_Error = 0
                                                AND prgroup.is_Sent_to_accounting = 1
        INNER JOIN capspay.Eo_Eor_Employee eor ON paysht.eor_employee_id = eor.Eor_Employee_Id
        INNER JOIN capspay.eo_eor_employee_master mast ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
		WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
		GROUP BY mast.ssn
		HAVING LEN(LTRIM(RTRIM(ISNULL(mast.ssn, '')))) != 9;
END