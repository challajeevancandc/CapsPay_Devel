
CREATE PROC Capspay.rp_exception_rpt_employees_with_negative_wages
AS

		/*
			rp_employees_with_negative_wages.sql
			Employees with Negative Wages
		*/

        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
        SELECT aa.corp_code AS EOR, 
               eor.last_name AS 'Last Name', 
               eor.first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(eor.SSN, 6, 4)) AS 'masked_SSN', 
               type.employee_type AS 'Emp Type', 
               eor.citizen_status AS 'Citizen Status', 
               SUM(pstax.amount_calculated_on) Wages
        FROM capspay.pr_invoice_group prgroup
             INNER JOIN capspay.ps_pay_sheet paysht ON prgroup.invoice_group_id = paysht.invoice_group_id
                                                       AND prgroup.is_deleted = 0
                                                       AND prgroup.Is_Sent_To_Accounting = 1
                                                       AND paysht.is_deleted = 0
             INNER JOIN capspay.tc_timecard_header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                            AND tched.is_deleted = 0
             INNER JOIN capspay.Ps_Eor_Tax pstax ON tched.Timecard_Header_Id = pstax.Timecard_Header_Id
                                                    AND pstax.Is_Deleted = 0
             INNER JOIN capspay.Aa_Employee_Type type ON paysht.Employee_Type_Id = type.Employee_Type_Id
                                                         AND type.is_deleted = 0
             INNER JOIN capspay.eo_eor_employee eo ON paysht.eor_employee_id = eo.Eor_Employee_Id
             INNER JOIN capspay.Eo_Eor_Employee_Master eor ON eo.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id
             INNER JOIN capspay.aa_eor aa ON prgroup.Eor_Id = aa.Eor_Id
        WHERE tax_type LIKE '%-FIT-%'
              AND YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND eo.Employee_Type_Id = 1
              AND type.Employee_Type != 'NRACW'
              AND RTRIM(LTRIM(LEN(eor.ssn))) = 9
              AND LEFT(eor.ssn, 3) != '000'
              AND LEFT(eor.ssn, 3) != '666'
              AND SUBSTRING(eor.ssn, 4, 2) != '00'
              AND RIGHT(eor.ssn, 4) != '0000'
              AND eor.ssn NOT LIKE '9%'
        GROUP BY aa.corp_code, 
                 eor.last_name, 
                 eor.first_name, 
                 eor.ssn, 
                 type.employee_type, 
                 eor.citizen_status
        HAVING SUM(pstax.amount_calculated_on) < 0;
END