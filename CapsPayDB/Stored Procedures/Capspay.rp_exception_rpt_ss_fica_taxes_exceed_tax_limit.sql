
CREATE PROC capspay.rp_exception_rpt_ss_fica_taxes_exceed_tax_limit
AS
		/*
		rp_ss_fica_taxes_exceed_tax_limit.sql
		FICA Taxes Exceed Tax Limit
		*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

		DECLARE @fica_wage_limit DECIMAL(18, 2) = 147000.00, @fica_limit DECIMAL(18, 2) = 9114.00;

		DECLARE @agg TABLE
		(
		EOR	varchar	(8),	     	     
		Last_Name	varchar	(50),	     	     
		First_Name	varchar	(50),	     	     
		masked_SSN	varchar	(11),	     	     
		Employee_Type	varchar	(5),	     	     
		Citizen_Type	varchar	(2),	     	     
		Tax_Description	varchar	(255),	     	     
		FICA_Wages	decimal	(38,2),    
		FICA_Amount	decimal	(38,2)    
		)
		
		INSERT INTO @agg
		(
		    EOR,
		    Last_Name,
		    First_Name,
		    masked_SSN,
		    Employee_Type,
		    Citizen_Type,
		    Tax_Description,
		    FICA_Wages,
		    FICA_Amount
		)
        SELECT aa_eor.corp_code AS 'EOR', 
               mast.last_name AS 'Last Name', 
               mast.first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN', 
               empType.employee_type AS 'Employee Type', 
               mast.citizen_status AS 'Citizen Type', 
               prtax.description AS 'Tax Description', 
               SUM(ISNULL(tcbil.Amount_calculated_on, 0)) AS 'FICA Wages', 
               SUM(ISNULL(tcbil.amount, 0)) AS 'FICA Amount'
        FROM CapsPay.pr_invoice_group prgroup
             INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND paysht.Is_deleted = 0
                                                       AND prgroup.Is_deleted = 0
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
        WHERE eor.Employee_Type_Id = 1
              AND YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND prtax.tax_type LIKE '%-FICA%'
              AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
              AND LEFT(mast.ssn, 3) != '000'
              AND LEFT(mast.ssn, 3) != '666'
              AND SUBSTRING(mast.ssn, 4, 2) != '00'
              AND RIGHT(mast.ssn, 4) != '0000'
              AND mast.ssn NOT LIKE '9%'
        GROUP BY aa_eor.corp_code, 
                 mast.last_name, 
                 mast.first_name, 
                 mast.ssn, 
                 empType.employee_type, 
                 mast.citizen_status, 
                 prtax.description

		select * from @agg where [FICA_Amount] > @fica_limit or  [FICA_Wages] > @fica_wage_limit order by [FICA_Amount] desc
END