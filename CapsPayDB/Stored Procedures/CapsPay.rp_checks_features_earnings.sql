SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO


CREATE PROCEDURE [CapsPay].[rp_checks_features_earnings] (@P_Invoice_Group_ID	       BIGINT,
															@P_Pay_Sheet_Id              BIGINT,
                                                            @P_Is_Separate_Expense_Check BIT,
                                                            @P_Void_Status               INT,
                                                            @P_Return_Rows               BIGINT,
                                                            @P_Check_Page                BIGINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      --DECLARE @V_Check_Page INT;
      --DECLARE @V_Return_Rows INT;
      DECLARE @V_Offset INT;
      DECLARE @V_Sql NVARCHAR(4000);

	  DECLARE @V_Invoice_Group_ID	       BIGINT = @P_Invoice_Group_ID;
	  DECLARE @V_Pay_Sheet_Id              BIGINT = @P_Pay_Sheet_Id;
      DECLARE @V_Is_Separate_Expense_Check BIT	  = @P_Is_Separate_Expense_Check;
      DECLARE @V_Void_Status               INT	  = @P_Void_Status;
      DECLARE @V_Return_Rows               BIGINT = @P_Return_Rows;
      DECLARE @V_Check_Page                BIGINT = @P_Check_Page;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual;

      IF OBJECT_ID('tempdb..#tAccrual2') IS NOT NULL
        DROP TABLE #taccrual2;

      IF OBJECT_ID('tempdb..#tAccrual3') IS NOT NULL
        DROP TABLE #taccrual3

      IF OBJECT_ID('tempdb..#tWorkingerf') IS NOT NULL
        DROP TABLE #tWorkingerf;

      IF OBJECT_ID('tempdb..#tWorkingerft') IS NOT NULL
        DROP TABLE #tWorkingerft;

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table;

      IF OBJECT_ID('tempdb..#tWorkingerfCons') IS NOT NULL
        DROP TABLE #tWorkingerfcons;

      IF OBJECT_ID('tempdb..#tmp_gross_lineserf') IS NOT NULL
        DROP TABLE #tmp_gross_lineserf;

      IF OBJECT_ID('tempdb..#tresultserf') IS NOT NULL
        DROP TABLE #tresultserf;

      ----------------------------------------------------------------------------------------------------
		CREATE TABLE #tmp_gross_lineserf
		 (
		 [timecard_gross_id] BIGINT,
		 [pay_type] VARCHAR(20) NULL,
		 [Timecard_Expense_Id] INT NULL,
		 [batch_id] BIGINT NULL,
		 [pay_type_id] INT NULL,
		 [location_id] SMALLINT,
		 project_location_id INT,
		 [timecard_header_id] BIGINT,
		 [is_expense] BIT NULL,
		 [is_taxable] BIT NULL,
		 [union_id] VARCHAR(20) NULL,
		 [occ_desc] VARCHAR(255) NULL,
		 [Work_Start_Date] DATE NULL,
		 [Work_End_Date] DATE NULL,
		 [work_state] VARCHAR(20) NULL,
		 [tk1_val] VARCHAR(20) NULL,
		 [calc_rate] DECIMAL(16, 6) NULL,
		 [pay_units] DECIMAL(9, 2) NULL,
		 [pay_amount] DECIMAL(20, 6) NULL,
		 [pension_hours] DECIMAL(9, 2) NULL,
		 [scale] DECIMAL(16, 4) NULL,
		 [pay_sheet_id] BIGINT NULL,
		 [is_hide_rate] BIT,
		 [expense_definition_id] INT NULL,
		 [mp1_units] INT,
		 [mp2_units] INT,
		 [Pay_Type_Code] VARCHAR(50),
		 [Is_Show_MP_Table]  BIT,
		 [Is_Meal_Penalty]  BIT

		 );

      --SELECT *
      INSERT INTO   #tmp_gross_lineserf
      --FROM   (
             --Gross
             SELECT          tcg.timecard_gross_id,
                             tcg.pay_type,
                             NULL AS Timecard_Expense_Id,
                             tch.batch_id,
                             tcg.pay_type_id,
                             loc.location_id,
                             proj_loc.project_location_id,
                             tch.timecard_header_id,
                             tcg.is_expense,
                             tcg.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                             tcg.work_state,
                             COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             tcg.g_calc_pay_rate AS calc_rate,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.g_pension_hours AS pension_hours,
                             tcg.scale,
                             tch.pay_sheet_id,
                             tcg.is_hide_rate,
							 NULL AS expense_definition_id,
							 Isnull(tcg.G_Mp1units,0) AS mp1_units,
							 Isnull(tcg.G_Mp2units,0) AS mp2_units,
							 tcg.Pay_Type_Code,
							 IIF(un.Union_Id='399' AND IAC.Contract_Id IS NOT NULL ,1,0) AS Is_Show_MP_Table,
							 tcg.Is_Meal_Penalty 
             FROM            CapsPay.Ps_Pay_Sheet ps
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
             INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                         AND tcg.is_deleted = 0
			 LEFT JOIN		 CapsPay.IAP_MP_Contract IAC ON IAC.Contract_Id = tcg.Contract_Id AND iac.Is_Deleted=0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
             --   AND occ.Is_Deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                   AND loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND (ps.pay_sheet_id = @V_Pay_Sheet_Id OR ps.Invoice_Group_Id = @V_Invoice_Group_Id)
             INSERT INTO   #tmp_gross_lineserf
             SELECT          tcg.timecard_gross_id,
                             tcg.pay_type,
                             NULL AS Timecard_Expense_Id,
                             tch.batch_id,
                             tcg.pay_type_id,
                             loc.location_id,
                             tcg.project_location_id,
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
							 NULL AS expense_definition_id,
							 Isnull(tcg.G_Mp1units,0) AS mp1_units,
							 Isnull(tcg.G_Mp2units,0) AS mp2_units,
							 tcg.Pay_Type_Code,
							 IIF(un.Union_Id='399' AND IAC.Contract_Id IS NOT NULL ,1,0) AS Is_Show_MP_Table,
							  0 AS Is_Meal_Penalty
             FROM            CapsPay.Ps_Pay_Sheet ps
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcg.is_deleted = 0
			 LEFT JOIN		 CapsPay.IAP_MP_Contract IAC ON IAC.Contract_Id = tcg.Contract_Id AND iac.Is_Deleted=0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
             -- AND occ.Is_Deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
                                                                   AND loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
                             AND (ps.pay_sheet_id = @V_Pay_Sheet_Id OR ps.Invoice_Group_Id = @V_Invoice_Group_Id)
             --Expenses
             INSERT INTO   #tmp_gross_lineserf
             SELECT          NULL AS timecard_gross_id,
                             exp_def.am_pay_code,
                             tce.timecard_expense_id,
                             tch.batch_id,
                             tce.pay_type_id,
                             loc.location_id,
                             proj_loc.project_location_id,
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
                             IIF(tce.is_fringeable = 1, IIF(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                             scale AS scale,
                             tch.pay_sheet_id,
                             0 AS is_hide_rate,
							 tce.Expense_Definition_Id,
							 0 AS mp1_units,
							 0 AS mp2_units,
							 0 AS Pay_Type_Code,
							 0 AS Is_Show_MP_Table,
							 0 AS Is_Meal_Penalty
             FROM            CapsPay.Ps_Pay_Sheet ps
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
             INNER JOIN      CapsPay.vw_tc_expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
                                                                  AND tce.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                   AND loc.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                     AND un.is_deleted = 0
             INNER JOIN      Capspay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                 AND exp_def.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND (ps.pay_sheet_id = @V_Pay_Sheet_Id OR ps.Invoice_Group_Id = @V_Invoice_Group_Id)
                             AND ISNULL(tch.timecard_type_id, 0) != 5
              --Other Pay
              INSERT INTO   #tmp_gross_lineserf
              SELECT          NULL AS timecard_gross_id,
                              other_pay_def.am_pay_code AS Pay_type,
                              NULL AS Timecard_Expense_Id,
                              tch.batch_id,
                              tco.pay_type_id,
                              loc.location_id,
                              proj_loc.project_location_id,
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
                              IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                              scale AS scale,
                              tch.pay_sheet_id,
                              0 AS is_hide_rate,
							  NULL AS expense_definition_id,
							  0 AS mp1_units,
							  0 AS mp2_units,
							  0 AS Pay_Type_Code,
							  0 AS Is_Show_MP_Table,
							  0 AS Is_Meal_Penalty
             FROM            CapsPay.Ps_Pay_Sheet ps
			 INNER JOIN Capspay.Tc_Timecard_Header tch ( NOLOCK ) ON ps.pay_sheet_id = tch.pay_sheet_id and tch.is_deleted=0
              INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ( NOLOCK ) ON tco.timecard_header_id = tch.timecard_header_id
                                                                     AND tco.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = tch.project_location_id
              INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
                                                                    AND loc.is_deleted = 0
              INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                      AND un.is_deleted = 0
              INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                          AND other_pay_def.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                 AND tch_tk.is_deleted = 0
              WHERE           tch.is_deleted = 0
                              AND (ps.pay_sheet_id = @V_Pay_Sheet_Id OR ps.Invoice_Group_Id = @V_Invoice_Group_Id)
                              AND ISNULL(tch.timecard_type_id, 0) != 5--) AS a;

      CREATE INDEX Ix_#tmp_gross_lineserf_batch_id
        ON #tmp_gross_lineserf ( batch_id );

      CREATE INDEX Ix_#tmp_gross_lineserf_pay_type_id
        ON #tmp_gross_lineserf ( pay_type_id );

      CREATE INDEX Ix_#tmp_gross_lineserf_location_id
        ON #tmp_gross_lineserf ( location_id );

      CREATE INDEX Ix_#tmp_gross_lineserf_timecard_header_id
        ON #tmp_gross_lineserf ( timecard_header_id );

      CREATE INDEX Ix_#tmp_gross_lineserf_pay_sheet_id
        ON #tmp_gross_lineserf ( pay_sheet_id );

  DROP TABLE IF EXISTS #Sick_Time_City_Zip_Code_Mapping;
    SELECT DISTINCT
           szip.State,
           szip.City,
           szip.County,
           szip.zip_from,
           szip.zip_to
    INTO #Sick_Time_City_Zip_Code_Mapping
    FROM #tmp_gross_lineserf tcg
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tcg.batch_id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = pb.Project_Location_Id
               AND projloc.Is_Deleted = 0
        LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping szip
            ON szip.State = projloc.State
               AND projloc.Zip
               BETWEEN szip.zip_from AND szip.zip_to
               AND szip.is_deleted = 0;
      CREATE TABLE #tWorkingerf
        (
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
		   prod_job_description     VARCHAR(60),
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           city                     VARCHAR(20),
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
           cost_group_id             BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_negative_adjustment   SMALLINT,
		   mp1_units INT,
		   mp2_units INT,
		   Pay_Type_Code VARCHAR(50),
		   Is_Show_MP_Table  BIT,
		   zip VARCHAR(10),
		   Is_Meal_Penalty BIT
        );

      CREATE INDEX Ix_tworking
        ON #tWorkingerf ( timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description );
		
         
      CREATE TABLE #tWorkingerft
        (
           table_id                 INT IDENTITY,
           consecutive_group_id     BIGINT,
           prev_work_end_date       DATE,
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
		   prod_job_description     VARCHAR(60),
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           city                     VARCHAR(20),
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
           is_negative_adjustment   SMALLINT,
		   mp1_units INT,
		   mp2_units INT,
		   Pay_Type_Code VARCHAR(50),
		   Is_Show_MP_Table  BIT,
		   Is_Meal_Penalty BIT
        );

      CREATE INDEX Ix_tworkingt
        ON #tWorkingerft ( timecard_gross_id, prev_work_end_date, work_start_date, work_end_date, union_number, work_state, earnings_description );

      CREATE TABLE #working_table
        (
           table_id                  INT,
           consecutive_sets_id       INT,
           consecutive_subset_id     INT,
           consecutive_group_calc_id INT,
           prev_work_end_date        DATE,
           work_start_date           DATE,
           is_exempt                 BIT,
		   pay_sheet_id int
        );

      CREATE TABLE #tWorkingerfcons
        (
           consecutive_group_id     BIGINT,
           pay_sheet_id             BIGINT,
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
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0)),
		   Verbiage1 VARCHAR(100) NULL,
		   Verbiage2 VARCHAR(100) NULL,
		   mp1_units INT,
		   mp2_units INT,
		   Pay_Type_Code VARCHAR(50),
		   Is_Show_MP_Table  BIT,
		   Is_Meal_Penalty BIT
        );

      CREATE INDEX Ix_tworkingcons
        ON #tWorkingerfcons ( timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF (@V_Pay_Sheet_Id IS NULL AND @V_Invoice_Group_ID is null)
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
            FROM   #tWorkingerf;

            RETURN;
        END;

      INSERT INTO #tWorkingerf
                  (pay_sheet_id,
                   timecard_gross_id,
				   prod_job_description,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   city,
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
                   is_negative_adjustment,
		           mp1_units,
		           mp2_units,
		           Pay_Type_Code,
				   Is_Show_MP_Table,
				   zip,
				   Is_Meal_Penalty)  
      SELECT     tcg.pay_sheet_id,
                 tcg.timecard_gross_id,
				 clb.Description AS prod_job_description,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.union_id AS Union_number,
                 loc.loc_code AS Work_state,
                 '' AS City,
                 pt.sort_order,
                 CONCAT(RTRIM(tcg.occ_desc), '-', pt.description) AS Earnings_description,
                 '' AS Tk1_name,
                 '' AS Tk1_val,
                 SUM(tcg.pay_units) AS Units,
                 SUM(tcg.pension_hours) AS Pen_units,
                 (CASE
                    WHEN tcg.scale = 1 THEN
                      tcg.calc_rate
                    ELSE
                      (tcg.calc_rate * tcg.scale)
                  END) AS Rate,
                 tcg.is_hide_rate,
                 SUM(tcg.pay_amount) AS Earnings_amount,
                 cl.check_stub_detail AS Client_check_stub_detail,
                 ig.eor_id,
                 cl.cost_group_id,
                 tcg.tk1_val AS Pay_card_gross_tk1_val,
                 tcha.is_negative_adjustment,
		         tcg.mp1_units,
		         tcg.mp2_units,
		         tcg.Pay_Type_Code,
				 tcg.Is_Show_MP_Table,
				 Ploc.zip,
				 tcg.Is_Meal_Penalty
      FROM       #tmp_gross_lineserf tcg
      INNER JOIN Capspay.Pa_Batch ON Pa_Batch.batch_id = tcg.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = Pa_Batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pa_batch.Project_Id AND proj.Is_Deleted=0
	  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.Client_Id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                           AND pt.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = cl.tracking_key_set_id
                                                       AND tk_set.is_deleted = 0
      LEFT JOIN  Capspay.As_Expense_Definition exp_def ON exp_def.am_pay_code = tcg.pay_type
                                                          AND tcg.expense_definition_id = exp_def.expense_definition_id
                                                          AND exp_def.is_deleted = 0
                                                          AND tcg.timecard_expense_id IS NOT NULL
      LEFT JOIN  Capspay.Su_Location Loc ON Tcg.location_id = Loc.location_id
                                            AND Loc.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project_Location Ploc ON Ploc.project_id = proj.project_id
                                                     AND Ploc.project_location_id = tcg.project_location_id
                                                     AND ploc.is_deleted = 0

      LEFT JOIN  #Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = Ploc.state
                                                                 AND Ploc.zip BETWEEN Szip.zip_from AND Szip.zip_to
																
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
	  LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num clb ON clb.Client_Prod_Job_Num_Id = ISNULL(Pa_Batch.Client_Prod_Job_Num_Id,'')
														AND clb.Is_Deleted=0
      WHERE      (@V_Void_Status IS NULL
                       OR @V_Void_Status = ISNULL(tcha.is_void_check, 0))
                 AND (@V_Is_Separate_Expense_Check IS NULL
                       OR (@V_Is_Separate_Expense_Check = 1
                           AND (exp_def.is_allow_pay_sep_check = 1
                                AND tcg.is_taxable = 0))
                       OR (@V_Is_Separate_Expense_Check = 0
                           AND NOT (exp_def.is_allow_pay_sep_check = 1
                                    AND tcg.is_taxable = 0))
                       OR (@V_Is_Separate_Expense_Check = 0
                           AND exp_def.is_allow_pay_sep_check IS NULL))
		GROUP BY                  tcg.pay_sheet_id,
                 tcg.timecard_gross_id,
				 clb.Description,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.union_id,
                 loc.loc_code,
              --   szip.city,
                 pt.sort_order,
                 CONCAT(RTRIM(tcg.occ_desc), '-', pt.description),
                 (CASE
                    WHEN tcg.scale = 1 THEN
                      tcg.calc_rate
                    ELSE
                      (tcg.calc_rate * tcg.scale)
                  END) ,
                 tcg.is_hide_rate,
                 cl.check_stub_detail,
                 ig.eor_id,
                 cl.cost_group_id,
                 tcg.tk1_val,
                 tcha.is_negative_adjustment,
				 tcg.mp1_units,
				 tcg.mp2_units,
				 tcg.Pay_Type_Code,
				 tcg.Is_Show_MP_Table,
				 Ploc.zip,
				 tcg.Is_Meal_Penalty;


UPDATE  t 

SET t.city=zip.city
FROM #tWorkingerf t

JOIN  CapsPay.Sick_Time_Accrual_Rule sr ON sr.state=t.work_state

AND sr.Is_Deleted=0  AND sr.Is_Active=1

JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.sick_rule_id=sr.Rule_Id

AND zip.is_deleted=0 AND t.zip between zip.zip_from AND zip.zip_to




      IF EXISTS (SELECT 1
                 FROM   #tWorkingerf
                 WHERE  client_check_stub_detail = 'dailycc')
        BEGIN
            UPDATE #tWorkingerf
            SET    tk1_name = 'Event',
                   tk1_val = ccgd.description
            FROM   #tWorkingerf
                   INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.eor_id = #tworkingerf.eor_id
                                                          AND ISNULL(ccd.tk1_val, '') = ISNULL(#tworkingerf.pay_card_gross_tk1_val, '')
                                                          AND ccd.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cost_Group ccg ON ccg.eor_id = #tworkingerf.eor_id
                                                           AND ccg.cost_group_id = #tworkingerf.cost_group_id
                                                           AND ccg.acct_type = ccd.acct_type
                                                           AND ccg.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cat_Type cct ON cct.eor_id = #tworkingerf.eor_id
                                                         AND cct.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_group_id = ccg.cost_group_id
                                                                   AND ccgd.cost_code_id = ccd.cost_code_id
                                                                   AND ccgd.cat_type_id = cct.cat_type_id
                                                                   AND ccgd.is_deleted = 0;
        END;

		IF EXISTS(SELECT 1
                FROM   #tWorkingerf
                WHERE  client_check_stub_detail= 'dailycpjn')
		BEGIN 
        UPDATE #tWorkingerf
        SET    tk1_name = 'Venue',
               tk1_val = prod_job_description
       FROM   #tWorkingerf  
				END;

      INSERT INTO #tWorkingerft
      SELECT 
	         NULL,
             LAG(work_end_date)
               OVER (
                 PARTITION BY pay_sheet_id,union_number, work_state, earnings_description, rate, is_negative_adjustment
                 ORDER BY work_start_date, work_end_date, timecard_gross_id ) Prev_work_end_date,
				 pay_sheet_id,             
           timecard_gross_id,        
		   prod_job_description ,    
           work_start_date,         
           work_end_date,         
           union_number,         
           work_state,          
           city,                    
           sort_order,               
           earnings_description,    
           tk1_name ,                
           tk1_val,                 
           units  ,                  
           pen_units,                
           rate ,                    
           is_hide_rate,             
           earnings_amount,          
           client_check_stub_detail, 
           eor_id,                   
           cost_group_id,            
           pay_card_gross_tk1_val,   
           is_negative_adjustment , 
		   mp1_units ,
		   mp2_units ,
		   Pay_Type_Code ,
		   Is_Show_MP_Table,
		   Is_Meal_Penalty
		   
      FROM   #tWorkingerf
      ORDER  BY
        work_start_date,
        work_end_date;

		DROP TABLE IF EXISTS #tmpps;
		CREATE TABLE #tmpps
		(id INT IDENTITY(1,1),
		pay_sheet_id BIGINT)

		INSERT INTO #tmpps(pay_sheet_id)
		SELECT DISTINCT pay_sheet_id
		FROM #tWorkingerft

		DECLARE @paysheetcount INT = (SELECT COUNT(DISTINCT pay_sheet_id) FROM #tWorkingerft)
		DECLARE @iterator INT =1;
		DECLARE @paysheetid BIGINT;
		IF (@V_Invoice_Group_ID is NOT null)
		Begin
		WHILE (@iterator<=@paysheetcount)
		BEGIN
        SELECT @paysheetid=pay_sheet_id FROM #tmpps WHERE id=@iterator;

      INSERT INTO #working_table
      SELECT table_id,
             consecutive_group_id,
             ROW_NUMBER()
               OVER (
                 PARTITION BY consecutive_group_id
                 ORDER BY work_start_date ),
             consecutive_group_id,
             prev_work_end_date,
             work_start_date,
             1 AS is_exempt,
			 pay_sheet_id
      FROM   (SELECT DENSE_RANK()
                       OVER (
                         ORDER BY pay_sheet_id,union_number, work_state, earnings_description, rate, is_negative_adjustment ) AS Consecutive_group_id,
                     table_id,
                     prev_work_end_date,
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
                     is_hide_rate,
                     earnings_amount,
                     client_check_stub_detail,
                     eor_id,
                     cost_group_id,
                     pay_card_gross_tk1_val
              FROM   #tWorkingerft
			  WHERE pay_sheet_id=@paysheetid) AS Temp1;			  
			  --SELECT @iterator,@paysheetcount,* FROM #working_table;
      EXEC Capspay.rp_consecutive_day_grouping;

      UPDATE #tWorkingerft
      SET    consecutive_group_id = #working_Table.consecutive_group_calc_id
      FROM   #tWorkingerft
             JOIN #working_table ON #tworkingerft.table_id = #working_Table.table_id
			 where #tWorkingerft.pay_sheet_id=@paysheetid;

			 TRUNCATE TABLE #working_table;
			 SET @iterator=@iterator+1;
			 END

		END
		ELSE
        begin
      INSERT INTO #working_table
      SELECT table_id,
             consecutive_group_id,
             ROW_NUMBER()
               OVER (
                 PARTITION BY consecutive_group_id
                 ORDER BY work_start_date ),
             consecutive_group_id,
             prev_work_end_date,
             work_start_date,
             1 AS is_exempt,
			 pay_sheet_id
      FROM   (SELECT DENSE_RANK()
                       OVER (
                         ORDER BY pay_sheet_id,union_number, work_state, earnings_description, rate, is_negative_adjustment ) AS Consecutive_group_id,
                     table_id,
                     prev_work_end_date,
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
                     is_hide_rate,
                     earnings_amount,
                     client_check_stub_detail,
                     eor_id,
                     cost_group_id,
                     pay_card_gross_tk1_val
              FROM   #tWorkingerft) AS Temp1;
			  
      EXEC Capspay.rp_consecutive_day_grouping;

      UPDATE #tWorkingerft
      SET    consecutive_group_id = #working_Table.consecutive_group_calc_id
      FROM   #tWorkingerft
             JOIN #working_table ON #tworkingerft.table_id = #working_Table.table_id;
		end
      ----------------------------------------------------------
      INSERT INTO #tWorkingerfcons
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
                   pay_card_gross_tk1_val,
		           mp1_units,
		           mp2_units,
		           Pay_Type_Code,
				   Is_Show_MP_Table,
				   Is_Meal_Penalty)
      SELECT     t1.consecutive_group_id,
                 t1.pay_sheet_id,
                 timecard_gross_id,
                 t2.work_start_date,
                 t2.work_end_date,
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
		         mp1_units,
		         mp2_units,
		         Pay_Type_Code,
				 t1.Is_Show_MP_Table,
				 t1.Is_Meal_Penalty
      FROM       #tWorkingerft t1
      INNER JOIN (SELECT pay_sheet_id,
                         MIN(work_start_date) AS work_start_date,
                         MAX(work_end_date) AS work_end_date,
                         #tworkingerft.consecutive_group_id
                  FROM   #tWorkingerft
                  GROUP  BY
                   pay_sheet_id,
                   #tworkingerft.consecutive_group_id) AS t2 ON t2.pay_sheet_id = t1.pay_sheet_id
                                                                AND t2.consecutive_group_id = t1.consecutive_group_id
      ORDER      BY
        work_start_date,
        work_end_date;

		DROP TABLE IF EXISTS #tworking1;

		SELECT DISTINCT work_state,city,pay_sheet_id
		INTO #tworking1
		FROM #tWorkingerft;



      CREATE TABLE #tresultserf
        (
           id                   INT IDENTITY,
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
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0)),
		   pay_sheet_id INT,
		   Verbiage1 VARCHAR(100) NULL,
		   Verbiage2 VARCHAR(100) NULL,
		   mp1_units INT,
		   mp2_units INT,
		   Pay_Type_Code VARCHAR(50),
		   Is_Show_MP_Table  BIT,
		   Is_Meal_Penalty BIT
        );

      INSERT INTO #tresultserf
      SELECT MIN(work_start_date) AS Work_start_date,
             MAX(work_end_date) AS Work_end_date,
             union_number,
             work_state,
             sort_order,
             earnings_description,
             MAX(tk1_name) AS Tk1_name,
             MAX(tk1_val) AS Tk1_val,
             SUM(units) AS Units,
             SUM(pen_units) AS Pen_units,
             MAX(rate) AS Rate,
            0 AS  is_hide_rate,
             SUM(earnings_amount) AS Earnings_amount,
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
			 pay_sheet_id,
			 Verbiage1,
			 Verbiage2,
		     mp1_units,
		     mp2_units,
		     Pay_Type_Code,
			 Is_Show_MP_Table,
			 Is_Meal_Penalty
      FROM   #tWorkingerfcons
      GROUP  BY
        union_number,
        work_state,
        sort_order,
        earnings_description,
        --is_hide_rate,
        consecutive_group_id,
        is_accrual,
        accrual_order,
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
			 pay_sheet_id,
			 Verbiage1,
			 Verbiage2,
			 mp1_units,
		     mp2_units,
		     Pay_Type_Code,
			 Is_Show_MP_Table,
			 Is_Meal_Penalty
			
      ORDER  BY pay_sheet_id,
        IIF(Is_Covid_Sick_Time=1,99, is_accrual),
        accrual_order,
        work_start_date,
        is_hide_rate,
        sort_order,
        work_state1,
		Is_Covid_Sick_Time;

      SET @V_Check_Page = (CASE
                             WHEN @V_Check_Page IS NULL
                                   OR @V_Check_Page < 1 THEN
                               1
                             ELSE
                               @V_Check_Page
                           END);
      SET @V_Return_Rows = (CASE
                              WHEN @V_Return_Rows IS NULL THEN
                                1000
                              ELSE
                                @V_Return_Rows
                            END);
      SET @V_Offset = ((@V_Check_Page - 1) * @V_Return_Rows);
      SET @V_Sql = CONCAT('Select * From #tresultserf Order By id OFFSET ', @V_Offset, ' ROWS FETCH NEXT ', @V_Return_Rows, ' ROWS ONLY');

      --Print(@V_Sql)
      EXEC sp_executesql
        @Statement = @V_Sql;

		
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual;

      IF OBJECT_ID('tempdb..#tAccrual2') IS NOT NULL
        DROP TABLE #taccrual2;

      IF OBJECT_ID('tempdb..#tAccrual3') IS NOT NULL
        DROP TABLE #taccrual3

      IF OBJECT_ID('tempdb..#tWorkingerf') IS NOT NULL
        DROP TABLE #tWorkingerf;

      IF OBJECT_ID('tempdb..#tWorkingerft') IS NOT NULL
        DROP TABLE #tWorkingerft;

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table;

      IF OBJECT_ID('tempdb..#tWorkingerfCons') IS NOT NULL
        DROP TABLE #tWorkingerfcons;
  ----------------------------------------------------------------------------------------------------
  END;

GO 
