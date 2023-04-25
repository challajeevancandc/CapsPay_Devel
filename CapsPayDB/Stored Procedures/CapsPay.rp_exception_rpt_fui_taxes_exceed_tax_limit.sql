CREATE PROC CapsPay.rp_exception_rpt_fui_taxes_exceed_tax_limit
AS

		/*
		select * from capspay.pr_tax_type where is_deleted = 0 and tax_type like '%futa%'
		rp_fui_taxes_exceed_tax_limit.sql
		FUI Taxes Exceed Tax Limit
		*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

		DECLARE @fui_wage_limit DECIMAL(18, 2) = 7000.00, @fui_limit DECIMAL(18, 2) = 42;
		
		DECLARE @agg TABLE
		(
		EOR	varchar				(8  ),
		Am_Customer_Num	varchar	(15	),
		Last_Name	varchar		(50	),
		First_Name	varchar		(50	),
		masked_SSN	varchar		(11	),
		Employee_Type	varchar	(5	),
		Citizen_Type	varchar	(2	),
		Tax_Description	varchar	(255),
		FUI_Wages	decimal(38,2),
		FUI_Amount	decimal(38,2)
		)

		INSERT INTO @agg
		(
		    EOR,
		    Am_Customer_Num,
		    Last_Name,
		    First_Name,
		    masked_SSN,
		    Employee_Type,
		    Citizen_Type,
		    Tax_Description,
		    FUI_Wages,
		    FUI_Amount
		)

        SELECT aa_eor.corp_code AS 'EOR', 
			   cli.Am_Customer_Num,
               mast.last_name AS 'Last Name', 
               mast.first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN', 
               empType.employee_type AS 'Employee Type', 
               mast.citizen_status AS 'Citizen Type', 
               prtax.description AS 'Tax Description', 
               SUM(ISNULL(tcbil.Amount_billed_on, 0)) AS 'FUI Wages', 
               SUM(ISNULL(tcbil.amount, 0)) AS 'FUI Amount'
        FROM CapsPay.pr_invoice_group prgroup (NOLOCK)
             INNER JOIN CapsPay.ps_pay_sheet paysht  (NOLOCK) ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND paysht.Is_deleted = 0
                                                       AND prgroup.Is_deleted = 0
                                                       AND prgroup.is_sent_to_accounting = 1
             INNER JOIN CapsPay.Tc_Timecard_Header tched  (NOLOCK) ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                            AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.cl_client cli  (NOLOCK) ON prgroup.client_id = cli.client_id
             INNER JOIN CapsPay.tc_timecard_billing_tax tcbil  (NOLOCK)  ON tched.Timecard_Header_Id = tcbil.Timecard_Header_Id
                                                    AND tcbil.Is_Deleted = 0
													AND tcbil.Tax_Type_Id = 4523
             INNER JOIN CapsPay.eo_eor_employee eor  (NOLOCK)  ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast  (NOLOCK)  ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
             INNER JOIN CapsPay.Aa_employee_Type empType  (NOLOCK)  ON eor.Employee_type_id = empType.Employee_type_id
             INNER JOIN CapsPay.pr_tax_type prtax  (NOLOCK)  ON tcbil.Tax_Type_Id = prtax.Tax_Type_Id
			 and prtax.Tax_Type_Id = 4523
             INNER JOIN CapsPay.Aa_eor  (NOLOCK)  ON prgroup.Eor_Id = aa_eor.Eor_Id
        WHERE eor.Employee_Type_Id = 1
              AND YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              --AND prtax.tax_type LIKE '%ER_FUTA-0%'
			  AND prtax.Tax_Type_Id = 4523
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
                 prtax.description,
				 cli.Am_Customer_Num

		select * from @agg where [FUI_Amount] > @fui_limit or  [FUI_Wages] > @fui_wage_limit order by EOR, [Last_Name], [First_Name], masked_SSN desc;

END