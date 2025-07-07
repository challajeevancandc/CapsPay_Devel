SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROC [CapsPay].[rp_exception_rpt_state_wages_not_equal_to_federal_wages]
AS
		/*
		rp_state_wages_not_equal_to_federal_wages.sql
		State Wages Not Equal to Federal Wages
		*/
BEGIN

        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



		DECLARE  @tc_taxable_wages TABLE
		(
		eor_employee_id	int, 
		pay_sheet_id	bigint,
		work_state	varchar	(2),	     	     
		work_country	varchar	(25),	     	     
		tc_taxable_wages	decimal	(38 ,6),    
		paysheet_taxable_wages	decimal	(18 ,2),    
		paysheet_percentage_wages	decimal	(12 ,8),    
		federal_liability_taxable_wages	decimal	(16  ,2),    
		state_liability_taxable_wages	decimal	(16  ,2)    
		)

		DECLARE @pretax_calculations TABLE 
		(
		eor_employee_id	int	,
		pay_sheet_id	BIGINT,    
		work_state	varchar	(2),	     	     
		work_country	varchar	(25),	     	     
		tc_taxable_wages	decimal	(38,6),    
		paysheet_taxable_wages	decimal	(18,2),    
		paysheet_percentage_wages	decimal	(12,8),    
		federal_liability_taxable_wages	decimal	(16,2),    
		state_liability_taxable_wages	decimal	(16,2),    
		k401_amount	decimal	(38 ,2),    
		s125_amount	decimal	(38 ,2),    
		k401_allocation	decimal	(38,6),    
		s125_allocation	decimal	(38,6)    
		)

		DECLARE @prorated_pretax TABLE 
		(
		Eor_Employee_Id	int,    
		work_state	varchar	(2),	     	     
		work_country	varchar	(25),	     	     
		timecard_taxable_wages	decimal	(38,6),    
		k401_allocation	decimal	(38,6),    
		s125_allocation	decimal	(38,6)    
		)
	
		DECLARE @tempstate TABLE 
		(
		corp_code	varchar	(8	),     	     
		last_name	varchar	(50	),     	     
		first_name	varchar	(50	),     	     
		ssn	varchar	(10),	     	     
		employee_type	varchar	(5),	     	     
		citizen_status	varchar	(2),	     	     
		eor_employee_Id	int	,    
		state_amount	decimal	(38,2)    
		)
		
		DECLARE @tempfed TABLE
		(
		Eor_Employee_id	int	,    
		fed_amount	decimal	(38,2)    
		)


		DECLARE @temp401k TABLE
		(
		Eor_Employee_id	int,    
		pay_sheet_id	bigint,    
		amount	decimal	(38,2)    
		)

		DECLARE @401kagg TABLE 
		(
			Eor_Employee_Id	int	,   
			amount	decimal	(38,2)   
			
			)


		DECLARE @s125agg TABLE 
		(
			Eor_Employee_Id	int	,   
			amount	decimal	(38,2)    
			)
		DECLARE @s125 TABLE 
		(
			Eor_Employee_Id	int	, 
			Pay_Sheet_Id BIGINT,
			amount	decimal	(38,2)    
		)

		DECLARE @ee_res_list TABLE 
		(
		Corp_Code	varchar	(8	),     	     
		last_name	varchar	(50	),     	     
		first_name	varchar	(50	),     	     
		masked_ssn	varchar	(11	),     	     
		ssn	varchar	(10),	     	     
		Employee_Type	varchar	(5),	     	     
		Citizen_Status	varchar	(2),	     	     
		eor_employee_id	INT,    
		state	varchar	(2),	     	     
		country	varchar	(2)	     	     
		)

		DECLARE @canada_taxable_wages TABLE 
		(
		eor_employee_id	int	,    
		country	varchar	(25),	     	     
		canadian_taxable_wages	decimal(38,6)    
		)


		DECLARE @tfinal TABLE 
		(
		Eor_Employee_Id	int	,    
		EOR	varchar	(8),	     	     
		Last_Name	varchar	(50	),     	     
		First_Name	varchar	(50	),     	     
		masked_SSN	varchar	(11	),     	     
		ssn					varchar	(10	),     	     
		resident_state		varchar	(2	),     	     
		resident_country	varchar	(2	),     	     
		Employee_Type		varchar	(5	),     	     
		Citizen_Status		varchar	(2	),     	     
		State_Wages	decimal	(38 ,2),    
		Fed_Wages	decimal	(38 ,2),    
		k401		decimal	(38 ,2),    
		S125		decimal	(38 ,2),    
		Fed_Wages_401K_S125	decimal	(38,2),    
		State_Wages_minus_Fed_Wages_401K_S125	decimal(38,2),    
		Canadian_Taxable_Wages	decimal	(38  ,	6),    
		work_state		char	(15),	     	     
		work_country	char	(25),	     	     
		timecard_taxable_wages	decimal	(18,2),    
		k401_allocation	decimal	(18  ,2),    
		s125_allocation	decimal	(18  ,2),    
		Is_Timecard_Data	smallint	,    
		Work_State_Count	int	    
		)

		DECLARE @tdetails TABLE 
		(
		eor_employee_id	int		, 
		State_Wages	decimal	(38 ,  	2   ) ,
		Fed_Wages	decimal	(38 ,  	2   ) ,
		k401	decimal	(38 ,2),    
		s125	decimal	(8   ,2),    
		Fed_Wages_401K_S125	decimal	(38 ,2),    
		State_Wages_minus_Fed_Wages_401K_S125	decimal (38   ,2)    ,
		Canadian_Taxable_Wages	decimal	(38   ,6)   , 
		work_state_count	int	    
		)

		DECLARE @tlist TABLE 
		(
		eor_employee_id	int
		)

		INSERT INTO @tempstate
		(
		    corp_code,
		    last_name,
		    first_name,
		    ssn,
		    employee_type,
		    citizen_status,
		    eor_employee_Id,
		    state_amount
		)


        SELECT aa_eor.corp_code, 
               mast.last_name, 
               mast.first_name, 
               mast.ssn, 
               empType.employee_type, 
               mast.citizen_status, 
               paysht.eor_employee_Id, 
               SUM(pstax.Amount_calculated_on) AS state_amount
        FROM CapsPay.pr_invoice_group prgroup
             INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND paysht.Is_deleted = 0
                                                       AND prgroup.Is_deleted = 0
                                                       AND prgroup.is_error = 0
                                                       AND prgroup.is_sent_to_accounting = 1
             INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                            AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.ps_eor_tax pstax ON tched.Timecard_header_Id = pstax.Timecard_header_Id
                                                    AND pstax.Is_deleted = 0
             INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_id = eor.Eor_Employee_id
             INNER JOIN CapsPay.pr_tax_type ptype ON pstax.Tax_Type_Id = ptype.Tax_Type_Id
             INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
             INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
        WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND ptype.tax_type LIKE '%-SIT-%'
        GROUP BY aa_eor.corp_code, 
                 mast.last_name, 
                 mast.first_name, 
                 mast.ssn, 
                 empType.employee_type, 
                 mast.citizen_status, 
                 paysht.eor_employee_Id;

				 INSERT INTO @tempfed
				 (
				     Eor_Employee_id,
				     fed_amount
				 )

        SELECT paysht.Eor_Employee_id, 
               SUM(pstax.Amount_calculated_on) fed_amount

        FROM CapsPay.pr_invoice_group prgroup
             INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND paysht.Is_deleted = 0
                                                       AND prgroup.Is_deleted = 0
                                                       AND prgroup.is_error = 0
                                                       AND prgroup.is_sent_to_accounting = 1
             INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                            AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.ps_eor_tax pstax ON tched.Timecard_header_Id = pstax.Timecard_header_Id
                                                    AND pstax.Is_deleted = 0
             INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_id = eor.Eor_Employee_id
             INNER JOIN CapsPay.pr_tax_type ptype ON pstax.Tax_Type_Id = ptype.Tax_Type_Id
             INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
             INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
		WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND ptype.tax_type LIKE '%-FIT-%'
        GROUP BY paysht.Eor_Employee_Id;

		--CREATE NONCLUSTERED INDEX [IX_employee_id]
		--ON @tempfed ([Eor_Employee_id],[fed_amount])
		INSERT INTO @temp401k
		(
		    Eor_Employee_id,
		    pay_sheet_id,
		    amount
		)

        SELECT Eor_Employee_id, 
			   pay_sheet_id,
               SUM(ISNULL(amount, 0)) amount

		FROM
		(
		select aa_eor.eor_id, paysht.Eor_Employee_Id, paysht.Invoice_Group_Id, paysht.Pay_Sheet_Id, ded.*
        FROM CapsPay.pr_invoice_group prgroup
             INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND paysht.Is_deleted = 0
                                                       AND prgroup.Is_deleted = 0
                                                       AND prgroup.is_error = 0
                                                       AND prgroup.is_sent_to_accounting = 1
             INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                            AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Deduction ded ON tched.Timecard_header_Id = ded.Timecard_header_Id
                                                    AND ded.Is_deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dt ON ded.deduction_type_Id = dt.Deduction_Type_Id
                                                    AND dt.Is_deleted = 0
													and dt.Description like '%401%'
													AND dt.description NOT LIKE '%LOAN%'
             INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_id = eor.Eor_Employee_id
             INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
             INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
		WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
		) details
        GROUP BY Eor_Employee_Id, Pay_Sheet_Id;

		INSERT INTO @s125
		(
		    Eor_Employee_Id,
		    Pay_Sheet_Id,
		    amount
		)

        SELECT paysht.Eor_Employee_id, 
		       paysht.Pay_Sheet_Id,
               SUM(ISNULL(ded.amount, 0)) amount

        FROM CapsPay.pr_invoice_group prgroup
             INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND paysht.Is_deleted = 0
                                                       AND prgroup.Is_deleted = 0
                                                       AND prgroup.is_error = 0
                                                       AND prgroup.is_sent_to_accounting = 1
             INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                            AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Deduction ded ON tched.Timecard_header_Id = ded.Timecard_header_Id
                                                    AND ded.Is_deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dt ON ded.deduction_type_Id = dt.Deduction_Type_Id
                                                    AND dt.Is_deleted = 0
													and dt.Description not like '%401%'
													AND dt.description NOT LIKE '%LOAN%'
			 INNER JOIN CapsPay.Pr_Deduction_Class dcla ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
												    AND dcla.is_deleted = 0
													AND ISNULL(dcla.symmetry_tax_id, 0) > 0
             INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_id = eor.Eor_Employee_id
             INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
             INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
		WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
        GROUP BY paysht.Eor_Employee_Id, paysht.Pay_Sheet_Id;

		
		INSERT INTO  @ee_res_list
		(
		    Corp_Code,
		    last_name,
		    first_name,
		    masked_ssn,
		    ssn,
		    Employee_Type,
		    Citizen_Status,
		    eor_employee_id,
		    state,
		    country
		)

	   SELECT DISTINCT 
	        aa_eor.Corp_Code,
			eem.last_name,
			eem.first_name,
		    CONCAT('xxx-xx-', substring(eem.ssn, 6,4)) as masked_ssn,
			eem.ssn,
			et.Employee_Type,
			eem.Citizen_Status,
			ee_list.eor_employee_id,
	       ea.state,
		   ea.country
		
		FROM
		(
			SELECT Eor_Employee_Id
			FROM @tempstate
			UNION ALL
			SELECT eor_employee_id 
			FROM @tempfed
			GROUP BY Eor_Employee_Id
		) ee_list
		JOIN capspay.Eo_Eor_Employee_Address ea
		ON ee_list.Eor_Employee_Id = ea.eor_employee_id
		AND ea.is_deleted = 0
		AND ea.addr_type = 'P'
		AND ea.is_latest = 1
		JOIN capspay.Eo_Eor_Employee ee
		on ea.Eor_Employee_Id = ee.Eor_Employee_Id
		and ee.is_deleted = 0
		JOIN capspay.Eo_Eor_Employee_Master eem
		on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
		and eem.is_deleted = 0
		JOIN capspay.aa_eor on ee.Eor_Id = aa_eor.eor_id
		and aa_eor.is_deleted = 0
		JOIN capspay.Aa_Employee_Type et
		on ee.Employee_Type_Id = et.Employee_Type_Id
		and et.is_deleted = 0


			/* timecard taxable wages */

			INSERT INTO @tc_taxable_wages
			(
			    eor_employee_id,
			    pay_sheet_id,
			    work_state,
			    work_country,
			    tc_taxable_wages,
			    paysheet_taxable_wages,
			    paysheet_percentage_wages,
			    federal_liability_taxable_wages,
			    state_liability_taxable_wages
			)

			select eor_employee_id, pay_sheet_id, work_state, work_country, sum(g_gross) as tc_taxable_wages, CONVERT(DECIMAL(18, 2), 0) AS paysheet_taxable_wages,
			CONVERT(DECIMAL(12, 8), 0) AS paysheet_percentage_wages, 
			CONVERT(DECIMAL(16, 2), 0) AS federal_liability_taxable_wages,
			CONVERT(DECIMAL(16, 2), 0) AS state_liability_taxable_wages

			FROM
			(
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer @],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tcg.Work_Start_Date,
			tcg.Work_End_Date,
			tcg.G_Hours,
			CASE 
				WHEN tcg.work_start_date != tcg.work_end_date AND tcg.g_hours = 1  AND (pt.Is_Regular_Pay = 1 or pt.Is_Overtime_Pay = 1) THEN (DATEDIFF(d, tcg.Work_Start_Date, tcg.work_end_date) + 1) * 8
				WHEN tcg.Work_Start_Date = tcg.Work_End_Date AND tch.Rate_Units = 'W' AND  tcg.g_hours = 1 AND (pt.Is_Regular_Pay = 1) THEN 8
				WHEN tcg.Work_Start_Date = tcg.Work_End_Date AND tch.Rate_Units = 'D' AND  tcg.g_hours = 1 AND (pt.Is_Regular_Pay = 1) THEN 8
				ELSE tcg.g_hours
			END AS hours_worked,
			tcg.Actual_Work_Hours,
			tcg.is_worked_hours,
			tcg.G_Gross,
			pt.Pay_Type,
			pt.Description,
			pt.Is_Regular_Pay,
			tcg.Is_Taxable,
			pt.Is_Overtime_Pay,
			pt.Is_Vacation,
			ps.Last_Name,
			ps.ssn,
			tch.Eor_Employee_Id,
			ISNULL(sloc.[Loc_State], '') as work_state,
			ISNULL(sloc.Country, '') as work_country,
			ps.pay_sheet_id,
			'tc_timecard_gross' as source
			from capspay.pr_invoice_group ig (nolock)
			join capspay.pr_invoice inv (nolock)
			on ig.invoice_group_id = inv.invoice_group_id
			and ig.is_deleted = 0
			and inv.is_deleted = 0
			and ig.Is_Sent_To_Accounting = 1
			and YEAR(ig.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			join capspay.ps_pay_sheet ps (nolock)
			on ig.Invoice_Group_Id =ps.Invoice_Group_Id
			and ps.is_deleted = 0
			join capspay.tc_timecard_header tch (nolock)
			on ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted = 0
			join capspay.tc_timecard_gross tcg (nolock)
			on tcg.Timecard_Header_Id = tch.Timecard_Header_Id
			and tcg.is_deleted = 0
			and tcg.Is_Taxable = 1
			join capspay.pr_pay_type pt (nolock)
			on tcg.Pay_Type_Id = pt.Pay_Type_Id
			and pt.is_deleted = 0
			join capspay.Ax_Union_Local ul (nolock)
			on tcg.Union_Local_Id = ul.Union_Local_Id
			and ul.is_deleted = 0
			join capspay.pa_batch ba (nolock)
			on tch.batch_id = ba.batch_id
			and ba.is_deleted = 0
			join capspay.cl_project proj (nolock)
			on ba.Project_Id = proj.project_id
			and proj.is_deleted = 0
			join capspay.cl_client cli (nolock)
			on proj.client_id = cli.client_id
			and cli.is_deleted = 0
			join capspay.Cl_Client_Type ct (nolock)
			on cli.Client_Type_Id = ct.Client_Type_Id
			join capspay.Su_Location sloc (nolock)
			on tcg.Location_Id = sloc.Location_Id
			and sloc.is_deleted = 0
			union all
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer @],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tce.Expense_Date,
			tce.Expense_Date,
			tce.Expense_Quantity,
			0 AS hours_worked,
			0 as Actual_Work_Hours,
			0 as is_worked_hours,
			tce.Expense_Amount,
			pt.Pay_Type,
			pt.Description,
			pt.Is_Regular_Pay,
			tce.Is_Taxable,
			pt.Is_Overtime_Pay,
			pt.Is_Vacation,
			ps.Last_Name,
			ps.ssn,
			tch.Eor_Employee_Id,
			ISNULL(sloc.[Loc_state], '') as work_state,
			ISNULL(sloc.Country, '') as work_country,
			ps.pay_sheet_id,
			'tc_expense' as source
			from capspay.pr_invoice_group ig (nolock)
			join capspay.pr_invoice inv (nolock)
			on ig.invoice_group_id = inv.invoice_group_id
			and ig.is_deleted = 0
			and inv.is_deleted = 0
			and ig.Is_Sent_To_Accounting = 1
			and YEAR(ig.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			join capspay.ps_pay_sheet ps (nolock)
			on ig.Invoice_Group_Id =ps.Invoice_Group_Id
			and ps.is_deleted = 0
			join capspay.tc_timecard_header tch (nolock)
			on ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted = 0
			join capspay.tc_expense tce (nolock)
			on tce.Timecard_Header_Id = tch.Timecard_Header_Id
			and tce.is_deleted = 0
			and tce.Is_Taxable = 1
			join capspay.pr_pay_type pt (nolock)
			on tce.Pay_Type_Id = pt.Pay_Type_Id
			and pt.is_deleted = 0
			join capspay.Hg_Schedule_Occupation hsco (nolock)
			on tce.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
			and hsco.is_deleted = 0
			join capspay.Hg_Schedule sch (nolock)
			on hsco.Schedule_Id = sch.Schedule_Id
			and sch.is_deleted = 0
			join capspay.hg_union_contract ucon (nolock)
			on sch.Union_Contract_Id = ucon.Union_Contract_Id
			and ucon.Is_Deleted = 0
			join capspay.Ax_Union_Local ul (nolock)
			on ucon.Union_Local_Id = ul.Union_Local_Id
			and ul.is_deleted = 0
			join capspay.pa_batch ba (nolock)
			on tch.batch_id = ba.batch_id
			and ba.is_deleted = 0
			join capspay.cl_project proj (nolock)
			on ba.Project_Id = proj.project_id
			and proj.is_deleted = 0
			join capspay.cl_client cli (nolock)
			on proj.client_id = cli.client_id
			and cli.is_deleted = 0
			join capspay.Cl_Client_Type ct (nolock)
			on cli.Client_Type_Id = ct.Client_Type_Id
			join capspay.Su_Location sloc (nolock)
			on tce.Location_Id = sloc.Location_Id
			and sloc.is_deleted = 0
			union all
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer @],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tco.Other_Pay_Date,
			tco.Other_pay_Date,
			tco.Other_Pay_Quantity,
			tco.Other_Pay_Quantity AS hours_worked,
			0 as Actual_Work_Hours,
			0 as is_worked_hours,
			tco.Other_Pay_Total_Gross,
			pt.Pay_Type,
			pt.Description,
			pt.Is_Regular_Pay,
			tco.Is_Taxable,
			pt.Is_Overtime_Pay,
			pt.Is_Vacation,
			ps.Last_Name,
			ps.ssn,
			tch.Eor_Employee_Id,
			ISNULL(sloc.[Loc_state], '') as work_state,
			ISNULL(sloc.Country, '') as work_country,
			ps.pay_sheet_id,
			'tc_other_pay' as source
			from capspay.pr_invoice_group ig (nolock)
			join capspay.pr_invoice inv (nolock)
			on ig.invoice_group_id = inv.invoice_group_id
			and ig.is_deleted = 0
			and inv.is_deleted = 0
			and ig.Is_Sent_To_Accounting = 1
			and YEAR(ig.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			join capspay.ps_pay_sheet ps (nolock)
			on ig.Invoice_Group_Id =ps.Invoice_Group_Id
			and ps.is_deleted = 0
			join capspay.tc_timecard_header tch (nolock)
			on ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted = 0
			join capspay.tc_other_pay tco (nolock)
			on tco.Timecard_Header_Id = tch.Timecard_Header_Id
			and tco.is_deleted = 0
			and tco.Is_Taxable = 1
			join capspay.pr_pay_type pt (nolock)
			on tco.Pay_Type_Id = pt.Pay_Type_Id
			and pt.is_deleted = 0
			join capspay.Hg_Schedule_Occupation hsco (nolock)
			on tco.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
			and hsco.is_deleted = 0
			join capspay.Hg_Schedule sch (nolock)
			on hsco.Schedule_Id = sch.Schedule_Id
			and sch.is_deleted = 0
			join capspay.hg_union_contract ucon (nolock)
			on sch.Union_Contract_Id = ucon.Union_Contract_Id
			and ucon.Is_Deleted = 0
			join capspay.Ax_Union_Local ul (nolock)
			on ucon.Union_Local_Id = ul.Union_Local_Id
			and ul.is_deleted = 0
			join capspay.pa_batch ba (nolock)
			on tch.batch_id = ba.batch_id
			and ba.is_deleted = 0
			join capspay.cl_project proj (nolock)
			on ba.Project_Id = proj.project_id
			and proj.is_deleted = 0
			join capspay.cl_client cli (nolock)
			on proj.client_id = cli.client_id
			and cli.is_deleted = 0
			join capspay.Cl_Client_Type ct (nolock)
			on cli.Client_Type_Id = ct.Client_Type_Id
			join capspay.Su_Location sloc (nolock)
			on tch.Location_Id = sloc.Location_Id
			and sloc.is_deleted = 0

			) details
			group by eor_employee_id, pay_sheet_id, work_state, work_country;

			UPDATE w
			SET w.paysheet_taxable_wages = agg.paysheet_taxable_wages
			FROM @tc_taxable_wages w
			JOIN
			(
			SELECT Pay_Sheet_Id, SUM(ISNULL(tc_taxable_wages, 0)) paysheet_taxable_wages
			FROM @tc_taxable_wages w
			GROUP BY Pay_Sheet_Id
			) agg 
			ON  w.Pay_Sheet_Id = agg.Pay_Sheet_Id;

			UPDATE w
			SET paysheet_percentage_wages = 
					CASE 
						WHEN paysheet_taxable_wages = 0 THEN 0 
						WHEN ABS(tc_taxable_wages / paysheet_taxable_wages) > 9999.99999999 THEN 9999.99999999
						ELSE CAST(tc_taxable_wages / paysheet_taxable_wages AS DECIMAL(12,8)) 
					END
			FROM @tc_taxable_wages w;


			/* canada / canadian taxable wages */
			INSERT 			into @canada_taxable_wages
			(
			    eor_employee_id,
			    country,
			    canadian_taxable_wages
			)

			select eor_employee_id, country, sum(g_gross) as canadian_taxable_wages

			FROM
			(
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer @],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tcg.Work_Start_Date,
			tcg.Work_End_Date,
			tcg.G_Hours,
			CASE 
				WHEN tcg.work_start_date != tcg.work_end_date AND tcg.g_hours = 1  AND (pt.Is_Regular_Pay = 1 or pt.Is_Overtime_Pay = 1) THEN (DATEDIFF(d, tcg.Work_Start_Date, tcg.work_end_date) + 1) * 8
				WHEN tcg.Work_Start_Date = tcg.Work_End_Date AND tch.Rate_Units = 'W' AND  tcg.g_hours = 1 AND (pt.Is_Regular_Pay = 1) THEN 8
				WHEN tcg.Work_Start_Date = tcg.Work_End_Date AND tch.Rate_Units = 'D' AND  tcg.g_hours = 1 AND (pt.Is_Regular_Pay = 1) THEN 8
				ELSE tcg.g_hours
			END AS hours_worked,
			tcg.Actual_Work_Hours,
			tcg.is_worked_hours,
			tcg.G_Gross,
			pt.Pay_Type,
			pt.Description,
			pt.Is_Regular_Pay,
			tcg.Is_Taxable,
			pt.Is_Overtime_Pay,
			pt.Is_Vacation,
			ps.Last_Name,
			ps.ssn,
			tch.Eor_Employee_Id,
			sloc.Country,
			'tc_timecard_gross' as source
			from capspay.pr_invoice_group ig (nolock)
			join capspay.pr_invoice inv (nolock)
			on ig.invoice_group_id = inv.invoice_group_id
			and ig.is_deleted = 0
			and inv.is_deleted = 0
			and ig.Is_Sent_To_Accounting = 1
			and YEAR(ig.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			join capspay.ps_pay_sheet ps (nolock)
			on ig.Invoice_Group_Id =ps.Invoice_Group_Id
			and ps.is_deleted = 0
			join capspay.tc_timecard_header tch (nolock)
			on ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted = 0
			join capspay.tc_timecard_gross tcg (nolock)
			on tcg.Timecard_Header_Id = tch.Timecard_Header_Id
			and tcg.is_deleted = 0
			and tcg.Is_Taxable = 1
			join capspay.pr_pay_type pt (nolock)
			on tcg.Pay_Type_Id = pt.Pay_Type_Id
			and pt.is_deleted = 0
			join capspay.Ax_Union_Local ul (nolock)
			on tcg.Union_Local_Id = ul.Union_Local_Id
			and ul.is_deleted = 0
			join capspay.pa_batch ba (nolock)
			on tch.batch_id = ba.batch_id
			and ba.is_deleted = 0
			join capspay.cl_project proj (nolock)
			on ba.Project_Id = proj.project_id
			and proj.is_deleted = 0
			join capspay.cl_client cli (nolock)
			on proj.client_id = cli.client_id
			and cli.is_deleted = 0
			join capspay.Cl_Client_Type ct (nolock)
			on cli.Client_Type_Id = ct.Client_Type_Id
			join capspay.Su_Location sloc (nolock)
			on tcg.Location_Id = sloc.Location_Id
			and sloc.is_deleted = 0
			and sloc.Country = 'CA'
			union all
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer @],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tce.Expense_Date,
			tce.Expense_Date,
			tce.Expense_Quantity,
			0 AS hours_worked,
			0 as Actual_Work_Hours,
			0 as is_worked_hours,
			tce.Expense_Amount,
			pt.Pay_Type,
			pt.Description,
			pt.Is_Regular_Pay,
			tce.Is_Taxable,
			pt.Is_Overtime_Pay,
			pt.Is_Vacation,
			ps.Last_Name,
			ps.ssn,
			tch.Eor_Employee_Id,
			sloc.Country,
			'tc_expense' as source
			from capspay.pr_invoice_group ig (nolock)
			join capspay.pr_invoice inv (nolock)
			on ig.invoice_group_id = inv.invoice_group_id
			and ig.is_deleted = 0
			and inv.is_deleted = 0
			and ig.Is_Sent_To_Accounting = 1
			and YEAR(ig.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			join capspay.ps_pay_sheet ps (nolock)
			on ig.Invoice_Group_Id =ps.Invoice_Group_Id
			and ps.is_deleted = 0
			join capspay.tc_timecard_header tch (nolock)
			on ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted = 0
			join capspay.tc_expense tce (nolock)
			on tce.Timecard_Header_Id = tch.Timecard_Header_Id
			and tce.is_deleted = 0
			and tce.Is_Taxable = 1
			join capspay.pr_pay_type pt (nolock)
			on tce.Pay_Type_Id = pt.Pay_Type_Id
			and pt.is_deleted = 0
			join capspay.Hg_Schedule_Occupation hsco (nolock)
			on tce.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
			and hsco.is_deleted = 0
			join capspay.Hg_Schedule sch (nolock)
			on hsco.Schedule_Id = sch.Schedule_Id
			and sch.is_deleted = 0
			join capspay.hg_union_contract ucon (nolock)
			on sch.Union_Contract_Id = ucon.Union_Contract_Id
			and ucon.Is_Deleted = 0
			join capspay.Ax_Union_Local ul (nolock)
			on ucon.Union_Local_Id = ul.Union_Local_Id
			and ul.is_deleted = 0
			join capspay.pa_batch ba (nolock)
			on tch.batch_id = ba.batch_id
			and ba.is_deleted = 0
			join capspay.cl_project proj (nolock)
			on ba.Project_Id = proj.project_id
			and proj.is_deleted = 0
			join capspay.cl_client cli (nolock)
			on proj.client_id = cli.client_id
			and cli.is_deleted = 0
			join capspay.Cl_Client_Type ct (nolock)
			on cli.Client_Type_Id = ct.Client_Type_Id
			join capspay.Su_Location sloc (nolock)
			on tce.Location_Id = sloc.Location_Id
			and sloc.is_deleted = 0
			and sloc.Country = 'CA'
			union all
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer @],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tco.Other_Pay_Date,
			tco.Other_pay_Date,
			tco.Other_Pay_Quantity,
			tco.Other_Pay_Quantity AS hours_worked,
			0 as Actual_Work_Hours,
			0 as is_worked_hours,
			tco.Other_Pay_Total_Gross,
			pt.Pay_Type,
			pt.Description,
			pt.Is_Regular_Pay,
			tco.Is_Taxable,
			pt.Is_Overtime_Pay,
			pt.Is_Vacation,
			ps.Last_Name,
			ps.ssn,
			tch.Eor_Employee_Id,
			sloc.Country,
			'tc_other_pay' as source
			from capspay.pr_invoice_group ig (nolock)
			join capspay.pr_invoice inv (nolock)
			on ig.invoice_group_id = inv.invoice_group_id
			and ig.is_deleted = 0
			and inv.is_deleted = 0
			and ig.Is_Sent_To_Accounting = 1
			and YEAR(ig.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			join capspay.ps_pay_sheet ps (nolock)
			on ig.Invoice_Group_Id =ps.Invoice_Group_Id
			and ps.is_deleted = 0
			join capspay.tc_timecard_header tch (nolock)
			on ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted = 0
			join capspay.tc_other_pay tco (nolock)
			on tco.Timecard_Header_Id = tch.Timecard_Header_Id
			and tco.is_deleted = 0
			and tco.Is_Taxable = 1
			join capspay.pr_pay_type pt (nolock)
			on tco.Pay_Type_Id = pt.Pay_Type_Id
			and pt.is_deleted = 0
			join capspay.Hg_Schedule_Occupation hsco (nolock)
			on tco.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
			and hsco.is_deleted = 0
			join capspay.Hg_Schedule sch (nolock)
			on hsco.Schedule_Id = sch.Schedule_Id
			and sch.is_deleted = 0
			join capspay.hg_union_contract ucon (nolock)
			on sch.Union_Contract_Id = ucon.Union_Contract_Id
			and ucon.Is_Deleted = 0
			join capspay.Ax_Union_Local ul (nolock)
			on ucon.Union_Local_Id = ul.Union_Local_Id
			and ul.is_deleted = 0
			join capspay.pa_batch ba (nolock)
			on tch.batch_id = ba.batch_id
			and ba.is_deleted = 0
			join capspay.cl_project proj (nolock)
			on ba.Project_Id = proj.project_id
			and proj.is_deleted = 0
			join capspay.cl_client cli (nolock)
			on proj.client_id = cli.client_id
			and cli.is_deleted = 0
			join capspay.Cl_Client_Type ct (nolock)
			on cli.Client_Type_Id = ct.Client_Type_Id
			join capspay.Su_Location sloc (nolock)
			on tch.Location_Id = sloc.Location_Id
			and sloc.is_deleted = 0
			and sloc.Country = 'CA'
			) details
			group by eor_employee_id, country;

			INSERT into @pretax_calculations
			(
			    eor_employee_id,
			    pay_sheet_id,
			    work_state,
			    work_country,
			    tc_taxable_wages,
			    paysheet_taxable_wages,
			    paysheet_percentage_wages,
			    federal_liability_taxable_wages,
			    state_liability_taxable_wages,
			    k401_amount,
			    s125_amount,
			    k401_allocation,
			    s125_allocation
			)
			select wage.*, 
			ISNULL(k.amount, 0) as [k401_amount], 
			ISNULL(s.amount, 0) as [s125_amount],
			case when wage.tc_taxable_wages = 0 then 0 else ROUND((ISNULL(k.amount, 0) * wage.paysheet_percentage_wages), 2) end as [k401_allocation], 
			case when wage.tc_taxable_wages = 0 then 0 else ROUND((ISNULL(s.amount, 0) * wage.paysheet_percentage_wages), 2) end as [s125_allocation]

			from @tc_taxable_wages wage
			left join @temp401k k
			on wage.Pay_Sheet_Id = k.Pay_Sheet_Id
			left join @s125 s
			on wage.Pay_Sheet_Id = s.Pay_Sheet_Id



			DELETE FROM @pretax_calculations WHERE [k401_amount]=0 and [s125_amount] = 0 and [k401_allocation]=0 and [s125_allocation] =0
			
			INSERT INTO @prorated_pretax
			(
			    Eor_Employee_Id,
			    work_state,
			    work_country,
			    timecard_taxable_wages,
			    k401_allocation,
			    s125_allocation
			)
			SELECT Eor_Employee_Id, work_state, work_country, SUM(isnull(tc_taxable_wages, 0)) AS timecard_taxable_wages, 
			SUM(ISNULL([k401_allocation], 0)) as [k401_allocation],
			SUM(ISNULL([s125_allocation], 0)) as [s125_allocation]
			FROM @pretax_calculations
			GROUP BY Eor_Employee_Id, work_state, work_country;

			INSERT INTO @401kagg
			(Eor_Employee_Id	, amount	)
			select Eor_Employee_Id,sum(amount) amount 
			FROM @temp401k group by Eor_Employee_Id;

			INSERT INTO @s125agg
			(Eor_Employee_Id	, amount	)
			select Eor_Employee_Id,sum(amount) amount 
			FROM @s125 group by Eor_Employee_Id;
		


/* canada / canadian taxable wages */
INSERT INTO @tfinal
(
    Eor_Employee_Id,
    EOR,
    Last_Name,
    First_Name,
    masked_SSN,
    ssn,
    resident_state,
    resident_country,
    Employee_Type,
    Citizen_Status,
    State_Wages,
    Fed_Wages,
    k401,
    S125,
    Fed_Wages_401K_S125,
    State_Wages_minus_Fed_Wages_401K_S125,
    Canadian_Taxable_Wages,
    work_state,
    work_country,
    timecard_taxable_wages,
    k401_allocation,
    s125_allocation,
    Is_Timecard_Data,
    Work_State_Count
)

	    SELECT *

		FROM
		(
        SELECT distinct 
			   tempstate.Eor_Employee_Id,
			   tempstate.corp_code AS 'EOR', 
               tempstate.last_name AS 'Last Name', 
               tempstate.first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(ee_res_list.ssn, 6, 4)) AS 'masked_SSN', 
			   ee_res_list.ssn,
			   ee_res_list.state as resident_state,
			   ee_res_list.country as resident_country,
               tempstate.employee_type AS 'Employee Type', 
               tempstate.citizen_status AS 'Citizen Status', 
               state_amount AS 'State Wages', 
               tempfed.fed_amount AS 'Fed Wages',
			   ISNULL(kag.amount, 0) AS 'k401',
			   ISNULL(sag.amount, 0) AS 'S125',
               tempfed.fed_amount + ISNULL(kag.amount, 0) + ISNULL(sag.amount, 0) AS [Fed Wages + k401 + S125],
			   state_amount - (tempfed.fed_amount + ISNULL(kag.amount, 0) + ISNULL(sag.amount, 0)) AS [State Wages - (Fed Wages + k401 + S125)],
			   ISNULL(canada_taxable_wages.canadian_taxable_wages, 0) as [Canadian_Taxable_Wages],
			   CONVERT(CHAR(15), SPACE(1)) AS work_state,
			   CONVERT(CHAR(25), SPACE(1)) AS work_country,
			   CONVERT(DECIMAL(18, 2), 0) AS [timecard_taxable_wages],
			   CONVERT(DECIMAL(18, 2), 0) AS [k401_allocation],
			   CONVERT(DECIMAL(18, 2), 0) AS s125_allocation,
			   CONVERT(SMALLINT, 0) AS Is_Timecard_Data,
			   CONVERT(INT, 0) AS Work_State_Count
        FROM @tempstate tempstate
             INNER JOIN @tempfed tempfed ON tempstate.Eor_Employee_Id = tempfed.Eor_Employee_Id
			 LEFT JOIN @ee_res_list ee_res_list ON tempstate.Eor_Employee_Id = ee_res_list.Eor_Employee_Id
			 LEFT JOIN @401kagg kag ON tempstate.Eor_Employee_Id = kag.Eor_Employee_Id
			 LEFT JOIN @s125agg sag ON tempstate.Eor_Employee_Id = sag.Eor_Employee_Id
			 LEFT JOIN @canada_taxable_wages canada_taxable_wages on tempstate.Eor_Employee_Id = canada_taxable_wages.Eor_Employee_Id
        WHERE state_amount != fed_amount
              AND RTRIM(LTRIM(LEN(ee_res_list.SSN))) = 9
              AND LEFT(ee_res_list.SSN, 3) != '000'
              AND LEFT(ee_res_list.SSN, 3) != '666'
              AND SUBSTRING(ee_res_list.SSN, 4, 2) != '00'
              AND RIGHT(ee_res_list.SSN, 4) != '0000'
              AND ee_res_list.SSN NOT LIKE '9%'
			  ) agg
		ORDER BY EOR, [Last Name], [First Name];
			
			INSERT into @tlist
			(
			    eor_employee_id
			)
			 SELECT DISTINCT eor_employee_id  from @tfinal where Is_Timecard_Data = 0;

			 INSERT INTO @tfinal (
			 Eor_Employee_Id, work_state, work_country, 
			 [k401_allocation], [s125_allocation], [k401], [S125], Canadian_Taxable_Wages, 
			 timecard_taxable_wages,
			 EOR, [Last_Name], [First_Name], masked_SSN, resident_state, resident_country, [Employee_Type], [Citizen_Status], Is_Timecard_Data
			 )
			 SELECT tax.Eor_Employee_Id, work_state, work_country,    
			 [k401_allocation], s125_allocation,  0,   0,	   0,
			   timecard_taxable_wages,
			   r.Corp_Code, r.Last_Name, r.First_Name, r.masked_ssn, r.State, r.Country, r.Employee_Type, r.Citizen_Status, 1
			 FROM @prorated_pretax tax
			 join @ee_res_list r
			 on tax.Eor_Employee_Id = r.Eor_Employee_Id
			 JOIN @tlist s
			 on tax.Eor_Employee_Id = s.Eor_Employee_Id

			 INSERT 		 into @tdetails
			 (
			     eor_employee_id,
			     State_Wages,
			     Fed_Wages,
			     k401,
			     s125,
			     Fed_Wages_401K_S125,
			     State_Wages_minus_Fed_Wages_401K_S125,
			     Canadian_Taxable_Wages,
			     work_state_count
			 )


			 select eor_employee_id, [State_Wages], [Fed_Wages], [k401], [s125], [t].[Fed_Wages_401K_S125], t.[State_Wages_minus_Fed_Wages_401K_S125], t.[Canadian_Taxable_Wages], CONVERT(int, 0) AS work_state_count
	
			 from  @tfinal t where Is_Timecard_Data = 0

			 UPDATE t
			 SET 
			 t.[State_Wages] = d.[State_Wages], 
			 t.[Fed_Wages] = d.[Fed_Wages], 
			 t.[k401] = d.[k401], 
			 t.[s125] = d.[s125], 
			 t.[Fed_Wages_401K_S125] = d.[Fed_Wages_401K_S125], 
			 t.[State_Wages_minus_Fed_Wages_401K_S125] = d.[State_Wages_minus_Fed_Wages_401K_S125], 
			 t.[Canadian_Taxable_Wages] = d.[Canadian_Taxable_Wages]
			 FROM @tfinal t
			 JOIN @tdetails d
			 on t.Eor_Employee_Id = d.Eor_Employee_Id
			 and t.Is_Timecard_Data = 1


             UPDATE t
			 set work_state_count = list.work_state_count
			 from @tfinal t
			 join
			 (
			 SELECT eor_employee_id, COUNT(*) as work_state_count
			 FROM @tfinal
			 GROUP By Eor_Employee_Id
			 ) list
			 on t.eor_employee_id = list.Eor_Employee_Id


			 -- SELECT * from @tfinal where work_state not in ('NJ', 'PA') and ([k401] + [s125])!=0 order by [EOR], [Last Name], [First Name], masked_SSN, work_state

			 SELECT * from @tfinal where ssn is not null order by [EOR], [Last_Name], [First_Name], masked_SSN, work_state 
--			 select * from @tc_taxable_wages where Eor_Employee_Id = 1817383
			 --select * from @tdetails where Eor_Employee_Id = 1817383
			 -- select * from @tfinal where Eor_Employee_Id = 1817383
			 -- select * from @tempstate where Eor_Employee_Id = 1817383

			 UPDATE tc
			 SET federal_liability_taxable_wages = agg.amount_calculated_on
			 FROM @tc_taxable_wages tc
			 JOIN (SELECT ps.pay_sheet_id, SUM(amount_calculated_on) amount_calculated_on, SUM(taxable_amount) taxable_amount, tax_type
			 FROM capspay.ps_pay_sheet ps (NOLOCK)
			 JOIN capspay.tc_timecard_header tch (NOLOCK)
			 ON ps.pay_sheet_id = tch.pay_sheet_id
			 AND ps.is_deleted = 0
			 AND tch.is_deleted = 0
			 JOIN capspay.ps_eor_tax tax (NOLOCK)
			 ON tch.timecard_header_id = tax.Timecard_Header_Id
			 AND tax.is_deleted = 0
			 AND tax.Is_Employee_Tax = 1
			 AND tax.Tax_Type LIKE '%-FIT-%'
			 GROUP BY ps.Pay_Sheet_Id, tax_type
			 )  agg
			 ON tc.Pay_Sheet_Id = agg.Pay_Sheet_Id

			 UPDATE tc
			 SET state_liability_taxable_wages = agg.amount_calculated_on
			 FROM @tc_taxable_wages tc
			 JOIN (SELECT ps.pay_sheet_id, SUM(amount_calculated_on) amount_calculated_on, SUM(taxable_amount) taxable_amount, tax_type
			 FROM capspay.ps_pay_sheet ps (NOLOCK)
			 JOIN capspay.tc_timecard_header tch (NOLOCK)
			 ON ps.pay_sheet_id = tch.pay_sheet_id
			 AND ps.is_deleted = 0
			 AND tch.is_deleted = 0
			 JOIN capspay.ps_eor_tax tax (NOLOCK)
			 ON tch.timecard_header_id = tax.Timecard_Header_Id
			 AND tax.is_deleted = 0
			 AND tax.Is_Employee_Tax = 1
			 AND tax.Tax_Type LIKE '%-SIT-%'
			 GROUP BY ps.Pay_Sheet_Id, tax_type
			 )  agg
			 ON tc.Pay_Sheet_Id = agg.Pay_Sheet_Id
			 /*
			 select distinct *
			 from (
			 select eor.Corp_Code, ig.invoice_group_id, tch.batch_id, inv.invoice_num, cli.Am_Customer_Num, cli.Client_Name, proj.Proj_Name, ps.check_number, ps.pay_date, ps.Last_Name, ps.First_Name,substring(ps.ssn, 6, 4) as last_4_ssn, paysheet_taxable_wages as timecard_taxable_wages, federal_liability_taxable_wages as fit_wages, state_liability_taxable_wages as sit_wages, federal_liability_taxable_wages / case when paysheet_taxable_wages=0 then null else paysheet_taxable_wages end as fit_wage_to_timecard_taxable_wage_muliple from @tc_taxable_wages w
			 join capspay.ps_pay_sheet ps (nolock)
			 on w.Pay_Sheet_Id = ps.Pay_Sheet_Id
			 and ps.is_deleted = 0
			 join capspay.pr_invoice_group ig (nolock)
			 on ps.Invoice_Group_Id = ig.Invoice_Group_Id
			 and ig.is_deleted = 0
			 join capspay.aa_eor eor (nolock)
			 on ig.eor_id = eor.eor_id
			 join capspay.tc_timecard_header tch (nolock)
			 on ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
			 and tch.is_deleted = 0
			 join capspay.pr_invoice inv (nolock)
			 on ig.Invoice_Group_Id = inv.Invoice_Group_Id
			 and ig.is_deleted= 0
			 join capspay.cl_client cli (nolock)
			 on ig.Client_Id = cli.Client_Id
			 join capspay.Cl_Project proj (nolock)
			 on  ig.Project_Id = proj.Project_Id
			 ) list
			 where fit_wage_to_timecard_taxable_wage_muliple >= 1.4
			 order by list.Pay_Date, list.Batch_Id, list.Check_Number
			 */
END


GO


