CREATE PROC CapsPay.rp_exception_rpt_puertorico_state_disability_insurance
AS

		/*
		rp_puertorico_state_disability_insurance.sql
		Puerto Rico SUI Wages and Taxes
		*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
        SELECT 'PR Resident SDI' AS Report_Name, 
               mast.Last_Name, 
               mast.First_Name, 
               CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN', 
               tax.description AS Tax_Description, 
               adr.State, 
               adr.Country, 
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
             INNER JOIN CapsPay.Eo_Eor_Employee_address adr ON emp.Eor_Employee_Id = adr.Eor_Employee_id
                                                               AND adr.Is_Deleted = 0
                                                               AND adr.Is_Latest = 1
                                                               AND adr.Addr_Type = 'P'
             INNER JOIN CapsPay.Pr_Tax_type tax ON pstax.Tax_Type_Id = tax.Tax_Type_Id
        WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
              AND LEFT(mast.ssn, 3) != '000'
              AND LEFT(mast.ssn, 3) != '666'
              AND SUBSTRING(mast.ssn, 4, 2) != '00'
              AND RIGHT(mast.ssn, 4) != '0000'
              AND mast.ssn NOT LIKE '9%'
              AND tax.Description = 'Puerto Rico SDI'
              AND adr.state = 'PR'
        GROUP BY mast.last_name, 
                 mast.first_name, 
                 mast.ssn, 
                 tax.description, 
                 adr.state, 
                 adr.Country;
  END  