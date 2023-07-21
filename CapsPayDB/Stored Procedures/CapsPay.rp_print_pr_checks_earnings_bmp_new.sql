SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings_bmp_New] (
															  @P_Invoice_Group_ID	BIGINT,
															  @P_Pay_Sheet_Id              BIGINT,
															  @P_Is_Separate_Expense_Check BIT,
                                                              @P_Void_Status               INT,
                                                              @P_Return_Rows               BIGINT,
                                                              @P_Check_Page                BIGINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Check_Page INT;
      DECLARE @V_Return_Rows INT;
      DECLARE @V_Offset INT;
	  DECLARE @V_Is_Gtn bit=(select Is_Gtn from #temp_Gtn);
	  --DECLARE @V_Invoice_Group_ID BIGINT=(select invoice_group_id from #temp_Gtn);
      DECLARE @V_Sql NVARCHAR(4000);
	  DECLARE @V_Pay_Year VARCHAR(10)=(SELECT TOP 1 YEAR(pay_date) FROM CapsPay.Ps_Pay_Sheet WHERE Invoice_Group_Id=@P_Invoice_Group_ID);

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual;

      IF OBJECT_ID('tempdb..#tAccrual2') IS NOT NULL
        DROP TABLE #taccrual2

      IF OBJECT_ID('tempdb..#tWorkinger') IS NOT NULL
        DROP TABLE #tWorkinger;

      IF OBJECT_ID('tempdb..#tWorkingert') IS NOT NULL
        DROP TABLE #tWorkingert;

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table;

      IF OBJECT_ID('tempdb..#tWorkingerCons') IS NOT NULL
        DROP TABLE #tWorkingercons;

      IF OBJECT_ID('tempdb..#tmp_gross_lineser') IS NOT NULL
        DROP TABLE #tmp_gross_lineser;

		CREATE TABLE #tmp_gross_lineser
		 (
		 [timecard_gross_id] bigint,
		 [pay_type] varchar(20) NULL,
		 [Timecard_Expense_Id] int NULL,
		 [batch_id] bigint NULL,
		 [pay_type_id] int NULL,
		 [location_id] smallint,
		 [timecard_header_id] bigint,
		 [is_expense] bit NULL,
		 [is_taxable] bit NULL,
		 [union_id] varchar(20) NULL,
		 [occ_desc] varchar(255) NULL,
		 [Work_Start_Date] date NULL,
		 [Work_End_Date] date NULL,
		 [work_state] varchar(20) NULL,
		 [tk1_val] varchar(20) NULL,
		 [calc_rate] decimal(16, 6) NULL,
		 [pay_units] decimal(9, 2) NULL,
		 [pay_amount] decimal(20, 6) NULL,
		 [pension_hours] decimal(9, 2) NULL,
		 [scale] decimal(16, 4) NULL,
		 [pay_sheet_id] bigint NULL,
		 [is_hide_rate] bit,
		 [workState] varchar(20) NULL,
		 [city] varchar(100)
		 )

      IF OBJECT_ID('tempdb..#tresultser') IS NOT NULL
        DROP TABLE #tresultser;

      ----------------------------------------------------------------------------------------------------

	  IF (@V_Is_Gtn=0 AND @P_Invoice_Group_ID IS NULL) 

	  BEGIN
	  INSERT INTO #tmp_gross_lineser

             --Gross
             SELECT          tcg.timecard_gross_id,
                             tcg.pay_type,
                             NULL AS Timecard_Expense_Id,
                             tch.batch_id,
                             tcg.pay_type_id,
                             loc.location_id,
                             tch.timecard_header_id,
                             tcg.is_expense,
                             tcg.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                             tcg.work_state,
                             COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             tcg.g_calc_pay_rate AS calc_rate,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.g_pension_hours AS pension_hours,
                             tcg.scale,
                             tch.pay_sheet_id,
                             tcg.is_hide_rate,
							 tcg.Work_State AS workState,
							 ISNULL(Szip.City,'') AS city
             FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
             INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                         AND tcg.is_deleted = 0
             INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
             -- AND occ.Is_Deleted = 0
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
             INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                   AND loc.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
			LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																		AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																		AND szip.is_deleted=0
			 WHERE           tch.is_deleted = 0
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             UNION ALL
             SELECT          tcg.timecard_gross_id,
                             tcg.pay_type,
                             NULL AS Timecard_Expense_Id,
                             tch.batch_id,
                             tcg.pay_type_id,
                             loc.location_id,
                             tch.timecard_header_id,
                             tcg.is_expense,
                             tcg.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             tcg.work_start_date AS Work_Start_Date,
                             tcg.work_end_date AS Work_End_Date,
                             tcg.work_state,
                             COALESCE(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             tcg.g_calc_pay_rate AS calc_rate,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.g_pension_hours AS pension_hours,
                             tcg.scale,
                             tch.pay_sheet_id,
                             tcg.is_hide_rate,
							 tcg.Work_State AS workState,
							 ISNULL(Szip.City,'') AS city
             FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcg.is_deleted = 0
             INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
             -- AND occ.Is_Deleted = 0
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = isnull(tcg.project_location_id, tch.project_location_id)
             INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
                                                                   AND loc.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
			LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																		AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																		AND szip.is_deleted=0
             WHERE           tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             --Expenses
             UNION ALL
             SELECT          NULL AS timecard_gross_id,
                             exp_def.am_pay_code,
                             tce.timecard_expense_id,
                             tch.batch_id,
                             tce.pay_type_id,
                             loc.location_id,
                             tch.timecard_header_id,
                             tce.is_expense,
                             tce.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             tce.expense_date AS Work_Start_Date,
                             tce.expense_date AS Work_End_Date,
                             loc.loc_state AS work_state,
                             COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             tce.expense_rate AS calc_rate,
                             tce.expense_quantity AS pay_units,
                             tce.expense_amount AS pay_amount,
                             iif(tce.is_fringeable = 1, iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                             scale AS scale,
                             tch.pay_sheet_id,
                             0 AS is_hide_rate,
							 tce.Work_State AS workState,
							 ISNULL(Szip.City,'') AS city
             FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      CapsPay.vw_tc_expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
                                                                  AND tce.is_deleted = 0
             INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
             INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                   AND loc.is_deleted = 0
             INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                     AND un.is_deleted = 0
             INNER JOIN      CapsPay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                 AND exp_def.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
			LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																		AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																		AND szip.is_deleted=0
             WHERE           tch.is_deleted = 0
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                             AND isnull(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT          NULL AS timecard_gross_id,
                              other_pay_def.am_pay_code AS Pay_type,
                              NULL AS Timecard_Expense_Id,
                              tch.batch_id,
                              tco.pay_type_id,
                              loc.location_id,
                              tch.timecard_header_id,
                              tco.is_expense,
                              tco.is_taxable,
                              un.union_id,
                              sched_occ.[description] AS occ_desc,
                              tco.other_pay_date AS Work_Start_Date,
                              tco.other_pay_date AS Work_End_Date,
                              loc.loc_state AS work_state,
                              COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                              tco.other_pay_rate AS calc_rate,
                              tco.other_pay_quantity AS pay_units,
                              tco.other_pay_total_gross AS pay_amount,
                              iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                              scale AS scale,
                              tch.pay_sheet_id,
                              0 AS is_hide_rate,
							 tco.Work_State AS workState,
							 ISNULL(Szip.City,'') AS city
              FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
              INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ( NOLOCK ) ON tco.timecard_header_id = tch.timecard_header_id
                                                                     AND tco.is_deleted = 0
              INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
              INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = tch.project_location_id
              INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
                                                                    AND loc.is_deleted = 0
              INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                      AND un.is_deleted = 0
              INNER JOIN      CapsPay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                          AND other_pay_def.is_deleted = 0
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                 AND tch_tk.is_deleted = 0
			LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																		AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																		AND szip.is_deleted=0
              WHERE           tch.is_deleted = 0
                              AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                              AND isnull(tch.timecard_type_id, 0) != 5 ;
	

			END

			ELSE IF (@V_Is_Gtn=1 AND @P_Invoice_Group_ID IS NOT NULL)
		    
		BEGIN

			  INSERT INTO #tmp_gross_lineser  
					 --Gross
					 SELECT          tcg.timecard_gross_id,
									 tcg.pay_type,
									 NULL AS Timecard_Expense_Id,
									 tch.batch_id,
									 tcg.pay_type_id,
									 loc.location_id,
									 tch.timecard_header_id,
									 tcg.is_expense,
									 tcg.is_taxable,
									 un.union_id,
									 sched_occ.[description] AS occ_desc,
									 isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
									 isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
									 tcg.work_state,
									 COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
									 tcg.g_calc_pay_rate AS calc_rate,
									 tcg.g_hours AS pay_units,
									 tcg.g_gross AS pay_amount,
									 tcg.g_pension_hours AS pension_hours,
									 tcg.scale,
									 tch.pay_sheet_id,
									 tcg.is_hide_rate,
									 tcg.Work_State AS workState,
									 ISNULL(Szip.City,'') AS city
					 FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
					 INNER JOIN Capspay.ps_pay_Sheet ps ON tch.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
					 INNER JOIN      CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
																	AND tcd.is_deleted = 0
					 INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
																				 AND tcd.timecard_day_id = tcg.timecard_day_id
																				 AND tcg.is_deleted = 0
					 INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
					 -- AND occ.Is_Deleted = 0
					 INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																							AND sched_occ.is_deleted = 0
					 INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
																			 AND un.is_deleted = 0
					 INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
					 INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
																		   AND loc.is_deleted = 0
					 LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																						AND tch_tk.is_deleted = 0
					LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																				AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																				AND szip.is_deleted=0
					 WHERE           tch.is_deleted = 0
							AND  Ps.invoice_group_id = @P_Invoice_Group_ID
					 UNION ALL
					 SELECT          tcg.timecard_gross_id,
									 tcg.pay_type,
									 NULL AS Timecard_Expense_Id,
									 tch.batch_id,
									 tcg.pay_type_id,
									 loc.location_id,
									 tch.timecard_header_id,
									 tcg.is_expense,
									 tcg.is_taxable,
									 un.union_id,
									 sched_occ.[description] AS occ_desc,
									 tcg.work_start_date AS Work_Start_Date,
									 tcg.work_end_date AS Work_End_Date,
									 tcg.work_state,
									 COALESCE(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
									 tcg.g_calc_pay_rate AS calc_rate,
									 tcg.g_hours AS pay_units,
									 tcg.g_gross AS pay_amount,
									 tcg.g_pension_hours AS pension_hours,
									 tcg.scale,
									 tch.pay_sheet_id,
									 tcg.is_hide_rate,
									 tcg.Work_State AS workState,
									 ISNULL(Szip.City,'') AS city
					 FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
					 INNER JOIN Capspay.ps_pay_Sheet ps ON tch.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
					 INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
																				 AND tcg.is_deleted = 0
					 INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
					 -- AND occ.Is_Deleted = 0
					 INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																							AND sched_occ.is_deleted = 0
					 INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
																			 AND un.is_deleted = 0
					 INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = isnull(tcg.project_location_id, tch.project_location_id)
					 INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
																		   AND loc.is_deleted = 0
					 LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																						AND tch_tk.is_deleted = 0
					LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																				AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																				AND szip.is_deleted=0
					 WHERE           tch.is_deleted = 0
									 AND tcg.timecard_day_id IS NULL
									AND  Ps.invoice_group_id = @P_Invoice_Group_ID
					 --Expenses
					 UNION ALL
					 SELECT          NULL AS timecard_gross_id,
									 exp_def.am_pay_code,
									 tce.timecard_expense_id,
									 tch.batch_id,
									 tce.pay_type_id,
									 loc.location_id,
									 tch.timecard_header_id,
									 tce.is_expense,
									 tce.is_taxable,
									 un.union_id,
									 sched_occ.[description] AS occ_desc,
									 tce.expense_date AS Work_Start_Date,
									 tce.expense_date AS Work_End_Date,
									 loc.loc_state AS work_state,
									 COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
									 tce.expense_rate AS calc_rate,
									 tce.expense_quantity AS pay_units,
									 tce.expense_amount AS pay_amount,
									 iif(tce.is_fringeable = 1, iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
									 scale AS scale,
									 tch.pay_sheet_id,
									 0 AS is_hide_rate,
									 tce.Work_State AS workState,
									 ISNULL(Szip.City,'') AS city
					 FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
					 INNER JOIN Capspay.ps_pay_Sheet ps ON tch.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
					 INNER JOIN      CapsPay.vw_tc_expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
																		  AND tce.is_deleted = 0
					 INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
					 INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
																		   AND loc.is_deleted = 0
					 INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
					 INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																							AND sched_occ.is_deleted = 0
					 INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
																			 AND un.is_deleted = 0
					 INNER JOIN      CapsPay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.expense_definition_id = tce.expense_definition_id
																						 AND exp_def.is_deleted = 0
					 LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																						AND tch_tk.is_deleted = 0
					LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																				AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																				AND szip.is_deleted=0
					 WHERE           tch.is_deleted = 0
									 AND Ps.invoice_group_id = @P_Invoice_Group_ID
									 AND isnull(tch.timecard_type_id, 0) != 5
					  --Other Pay
					  UNION ALL
					  SELECT          NULL AS timecard_gross_id,
									  other_pay_def.am_pay_code AS Pay_type,
									  NULL AS Timecard_Expense_Id,
									  tch.batch_id,
									  tco.pay_type_id,
									  loc.location_id,
									  tch.timecard_header_id,
									  tco.is_expense,
									  tco.is_taxable,
									  un.union_id,
									  sched_occ.[description] AS occ_desc,
									  tco.other_pay_date AS Work_Start_Date,
									  tco.other_pay_date AS Work_End_Date,
									  loc.loc_state AS work_state,
									  COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
									  tco.other_pay_rate AS calc_rate,
									  tco.other_pay_quantity AS pay_units,
									  tco.other_pay_total_gross AS pay_amount,
									  iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
									  scale AS scale,
									  tch.pay_sheet_id,
									  0 AS is_hide_rate,
									 tco.Work_State AS workState,
									 ISNULL(Szip.City,'') AS city
					  FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
					  INNER JOIN Capspay.ps_pay_Sheet ps ON tch.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
					  INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ( NOLOCK ) ON tco.timecard_header_id = tch.timecard_header_id
																			 AND tco.is_deleted = 0
					  INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
					  INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																							 AND sched_occ.is_deleted = 0
					  INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = tch.project_location_id
					  INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
																			AND loc.is_deleted = 0
					  INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
																			  AND un.is_deleted = 0
					  INNER JOIN      CapsPay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
																								  AND other_pay_def.is_deleted = 0
					  LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																						 AND tch_tk.is_deleted = 0
					LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = proj_loc.state
																				AND proj_loc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																				AND szip.is_deleted=0
					  WHERE           tch.is_deleted = 0
									  AND Ps.invoice_group_id = @P_Invoice_Group_ID
									  AND isnull(tch.timecard_type_id, 0) != 5 ;
			END

	

      CREATE NONCLUSTERED COLUMNSTORE INDEX  Ix_#tmp_gross_lineser_batch_id
        ON #tmp_gross_lineser ( batch_id,pay_type_id,location_id,timecard_header_id,pay_sheet_id );


      CREATE TABLE #tWorkinger
        (
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
		   prod_job_description		VARCHAR(60),
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_negative_adjustment   SMALLINT
        );

      CREATE NONCLUSTERED COLUMNSTORE INDEX Ix_tworking
        ON #tWorkinger ( timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description );

      CREATE TABLE #tWorkingert
        (
           table_id                 INT IDENTITY,
           consecutive_group_id     BIGINT,
           prev_work_end_date       DATE,
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
		   prod_job_description		VARCHAR(60),
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_negative_adjustment   SMALLINT
        );

      CREATE NONCLUSTERED COLUMNSTORE INDEX Ix_tworkingt
        ON #tWorkingert ( timecard_gross_id, prev_work_end_date, work_start_date, work_end_date, union_number, work_state, earnings_description );

      CREATE TABLE #working_table
        (
           table_id                  INT,
           consecutive_sets_id       INT,
           consecutive_subset_id     INT,
           consecutive_group_calc_id INT,
           prev_work_end_date        DATE,
           work_start_date           DATE,
           is_exempt                 BIT
        );

      CREATE TABLE #taccrual
        (
           table_id            INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
		   accrued_hours	   DECIMAL(8,2),
		   taken_hours	   DECIMAL(8,2),
           row_num             INT,
		   Is_Show_Last_Pay_Period_Balance BIT NULL DEFAULT ((0)),
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0))
        )

      CREATE TABLE #taccrual2
        (
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
		   accrued_hours	   DECIMAL(8,2),
		   taken_hours	   DECIMAL(8,2),
		   total_accrued_hours DECIMAL(8, 2),
           rule_id             INT,
		   Is_Show_Last_Pay_Period_Balance BIT NULL DEFAULT ((0)),
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0))
        )

      CREATE TABLE #tWorkingercons
        (
           consecutive_group_id     BIGINT,
		   pay_sheet_id				BIGINT,
           timecard_gross_id        BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_accrual               TINYINT DEFAULT '0',
           accrual_order            TINYINT DEFAULT '0',
           pay_date                 DATE,
           work_state1          VARCHAR(50),
           city1                VARCHAR(100),
           hours1               DECIMAL(8, 2),
		   accrued_hours1       DECIMAL(8,2),
           work_state2          VARCHAR(50),
           city2                VARCHAR(100),
           hours2               DECIMAL(8, 2),
		   accrued_hours2       DECIMAL(8,2),
           work_state3          VARCHAR(50),
           city3                VARCHAR(100),
           hours3               DECIMAL(8, 2),
		   accrued_hours3       DECIMAL(8,2),
		   Is_Show_Last_Pay_Period_Balance1 BIT NULL DEFAULT ((0)),
		   Is_Show_Last_Pay_Period_Balance2 BIT NULL DEFAULT ((0)),
		   Is_Show_Last_Pay_Period_Balance3 BIT NULL DEFAULT ((0)),
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0))
        );

      CREATE NONCLUSTERED COLUMNSTORE INDEX Ix_tworkingcons
        ON #tWorkingercons ( timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here

  /*
  IF (@P_Pay_Sheet_Id IS NULL AND @P_Invoice_Group_ID IS NULL)
        BEGIN
            SELECT work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   earnings_description,
                   tk1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   earnings_amount
            FROM   #tWorkinger;
            RETURN;
        END;
*/

      INSERT INTO #tWorkinger
                  ( pay_sheet_id,
                   timecard_gross_id,
				   prod_job_description,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   sort_order,
                   earnings_description,
                   tk1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   is_hide_rate,
                   earnings_amount,
                   client_check_stub_detail,
                   eor_id,
                   cost_group_id,
                   pay_card_gross_tk1_val,
                   is_negative_adjustment)
      SELECT     DISTINCT
                 tcg.pay_sheet_id,
                 tcg.timecard_gross_id,
				 clb.Description AS prod_job_description,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 union_id AS Union_number,
                 loc.loc_code AS Work_state,
                 pt.sort_order,
                 concat(RTRIM(tcg.occ_desc), '-', pt.description) AS Earnings_description,
                 '' AS Tk1_name,
                 '' AS Tk1_val,
                 tcg.pay_units AS Units,
                 tcg.pension_hours AS Pen_units,
                 (CASE
                    WHEN tcg.scale = 1 THEN
                      tcg.calc_rate
                    ELSE
                      (tcg.calc_rate * tcg.scale)
                  END) AS Rate,
                 tcg.is_hide_rate,
                 tcg.pay_amount AS Earnings_amount,
                 cl.check_stub_detail AS Client_check_stub_detail,
                 ig.eor_id,
                 cl.cost_group_id,
                 tcg.tk1_val AS Pay_card_gross_tk1_val,
                 tcha.is_negative_adjustment
      FROM       #tmp_gross_lineser tcg
      INNER JOIN CapsPay.Pa_Batch ON Pa_Batch.batch_id = tcg.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = Pa_Batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = ig.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                           AND pt.is_deleted = 0
      LEFT JOIN  CapsPay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = cl.tracking_key_set_id
                                                       AND tk_set.is_deleted = 0
      LEFT JOIN  CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tcg.timecard_header_id
                                           AND tce.is_deleted = 0
                                           AND tce.expense_definition_id IS NOT NULL
      LEFT JOIN  CapsPay.As_Expense_Definition exp_def ON exp_def.am_pay_code = tcg.pay_type
                                                          AND tce.expense_definition_id = exp_def.expense_definition_id
                                                          AND exp_def.is_deleted = 0
                                                          AND tcg.timecard_expense_id IS NOT NULL
      LEFT JOIN  CapsPay.Su_Location loc ON tcg.location_id = loc.location_id
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcg.timecard_header_id
	  LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num clb ON clb.Client_Prod_Job_Num_Id = ISNULL(Pa_Batch.Client_Prod_Job_Num_Id,'')
														AND clb.Is_Deleted=0
      WHERE      (@P_Pay_Sheet_Id = tcg.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(tcha.is_void_check, 0))
                 AND (@P_Is_Separate_Expense_Check IS NULL
                       OR (@P_Is_Separate_Expense_Check = 1
                           AND (exp_def.is_allow_pay_sep_check = 1
                                AND tcg.is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND NOT (exp_def.is_allow_pay_sep_check = 1
                                    AND tcg.is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND exp_def.is_allow_pay_sep_check IS NULL));

      IF EXISTS (SELECT 1
                 FROM   #tWorkinger
                 WHERE  client_check_stub_detail = 'dailycc')
        BEGIN
            UPDATE #tWorkinger
            SET    tk1_name = 'Event',
                   tk1_val = ccgd.description
            FROM   #tWorkinger
                   INNER JOIN CapsPay.Cc_Cost_Code ccd ON ccd.eor_id = #tworkinger.eor_id
                                                          AND isnull(ccd.tk1_val, '') = isnull(#tworkinger.pay_card_gross_tk1_val, '')
                                                          AND ccd.is_deleted = 0
                   INNER JOIN CapsPay.Cc_Cost_Group ccg ON ccg.eor_id = #tworkinger.eor_id
                                                           AND ccg.cost_group_id = #tworkinger.cost_group_id
                                                           AND ccg.acct_type = ccd.acct_type
                                                           AND ccg.is_deleted = 0
                   INNER JOIN CapsPay.Cc_Cat_Type cct ON cct.eor_id = #tworkinger.eor_id
                                                         AND cct.is_deleted = 0
                   INNER JOIN CapsPay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_group_id = ccg.cost_group_id
                                                                   AND ccgd.cost_code_id = ccd.cost_code_id
                                                                   AND ccgd.cat_type_id = cct.cat_type_id
                                                                   AND ccgd.is_deleted = 0;
        END;
		IF EXISTS (SELECT 1
                 FROM   #tWorkinger
                 WHERE  client_check_stub_detail = 'dailycpjn')
        BEGIN
            UPDATE #tWorkinger
            SET    tk1_name = 'Venue',
                   tk1_val = prod_job_description
            FROM   #tWorkinger                   
        END;

      INSERT INTO #tWorkingert
      SELECT NULL,
             lag(work_end_date)
               OVER (
                 PARTITION BY union_number, work_state, earnings_description, rate, is_negative_adjustment
                 ORDER BY work_start_date, work_end_date, timecard_gross_id ) Prev_work_end_date,
             *
      FROM   #tWorkinger
      ORDER  BY
        work_start_date,
        work_end_date;

      INSERT INTO #working_table
      SELECT table_id,
             consecutive_group_id,
             row_number()
               OVER (
                 PARTITION BY consecutive_group_id
                 ORDER BY work_start_date ),
             consecutive_group_id,
             prev_work_end_date,
             work_start_date,
             1 AS is_exempt
      FROM   (SELECT dense_rank()
                       OVER (
                         ORDER BY union_number, work_state, earnings_description, rate, is_negative_adjustment ) AS Consecutive_group_id,
                     table_id,
                     prev_work_end_date,
                     pay_sheet_id,
                     timecard_gross_id,
                     work_start_date,
                     work_end_date,
                     union_number,
                     work_state,
                     earnings_description,
                     tk1_name,
                     tk1_val,
                     units,
                     pen_units,
                     rate,
                     is_hide_rate,
                     earnings_amount,
                     client_check_stub_detail,
                     eor_id,
                     cost_group_id,
                     pay_card_gross_tk1_val
              FROM   #tWorkingert) AS Temp1;

      EXEC CapsPay.rp_consecutive_day_grouping;

      UPDATE #tWorkingert
      SET    consecutive_group_id = #working_Table.consecutive_group_calc_id
      FROM   #tWorkingert
             JOIN #working_table ON #tworkingert.table_id = #working_Table.table_id;

      ----------------------------------------------------------
      INSERT INTO #tWorkingercons
                  (consecutive_group_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   sort_order,
                   earnings_description,
                   tk1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   is_hide_rate,
                   earnings_amount,
                   client_check_stub_detail,
                   eor_id,
                   cost_group_id,
                   pay_card_gross_tk1_val)
      SELECT consecutive_group_id,
             pay_sheet_id,
             timecard_gross_id,
             work_start_date,
             work_end_date,
             union_number,
             work_state,
             sort_order,
             earnings_description,
             tk1_name,
             tk1_val,
             units,
             pen_units,
             rate,
             is_hide_rate,
             earnings_amount,
             client_check_stub_detail,
             eor_id,
             cost_group_id,
             pay_card_gross_tk1_val
      FROM   #tWorkingert --, (SELECT @SWGV_n=0) r*/
      ORDER  BY
        work_start_date,
        work_end_date;

		DROP TABLE IF EXISTS #tworking1;

		SELECT DISTINCT workState as work_state,city
		INTO #tworking1
		FROM #tmp_gross_lineser;

	EXEC CapsPay.usp_checkstub_sick_balance @P_Pay_Sheet_Id;

      INSERT INTO #taccrual
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
				   accrued_hours,
				   taken_hours,
				   Is_Show_Last_Pay_Period_Balance,
				   Is_Covid_Sick_Time)
      SELECT employee_accrual_id,
             work_state,
             city,
             hours,
			 accrued_hours,
			 taken_hours,
			 Is_Show_Last_Pay_Period_Balance,
			 Is_Covid_Sick_Time
      FROM   #taccrual2
		WHERE work_state = 'CA'
		AND isnull(city, '') = ''
      ORDER  BY
        work_state

      UPDATE #taccrual
      SET    row_num = iif((table_id % 3) != 0, table_id % 3, 3)


      INSERT INTO #tWorkingercons
                  (is_accrual,
                   pay_date)
      SELECT 1,
             pay_date
      FROM   Capspay.Ps_Pay_Sheet
      WHERE  pay_sheet_id = @P_Pay_Sheet_Id

      INSERT INTO #tWorkingercons
                  (is_accrual,
                   work_state1,
                   city1,
                   hours1,
				   accrued_hours1,
                   Is_Show_Last_Pay_Period_Balance1,
				   work_state2,
                   city2,
                   hours2,
				   accrued_hours2,
				   Is_Show_Last_Pay_Period_Balance2,
                   work_state3,
                   city3,
                   hours3,
				   accrued_hours3,
				   Is_Show_Last_Pay_Period_Balance3)
      SELECT          1,
                      A1.work_state,
                      A1.city,
                      A1.hours,
					  a1.accrued_hours,
                      a1.Is_Show_Last_Pay_Period_Balance,
					  A2.work_state,
                      A2.city,
                      A2.hours,
					  a2.accrued_hours,
                      a2.Is_Show_Last_Pay_Period_Balance,
					  A3.work_state,
                      A3.city,
                      A3.hours,
					  a3.accrued_hours,
					  a3.Is_Show_Last_Pay_Period_Balance
      FROM            #taccrual a1
      LEFT OUTER JOIN #taccrual a2 ON A1.table_id = A2.table_id - 1
                                      AND A1.row_num = A2.row_num - 1
									  AND ISNULL(a2.Is_Covid_Sick_Time,0)=0
      LEFT OUTER JOIN #taccrual a3 ON A1.table_id = A3.table_id - 2
                                      AND A1.row_num = A3.row_num - 2
									  AND ISNULL(a3.Is_Covid_Sick_Time,0)=0
      WHERE           A1.row_num = 1 AND ISNULL(a1.Is_Covid_Sick_Time,0)=0;

      INSERT INTO #tWorkingercons
                  (is_accrual,
                   work_state1,
                   city1,
                   hours1,
				   accrued_hours1,
                   Is_Show_Last_Pay_Period_Balance1,
				   work_state2,
                   city2,
                   hours2,
				   accrued_hours2,
				   Is_Show_Last_Pay_Period_Balance2,
                   work_state3,
                   city3,
                   hours3,
				   accrued_hours3,
				   Is_Show_Last_Pay_Period_Balance3,
				   Is_Covid_Sick_Time)
      SELECT          1,
                      A1.work_state,
                      A1.city,
                      A1.hours,
					  a1.accrued_hours,
                      a1.Is_Show_Last_Pay_Period_Balance,
					  '' AS work_state,
                      '' AS city,
                      0 AS hours,
					  0 AS accrued_hours,
                      0 AS Is_Show_Last_Pay_Period_Balance,
					  '' AS work_state,
                      '' AS city,
                      0 AS hours,
					  0 AS accrued_hours,
					  0 AS Is_Show_Last_Pay_Period_Balance,
					  a1.Is_Covid_Sick_Time
      FROM            #taccrual a1
      WHERE           ISNULL(a1.Is_Covid_Sick_Time,0)=1;

      CREATE TABLE #tresultser
        (
           id                   INT IDENTITY,
		   invoice_group_id     BIGINT,
		   pay_sheet_id			BIGINT,
		   eor_employee_id      INT,
           work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           sort_order           SMALLINT,
           earnings_description VARCHAR(128),
           tk1_name             VARCHAR(50),
           tk1_val              VARCHAR(250),
           units                DECIMAL(18, 2),
           pen_units            DECIMAL(18, 2),
           rate                 DECIMAL(20, 6),
           is_hide_rate         SMALLINT,
           earnings_amount      DECIMAL(20, 6),
           is_accrual           TINYINT DEFAULT '0',
           pay_date             DATE,
           work_state1          VARCHAR(50),
           city1                VARCHAR(100),
           hours1               DECIMAL(8, 2),
		   accrued_hours1       DECIMAL(8,2),
           work_state2          VARCHAR(50),
           city2                VARCHAR(100),
           hours2               DECIMAL(8, 2),
		   accrued_hours2       DECIMAL(8,2),
           work_state3          VARCHAR(50),
           city3                VARCHAR(100),
           hours3               DECIMAL(8, 2),
		   accrued_hours3       DECIMAL(8,2),
		   isShowLastPPBalance1 BIT DEFAULT ((0)),
		   isShowLastPPBalance2 BIT DEFAULT ((0)),
		   isShowLastPPBalance3 BIT DEFAULT ((0)),
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0))
        );

      INSERT INTO #tresultser
      SELECT 
			 ps.invoice_group_id ,
			 ps.pay_sheet_id,		
			 ps.eor_employee_id , 	
			 MIN(twc.work_start_date) AS Work_start_date,
             MAX(twc.work_end_date) AS Work_end_date,
             twc.union_number,
             twc.work_state,
             twc.sort_order,
             twc.earnings_description,
             MAX(twc.tk1_name) AS Tk1_name,
             MAX(twc.tk1_val) AS Tk1_val,
             SUM(twc.units) AS Units,
             SUM(twc.pen_units) AS Pen_units,
             MAX(twc.rate) AS Rate,
             twc.is_hide_rate,
             SUM(twc.earnings_amount) AS Earnings_amount,
             twc.is_accrual,
             twc.pay_date,
             twc.work_state1,
             twc.city1,
             twc.hours1,
			 twc.accrued_hours1,
             twc.work_state2,
             twc.city2,
             twc.hours2,
             twc.accrued_hours2,
			 twc.work_state3,
             twc.city3,
             twc.hours3,
			 twc.accrued_hours3,
			 twc.Is_Show_Last_Pay_Period_Balance1,
			 twc.Is_Show_Last_Pay_Period_Balance2,
			 twc.Is_Show_Last_Pay_Period_Balance3,
			 twc.Is_Covid_Sick_Time
      FROM   #tWorkingercons twc
	  LEFT JOIN capspay.ps_pay_sheet ps ON ps.pay_sheet_id = twc.pay_sheet_id
      WHERE  twc.is_accrual = 0
              OR (twc.is_accrual = 1
                  AND (twc.pay_date IS NOT NULL
                        OR twc.work_state1 IS NOT NULL))
      GROUP  BY
        twc.union_number,
        twc.work_state,
        twc.sort_order,
        twc.earnings_description,
        twc.is_hide_rate,
        twc.consecutive_group_id,
        twc.is_accrual,
        twc.accrual_order,
        twc.pay_date,
        twc.work_state1,
        twc.city1,
        twc.hours1,
		twc.accrued_hours1,
        twc.work_state2,
        twc.city2,
        twc.hours2,
        twc.accrued_hours2,
		twc.work_state3,
        twc.city3,
        twc.hours3,
		twc.accrued_hours3,
		twc.Is_Show_Last_Pay_Period_Balance1,
		twc.Is_Show_Last_Pay_Period_Balance2,
		twc.Is_Show_Last_Pay_Period_Balance3,
		twc.Is_Covid_Sick_Time,
		ps.invoice_group_id ,
		ps.pay_sheet_id,		
		ps.eor_employee_id ,
		twc.work_start_date
      ORDER  BY
        twc.is_accrual,
        twc.work_start_date,
        twc.is_hide_rate,
        twc.sort_order,
		twc.Is_Covid_Sick_Time;

      SET @V_Check_Page = (CASE
                             WHEN @P_Check_Page IS NULL
                                   OR @P_Check_Page < 1 THEN
                               1
                             ELSE
                               @P_Check_Page
                           END);
      SET @V_Return_Rows = (CASE
                              WHEN @P_Return_Rows IS NULL THEN
                                1000
                              ELSE
                                @P_Return_Rows
                            END);
							
							
							
	 --PRINT @V_Pay_Year
      SET @V_Offset = ((@V_Check_Page - 1) * @V_Return_Rows);
      SET @V_Sql = concat('Select *,'+@V_Pay_Year+' AS Pay_Year From #tresultser Order By id OFFSET ', @V_Offset, ' ROWS FETCH NEXT ', @V_Return_Rows, ' ROWS ONLY');
	  --PRINT @V_Pay_Year
      --Print(@V_Sql)
      EXEC sp_executesql
        @Statement = @V_Sql;

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tresultser') IS NOT NULL
        DROP TABLE #tresultser;

      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual;

      IF OBJECT_ID('tempdb..#tWorkinger') IS NOT NULL
        DROP TABLE #tWorkinger;

      IF OBJECT_ID('tempdb..#tWorkingert') IS NOT NULL
        DROP TABLE #tWorkingert;

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table;

      IF OBJECT_ID('tempdb..#tWorkingerCons') IS NOT NULL
        DROP TABLE #tWorkingercons;
  ----------------------------------------------------------------------------------------------------
  END;

GO


