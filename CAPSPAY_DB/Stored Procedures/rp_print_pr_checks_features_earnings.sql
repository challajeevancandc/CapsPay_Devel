<<<<<<< HEAD
<<<<<<< HEAD
||||||| parent of ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
SET Quoted_identifier ON
SET Ansi_nulls ON
||||||| parent of e38c546586... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
SET Quoted_identifier ON
SET Ansi_nulls ON
=======
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
>>>>>>> e38c546586... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 

GO

=======
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

>>>>>>> ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_features_earnings] (@P_Pay_Sheet_Id              BIGINT,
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
      DECLARE @V_Sql NVARCHAR(4000);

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
      SELECT *
      INTO   #tmp_gross_lineserf
      FROM   (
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
                             tcg.is_hide_rate
             FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                         AND tcg.is_deleted = 0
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
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             UNION ALL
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
                             tcg.is_hide_rate
             FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcg.is_deleted = 0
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
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             --Expenses
             UNION ALL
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
                             0 AS is_hide_rate
             FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      Capspay.Tc_Expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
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
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                             AND ISNULL(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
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
                              0 AS is_hide_rate
              FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
              INNER JOIN      Capspay.Tc_Other_Pay tco ( NOLOCK ) ON tco.timecard_header_id = tch.timecard_header_id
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
                              AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                              AND ISNULL(tch.timecard_type_id, 0) != 5) AS a;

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

      CREATE TABLE #taccrual
        (
           idtable             INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           row_num             INT
        );

      CREATE TABLE #taccrual2
        (
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           rule_id             INT
        )

      CREATE TABLE #tWorkingerf
        (
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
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
           is_negative_adjustment   SMALLINT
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
           is_negative_adjustment   SMALLINT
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
           is_exempt                 BIT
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
           work_state1              VARCHAR(50),
           city1                    VARCHAR(100),
           hours1                   DECIMAL(8, 2),
           work_state2              VARCHAR(50),
           city2                    VARCHAR(100),
           hours2                   DECIMAL(8, 2),
           work_state3              VARCHAR(50),
           city3                    VARCHAR(100),
           hours3                   DECIMAL(8, 2)
        );

      CREATE INDEX Ix_tworkingcons
        ON #tWorkingerfcons ( timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Pay_Sheet_Id IS NULL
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
                   is_negative_adjustment)
      SELECT     DISTINCT
                 tcg.pay_sheet_id,
                 tcg.timecard_gross_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 union_id AS Union_number,
                 loc.loc_code AS Work_state,
                 szip.city AS City,
                 pt.sort_order,
                 CONCAT(RTRIM(tcg.occ_desc), '-', pt.description) AS Earnings_description,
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
      FROM       #tmp_gross_lineserf tcg
      INNER JOIN Capspay.Pa_Batch ON Pa_Batch.batch_id = tcg.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = Pa_Batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                           AND pt.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = cl.tracking_key_set_id
                                                       AND tk_set.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Expense tce ON tce.timecard_header_id = tcg.timecard_header_id
                                           AND tce.is_deleted = 0
                                           AND tce.expense_definition_id IS NOT NULL
      LEFT JOIN  Capspay.As_Expense_Definition exp_def ON exp_def.am_pay_code = tcg.pay_type
                                                          AND tce.expense_definition_id = exp_def.expense_definition_id
                                                          AND exp_def.is_deleted = 0
                                                          AND tcg.timecard_expense_id IS NOT NULL
      LEFT JOIN  Capspay.Su_Location Loc ON Tcg.location_id = Loc.location_id
                                            AND Loc.is_deleted = 0
      LEFT JOIN Capspay.Cl_Project_Location Ploc ON Ploc.project_id = Ig.project_id
                                                     AND Ploc.project_location_id = tcg.project_location_id
                                                     AND ploc.is_deleted = 0
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping Szip ON Szip.state = Ploc.state
                                                                 AND Ploc.zip BETWEEN Szip.zip_from AND Szip.zip_to
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = tcg.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = ISNULL(tcha.is_void_check, 0))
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
                 FROM   #tWorkingerf
                 WHERE  client_check_stub_detail = 'dailycc')
        BEGIN
            UPDATE #tWorkingerf
            SET    tk1_name = 'Event',
                   tk1_val = ccgd.description
<<<<<<< HEAD
            FROM   #tWorkingerf
                   INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.eor_id = #tWorkingerf.eor_id
                                                          AND ISNULL(ccd.tk1_val, '') = ISNULL(#tWorkingerf.pay_card_gross_tk1_val, '')
||||||| parent of ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
            FROM   #tworking
                   INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.eor_id = #tworking.eor_id
<<<<<<< HEAD
                                                          AND isnull(ccd.tk1_val, '') = isnull(#tworking.pay_card_gross_tk1_val, '')
=======
            FROM   #tworking
                   INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.eor_id = #tworking.eor_id
                                                          AND ISNULL(ccd.tk1_val, '') = ISNULL(#tworking.pay_card_gross_tk1_val, '')
>>>>>>> ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
||||||| parent of e38c546586... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
                                                          AND isnull(ccd.tk1_val, '') = isnull(#tworking.pay_card_gross_tk1_val, '')
=======
                                                          AND ISNULL(ccd.tk1_val, '') = ISNULL(#tworking.pay_card_gross_tk1_val, '')
>>>>>>> e38c546586... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
                                                          AND ccd.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cost_Group ccg ON ccg.eor_id = #tWorkingerf.eor_id
                                                           AND ccg.cost_group_id = #tWorkingerf.cost_group_id
                                                           AND ccg.acct_type = ccd.acct_type
                                                           AND ccg.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cat_Type cct ON cct.eor_id = #tWorkingerf.eor_id
                                                         AND cct.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_group_id = ccg.cost_group_id
                                                                   AND ccgd.cost_code_id = ccd.cost_code_id
                                                                   AND ccgd.cat_type_id = cct.cat_type_id
                                                                   AND ccgd.is_deleted = 0;
        END;

      INSERT INTO #tWorkingerft
      SELECT NULL,
             LAG(work_end_date)
               OVER (
                 PARTITION BY union_number, work_state, earnings_description, rate, is_negative_adjustment
                 ORDER BY work_start_date, work_end_date, timecard_gross_id ) Prev_work_end_date,
             *
      FROM   #tWorkingerf
      ORDER  BY
        work_start_date,
        work_end_date;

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
             1 AS is_exempt
      FROM   (SELECT DENSE_RANK()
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
             JOIN #working_table ON #tWorkingerft.table_id = #working_Table.table_id;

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
                   pay_card_gross_tk1_val)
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
                 pay_card_gross_tk1_val
      FROM       #tWorkingerft t1
      INNER JOIN (SELECT pay_sheet_id,
                         MIN(work_start_date) AS work_start_date,
                         MAX(work_end_date) AS work_end_date,
						 #tWorkingerft.consecutive_group_id
                  FROM   #tWorkingerft
                  GROUP  BY
                   pay_sheet_id,
				   #tWorkingerft.consecutive_group_id) AS t2 ON t2.pay_sheet_id = t1.pay_sheet_id AND t2.consecutive_group_id = t1.consecutive_group_id
      ORDER      BY
        work_start_date,
        work_end_date;

      INSERT INTO #taccrual2
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   rule_id)
      SELECT     MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                 Stapd.work_state,
                 Stapd.city,
<<<<<<< HEAD
<<<<<<< HEAD
                 SUM((IIF(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > ISNULL(sick.available_balance_cap, 0.00)
                           AND sick.available_balance_cap != 0), sick.available_balance_cap - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                                                                                                                           + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
||||||| parent of ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
                 SUM((iif(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > isnull(sick.available_balance_cap, 0.00)
                           AND sick.available_balance_cap != 0), sick.available_balance_cap - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                                                                                                                           + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
=======
                 SUM((IIF(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap)
                           AND COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) != 0),
                           COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                      + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
>>>>>>> ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
||||||| parent of e38c546586... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
                 SUM((iif(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > isnull(sick.available_balance_cap, 0.00)
                           AND sick.available_balance_cap != 0), sick.available_balance_cap - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                                                                                                                           + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
=======
                 SUM((IIF(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap)
                           AND COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) != 0),
                           COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                      + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
>>>>>>> e38c546586... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
                 stapd.rule_id
      FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     Sheet.eor_employee_id,
                             Ig.client_id,
                             work_state,
                             Stapd.city,
                             MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                             MAX(stapd.last_paid_date) AS last_paid_date
                  FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Sick_Time_Accrual_Rule sickrule ON Sickrule.rule_id = Stapd.rule_id
                                                                        AND sickrule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sickrule.rule_id
                                                                            AND csrle.client_id = stapd.client_id
                                                                            AND csrle.is_active = 1
                                                                            AND csrle.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
                                                            AND Ig.client_id = Stapd.client_id
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND stapd.is_deleted = 0
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             AND stapd.last_paid_date < sheet.pay_date
                             AND Sickrule.is_show_on_check_stub = 1
                             AND Stapd.work_state IN (SELECT DISTINCT
                                                             SUBSTRING(work_state, 0, 3)
                                                      FROM   #tWorkingerf)
                             AND (Stapd.city IN (SELECT DISTINCT
                                                        city
                                                 FROM   #tWorkingerf)
                                   OR Stapd.city = '')
                  GROUP      BY
                   Sheet.eor_employee_id,
                   Ig.client_id,
                   work_state,
                   Stapd.city,
                   stapd.last_worked_date,
                   stapd.rule_id) t1 ON T1.employee_accrual_id = Stapd.processeed_history_id
                                        AND Stapd.is_eligible = 1
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON sick.rule_id = Stapd.rule_id
                                                        AND ISNULL(sick.city, '') = ISNULL(Stapd.city, '')
                                                        AND sick.is_deleted = 0
                                                        AND sick.is_active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sick.rule_id
                                                                AND csrle.client_id = stapd.client_id
                                                                AND csrle.is_active = 1
                                                                AND csrle.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_srle ON ce_srle.sick_time_rule_id = sick.rule_id
                                                                      AND ce_srle.client_id = stapd.client_id
                                                                      AND ce_srle.is_deleted = 0
                                                                      AND ce_srle.is_apply_sick_time = 1
      GROUP      BY
        stapd.work_state,
        stapd.city,
        stapd.rule_id

      INSERT INTO #taccrual
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours)
      SELECT employee_accrual_id,
             work_state,
             city,
             hours
      FROM   #taccrual2
      ORDER  BY
        work_state

      UPDATE #taccrual
      SET    row_num = IIF((idtable % 3) != 0, idtable % 3, 3)

      IF EXISTS (SELECT 1
                 FROM   #taccrual)
        BEGIN
            INSERT INTO #tWorkingerfcons
                        (is_accrual)
            SELECT 1
            UNION ALL
            SELECT 1;

            INSERT INTO #tWorkingerfcons
                        (is_accrual,
                         pay_date)
            SELECT 1,
                   pay_date
            FROM   Capspay.Ps_Pay_Sheet
            WHERE  pay_sheet_id = @P_Pay_Sheet_Id;
        END;

      INSERT INTO #tWorkingerfcons
                  (is_accrual,
                   work_state1,
                   city1,
                   hours1,
                   work_state2,
                   city2,
                   hours2,
                   work_state3,
                   city3,
                   hours3)
      SELECT          1,
                      a1.work_state,
                      a1.city,
                      a1.hours,
                      a2.work_state,
                      a2.city,
                      a2.hours,
                      a3.work_state,
                      a3.city,
                      a3.hours
      FROM            #taccrual a1
      LEFT OUTER JOIN #taccrual a2 ON a1.idtable = a2.idtable - 1
                                      AND a1.row_num = a2.row_num - 1
      LEFT OUTER JOIN #taccrual a3 ON a1.idtable = a3.idtable - 2
                                      AND a1.row_num = a3.row_num - 2
      WHERE           a1.row_num = 1;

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
           work_state2          VARCHAR(50),
           city2                VARCHAR(100),
           hours2               DECIMAL(8, 2),
           work_state3          VARCHAR(50),
           city3                VARCHAR(100),
           hours3               DECIMAL(8, 2)
        );

<<<<<<< HEAD

        INSERT INTO #tresultserf
                    SELECT   MIN(work_start_date) AS Work_start_date ,
                             MAX(work_end_date) AS Work_end_date ,
                             union_number ,
                             work_state ,
                             sort_order ,
                             earnings_description ,
                             MAX(tk1_name) AS Tk1_name ,
                             MAX(tk1_val) AS Tk1_val ,
                             SUM(units) AS Units ,
                             SUM(pen_units) AS Pen_units ,
                             MAX(rate) AS Rate ,
                             is_hide_rate ,
                             SUM(earnings_amount) AS Earnings_amount ,
                             is_accrual ,
                             pay_date ,
                             work_state1 ,
                             city1 ,
                             hours1 ,
                             work_state2 ,
                             city2 ,
                             hours2 ,
                             work_state3 ,
                             city3 ,
                             hours3
                    FROM     #tWorkingerfcons
                    GROUP BY union_number ,
                             work_state ,
                             sort_order ,
                             earnings_description ,
                             is_hide_rate ,
                             consecutive_group_id ,
                             is_accrual ,
                             accrual_order ,
                             pay_date ,
                             work_state1 ,
                             city1 ,
                             hours1 ,
                             work_state2 ,
                             city2 ,
                             hours2 ,
                             work_state3 ,
                             city3 ,
                             hours3
                    ORDER BY is_accrual ,
                             accrual_order ,
                             Work_start_date ,
                             is_hide_rate ,
                             sort_order,
							 work_state1;

        SET @V_Check_Page = ( CASE WHEN @P_Check_Page IS NULL
                                        OR @P_Check_Page < 1 THEN 1
                                   ELSE @P_Check_Page
                              END
                            );
        SET @V_Return_Rows = ( CASE WHEN @P_Return_Rows IS NULL THEN 1000
                                    ELSE @P_Return_Rows
                               END
                             );
        SET @V_Offset = (( @V_Check_Page - 1 ) * @V_Return_Rows );
        SET @V_Sql = CONCAT(
                               'Select * From #tresultserf Order By id OFFSET ' ,
                               @V_Offset ,
                               ' ROWS FETCH NEXT ' ,
                               @V_Return_Rows ,
                               ' ROWS ONLY'
                           );

        --Print(@V_Sql)
        EXEC sp_executesql @Statement = @V_Sql;
||||||| parent of ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 
      INSERT INTO #tresults
      SELECT work_start_date AS Work_start_date,
             work_end_date AS Work_end_date,
             union_number,
             work_state,
             sort_order,
             earnings_description,
             tk1_name AS Tk1_name,
             tk1_val AS Tk1_val,
             units AS Units,
             pen_units AS Pen_units,
             rate AS Rate,
             is_hide_rate,
             earnings_amount AS Earnings_amount,
             is_accrual,
             pay_date,
             work_state1,
             city1,
             hours1,
             work_state2,
             city2,
             hours2,
             work_state3,
             city3,
             hours3
      FROM   #tworkingcons
      ORDER  BY
        is_accrual,
        work_start_date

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
      SET @V_Offset = ((@V_Check_Page - 1) * @V_Return_Rows);
      SET @V_Sql = CONCAT('Select * From #tResults Order By id OFFSET ', @V_Offset, ' ROWS FETCH NEXT ', @V_Return_Rows, ' ROWS ONLY');

      --Print(@V_Sql)
      EXEC sp_executesql
        @Statement = @V_Sql;
=======
      INSERT INTO #tresults
      SELECT work_start_date AS Work_start_date,
             work_end_date AS Work_end_date,
             union_number,
             work_state,
             sort_order,
             earnings_description,
             tk1_name AS Tk1_name,
             tk1_val AS Tk1_val,
             units AS Units,
             pen_units AS Pen_units,
             rate AS Rate,
             is_hide_rate,
             earnings_amount AS Earnings_amount,
             is_accrual,
             pay_date,
             work_state1,
             city1,
             hours1,
             work_state2,
             city2,
             hours2,
             work_state3,
             city3,
             hours3
      FROM   #tworkingcons
      ORDER  BY
        is_accrual,
        work_start_date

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
      SET @V_Offset = ((@V_Check_Page - 1) * @V_Return_Rows);
      SET @V_Sql = CONCAT('Select * From #tResults Order By id OFFSET ', @V_Offset, ' ROWS FETCH NEXT ', @V_Return_Rows, ' ROWS ONLY');

      --Print(@V_Sql)
      EXEC sp_executesql
        @Statement = @V_Sql;
>>>>>>> ef8368e657... re #3711 Reverted Changes for Min/Max Employee Count and Implemented report Changes 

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
