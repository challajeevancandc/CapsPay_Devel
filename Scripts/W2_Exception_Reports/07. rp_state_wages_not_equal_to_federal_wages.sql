		SET ANSI_NULLS ON;
		GO
		SET QUOTED_IDENTIFIER OFF;
		GO

		/*
		rp_state_wages_not_equal_to_federal_wages.sql
		State Wages Not Equal to Federal Wages
		*/


        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        IF OBJECT_ID('tempdb..#tc_taxable_wages') IS NOT NULL
            DROP TABLE #tc_taxable_wages;
        IF OBJECT_ID('tempdb..#pretax_calculations') IS NOT NULL
            DROP TABLE #pretax_calculations;
        IF OBJECT_ID('tempdb..#prorated_pretax') IS NOT NULL
            DROP TABLE #prorated_pretax
        IF OBJECT_ID('tempdb..#tempstate') IS NOT NULL
            DROP TABLE #tempstate;
        IF OBJECT_ID('tempdb..#tempfed') IS NOT NULL
            DROP TABLE #tempfed;
        IF OBJECT_ID('tempdb..#temp401k') IS NOT NULL
            DROP TABLE #temp401k;
        IF OBJECT_ID('tempdb..[#401kagg]') IS NOT NULL
            DROP TABLE [#401kagg];
        IF OBJECT_ID('tempdb..[#401k]') IS NOT NULL
            DROP TABLE [#401k];
        IF OBJECT_ID('tempdb..[#s125agg]') IS NOT NULL
            DROP TABLE [#s125agg];
        IF OBJECT_ID('tempdb..[#s125]') IS NOT NULL
            DROP TABLE [#s125];
        IF OBJECT_ID('tempdb..#ee_res_list') IS NOT NULL
            DROP TABLE #ee_res_list;
        IF OBJECT_ID('tempdb..#canada_taxable_wages') IS NOT NULL
            DROP TABLE #canada_taxable_wages;
        IF OBJECT_ID('tempdb..#tfinal') IS NOT NULL
            DROP TABLE #tfinal;
        IF OBJECT_ID('tempdb..#tdetails') IS NOT NULL
            DROP TABLE #tdetails;
        IF OBJECT_ID('tempdb..#tlist') IS NOT NULL
            DROP TABLE #tlist;

        SELECT aa_eor.corp_code, 
               mast.last_name, 
               mast.first_name, 
               mast.ssn, 
               empType.employee_type, 
               mast.citizen_status, 
               paysht.eor_employee_Id, 
               SUM(pstax.Amount_calculated_on) AS state_amount
        INTO #tempstate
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

        SELECT paysht.Eor_Employee_id, 
               SUM(pstax.Amount_calculated_on) fed_amount
        INTO #tempfed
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

		CREATE NONCLUSTERED INDEX [IX_employee_id]
		ON #tempfed ([Eor_Employee_id],[fed_amount])

        SELECT Eor_Employee_id, 
			   pay_sheet_id,
               SUM(ISNULL(amount, 0)) amount
        INTO #temp401k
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

        SELECT paysht.Eor_Employee_id, 
		       paysht.Pay_Sheet_Id,
               SUM(ISNULL(ded.amount, 0)) amount
        INTO #s125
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
		INTO #ee_res_list
		FROM
		(
			SELECT Eor_Employee_Id
			FROM #tempstate
			UNION ALL
			SELECT eor_employee_id 
			FROM #tempfed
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
			select eor_employee_id, pay_sheet_id, work_state, work_country, sum(g_gross) as tc_taxable_wages, CONVERT(DECIMAL(18, 2), 0) AS paysheet_taxable_wages,
			CONVERT(DECIMAL(12, 8), 0) AS paysheet_percentage_wages, 
			CONVERT(DECIMAL(16, 2), 0) AS federal_liability_taxable_wages,
			CONVERT(DECIMAL(16, 2), 0) AS state_liability_taxable_wages
			into #tc_taxable_wages
			FROM
			(
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer #],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tcg.Work_Start_Date,
			tcg.Work_End_Date,
			tcg.G_Hours,
			CASE 
				WHEN tcg.work_start_date != work_end_date AND tcg.g_hours = 1  AND (pt.Is_Regular_Pay = 1 or pt.Is_Overtime_Pay = 1) THEN (DATEDIFF(d, tcg.Work_Start_Date, tcg.work_end_date) + 1) * 8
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
			cli.Am_Customer_Num as [Customer #],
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
			cli.Am_Customer_Num as [Customer #],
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
			FROM #tc_taxable_wages w
			JOIN
			(
			SELECT Pay_Sheet_Id, SUM(ISNULL(tc_taxable_wages, 0)) paysheet_taxable_wages
			FROM #tc_taxable_wages w
			GROUP BY Pay_Sheet_Id
			) agg 
			ON  w.Pay_Sheet_Id = agg.Pay_Sheet_Id;

			UPDATE w
			SET paysheet_percentage_wages = CASE WHEN paysheet_taxable_wages = 0 THEN 0 ELSE tc_taxable_wages / paysheet_taxable_wages END
			FROM #tc_taxable_wages w;


			/* canada / canadian taxable wages */
			select eor_employee_id, country, sum(g_gross) as canadian_taxable_wages
			into #canada_taxable_wages
			FROM
			(
			select 
			ig.pay_date,
			ba.batch_id,
			cli.Client_Parent_Id,
			cli.client_id,
			cli.Am_Customer_Num as [Customer #],
			cli.Client_Name, 
			ct.Client_Type,
			ul.Union_Id,
			tch.Rate_Units,
			tcg.Work_Start_Date,
			tcg.Work_End_Date,
			tcg.G_Hours,
			CASE 
				WHEN tcg.work_start_date != work_end_date AND tcg.g_hours = 1  AND (pt.Is_Regular_Pay = 1 or pt.Is_Overtime_Pay = 1) THEN (DATEDIFF(d, tcg.Work_Start_Date, tcg.work_end_date) + 1) * 8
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
			cli.Am_Customer_Num as [Customer #],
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
			cli.Am_Customer_Num as [Customer #],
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


			select wage.*, 
			ISNULL(k.amount, 0) as [401k_amount], 
			ISNULL(s.amount, 0) as [s125_amount],
			case when wage.tc_taxable_wages = 0 then 0 else ROUND((ISNULL(k.amount, 0) * wage.paysheet_percentage_wages), 2) end as [401k_allocation], 
			case when wage.tc_taxable_wages = 0 then 0 else ROUND((ISNULL(s.amount, 0) * wage.paysheet_percentage_wages), 2) end as [s125_allocation]
			into #pretax_calculations
			from #tc_taxable_wages wage
			left join #temp401k k
			on wage.Pay_Sheet_Id = k.Pay_Sheet_Id
			left join #s125 s
			on wage.Pay_Sheet_Id = s.Pay_Sheet_Id

			DELETE FROM #pretax_calculations WHERE [401k_amount]=0 and [s125_amount] = 0 and [401k_allocation]=0 and [s125_allocation] =0
			SELECT Eor_Employee_Id, work_state, work_country, SUM(isnull(tc_taxable_wages, 0)) AS timecard_taxable_wages, 
			SUM(ISNULL([401k_allocation], 0)) as [401k_allocation],
			SUM(ISNULL([s125_allocation], 0)) as [s125_allocation]
			INTO #prorated_pretax
			FROM #pretax_calculations
			GROUP BY Eor_Employee_Id, work_state, work_country;


			select Eor_Employee_Id,sum(amount) amount into [#401Kagg] from #temp401k group by Eor_Employee_Id;
			select Eor_Employee_Id,sum(amount) amount into [#s125agg] from #s125 group by Eor_Employee_Id;
			



/* canada / canadian taxable wages */
	    SELECT *
		INTO #tfinal
		FROM
		(
        SELECT distinct 
			   #tempstate.Eor_Employee_Id,
			   #tempstate.corp_code AS 'EOR', 
               #tempstate.last_name AS 'Last Name', 
               #tempstate.first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(#ee_res_list.ssn, 6, 4)) AS 'masked_SSN', 
			   #ee_res_list.ssn,
			   #ee_res_list.state as resident_state,
			   #ee_res_list.country as resident_country,
               #tempstate.employee_type AS 'Employee Type', 
               #tempstate.citizen_status AS 'Citizen Status', 
               state_amount AS 'State Wages', 
               #tempfed.fed_amount AS 'Fed Wages',
			   ISNULL(kag.amount, 0) AS '401K',
			   ISNULL(sag.amount, 0) AS 'S125',
               #tempfed.fed_amount + ISNULL(kag.amount, 0) + ISNULL(sag.amount, 0) AS [Fed Wages + 401K + S125],
			   state_amount - (#tempfed.fed_amount + ISNULL(kag.amount, 0) + ISNULL(sag.amount, 0)) AS [State Wages - (Fed Wages + 401K + S125)],
			   ISNULL(#canada_taxable_wages.canadian_taxable_wages, 0) as [Canadian Taxable Wages],
			   CONVERT(CHAR(15), SPACE(1)) AS work_state,
			   CONVERT(CHAR(25), SPACE(1)) AS work_country,
			   CONVERT(DECIMAL(18, 2), 0) AS [timecard_taxable_wages],
			   CONVERT(DECIMAL(18, 2), 0) AS [401k_allocation],
			   CONVERT(DECIMAL(18, 2), 0) AS s125_allocation,
			   CONVERT(SMALLINT, 0) AS Is_Timecard_Data,
			   CONVERT(INT, 0) AS Work_State_Count
        FROM #tempstate
             INNER JOIN #tempfed ON #tempstate.Eor_Employee_Id = #tempfed.Eor_Employee_Id
			 LEFT JOIN #ee_res_list ON #tempstate.Eor_Employee_Id = #ee_res_list.Eor_Employee_Id
			 LEFT JOIN [#401kagg] kag ON #tempstate.Eor_Employee_Id = kag.Eor_Employee_Id
			 LEFT JOIN [#s125agg] sag ON #tempstate.Eor_Employee_Id = sag.Eor_Employee_Id
			 LEFT JOIN #canada_taxable_wages on #tempstate.Eor_Employee_Id = #canada_taxable_wages.Eor_Employee_Id
        WHERE state_amount != fed_amount
              AND RTRIM(LTRIM(LEN(#ee_res_list.SSN))) = 9
              AND LEFT(#ee_res_list.SSN, 3) != '000'
              AND LEFT(#ee_res_list.SSN, 3) != '666'
              AND SUBSTRING(#ee_res_list.SSN, 4, 2) != '00'
              AND RIGHT(#ee_res_list.SSN, 4) != '0000'
              AND #ee_res_list.SSN NOT LIKE '9%'
			  ) agg
		ORDER BY EOR, [Last Name], [First Name];
			
			 SELECT DISTINCT eor_employee_id into #tlist from #tfinal where Is_Timecard_Data = 0;

			 INSERT INTO #tfinal (
			 Eor_Employee_Id, work_state, work_country, 
			 [401k_allocation], [s125_allocation], [401K], [S125], [Canadian Taxable Wages], 
			 timecard_taxable_wages,
			 EOR, [Last Name], [First Name], masked_SSN, resident_state, resident_country, [Employee Type], [Citizen Status], Is_Timecard_Data
			 )
			 SELECT tax.Eor_Employee_Id, work_state, work_country,    
			 [401k_allocation], s125_allocation,  0,   0,	   0,
			   timecard_taxable_wages,
			   r.Corp_Code, r.Last_Name, r.First_Name, r.masked_ssn, r.State, r.Country, r.Employee_Type, r.Citizen_Status, 1
			 FROM #prorated_pretax tax
			 join #ee_res_list r
			 on tax.Eor_Employee_Id = r.Eor_Employee_Id
			 JOIN #tlist s
			 on tax.Eor_Employee_Id = s.Eor_Employee_Id

			 
			 select eor_employee_id, [State Wages], [Fed Wages], [401k], [s125], [Fed Wages + 401K + S125], t.[State Wages - (Fed Wages + 401K + S125)], t.[Canadian Taxable Wages], CONVERT(int, 0) AS work_state_count
			 into #tdetails
			 from  #tfinal t where Is_Timecard_Data = 0

			 UPDATE t
			 SET 
			 t.[State Wages] = d.[State Wages], 
			 t.[Fed Wages] = d.[Fed Wages], 
			 t.[401k] = d.[401k], 
			 t.[s125] = d.[s125], 
			 t.[Fed Wages + 401K + S125] = d.[Fed Wages + 401K + S125], 
			 t.[State Wages - (Fed Wages + 401K + S125)] = d.[State Wages - (Fed Wages + 401K + S125)], 
			 t.[Canadian Taxable Wages] = d.[Canadian Taxable Wages]
			 FROM #tfinal t
			 JOIN #tdetails d
			 on t.Eor_Employee_Id = d.Eor_Employee_Id
			 and t.Is_Timecard_Data = 1


             UPDATE t
			 set work_state_count = list.work_state_count
			 from #tfinal t
			 join
			 (
			 SELECT eor_employee_id, COUNT(*) as work_state_count
			 FROM #tfinal
			 GROUP By Eor_Employee_Id
			 ) list
			 on t.eor_employee_id = list.Eor_Employee_Id


			 -- SELECT * from #tfinal where work_state not in ('NJ', 'PA') and ([401k] + [s125])!=0 order by [EOR], [Last Name], [First Name], masked_SSN, work_state

			 SELECT * from #tfinal where ssn is not null order by [EOR], [Last Name], [First Name], masked_SSN, work_state 
--			 select * from #tc_taxable_wages where Eor_Employee_Id = 1817383
			 --select * from #tdetails where Eor_Employee_Id = 1817383
			 -- select * from #tfinal where Eor_Employee_Id = 1817383
			 -- select * from #tempstate where Eor_Employee_Id = 1817383

			 update tc
			 set federal_liability_taxable_wages = agg.amount_calculated_on
			 from #tc_taxable_wages tc
			 join (select ps.pay_sheet_id, SUM(amount_calculated_on) amount_calculated_on, SUM(taxable_amount) taxable_amount, tax_type
			 from capspay.ps_pay_sheet ps (nolock)
			 join capspay.tc_timecard_header tch (nolock)
			 on ps.pay_sheet_id = tch.pay_sheet_id
			 and ps.is_deleted = 0
			 and tch.is_deleted = 0
			 join capspay.ps_eor_tax tax (nolock)
			 on tch.timecard_header_id = tax.Timecard_Header_Id
			 and tax.is_deleted = 0
			 and tax.Is_Employee_Tax = 1
			 and tax.Tax_Type like '%-FIT-%'
			 group by ps.Pay_Sheet_Id, tax_type
			 )  agg
			 on tc.Pay_Sheet_Id = agg.Pay_Sheet_Id

			 update tc
			 set state_liability_taxable_wages = agg.amount_calculated_on
			 from #tc_taxable_wages tc
			 join (select ps.pay_sheet_id, SUM(amount_calculated_on) amount_calculated_on, SUM(taxable_amount) taxable_amount, tax_type
			 from capspay.ps_pay_sheet ps (nolock)
			 join capspay.tc_timecard_header tch (nolock)
			 on ps.pay_sheet_id = tch.pay_sheet_id
			 and ps.is_deleted = 0
			 and tch.is_deleted = 0
			 join capspay.ps_eor_tax tax (nolock)
			 on tch.timecard_header_id = tax.Timecard_Header_Id
			 and tax.is_deleted = 0
			 and tax.Is_Employee_Tax = 1
			 and tax.Tax_Type like '%-SIT-%'
			 group by ps.Pay_Sheet_Id, tax_type
			 )  agg
			 on tc.Pay_Sheet_Id = agg.Pay_Sheet_Id

			 select distinct *
			 from (
			 select eor.Corp_Code, ig.invoice_group_id, tch.batch_id, inv.invoice_num, cli.Am_Customer_Num, cli.Client_Name, proj.Proj_Name, ps.check_number, ps.pay_date, ps.Last_Name, ps.First_Name,substring(ps.ssn, 6, 4) as last_4_ssn, paysheet_taxable_wages as timecard_taxable_wages, federal_liability_taxable_wages as fit_wages, state_liability_taxable_wages as sit_wages, federal_liability_taxable_wages / case when paysheet_taxable_wages=0 then null else paysheet_taxable_wages end as fit_wage_to_timecard_taxable_wage_muliple from #tc_taxable_wages w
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


