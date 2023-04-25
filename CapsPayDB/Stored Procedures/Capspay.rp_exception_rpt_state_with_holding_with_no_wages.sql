CREATE PROC Capspay.rp_exception_rpt_state_with_holding_with_no_wages
AS		
		/*
			rp_state_with_holding_with_no_wages.sql
			State Withholdings with No Wages
		*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN        
		SELECT corp_code AS 'EOR', 
               last_name AS 'Last Name', 
               first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)) AS 'masked_SSN', 
               employee_type AS 'Employee Type', 
               citizen_status AS 'Citizen Status', 
               state AS 'State', 
               res_state AS 'Resident State', 
               SUM(State_amount) AS 'State Wages', 
               SUM(State_wh) AS 'State Amount'
        FROM
        (
            SELECT aa_eor.corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   pstax.state, 
                   adr.state AS res_state,
                   CASE
                       WHEN prtax.tax_type LIKE '%SIT-000'
                       THEN pstax.Amount_Calculated_On
                       ELSE 0
                   END AS State_amount,
                   CASE
                       WHEN prtax.tax_type LIKE '%SIT-000'
                       THEN pstax.amount
                       ELSE 0
                   END AS State_wh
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
                 INNER JOIN CapsPay.Eo_Eor_Employee_address adr ON paysht.eor_employee_id = adr.eor_employee_id
                                                                   AND adr.Is_Latest = 1
                 INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
                 INNER JOIN CapsPay.pr_tax_type prtax ON pstax.Tax_Type_Id = prtax.Tax_Type_Id
                 INNER JOIN CapsPay.Aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND eor.Employee_Type_Id = 1
				  AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
				  AND LEFT(mast.ssn, 3) != '000'
				  AND LEFT(mast.ssn, 3) != '666'
				  AND SUBSTRING(mast.ssn, 4, 2) != '00'
				  AND RIGHT(mast.ssn, 4) != '0000'
				  AND mast.ssn NOT LIKE '9%'
        ) zz

        GROUP BY corp_code, 
                 last_name, 
                 first_name, 
                 ssn, 
                 employee_type, 
                 citizen_status, 
                 state, 
                 res_state
        HAVING SUM(State_amount) = 0
               AND SUM(State_wh) <> 0
        ORDER BY Last_Name;
END