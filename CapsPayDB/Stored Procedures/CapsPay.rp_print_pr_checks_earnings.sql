SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings] @P_Invoice_Group_ID BIGINT,
														 @P_Pay_Sheet_Id              BIGINT,
                                                         @P_Is_Separate_Expense_Check BIT,
                                                         @P_Void_Status               INT,
                                                         @P_Return_Rows               BIGINT,
                                                         @P_Check_Page                BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      --DECLARE @V_Check_Page BIGINT
      --DECLARE @V_Return_Rows BIGINT
      DECLARE @V_Offset BIGINT
      DECLARE @V_Sql NVARCHAR(4000)

	  DECLARE @V_Invoice_Group_ID	       BIGINT = @P_Invoice_Group_ID;
	  DECLARE @V_Pay_Sheet_Id              BIGINT = @P_Pay_Sheet_Id;
      DECLARE @V_Is_Separate_Expense_Check BIT	  = @P_Is_Separate_Expense_Check;
      DECLARE @V_Void_Status               INT	  = @P_Void_Status;
      DECLARE @V_Return_Rows               BIGINT = @P_Return_Rows;
      DECLARE @V_Check_Page                BIGINT = @P_Check_Page;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables      
      IF OBJECT_ID('tempdb..#tworking1') IS NOT NULL
        DROP TABLE #tworking1

      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual

      IF OBJECT_ID('tempdb..#tAccrual2') IS NOT NULL
        DROP TABLE #taccrual2

      IF OBJECT_ID('tempdb..#tmp_gross_lines1') IS NOT NULL
        DROP TABLE #tmp_gross_lines1

      IF OBJECT_ID('tempdb..#tresultser') IS NOT NULL
        DROP TABLE #tresultser

      ----------------------------------------------------------------------------------------------------
		CREATE TABLE #tmp_gross_lines1
		 (
		 [timecard_gross_id] bigint,
		 [batch_id] bigint NULL,
		 [pay_type_id] int NULL,
		 [location_id] int,
		 [project_location_id] int,
		 [timecard_header_id] bigint,
		 
		 --[pay_type] varchar(20) NULL,
		 --[Timecard_Expense_Id] int NULL,
		 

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
		 [is_hide_rate] bit--,
		 --[workState] varchar(20) NULL,
		 --[city] varchar(100)
		 );

      if (@V_Invoice_Group_Id is not null)
	  BEGIN
      INSERT INTO   #tmp_gross_lines1
      --FROM   (
             --Gross
             SELECT          Tcg.timecard_gross_id,
                             Tch.batch_id,
                             Tcg.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tcg.is_expense,
                             Tcg.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             ISNULL(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                             ISNULL(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                             Tcg.work_state,
                             COALESCE(Tcg.tk1_val, Tcd.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tcg.g_calc_pay_rate AS Calc_rate,
                             Tcg.g_hours AS Pay_units,
                             Tcg.g_gross AS Pay_amount,
                             Tcg.g_pension_hours AS Pension_hours,
                             Tcg.scale,
                             Tch.pay_sheet_id,
                             Tcg.is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                            AND Tcd.is_deleted = 0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                                         AND Tcg.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tcg.occupation_id
             --   AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tcg.union_local_id
                                                                     AND Un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON Proj_loc.project_location_id = Tcg.project_location_id
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON Loc.location_id = Proj_loc.location_id
                                                                 AND Loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           ps.is_deleted = 0
                             AND ps.Invoice_Group_Id = @V_Invoice_Group_Id

             INSERT INTO   #tmp_gross_lines1
             SELECT          Tcg.timecard_gross_id,
                             Tch.batch_id,
                             Tcg.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tcg.is_expense,
                             Tcg.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tcg.work_start_date AS Work_start_date,
                             Tcg.work_end_date AS Work_end_date,
                             Tcg.work_state,
                             COALESCE(Tcg.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tcg.g_calc_pay_rate AS Calc_rate,
                             Tcg.g_hours AS Pay_units,
                             Tcg.g_gross AS Pay_amount,
                             Tcg.g_pension_hours AS Pension_hours,
                             Tcg.scale,
                             Tch.pay_sheet_id,
                             Tcg.is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                         AND Tcg.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tcg.occupation_id
             --AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tcg.union_local_id
                                                                     AND Un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON Proj_loc.project_location_id = Tcg.project_location_id
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON Loc.location_id = Proj_loc.location_id
                                                                 AND Loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           ps.is_deleted = 0
                             AND Tcg.timecard_day_id IS NULL
                             AND ps.Invoice_Group_Id = @V_Invoice_Group_Id
             --Expenses
             INSERT INTO   #tmp_gross_lines1
             SELECT          NULL AS Timecard_gross_id,
                             Tch.batch_id,
                             Tce.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tce.is_expense,
                             Tce.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tce.expense_date AS Work_start_date,
                             Tce.expense_date AS Work_end_date,
                             Loc.loc_state AS Work_state,
                             COALESCE(Tce.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tce.expense_rate AS Calc_rate,
                             Tce.expense_quantity AS Pay_units,
                             Tce.expense_amount AS Pay_amount,
                             IIF(Tce.is_fringeable = 1, IIF(Tce.expense_quantity = 0, 1.0, Tce.expense_quantity), 0) AS Pension_hours,
                             scale AS Scale,
                             Tch.pay_sheet_id,
                             0 AS Is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      Capspay.Tc_Expense tce ( NOLOCK ) ON Tce.timecard_header_id = Tch.timecard_header_id
                                                                  AND Tce.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON Proj_loc.project_location_id = Tce.project_location_id
             INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON Loc.location_id = Tce.location_id
                                                                   AND Loc.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tch.occupation_id
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tch.union_local_id
                                                                     AND Un.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           ps.is_deleted = 0
                             AND ps.Invoice_Group_Id = @V_Invoice_Group_Id
                             AND ISNULL(Tch.timecard_type_id, 0) != 5;
              --Other Pay
              INSERT INTO   #tmp_gross_lines1
              SELECT          NULL AS Timecard_gross_id,
                              Tch.batch_id,
                              Tco.pay_type_id,
                              Loc.location_id,
                              Proj_loc.project_location_id,
                              Tch.timecard_header_id,
                              Tco.is_expense,
                              Tco.is_taxable,
                              Un.union_id,
                              Sched_occ.[description] AS Occ_desc,
                              Tco.other_pay_date AS Work_start_date,
                              Tco.other_pay_date AS Work_end_date,
                              Loc.loc_state AS Work_state,
                              COALESCE(Tco.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                              Tco.other_pay_rate AS Calc_rate,
                              Tco.other_pay_quantity AS Pay_units,
                              Tco.other_pay_total_gross AS Pay_amount,
                              IIF(Tco.is_fringeable = 1, IIF(Tco.other_pay_quantity = 0, 1.0, Tco.other_pay_quantity), 0) AS Pension_hours,
                              scale AS Scale,
                              Tch.pay_sheet_id,
                              0 AS Is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id AND tch.is_deleted=0
              INNER JOIN      Capspay.Tc_Other_Pay tco ( NOLOCK ) ON Tco.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tco.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tch.occupation_id
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                     AND Sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON Proj_loc.project_location_id = Tch.project_location_id
              INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON Loc.location_id = Proj_loc.location_id
                                                                    AND Loc.is_deleted = 0
              INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tch.union_local_id
                                                                      AND Un.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                 AND Tch_tk.is_deleted = 0
              WHERE           ps.is_deleted = 0
                             AND ps.Invoice_Group_Id = @V_Invoice_Group_Id
                              AND ISNULL(Tch.timecard_type_id, 0) != 5--) AS A;

	END
	ELSE
	BEGIN
      INSERT INTO   #tmp_gross_lines1
      --FROM   (
             --Gross
             SELECT          Tcg.timecard_gross_id,
                             Tch.batch_id,
                             Tcg.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tcg.is_expense,
                             Tcg.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             ISNULL(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                             ISNULL(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                             Tcg.work_state,
                             COALESCE(Tcg.tk1_val, Tcd.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tcg.g_calc_pay_rate AS Calc_rate,
                             Tcg.g_hours AS Pay_units,
                             Tcg.g_gross AS Pay_amount,
                             Tcg.g_pension_hours AS Pension_hours,
                             Tcg.scale,
                             Tch.pay_sheet_id,
                             Tcg.is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                            AND Tcd.is_deleted = 0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                                         AND Tcg.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tcd.occupation_id, Tch.occupation_id)
             --   AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = ISNULL(Tcg.union_local_id, Tch.union_local_id)
                                                                     AND Un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON Proj_loc.project_location_id = COALESCE(Tcg.project_location_id, Tcd.project_location_id, Tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON Loc.location_id = COALESCE(Proj_loc.location_id, Tcd.location_id)
                                                                 AND Loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           ps.is_deleted = 0
                             AND ps.pay_sheet_id = @V_Pay_Sheet_Id

             INSERT INTO   #tmp_gross_lines1
             SELECT          Tcg.timecard_gross_id,
                             Tch.batch_id,
                             Tcg.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tcg.is_expense,
                             Tcg.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tcg.work_start_date AS Work_start_date,
                             Tcg.work_end_date AS Work_end_date,
                             Tcg.work_state,
                             COALESCE(Tcg.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tcg.g_calc_pay_rate AS Calc_rate,
                             Tcg.g_hours AS Pay_units,
                             Tcg.g_gross AS Pay_amount,
                             Tcg.g_pension_hours AS Pension_hours,
                             Tcg.scale,
                             Tch.pay_sheet_id,
                             Tcg.is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                         AND Tcg.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tch.occupation_id)
             --AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = ISNULL(Tcg.union_local_id, Tch.union_local_id)
                                                                     AND Un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON Proj_loc.project_location_id = ISNULL(Tcg.project_location_id, Tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON Loc.location_id = Proj_loc.location_id
                                                                 AND Loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           ps.is_deleted = 0
                             AND Tcg.timecard_day_id IS NULL
                             AND ps.pay_sheet_id = @V_Pay_Sheet_Id
             --Expenses
             INSERT INTO   #tmp_gross_lines1
             SELECT          NULL AS Timecard_gross_id,
                             Tch.batch_id,
                             Tce.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tce.is_expense,
                             Tce.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tce.expense_date AS Work_start_date,
                             Tce.expense_date AS Work_end_date,
                             Loc.loc_state AS Work_state,
                             COALESCE(Tce.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tce.expense_rate AS Calc_rate,
                             Tce.expense_quantity AS Pay_units,
                             Tce.expense_amount AS Pay_amount,
                             IIF(Tce.is_fringeable = 1, IIF(Tce.expense_quantity = 0, 1.0, Tce.expense_quantity), 0) AS Pension_hours,
                             scale AS Scale,
                             Tch.pay_sheet_id,
                             0 AS Is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      Capspay.Tc_Expense tce ( NOLOCK ) ON Tce.timecard_header_id = Tch.timecard_header_id
                                                                  AND Tce.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON Proj_loc.project_location_id = ISNULL(Tce.project_location_id, Tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON Loc.location_id = COALESCE(Tce.location_id, Proj_loc.location_id, Tch.location_id)
                                                                   AND Loc.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tch.occupation_id
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tch.union_local_id
                                                                     AND Un.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           ps.is_deleted = 0
                             AND ps.pay_sheet_id = @V_Pay_Sheet_Id
                             AND ISNULL(Tch.timecard_type_id, 0) != 5;
              --Other Pay
              INSERT INTO   #tmp_gross_lines1
              SELECT          NULL AS Timecard_gross_id,
                              Tch.batch_id,
                              Tco.pay_type_id,
                              Loc.location_id,
                              Proj_loc.project_location_id,
                              Tch.timecard_header_id,
                              Tco.is_expense,
                              Tco.is_taxable,
                              Un.union_id,
                              Sched_occ.[description] AS Occ_desc,
                              Tco.other_pay_date AS Work_start_date,
                              Tco.other_pay_date AS Work_end_date,
                              Loc.loc_state AS Work_state,
                              COALESCE(Tco.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                              Tco.other_pay_rate AS Calc_rate,
                              Tco.other_pay_quantity AS Pay_units,
                              Tco.other_pay_total_gross AS Pay_amount,
                              IIF(Tco.is_fringeable = 1, IIF(Tco.other_pay_quantity = 0, 1.0, Tco.other_pay_quantity), 0) AS Pension_hours,
                              scale AS Scale,
                              Tch.pay_sheet_id,
                              0 AS Is_hide_rate
             FROM            CapsPay.Ps_Pay_Sheet ps 
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id AND tch.is_deleted=0
              INNER JOIN      Capspay.Tc_Other_Pay tco ( NOLOCK ) ON Tco.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tco.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tch.occupation_id
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                     AND Sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON Proj_loc.project_location_id = Tch.project_location_id
              INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON Loc.location_id = Proj_loc.location_id
                                                                    AND Loc.is_deleted = 0
              INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tch.union_local_id
                                                                      AND Un.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                 AND Tch_tk.is_deleted = 0
              WHERE           ps.is_deleted = 0
                             AND ps.pay_sheet_id = @V_Pay_Sheet_Id
                              AND ISNULL(Tch.timecard_type_id, 0) != 5--) AS A;


	END

      CREATE COLUMNSTORE INDEX Ix_#tmp_gross_lines1_batch_id
        ON #tmp_gross_lines1(batch_id,pay_type_id,location_id,timecard_header_id,pay_sheet_id)

      --CREATE INDEX Ix_#tmp_gross_lines1_pay_type_id
      --  ON #tmp_gross_lines1(pay_type_id)

      --CREATE INDEX Ix_#tmp_gross_lines1_location_id
      --  ON #tmp_gross_lines1(location_id)

      --CREATE INDEX Ix_#tmp_gross_lines1_timecard_header_id
      --  ON #tmp_gross_lines1(timecard_header_id)

      --CREATE INDEX Ix_#tmp_gross_lines1_pay_sheet_id
      --  ON #tmp_gross_lines1(pay_sheet_id)

      CREATE TABLE #tworking1
        (
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           city                     VARCHAR(20),
           earnings_description     VARCHAR(100),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(18, 6),
           earnings_amount          DECIMAL(18, 2),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_hide_rate             TINYINT DEFAULT '0',
           is_accrual               TINYINT DEFAULT '0',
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
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0)),
		   Verbiage1 VARCHAR(100) NULL,
		   Verbiage2 VARCHAR(100) NULL
        )

      CREATE TABLE #taccrual
        (
           table_id            INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           accrued_hours       DECIMAL(8, 2),
           taken_hours         DECIMAL(8, 2),
           row_num             INT,
		   Is_Show_Last_Pay_Period_Balance BIT NULL DEFAULT ((0)),
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0)),
		   pay_sheet_id INT,
		   Verbiage VARCHAR(100) NULL
        )

    CREATE TABLE #taccrual2
    (
        employee_accrual_id BIGINT,
        work_state VARCHAR(50),
        city VARCHAR(100),
        hours DECIMAL(8, 2),
        accrued_hours DECIMAL(8, 2),
        taken_hours DECIMAL(8, 2),
		total_accrued_hours DECIMAL(8, 2),
        rule_id INT,
		Is_Show_Last_Pay_Period_Balance BIT NULL DEFAULT ((0)),
		Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0)),
		pay_sheet_id INT,
		   Verbiage VARCHAR(100) NULL
    );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF (@V_Pay_Sheet_Id IS NULL AND @V_Invoice_Group_Id IS NULL)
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
                   earnings_amount,
                   is_hide_rate
            FROM   #tworking1

            RETURN
        END

      INSERT INTO #tworking1
                  (pay_sheet_id,
                   timecard_gross_id,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   city,
                   earnings_description,
                   tk1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   earnings_amount,
                   client_check_stub_detail,
                   eor_id,
                   cost_group_id,
                   pay_card_gross_tk1_val,
                   is_hide_rate)
      SELECT     Tcg.pay_sheet_id,
                 Tcg.timecard_gross_id,
                 Tcg.work_start_date,
                 Tcg.work_end_date,
                 Tcg.union_id AS Union_number,
                 Loc.loc_code AS Work_state,
                 Szip.city AS City,
                 CONCAT(RTRIM(Tcg.occ_desc), '-', Pt.description) AS Earnings_description,
                 '' AS Tk1_name,
                 '' AS Tk1_val,
                 Tcg.pay_units AS Units,
                 Tcg.pension_hours AS Pen_units,
                 (CASE
                    WHEN Tcg.scale = 1 THEN
                      Tcg.calc_rate
                    ELSE
                      (Tcg.calc_rate * Tcg.scale)
                  END) AS Rate,
                 Tcg.pay_amount AS Earnings_amount,
                 Cl.check_stub_detail AS Client_check_stub_detail,
                 Ig.eor_id,
                 Cl.cost_group_id,
                 Tcg.tk1_val AS Pay_card_gross_tk1_val,
                 Tcg.is_hide_rate
      FROM       #tmp_gross_lines1 tcg
      INNER JOIN Capspay.Pa_Batch ON Pa_Batch.batch_id = Tcg.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pa_Batch.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id
                                                AND Ig.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pa_batch.Project_Id AND proj.Is_Deleted=0
	  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.Client_Id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
                                           AND Pt.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON Tk_set.tracking_key_set_id = Cl.tracking_key_set_id
                                                       AND Tk_set.is_deleted = 0
      LEFT JOIN  Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
                                            AND Loc.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project_Location ploc ON Ploc.project_id = proj.project_id
                                                     AND Ploc.project_location_id = Tcg.project_location_id
                                                     AND Ploc.is_deleted = 0
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping szip ON Szip.state = Ploc.state
                                                                 AND Ploc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																 AND szip.is_deleted=0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
      WHERE      (@V_Void_Status IS NULL
                       OR @V_Void_Status = ISNULL(Tcha.is_void_check, 0))
                 AND (@V_Is_Separate_Expense_Check IS NULL
                       OR (@V_Is_Separate_Expense_Check = 1
                           AND (Tcg.is_expense = 1
                                AND Tcg.is_taxable = 0))
                       OR (@V_Is_Separate_Expense_Check = 0
                           AND NOT (Tcg.is_expense = 1
                                    AND Tcg.is_taxable = 0)))

      IF EXISTS(SELECT 1
                FROM   #tworking1
                WHERE  client_check_stub_detail = 'dailycc')
        UPDATE #tworking1
        SET    tk1_name = 'Event',
               tk1_val = Cost_group_detail.description
        FROM   #tworking1
               INNER JOIN Capspay.Cc_Cost_Code cost_code ON Cost_code.eor_id = #tworking1.eor_id
                                                            AND ISNULL(Cost_code.tk1_val, '') = ISNULL(#tworking1.pay_card_gross_tk1_val, '')
                                                            AND Cost_code.is_deleted = 0
               INNER JOIN Capspay.Cc_Cost_Group cost_group ON Cost_group.eor_id = #tworking1.eor_id
                                                              AND Cost_group.cost_group_id = #tworking1.cost_group_id
                                                              AND Cost_group.acct_type = Cost_code.acct_type
                                                              AND Cost_group.is_deleted = 0
               INNER JOIN Capspay.Cc_Cat_Type cat_type ON Cat_type.eor_id = #tworking1.eor_id
                                                          AND Cat_type.is_deleted = 0
               INNER JOIN Capspay.Cc_Cost_Group_Detail cost_group_detail ON Cost_group_detail.cost_group_id = Cost_group.cost_group_id
                                                                            AND Cost_group_detail.cost_code_id = Cost_code.cost_code_id
                                                                            AND Cost_group_detail.cat_type_id = Cat_type.cat_type_id
                                                                            AND Cost_group_detail.is_deleted = 0

	EXEC CapsPay.usp_checkstub_sick_balance @V_Pay_Sheet_Id, @V_Invoice_Group_Id;
		
      INSERT INTO #taccrual
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   accrued_hours,
                   taken_hours,
				   Is_Show_Last_Pay_Period_Balance,
				   Is_Covid_Sick_Time,
				   pay_sheet_id,
				   Verbiage)
      SELECT employee_accrual_id,
             work_state,
             city,
             hours,
             accrued_hours,
             taken_hours,
			 Is_Show_Last_Pay_Period_Balance,
			 Is_Covid_Sick_Time,
			 pay_sheet_id,
			 Verbiage
      FROM   #taccrual2
      ORDER  BY
        work_state,
		IIF(Verbiage=REPLACE('CA COVID-19 Supp Sick – COVID-19',CHAR(63),'–'),1,IIF(Verbiage=REPLACE('CA COVID-19 Supp Sick – Covered Reason',CHAR(63),'–'),2,0))

      UPDATE #taccrual
      SET    row_num = IIF((table_id % 3) != 0, table_id % 3, 3)

      IF EXISTS(SELECT 1
                FROM   #taccrual)
        BEGIN
            INSERT INTO #tWorking1
                        (is_accrual,pay_sheet_id)
            SELECT 1,ps.pay_sheet_id
			From CapsPay.ps_pay_sheet ps
			Where (ps.pay_sheet_id = @V_Pay_Sheet_Id OR ps.invoice_group_id = @V_Invoice_Group_ID)
            UNION ALL
            SELECT 1,ps.pay_sheet_id
			From CapsPay.ps_pay_sheet ps
			Where (ps.pay_sheet_id = @V_Pay_Sheet_Id OR ps.invoice_group_id = @V_Invoice_Group_ID)


            INSERT INTO #tworking1
                        (is_accrual,
                         pay_date,pay_sheet_id)
            SELECT TOP 1 1,
                   pay_date,pay_sheet_id
            FROM   Capspay.Ps_Pay_Sheet ps
            WHERE (@V_Pay_Sheet_Id IS NULL OR  ps.pay_sheet_id = @V_Pay_Sheet_Id)
			AND (@V_Invoice_Group_Id IS NULL OR ps.Invoice_Group_Id = @V_Invoice_Group_Id);
        END
		
      INSERT INTO #tworking1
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
				   Is_Covid_Sick_Time,
				   pay_sheet_id)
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
					  a3.Is_Show_Last_Pay_Period_Balance,
					  a1.Is_Covid_Sick_Time,
					  a1.pay_sheet_id
      FROM            #taccrual a1
      LEFT OUTER JOIN #taccrual a2 ON A1.table_id = A2.table_id - 1
                                      AND A1.row_num = A2.row_num - 1
									  AND ISNULL(a2.Is_Covid_Sick_Time,0)=0
      LEFT OUTER JOIN #taccrual a3 ON A1.table_id = A3.table_id - 2
                                      AND A1.row_num = A3.row_num - 2
									  AND ISNULL(a3.Is_Covid_Sick_Time,0)=0
      WHERE           A1.row_num = 1
	  AND a1.Is_Covid_Sick_Time=0;

      INSERT INTO #tworking1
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
				   Is_Covid_Sick_Time,
				   pay_sheet_id,
				   Verbiage1,
				   Verbiage2)
      SELECT          1,
                      A1.work_state,
                      A1.city,
                      A1.taken_hours,
					  a1.accrued_hours,
                      a1.Is_Show_Last_Pay_Period_Balance,
					  a2.work_state AS work_state,
                      a2.city AS city,
                      a2.taken_hours AS hours,
					  a2.accrued_hours AS accrued_hours,
                      a2.Is_Show_Last_Pay_Period_Balance AS Is_Show_Last_Pay_Period_Balance,
					  '' AS work_state,
                      '' AS city,
                      0 AS hours,
					  0 AS accrued_hours,
					  0 AS Is_Show_Last_Pay_Period_Balance,
					  a1.Is_Covid_Sick_Time,
					  a1.pay_sheet_id,
					  a1.Verbiage,
					  a2.Verbiage
      FROM            #taccrual a1
      LEFT OUTER JOIN #taccrual a2 ON A1.table_id = A2.table_id - 1
                                      AND A1.row_num = A2.row_num - 1
									  AND ISNULL(a2.Is_Covid_Sick_Time,0)=1
      WHERE           a1.Is_Covid_Sick_Time=1
	  AND a1.row_num=1;
	  INSERT INTO #tworking1
	      (
	          pay_sheet_id,
	          timecard_gross_id,
	          work_start_date,
	          work_end_date,
	          union_number,
	          work_state,
	          city,
	          earnings_description,
	          tk1_name,
	          tk1_val,
	          units,
	          pen_units,
	          rate,
	          earnings_amount,
	          client_check_stub_detail,
	          eor_id,
	          cost_group_id,
	          pay_card_gross_tk1_val,
	          is_hide_rate,
	          is_accrual,
	          pay_date,
	          work_state1,
	          city1,
	          hours1,
	          accrued_hours1,
	          work_state2,
	          city2,
	          hours2,
	          accrued_hours2,
	          work_state3,
	          city3,
	          hours3,
	          accrued_hours3,
	          Is_Show_Last_Pay_Period_Balance1,
	          Is_Show_Last_Pay_Period_Balance2,
	          Is_Show_Last_Pay_Period_Balance3,
	          Is_Covid_Sick_Time,
	          Verbiage1,
	          Verbiage2
	      )
	  SELECT  @V_Pay_Sheet_Id AS pay_sheet_id,
	          NULL AS timecard_gross_id,
	          NULL AS work_start_date,
	          NULL AS work_end_date,
	          NULL AS union_number,
	          NULL AS work_state,
	          NULL AS city,
	          NULL AS earnings_description,
	          NULL AS tk1_name,
	          NULL AS tk1_val,
	          NULL AS units,
	          NULL AS pen_units,
	          NULL AS rate,
	          NULL AS earnings_amount,
	          NULL AS client_check_stub_detail,
	          NULL AS eor_id,
	          NULL AS cost_group_id,
	          NULL AS pay_card_gross_tk1_val,
	          0 AS is_hide_rate,
	          1 AS is_accrual,
	          NULL AS pay_date,
	          'CA' AS work_state1,
	          '' AS city1,
	          0 AS hours1,
	          0 AS accrued_hours1,
	          'CA' AS work_state2,
	          '' AS city2,
	          0 AS hours2,
	          0 AS accrued_hours2,
	          '' AS work_state3,
	          '' AS city3,
	          0 AS hours3,
	          0 AS accrued_hours3,
	          0 AS Is_Show_Last_Pay_Period_Balance1,
	          0 AS Is_Show_Last_Pay_Period_Balance2,
	          0 AS Is_Show_Last_Pay_Period_Balance3,
	          1 AS Is_Covid_Sick_Time,
	          REPLACE('CA COVID-19 Supp Sick – COVID-19',CHAR(63),'–') AS Verbiage1,
	          REPLACE('CA COVID-19 Supp Sick – Covered Reason',CHAR(63),'–') AS Verbiage2
	  WHERE NOT EXISTS(SELECT 1
	  FROM #tworking1
	  WHERE Is_Covid_Sick_Time=1)
	  AND EXISTS(SELECT 1
	  FROM #tworking1 WHERE work_state LIKE 'CA%')

      SET @V_Check_Page = CASE
                            WHEN @V_Check_Page IS NULL
                                  OR @V_Check_Page < 1 THEN
                              1
                            ELSE
                              @V_Check_Page
                          END
      SET @V_Return_Rows = CASE
                             WHEN @V_Return_Rows IS NULL THEN
                               1000
                             ELSE
                               @V_Return_Rows
                           END
      SET @V_Offset = (@V_Check_Page - 1) * @V_Return_Rows;

      CREATE TABLE #tresultser
        (
           id                   INT IDENTITY,
           work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           earnings_description VARCHAR(128),
           tk1_name             VARCHAR(50),
           tk1_val              VARCHAR(250),
           units                DECIMAL(18, 2),
           pen_units            DECIMAL(18, 2),
           rate                 DECIMAL(20, 6),
           earnings_amount      DECIMAL(20, 6),
           is_hide_rate         SMALLINT,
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
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0)),
		   pay_sheet_id int,
		   Verbiage1 VARCHAR(100) NULL,
		   Verbiage2 VARCHAR(100) NULL
        );

      INSERT INTO #tresultser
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
             earnings_amount,
             is_hide_rate,
             is_accrual,
             pay_date,
             work_state1,
             city1,
             hours1,
			 accrued_hours1,
             work_state2,
             city2,
             hours2,
             accrued_hours2,
			 work_state3,
             city3,
             hours3,
			 accrued_hours3,
			 Is_Show_Last_Pay_Period_Balance1,
			 Is_Show_Last_Pay_Period_Balance2,
			 Is_Show_Last_Pay_Period_Balance3,
			 ISNULL(Is_Covid_Sick_Time,0) AS Is_Covid_Sick_Time,
			 pay_sheet_id,
			 verbiage1,
			 Verbiage2
      FROM   #tworking1
      WHERE  is_accrual = 0
              OR (is_accrual = 1
                  AND (pay_date IS NOT NULL
                        OR work_state1 IS NOT NULL))
      ORDER  BY
        is_accrual,
        work_start_date,
        timecard_gross_id,
		Is_Covid_Sick_Time
      OFFSET  @V_Offset ROWS  FETCH NEXT  @V_Return_Rows ROWS ONLY
      SET @V_Sql = 'Select * From #tresultser';

      EXEC sp_executesql
        @Statement = @V_Sql;

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables    
      IF OBJECT_ID('tempdb..#tworking1') IS NOT NULL
        DROP TABLE #tworking1

      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual

      IF OBJECT_ID('tempdb..#tmp_gross_lines1') IS NOT NULL
        DROP TABLE #tmp_gross_lines1
  ----------------------------------------------------------------------------------------------------
  END

GO
