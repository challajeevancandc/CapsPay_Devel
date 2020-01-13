SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_check_register_bmp] @P_Office                TINYINT,
                                                   @P_Client_Id             VARCHAR(Max),
                                                   @P_Project_Id            VARCHAR(Max),
                                                   @P_Invoice_Group_Id_From BIGINT,
                                                   @P_Invoice_Group_Id_To   BIGINT,
                                                   @P_Invoice_Num_From      BIGINT,
                                                   @P_Invoice_Num_To        BIGINT,
                                                   @P_Batch_From            BIGINT,
                                                   @P_Batch_To              BIGINT,
                                                   @P_Ssn_From              VARCHAR(10),
                                                   @P_Ssn_To                VARCHAR(10),
                                                   @P_Invoice_Date_From     DATE,
                                                   @P_Invoice_Date_To       DATE,
                                                   @P_Work_Date_From        DATE,
                                                   @P_Work_Date_To          DATE,
                                                   @P_Check_Date_From       DATE,
                                                   @P_Check_Date_To         DATE,
                                                   @P_Aggregate_By          VARCHAR(50),
                                                   @P_Order_By              VARCHAR(50),
                                                   @P_Eor_Id                TINYINT,
                                                   @P_User_Id               INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  temp tables and variables
      -- Development
      DECLARE @V_User_Name VARCHAR(100);
      DECLARE @V_Eor_Name VARCHAR(45);
      DECLARE @V_Logo_Path VARCHAR(200);
      DECLARE @Sql NVARCHAR(Max);
	  DECLARE @V_Print_Params VARCHAR(Max);
      DECLARE @V_Pay_Sheets INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @P_Office = NULL;
            SET @P_Client_Id = NULL;
            SET @P_Project_Id = NULL;
            SET @P_Invoice_Group_Id_From = NULL;
            SET @P_Invoice_Group_Id_To = NULL;
            SET @P_Invoice_Num_From = NULL;
            SET @P_Invoice_Num_To = NULL;
            SET @P_Batch_From = 58808;
            SET @P_Batch_To = 58808;
            SET @P_Ssn_From = NULL;
            SET @P_Ssn_To = NULL;
            SET @P_Invoice_Date_From = NULL;
            SET @P_Invoice_Date_To = NULL;
            SET @P_Work_Date_From = NULL;
            SET @P_Work_Date_To = NULL;
            SET @P_Check_Date_From = NULL;
            SET @P_Check_Date_To = NULL;
            SET @P_Aggregate_By = 'Invoice';
            SET @P_Order_By = 'Check';
            SET @P_Eor_Id = '1';
            SET @P_User_Id = 1799;
        END;

      IF isnull(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Invoice';

      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id);
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @P_Eor_Id
                                AND is_deleted = 0);
      SET @V_Logo_Path = (SELECT isnull(logo_path, 'CAPSUniversalLogo.jpg')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0);

      --  cleanup
      IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL
        DROP TABLE #tmpcrkeys;

      IF OBJECT_ID('tempdb..#tmpCRTx') IS NOT NULL
        DROP TABLE #tmpcrtx;

      IF OBJECT_ID('tempdb..#tmpCRTx2') IS NOT NULL
        DROP TABLE #tmpcrtx2;

      IF OBJECT_ID('tempdb..#tmpCRCTab') IS NOT NULL
        DROP TABLE #tmpcrctab;

      IF OBJECT_ID('tempdb..#tmpCRRegister') IS NOT NULL
        DROP TABLE #tmpcrregister;

      IF OBJECT_ID('tempdb..#tmpCRPayments') IS NOT NULL
        DROP TABLE #tmpcrpayments;

      IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w4') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w4;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

      IF OBJECT_ID('tempdb..#tmp_concated_fields') IS NOT NULL
        DROP TABLE #tmp_concated_fields

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_emp_work_dates

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_check_dd_amount') IS NOT NULL
        DROP TABLE #tmp_check_dd_amount

      IF OBJECT_ID('tempdb..#tmp_ps_work_dates') IS NOT NULL
        DROP TABLE #tmp_ps_work_dates

      CREATE TABLE #tmpcrctab
        (
           table_id              BIGINT IDENTITY,
           pay_sheet_id          BIGINT NOT NULL,
           rownum                BIGINT,
           pay_type_code         VARCHAR(50),
           pay_sort_order        VARCHAR(10),
           pay_cost_code         VARCHAR(100),
           pay_work_state        VARCHAR(20),
           pay_units             DECIMAL(18, 4),
           hour_units            DECIMAL(18, 4),
           pay_rate              DECIMAL(18, 4),
           pay_amount            DECIMAL(18, 2),
           pay_taxable_gross     DECIMAL(18, 2),
           pay_nontaxable_gross  DECIMAL(18, 2),
           pay_taxable_units     DECIMAL(18, 2),
           pay_nontaxable_units  DECIMAL(18, 2),
           hour_taxable_units    DECIMAL(18, 2),
           hour_nontaxable_units DECIMAL(18, 2),
           ded_type_code         VARCHAR(255),
           ded_cost_code         VARCHAR(100),
           ded_amount            DECIMAL(18, 2),
           fr_type_code          VARCHAR(255),
           fr_cost_code          VARCHAR(100),
           fr_amount             DECIMAL(18, 2),
           PRIMARY KEY ( table_id )
        );

      CREATE INDEX Ix_tmpcrctab_pay_sheet_id
        ON #tmpcrctab(pay_sheet_id)

      CREATE TABLE #tmp_ig_employee_state_w4
        (
           eor_employee_id BIGINT,
           state           VARCHAR(5),
           info_date       DATETIME,
           w4source        VARCHAR(15),
           w4_parms        VARCHAR(Max)
        );

      CREATE TABLE #tmpcrtx
        (
           table_id              BIGINT IDENTITY,
           pay_sheet_id          BIGINT,
           pay_sheet_id_dummy    BIGINT,
           tx_type               VARCHAR(10),
           tx_order              BIGINT,
           rownum                BIGINT NULL,
           tx_item               VARCHAR(255),
           work_state            VARCHAR(20),
           pay_units             DECIMAL(18, 4),
           hour_units            DECIMAL(18, 4),
           tx_rate               DECIMAL(18, 4),
           sort_order            VARCHAR(20),
           cost_code             VARCHAR(100),
           tx_amount             DECIMAL(18, 2),
           pay_taxable_gross     DECIMAL(18, 2),
           pay_nontaxable_gross  DECIMAL(18, 2),
           pay_taxable_units     DECIMAL(18, 2),
           pay_nontaxable_units  DECIMAL(18, 2),
           hour_taxable_units    DECIMAL(18, 2),
           hour_nontaxable_units DECIMAL(18, 2),
           client_id             BIGINT,
           fringe_type           VARCHAR(5),
           overhead_type         VARCHAR(10),
           overhead_type_id      BIGINT,
           fringe_line_updated   TINYINT DEFAULT 0,
           PRIMARY KEY ( table_id )
        );

      CREATE INDEX Ix_tmpcrtx_pay_sheet_id
        ON #tmpcrtx(pay_sheet_id)

      CREATE TABLE #tmpcrkeys
        (
           table_id             BIGINT IDENTITY,
           pay_sheet_id         BIGINT,
           eor_employee_id      BIGINT,
           client_id            BIGINT,
           as_of_date           DATETIME,
           is_corp              SMALLINT,
           is_feature           SMALLINT,
           pay_sheet_id_payment BIGINT,
           sheet_check_number   BIGINT,
           PRIMARY KEY ( table_id )
        );

      CREATE INDEX Ix_tmpcrkeys_pay_sheet_id
        ON #tmpcrkeys(pay_sheet_id)

      CREATE INDEX Ix_tmpcrkeys_pay_sheet_id_payment
        ON #tmpcrkeys(pay_sheet_id_payment)

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF @P_Office IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Office : ', (SELECT process_center_name
                                                                    FROM   Capspay.Ax_Office
                                                                    WHERE  office_id = @P_Office), ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                             concat(';', client_name)
                                                                                      FROM   Capspay.Cl_Client icl
                                                                                      JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                      ORDER  BY
                                                                                       concat(';', client_name)
                                                                                      FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Project : ', (SELECT DISTINCT
                                                                                STUFF((SELECT DISTINCT
                                                                                              concat(';', icl.proj_name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                       ORDER  BY
                                                                                        concat(';', icl.proj_name)
                                                                                       FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Group: ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From))

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To))
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From))

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Print_Params = concat(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Num_To))
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END
      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Batch : ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Print_Params = concat(@V_Print_Params, 'to : ', @P_Batch_To)
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'SSN From : ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Print_Params = concat(@V_Print_Params, 'SSN To : ', @P_Ssn_To)
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date : ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END
      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Work Date : ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END
      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Check Date : ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Eor_Id IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Corp : ', (SELECT corp_name
                                                                  FROM   Capspay.Aa_Eor
                                                                  WHERE  eor_id = @P_Eor_Id), ';    ')

      --  Grab the keys
      INSERT #tmpcrkeys
             (pay_sheet_id,
              eor_employee_id,
              client_id,
              as_of_date,
              is_corp,
              is_feature,
              pay_sheet_id_payment,
              sheet_check_number)
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 cl.client_id AS client_id,
                 COALESCE(ig.finalized_date, concat(format(ig.pay_date, 'yyyy-MM-dd'), ' 23:59:59')) AS as_of_date,
                 CASE
                   WHEN ps.eor_loan_out_corp_id IS NULL THEN
                     0
                   ELSE
                     1
                 END AS is_corp,
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature,
                 COALESCE(psReissue.pay_sheet_id, ps.pay_sheet_id) AS pay_sheet_id_payment,
                 isnull(COALESCE(psReissue.check_number, ps.check_number), '0') AS sheet_check_number
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
                                             AND office.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Pay_Sheet psReissue ON psReissue.pay_sheet_reprint_id = ps.pay_sheet_id
                                                   AND psReissue.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                   AND cl_type.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                 AND (@P_Batch_From IS NULL
                       OR (pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To))
                 AND (@P_Ssn_From IS NULL
                       OR (ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (Cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (tch.start_of_week BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ig.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To))
                 AND (ig.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                            OR (@P_Batch_From IS NOT NULL
                                AND @P_Batch_From = @P_Batch_To)))
                 AND ig.is_deleted = 0

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT          tcg.work_state,
                             tch.pay_sheet_id,
                             tcg.work_start_date,
                             tcg.work_end_date,
                             tch.timecard_header_id,
                             tcg.timecard_gross_id,
                             NULL AS Timecard_Expense_Id,
                             NULL AS Timecard_Other_Pay_Id,
                             tcg.pay_type_id,
                             COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                             COALESCE(tcg.tk3_val, tcd.tk3_val, tch_tk.tk3_val) AS tk3_val,
                             COALESCE(tcg.tk4_val, tcd.tk4_val, tch_tk.tk4_val) AS tk4_val,
                             COALESCE(tcg.tk5_val, tcd.tk5_val, tch_tk.tk5_val) AS tk5_val,
                             tcg.g_calc_pay_rate AS calc_rate,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.is_taxable,
                             CONCAT(sched_occ.Occ_Code,' ',sched_occ.description) AS occ_description,
                             un.union_local_id,
                             un.description union_description,
                             loc.loc_code,
                             proj.proj_name,
                             proj.job_number
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.timecard_day_id = tcd.timecard_day_id
                                                              AND tcg.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             INNER JOIN      #tmpcrkeys ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                        AND proj.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                          AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                          AND sched.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                        AND loc.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                          AND un.is_deleted = 0
             WHERE           tch.is_deleted = 0
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT          tcg.work_state,
                             tch.pay_sheet_id,
                             tcg.work_start_date,
                             tcg.work_end_date,
                             tch.timecard_header_id,
                             tcg.timecard_gross_id,
                             NULL AS Timecard_Expense_Id,
                             NULL AS Timecard_Other_Pay_Id,
                             tcg.pay_type_id,
                             COALESCE(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             COALESCE(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
                             COALESCE(tcg.tk3_val, tch_tk.tk3_val) AS tk3_val,
                             COALESCE(tcg.tk4_val, tch_tk.tk4_val) AS tk4_val,
                             COALESCE(tcg.tk5_val, tch_tk.tk5_val) AS tk5_val,
                             tcg.g_calc_pay_rate AS calc_rate,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.is_taxable,
                             CONCAT(sched_occ.Occ_Code,' ',sched_occ.description) AS occ_description,
                             un.union_local_id,
                             un.description union_description,
                             loc.loc_code,
                             proj.proj_name,
                             proj.job_number
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             INNER JOIN      #tmpcrkeys ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                        AND proj.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                          AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                          AND sched.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                        AND loc.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                          AND un.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
             --Expenses
             UNION ALL
             SELECT          loc.loc_state AS work_state,
                             tch.pay_sheet_id,
                             tce.expense_date AS work_start_date,
                             tce.expense_date AS work_end_date,
                             tch.timecard_header_id,
                             NULL AS timecard_gross_id,
                             tce.timecard_expense_id,
                             NULL AS timecard_other_pay_id,
                             tce.pay_type_id,
                             COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             COALESCE(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                             COALESCE(tce.tk3_val, tch_tk.tk3_val) AS tk3_val,
                             COALESCE(tce.tk4_val, tch_tk.tk4_val) AS tk4_val,
                             COALESCE(tce.tk5_val, tch_tk.tk5_val) AS tk5_val,
                             tce.expense_rate AS calc_rate,
                             tce.expense_quantity AS pay_units,
                             tce.expense_amount AS pay_amount,
                             tce.is_taxable,
                             CONCAT(sched_occ.Occ_Code,' ',sched_occ.description) AS occ_description,
                             un.union_local_id,
                             un.description union_description,
                             loc.loc_code,
                             proj.proj_name,
                             proj.job_number
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                        AND loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             INNER JOIN      #tmpcrkeys ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                        AND proj.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                          AND sched.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                          AND un.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND isnull(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT          loc.loc_state AS work_state,
                              tch.pay_sheet_id,
                              tco.other_pay_date AS work_start_date,
                              tco.other_pay_date AS work_end_date,
                              tch.timecard_header_id,
                              NULL AS timecard_gross_id,
                              NULL AS Timecard_Expense_Id,
                              tco.timecard_other_pay_id AS timecard_other_pay_id,
                              tco.pay_type_id,
                              COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                              COALESCE(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                              COALESCE(tco.tk3_val, tch_tk.tk3_val) AS tk3_val,
                              COALESCE(tco.tk4_val, tch_tk.tk4_val) AS tk4_val,
                              COALESCE(tco.tk5_val, tch_tk.tk5_val) AS tk5_val,
                              tco.other_pay_rate AS calc_rate,
                              tco.other_pay_quantity AS pay_units,
                              tco.other_pay_total_gross AS pay_amount,
                              is_taxable AS is_taxable,
                              CONCAT(sched_occ.Occ_Code,' ',sched_occ.description) AS occ_description,
                              un.union_local_id,
                              un.description union_description,
                              loc.loc_code,
                              proj.proj_name,
                              proj.job_number
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                          AND tco.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                      AND proj_loc.is_deleted = 0
              INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                         AND loc.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
              INNER JOIN      #tmpcrkeys ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                          AND sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
              INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                          AND cont.is_deleted = 0
              INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                           AND un.is_deleted = 0
              INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                               AND other_pay_def.is_deleted = 0
              WHERE           tch.is_deleted = 0
                              AND isnull(tch.timecard_type_id, 0) != 5) AS a

      --  Transactions
      --  Earnings - gross pay
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   work_state,
                   pay_units,
                   hour_units,
                   tx_rate,
                   sort_order,
                   cost_code,
                   tx_amount,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units,
                   hour_taxable_units,
                   hour_nontaxable_units)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'PAY' AS tx_type,
                 pt.description AS tx_item,
                 tcg.work_state,
                 SUM(iif(pt.is_show_hours = 0, isnull(COALESCE(tcga.split_hours, tcg.pay_units), 0), 0)) AS pay_units,
                 SUM(iif(pt.is_show_hours = 1, isnull(COALESCE(tcga.split_hours, tcg.pay_units), 0), 0)) AS hour_units,
                 tcg.calc_rate AS tx_rate,
                 pt.sort_order AS sort_order,
                 concat(COALESCE(tcga.tk3_val, tcg.tk3_val, ''), CASE
                                                                   WHEN COALESCE(tcga.tk2_val, tcg.tk2_val, '') > '' THEN
                                                                     concat('.', COALESCE(tcga.tk2_val, tcg.tk2_val))
                                                                   ELSE
                                                                     ''
                                                                 END, CASE
                                                                        WHEN COALESCE(tcga.tk1_val, tcg.tk1_val, '') > '' THEN
                                                                          concat('.', COALESCE(tcga.tk1_val, tcg.tk1_val))
                                                                        ELSE
                                                                          ''
                                                                      END, CASE
                                                                             WHEN COALESCE(tcga.tk4_val, tcg.tk4_val, '') > '' THEN
                                                                               concat('.', COALESCE(tcga.tk4_val, tcg.tk4_val))
                                                                             ELSE
                                                                               ''
                                                                           END, CASE
                                                                                  WHEN COALESCE(tcga.tk5_val, tcg.tk5_val, '') > '' THEN
                                                                                    concat('.', COALESCE(tcga.tk5_val, tcg.tk5_val))
                                                                                  ELSE
                                                                                    ''
                                                                                END) AS cost_code,
                 SUM(COALESCE(tcga.split_gross, tcg.pay_amount)) AS tx_amount,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                         COALESCE(tcga.split_gross, tcg.pay_amount)
                       ELSE
                         0
                     END) AS pay_taxable_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                         COALESCE(tcga.split_gross, tcg.pay_amount)
                       ELSE
                         0
                     END) AS pay_nontaxable_gross,
                 SUM(iif(pt.is_show_hours = 0, CASE
                                                 WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                                                   COALESCE(tcga.split_hours, tcg.pay_units)
                                                 ELSE
                                                   0
                                               END, 0)) AS pay_taxable_units,
                 SUM(iif(pt.is_show_hours = 0, CASE
                                                 WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                                                   COALESCE(tcga.split_hours, tcg.pay_units)
                                                 ELSE
                                                   0
                                               END, 0)) AS pay_nontaxable_units,
                 SUM(iif(pt.is_show_hours = 1, CASE
                                                 WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                                                   COALESCE(tcga.split_hours, tcg.pay_units)
                                                 ELSE
                                                   0
                                               END, 0)) AS hour_taxable_units,
                 SUM(iif(pt.is_show_hours = 1, CASE
                                                 WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                                                   COALESCE(tcga.split_hours, tcg.pay_units)
                                                 ELSE
                                                   0
                                               END, 0)) AS hour_nontaxable_units
      FROM       #tmpcrkeys
      INNER JOIN #tmp_gross_lines tcg ON #tmpcrkeys.pay_sheet_id = tcg.pay_sheet_id
      LEFT JOIN  Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                         AND tcga.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcg.timecard_header_id
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        pt.description,
        tcg.work_state,
        tcg.calc_rate,
        pt.sort_order,
        concat(COALESCE(tcga.tk3_val, tcg.tk3_val, ''), CASE
                                                          WHEN COALESCE(tcga.tk2_val, tcg.tk2_val, '') > '' THEN
                                                            concat('.', COALESCE(tcga.tk2_val, tcg.tk2_val))
                                                          ELSE
                                                            ''
                                                        END, CASE
                                                               WHEN COALESCE(tcga.tk1_val, tcg.tk1_val, '') > '' THEN
                                                                 concat('.', COALESCE(tcga.tk1_val, tcg.tk1_val))
                                                               ELSE
                                                                 ''
                                                             END, CASE
                                                                    WHEN COALESCE(tcga.tk4_val, tcg.tk4_val, '') > '' THEN
                                                                      concat('.', COALESCE(tcga.tk4_val, tcg.tk4_val))
                                                                    ELSE
                                                                      ''
                                                                  END, CASE
                                                                         WHEN COALESCE(tcga.tk5_val, tcg.tk5_val, '') > '' THEN
                                                                           concat('.', COALESCE(tcga.tk5_val, tcg.tk5_val))
                                                                         ELSE
                                                                           ''
                                                                       END),
        tcha.is_negative_adjustment
      ORDER      BY
        #tmpcrkeys.pay_sheet_id,
        pt.sort_order,
        pt.description,
        tcg.work_state,
        tcg.calc_rate,
        tcha.is_negative_adjustment ASC;

      --  Employee Deductions
      --  Deductions - employee tax
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'DED',
                 CASE
                   WHEN COALESCE(emp_tax.state, '') != '' THEN
                     concat(taxType.description, ' - ', emp_tax.state)
                   ELSE
                     taxType.description
                 END AS tx_item,
                 NULL AS sort_order,
                 SUM(isnull(emp_tax.amount, 0))
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpcrkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON tch.timecard_header_id = emp_tax.timecard_header_id
                                               AND emp_tax.is_employee_tax = 1
                                               AND emp_tax.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.Timecard_Header_Id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON emp_tax.tax_type_id = taxType.tax_type_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address empAddr ON ps.eor_employee_address_res_id = empAddr.eor_employee_address_id
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        CASE
          WHEN COALESCE(emp_tax.state, '') != '' THEN
            concat(taxType.description, ' - ', emp_tax.state)
          ELSE
            taxType.description
        END,
        tcha.is_negative_adjustment,
        taxType.sort_order
      ORDER      BY
        #tmpcrkeys.pay_sheet_id,
        taxType.sort_order,
        tx_item,
        tcha.is_negative_adjustment ASC;

      --  Deductions - regular
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'DED',
                 ded_type.description,
                 200000,
                 SUM(isnull(ded.amount, 0))
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction ded ON tch.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_not_taken = 0
                                                      AND ded.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded.deduction_type_id = ded_type.deduction_type_id
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        ded_type.description,
        tcha.is_negative_adjustment
      ORDER      BY
        #tmpcrkeys.pay_sheet_id,
        ded_type.description,
        tcha.is_negative_adjustment ASC;

      --  Deductions - garnishments
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'DED' AS tx_type,
                 concat(MAX(garn_type.garnishment_type), isnull(concat(' - ', COALESCE(CASE
                                                                                         WHEN eo_garn.case_identifier = '' THEN
                                                                                           NULL
                                                                                         ELSE
                                                                                           eo_garn.case_identifier
                                                                                       END, CASE
                                                                                              WHEN eo_garn.order_identifier = '' THEN
                                                                                                NULL
                                                                                              ELSE
                                                                                                eo_garn.order_identifier
                                                                                            END, CASE
                                                                                                   WHEN eo_garn.identifier = '' THEN
                                                                                                     NULL
                                                                                                   ELSE
                                                                                                     eo_garn.identifier
                                                                                                 END)), '')) AS pay_type_code,
                 300000 AS sort_order,
                 SUM(isnull(garn.amount, 0)) AS tx_amount
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Ps_Deduction garn ON #tmpcrkeys.pay_sheet_id = garn.pay_sheet_id
                                              AND garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON garn.eor_employee_garnishment_id = eo_garn.eor_employee_garnishment_id
      LEFT JOIN  Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eo_garn.garnishment_type_id
                                                          AND garn_type.is_deleted = 0
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        isnull(concat(' - ', COALESCE(CASE
                                        WHEN eo_garn.case_identifier = '' THEN
                                          NULL
                                        ELSE
                                          eo_garn.case_identifier
                                      END, CASE
                                             WHEN eo_garn.order_identifier = '' THEN
                                               NULL
                                             ELSE
                                               eo_garn.order_identifier
                                           END, CASE
                                                  WHEN eo_garn.identifier = '' THEN
                                                    NULL
                                                  ELSE
                                                    eo_garn.identifier
                                                END)), '')
      ORDER      BY
        #tmpcrkeys.pay_sheet_id,
        pay_type_code;

      --  Deductions - trusts
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'DED' AS tx_type,
                 concat('Trust Fund', isnull(concat(' - ', CASE
                                                             WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN
                                                               NULL
                                                             ELSE
                                                               COALESCE(vendor2.vendor_name, vendor.vendor_name)
                                                           END), '')) AS pay_type_code,
                 400000 AS sort_order,
                 SUM(isnull(trust.amount, 0)) AS tx_amount
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Ps_Deduction trust ON #tmpcrkeys.pay_sheet_id = trust.pay_sheet_id
                                               AND trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor vendor2 ON eo_trust.pr_vendor2_id = vendor2.pr_vendor_id
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        concat('Trust Fund', isnull(concat(' - ', CASE
                                                    WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN
                                                      NULL
                                                    ELSE
                                                      COALESCE(vendor2.vendor_name, vendor.vendor_name)
                                                  END), ''))
      ORDER      BY
        #tmpcrkeys.pay_sheet_id,
        pay_type_code;

      --  Employer fringes
      --  Non-wage compensation
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount,
                   client_id,
                   fringe_type)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'FR',
                 CASE
                   WHEN COALESCE(billing.work_state, '') != '' THEN
                     concat(dedType.description, ' - ', billing.work_state)
                   ELSE
                     dedType.description
                 END AS tx_item,
                 1 AS sort_order,
                 CASE
                   WHEN #tmpcrkeys.is_feature = 1 THEN
                     COALESCE(billing.tk1_val, '')
                   ELSE
                     ''
                 END AS cost_code,
                 SUM(isnull(billing.amount, 0)),
                 MAX(#tmpcrkeys.client_id) AS client_id,
                 'D' AS fringe_type
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tch.timecard_header_id = billing.timecard_header_id
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
      WHERE      dedType.is_billable_deduction = 0
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        CASE
          WHEN COALESCE(billing.work_state, '') != '' THEN
            concat(dedType.description, ' - ', billing.work_state)
          ELSE
            dedType.description
        END,
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            COALESCE(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment
      ORDER      BY
        tx_item,
        cost_code,
        tcha.is_negative_adjustment ASC;

      UPDATE #tmpcrtx
      SET    #tmpcrtx.cost_code = cgo.tk1_val,
             #tmpcrtx.fringe_line_updated = 1
      FROM   #tmpcrtx
             INNER JOIN Capspay.Cc_Cost_Code cc ON cc.tk1_val = #tmpcrtx.cost_code
                                                   AND cc.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_code_id = cc.cost_code_id
                                                             AND ccgd.is_deleted = 0
             INNER JOIN Capspay.Cl_Client cl ON cl.cost_group_id = ccgd.cost_group_id
                                                AND cl.client_id = #tmpcrtx.client_id
                                                AND cl.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo ON ccgd.cat_type_id = cgo.cat_type_id
                                                              AND cgo.cost_group_id = ccgd.cost_group_id
                                                              AND cgo.is_deleted = 0
             INNER JOIN Capspay.Cc_Overhead_Type ot ON ot.overhead_type_id = cgo.overhead_type_id
                                                       AND ot.eor_id = @P_Eor_Id
                                                       AND ot.is_deleted = 0
                                                       AND LOWER(ot.description) = 'other'
      WHERE  cost_code IS NOT NULL
             AND tx_type = 'FR'
             AND fringe_type = 'D';

      --  Taxes
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount,
                   client_id,
                   fringe_type,
                   overhead_type)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'FR',
                 CASE
                   WHEN COALESCE(billing.work_state, '') != '' THEN
                     concat(taxType.description, ' - ', billing.work_state)
                   ELSE
                     taxType.description
                 END AS tx_item,
                 concat(CASE
                          WHEN taxType.is_fed = 1 THEN
                            'a'
                          WHEN billing.work_state = empAddr.state THEN
                            'b'
                          ELSE
                            'c'
                        END, isnull(taxType.sort_order, '1')) AS sort_order,
                 CASE
                   WHEN #tmpcrkeys.is_feature = 1 THEN
                     COALESCE(billing.tk1_val, '')
                   ELSE
                     ''
                 END AS cost_code,
                 SUM(isnull(billing.amount, 0)),
                 MAX(#tmpcrkeys.client_id) AS client_id,
                 'T' AS fringe_type,
                 MAX(taxType.overhead_type) AS overhead_type
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpcrkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address empAddr ON ps.eor_employee_address_res_id = eor_employee_address_id
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        concat(CASE
                 WHEN taxType.is_fed = 1 THEN
                   'a'
                 WHEN billing.work_state = empAddr.state THEN
                   'b'
                 ELSE
                   'c'
               END, isnull(taxType.sort_order, '1')),
        CASE
          WHEN COALESCE(billing.work_state, '') != '' THEN
            concat(taxType.description, ' - ', billing.work_state)
          ELSE
            taxType.description
        END,
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            COALESCE(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment
      ORDER      BY
        CASE
          WHEN COALESCE(billing.work_state, '') != '' THEN
            concat(taxType.description, ' - ', billing.work_state)
          ELSE
            taxType.description
        END,
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            COALESCE(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment ASC;

      UPDATE #tmpcrtx
      SET    #tmpcrtx.cost_code = cgo.tk1_val,
             #tmpcrtx.fringe_line_updated = 1
      FROM   #tmpcrtx
             INNER JOIN Capspay.Cc_Cost_Code cc ON cc.tk1_val = #tmpcrtx.cost_code
                                                   AND cc.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_code_id = cc.cost_code_id
                                                             AND ccgd.is_deleted = 0
             INNER JOIN Capspay.Cl_Client cl ON cl.cost_group_id = ccgd.cost_group_id
                                                AND cl.client_id = #tmpcrtx.client_id
                                                AND cl.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo ON ccgd.cat_type_id = cgo.cat_type_id
                                                              AND cgo.cost_group_id = ccgd.cost_group_id
                                                              AND cgo.is_deleted = 0
             INNER JOIN Capspay.Cc_Overhead_Type ot ON ot.overhead_type_id = cgo.overhead_type_id
                                                       AND ot.eor_id = @P_Eor_Id
                                                       AND ot.is_deleted = 0
                                                       AND #tmpcrtx.overhead_type = (CASE
                                                                                       WHEN #tmpcrtx.overhead_type IS NOT NULL THEN
                                                                                         ot.overhead_type
                                                                                       ELSE
                                                                                         #tmpcrtx.overhead_type
                                                                                     END)
                                                       AND 'other' = (CASE
                                                                        WHEN #tmpcrtx.overhead_type IS NULL THEN
                                                                          LOWER(ot.description)
                                                                        ELSE
                                                                          'other'
                                                                      END)
      WHERE  cost_code IS NOT NULL
             AND tx_type = 'FR'
             AND fringe_type = 'T';

      --  Union Fringes
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount,
                   client_id,
                   fringe_type,
                   overhead_type)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'FR',
                 COALESCE(frType.fringe_sub_type, ''),
                 MAX(frType.print_order) AS print_order,
                 CASE
                   WHEN #tmpcrkeys.is_feature = 1 THEN
                     COALESCE(billing.tk1_val, '')
                   ELSE
                     ''
                 END AS cost_code,
                 SUM(isnull(billing.fringe_amount, 0)) AS tx_amount,
                 #tmpcrkeys.client_id AS client_id,
                 'F' AS fringe_type,
                 MAX(frLine.overhead_type) AS overhead_type
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.Timecard_Header_Id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      WHERE      frType.is_holiday = 0
                 AND frType.is_vacation = 0
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        #tmpcrkeys.client_id,
        COALESCE(frType.fringe_sub_type, ''),
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            COALESCE(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment
      ORDER      BY
        COALESCE(frType.fringe_sub_type, ''),
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            COALESCE(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment ASC;

      UPDATE #tmpcrtx
      SET    #tmpcrtx.cost_code = cgo.tk1_val,
             #tmpcrtx.fringe_line_updated = 1
      FROM   #tmpcrtx
             INNER JOIN Capspay.Cc_Cost_Code cc ON cc.tk1_val = #tmpcrtx.cost_code
                                                   AND cc.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_code_id = cc.cost_code_id
                                                             AND ccgd.is_deleted = 0
             INNER JOIN Capspay.Cl_Client cl ON cl.cost_group_id = ccgd.cost_group_id
                                                AND cl.client_id = #tmpcrtx.client_id
                                                AND cl.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo ON ccgd.cat_type_id = cgo.cat_type_id
                                                              AND cgo.cost_group_id = ccgd.cost_group_id
                                                              AND cgo.is_deleted = 0
             INNER JOIN Capspay.Cc_Overhead_Type ot ON ot.overhead_type_id = cgo.overhead_type_id
                                                       AND ot.eor_id = @P_Eor_Id
                                                       AND ot.is_deleted = 0
                                                       AND #tmpcrtx.overhead_type = (CASE
                                                                                       WHEN #tmpcrtx.overhead_type IS NOT NULL THEN
                                                                                         ot.overhead_type
                                                                                       ELSE
                                                                                         #tmpcrtx.overhead_type
                                                                                     END)
                                                       AND 'other' = (CASE
                                                                        WHEN #tmpcrtx.overhead_type IS NULL THEN
                                                                          LOWER(ot.description)
                                                                        ELSE
                                                                          'other'
                                                                      END)
      WHERE  cost_code IS NOT NULL
             AND tx_type = 'FR'
             AND fringe_type = 'F';

      --  W/C & Fees
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount,
                   client_id,
                   fringe_type,
                   overhead_type_id)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'FR',
                 CASE
                   WHEN COALESCE(billing.work_state, '') != '' THEN
                     concat(billing.description, ' - ', billing.work_state)
                   ELSE
                     billing.description
                 END AS tx_item,
                 99999,
                 CASE
                   WHEN #tmpcrkeys.is_feature = 1 THEN
                     COALESCE(billing.tk1_val, '')
                   ELSE
                     ''
                 END AS cost_code,
                 SUM(isnull(billing.amount, 0)) AS tx_amount,
                 MAX(#tmpcrkeys.client_id) AS client_id,
                 'F&R' AS fringe_type,
                 MAX(feeType.overhead_type_id) AS overhead_type_id
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing billing ON tch.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      WHERE      NOT (billing.line_type IN ('D', 'T', 'W'))
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        CASE
          WHEN COALESCE(billing.work_state, '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END,
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            COALESCE(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment
      ORDER      BY
        CASE
          WHEN COALESCE(billing.work_state, '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END,
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            COALESCE(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment ASC;

      UPDATE #tmpcrtx
      SET    #tmpcrtx.cost_code = cgo.tk1_val,
             #tmpcrtx.fringe_line_updated = 1
      FROM   #tmpcrtx tcrt
             INNER JOIN Capspay.Cc_Cost_Code cc ON cc.tk1_val = tcrt.cost_code
                                                   AND cc.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_code_id = cc.cost_code_id
                                                             AND ccgd.is_deleted = 0
             INNER JOIN Capspay.Cl_Client cl ON cl.cost_group_id = ccgd.cost_group_id
                                                AND cl.client_id = tcrt.client_id
                                                AND cl.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo ON ccgd.cat_type_id = cgo.cat_type_id
                                                              AND cgo.cost_group_id = ccgd.cost_group_id
                                                              AND cgo.is_deleted = 0
             INNER JOIN Capspay.Cc_Overhead_Type ot ON ot.overhead_type_id = cgo.overhead_type_id
                                                       AND ot.eor_id = @P_Eor_Id
                                                       AND ot.is_deleted = 0
                                                       AND 1 = (CASE
                                                                  WHEN tcrt.overhead_type IS NOT NULL THEN
                                                                    (SELECT 1
                                                                     WHERE  tcrt.overhead_type = ot.overhead_type)
                                                                  ELSE
                                                                    (SELECT 1
                                                                     WHERE  LOWER(ot.description) = 'other')
                                                                END)
      WHERE  tcrt.cost_code IS NOT NULL
             AND tx_type = 'FR'
             AND fringe_type = 'F&R';

      --  W/C (Line Type W)
      INSERT INTO #tmpcrtx
                  (pay_sheet_id,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount,
                   client_id,
                   fringe_type)
      SELECT     #tmpcrkeys.pay_sheet_id,
                 'FR' AS tx_type,
                 CASE
                   WHEN isnull((billing.work_state), '') != '' THEN
                     concat(billing.description, ' - ', billing.work_state)
                   ELSE
                     billing.description
                 END AS tx_item,
                 99999 AS sort_order,
                 CASE
                   WHEN #tmpcrkeys.is_feature = 1 THEN
                     isnull(billing.tk1_val, '')
                   ELSE
                     ''
                 END AS cost_code,
                 SUM(isnull(billing.amount, 0)) AS tx_amount,
                 MAX(#tmpcrkeys.client_id) AS client_id,
                 'W' AS fringe_type
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.Timecard_Header_Id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON tch.timecard_header_id = billing.timecard_header_id
                                                                     AND billing.is_deleted = 0
      GROUP      BY
        #tmpcrkeys.pay_sheet_id,
        CASE
          WHEN isnull((billing.work_state), '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END,
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            isnull(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment
      ORDER      BY
        CASE
          WHEN isnull((billing.work_state), '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END,
        CASE
          WHEN #tmpcrkeys.is_feature = 1 THEN
            isnull(billing.tk1_val, '')
          ELSE
            ''
        END,
        tcha.is_negative_adjustment ASC;

      UPDATE #tmpcrtx
      SET    #tmpcrtx.cost_code = cgo.tk1_val,
             #tmpcrtx.fringe_line_updated = 1
      FROM   #tmpcrtx
             INNER JOIN Capspay.Cc_Cost_Code cc ON cc.tk1_val = #tmpcrtx.cost_code
                                                   AND cc.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_code_id = cc.cost_code_id
                                                             AND ccgd.is_deleted = 0
             INNER JOIN Capspay.Cl_Client cl ON cl.cost_group_id = ccgd.cost_group_id
                                                AND cl.client_id = #tmpcrtx.client_id
                                                AND cl.is_deleted = 0
             INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo ON ccgd.cat_type_id = cgo.cat_type_id
                                                              AND cgo.cost_group_id = ccgd.cost_group_id
                                                              AND cgo.is_deleted = 0
             INNER JOIN Capspay.Cc_Overhead_Type ot ON ot.overhead_type_id = cgo.overhead_type_id
                                                       AND ot.eor_id = @P_Eor_Id
                                                       AND ot.is_deleted = 0
                                                       AND UPPER(ot.overhead_type) = 'WC'
      WHERE  cost_code IS NOT NULL
             AND tx_type = 'FR'
             AND fringe_type = 'W';

      -- Make cost codes that are not updated to fringe lines as empty.
      UPDATE #tmpcrtx
      SET    cost_code = ''
      WHERE  fringe_line_updated = 0
             AND tx_type = 'FR';

      --  cross-tab
      DELETE FROM #tmpcrtx
      WHERE  tx_amount = 0;

      UPDATE #tmpcrtx
      SET    rownum = t2.rownumber
      FROM   #tmpcrtx t1
             INNER JOIN (SELECT row_number()
                                  OVER (
                                    Partition BY pay_sheet_id, tx_type
                                    ORDER BY table_id ) rowNumber,
                                pay_sheet_id,
                                tx_type,
                                table_id
                         FROM   #tmpcrtx) t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                                AND t1.tx_type = t2.tx_type
                                                AND t1.table_id = t2.table_id;

      SELECT *
      INTO   #tmpcrtx2
      FROM   #tmpcrtx;

      --  create cross-tab result set (Pay, Ded and Billing items side-by-side)
      INSERT #tmpcrctab
             (pay_sheet_id,
              rownum)
      SELECT    t1.pay_sheet_id,
                COALESCE(t1.rownum, t2.rownum) AS sequence
      FROM      #tmpcrtx t1
      LEFT JOIN #tmpcrtx2 t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                AND t1.rownum = t2.rownum
      GROUP     BY
        t1.pay_sheet_id,
        COALESCE(t1.rownum, t2.rownum);

      UPDATE #tmpcrctab
      SET    pay_type_code = t1.tx_item,
             pay_work_state = t1.work_state,
             pay_cost_code = t1.cost_code,
             pay_units = t1.pay_units,
             hour_units = t1.hour_units,
             pay_rate = t1.tx_rate,
             pay_amount = t1.tx_amount,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units,
             hour_taxable_units = t1.hour_taxable_units,
             hour_nontaxable_units = t1.hour_nontaxable_units
      FROM   #tmpcrctab tr,
             #tmpcrtx t1
      WHERE  tr.pay_sheet_id = t1.pay_sheet_id
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'PAY';

      UPDATE #tmpcrctab
      SET    ded_type_code = t1.tx_item,
             ded_cost_code = t1.cost_code,
             ded_amount = t1.tx_amount
      FROM   #tmpcrctab tr,
             #tmpcrtx t1
      WHERE  tr.pay_sheet_id = t1.pay_sheet_id
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'DED';

      UPDATE #tmpcrctab
      SET    fr_type_code = t1.tx_item,
             fr_cost_code = t1.cost_code,
             fr_amount = t1.tx_amount
      FROM   #tmpcrctab tr,
             #tmpcrtx t1
      WHERE  tr.pay_sheet_id = t1.pay_sheet_id
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'FR';

      --	allowances for res state, work states
      IF OBJECT_ID('tempdb..#tmp_ig_employee_states') IS NOT NULL
        DROP TABLE #tmp_ig_employee_states;

      CREATE TABLE #tmp_ig_employee_states
        (
           eor_employee_id BIGINT,
           state           VARCHAR(15),
           pay_sheet_id    BIGINT,
           info_date       DATETIME
        );

      INSERT INTO #tmp_ig_employee_states
                  (eor_employee_id,
                   state,
                   pay_sheet_id,
                   info_date)
      --	res state
      SELECT     DISTINCT
                 #tmpcrkeys.eor_employee_id,
                 eor_emp_addr.state,
                 #tmpcrkeys.pay_sheet_id,
                 #tmpcrkeys.as_of_date
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpcrkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      WHERE      #tmpcrkeys.is_corp = 0
      UNION -- work states
      SELECT     DISTINCT
                 #tmpcrkeys.eor_employee_id,
                 tcg.work_state,
                 #tmpcrkeys.pay_sheet_id,
                 MAX(#tmpcrkeys.as_of_date) AS as_of_date
      FROM       #tmpcrkeys
      INNER JOIN #tmp_gross_lines tcg ON #tmpcrkeys.pay_sheet_id = tcg.pay_sheet_id
      WHERE      #tmpcrkeys.is_corp = 0
      GROUP      BY
        #tmpcrkeys.eor_employee_id,
        tcg.work_state,
        #tmpcrkeys.pay_sheet_id

      CREATE INDEX Ix_zz_ig_employee_states_eor_employee_id_state
        ON #tmp_ig_employee_states(eor_employee_id ASC, state)

      EXECUTE Capspay.rp_get_allowances_for_states;

      IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w42') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w42;

      SELECT *
      INTO   #tmp_ig_employee_state_w42
      FROM   #tmp_ig_employee_state_w4;

      SELECT DISTINCT
             O_icr_keys.pay_sheet_id,
             REPLACE(STUFF((SELECT DISTINCT
                                   concat(',', Tcg.occ_description)
                            FROM   #tmp_gross_lines tcg
                            WHERE  tcg.pay_sheet_id = O_icr_keys.pay_sheet_id
                            FOR Xml Path ('')), 1, 1, ''), '&amp;', '&') AS Occ_description,
             REPLACE(STUFF((SELECT DISTINCT
                                   concat(',', tcg.union_description)
                            FROM   #tmp_gross_lines tcg
                            WHERE  tcg.pay_sheet_id = O_icr_keys.pay_sheet_id
                            ORDER  BY
                             concat(',', tcg.union_description)
                            FOR Xml Path ('')), 1, 1, ''), '&amp;', '&') AS Unionlocal,
             STUFF((SELECT DISTINCT
                           concat(',', tcg.work_state)
                    FROM   #tmp_gross_lines tcg
                    WHERE  tcg.pay_sheet_id = O_icr_keys.pay_sheet_id
                    ORDER  BY
                     concat(',', tcg.work_state)
                    FOR Xml Path('')), 1, 1, '') AS Work_states,
             STUFF((SELECT DISTINCT
                           concat(',', tcg.proj_name)
                    FROM   #tmp_gross_lines tcg
                    WHERE  tcg.pay_sheet_id = O_icr_keys.pay_sheet_id
                    ORDER  BY
                     concat(',', tcg.proj_name)
                    FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS proj_name,
             STUFF((SELECT DISTINCT
                           concat(',', tcg.job_number)
                    FROM   #tmp_gross_lines tcg
                    WHERE  tcg.pay_sheet_id = O_icr_keys.pay_sheet_id
                    ORDER  BY
                     concat(',', tcg.job_number)
                    FOR Xml Path('')), 1, 1, '') AS Job_number,
             STUFF((SELECT     DISTINCT
                               concat(',', inv.invoice_num)
                    FROM       #tmpcrkeys i_iwr_keys
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = i_iwr_keys.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                                         AND inv.is_deleted = 0
                    WHERE      I_iwr_keys.pay_sheet_id = O_icr_keys.pay_sheet_id
                    ORDER      BY
                     concat(',', inv.invoice_num)
                    FOR Xml Path('')), 1, 1, '') AS Invoices,
             STUFF((SELECT     DISTINCT
                               concat(',', Pb.batch_id)
                    FROM       #tmpcrkeys i_iwr_keys
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = i_iwr_keys.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                      AND pb.is_deleted = 0
                    WHERE      I_iwr_keys.pay_sheet_id = O_icr_keys.pay_sheet_id
                    ORDER      BY
                     concat(',', Pb.batch_id)
                    FOR Xml Path('')), 1, 1, '') AS [Batches]
      INTO   #tmp_concated_fields
      FROM   #tmpcrkeys O_icr_keys

      SELECT pay_sheet_id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
             row_number()
               OVER(
                 ORDER BY pay_sheet_id) AS rownum
      INTO   #tmp_pay_sheet_emp_work_dates
      FROM   #tmp_gross_lines

      CREATE TABLE #generic_dates_stuff
        (
           pay_sheet_id    BIGINT,
           work_start_date DATE,
           dt              INT,
           dm              INT,
           dy              INT
        )

      SET @V_Pay_Sheets=(SELECT COUNT(*)
                         FROM   #tmp_pay_sheet_emp_work_dates)

      WHILE @J <= @V_Pay_Sheets
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_pay_sheet_emp_work_dates
            WHERE  rownum = @J

            SET @V_Date_Diff= DATEDIFF(Day, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                  INSERT INTO #generic_dates_stuff
                  SELECT DISTINCT
                         pay_sheet_id,
                         DATEADD(Day, @I, @V_Min_Work_Date),
                         DATENAME(Day, DATEADD(Day, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(Day, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(Day, @I, @V_Min_Work_Date)) AS dy
                  FROM   #tmp_pay_sheet_emp_work_dates
                  WHERE  rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

      SELECT DISTINCT
             t2.pay_sheet_id,
             dense_rank()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR Xml Path('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      SELECT DISTINCT
             pay_sheet_id,
             dense_rank()
               OVER(
                 ORDER BY dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR Xml Path('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      SELECT DISTINCT
             t2.pay_sheet_id,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                    ORDER  BY
                     rk
                    FOR Xml Path('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2

      --check and dd amount
      SELECT     payment.pay_sheet_id,
                 SUM(isnull(iif(payment.payment_type = 'C', payment.amount, 0), 0))AS check_amount,
                 SUM(isnull(iif(payment.payment_type = 'D', payment.amount, 0), 0))AS dd_amount
      INTO       #tmp_check_dd_amount
      FROM       Capspay.Ps_Payment payment
      INNER JOIN #tmpcrkeys ON payment.pay_sheet_id = #tmpcrkeys.pay_sheet_id_payment
                               AND isnull(#tmpcrkeys.sheet_check_number, 0) = isnull(payment.check_number, 0)
                               AND payment.is_deleted = 0
                               AND payment.ps_payment_void_from_id IS NULL
      GROUP      BY
        payment.pay_sheet_id

      --min and max work_dates
      SELECT     #tmpcrkeys.pay_sheet_id,
                 MIN(tcg.work_start_date) AS Min_work_date,
                 MAX(tcg.work_end_date) AS Max_work_date
      INTO       #tmp_ps_work_dates
      FROM       #tmpcrkeys
      INNER JOIN #tmp_gross_lines tcg ON tcg.pay_sheet_id = #tmpcrkeys.pay_sheet_id
      GROUP      BY
        #tmpcrkeys.pay_sheet_id

      --  pay sheet header data
      SELECT     DISTINCT
                 NULL AS table_id,
                 ps.pay_sheet_id,
                 #tmpcrkeys.is_feature AS is_feature,
                 office.process_center_name AS Process_Center_Name,
                 isnull(office.addr_line_1, '') AS Addr_Line_1,
                 isnull(office.addr_line_2, '') AS Addr_Line_2,
                 isnull(office.addr_city, '') AS Addr_City,
                 isnull(office.addr_state, '') AS Addr_State,
                 isnull(office.addr_zip, '') AS Addr_Zip,
                 isnull(office.addr_country, '') AS Addr_Country,
                 isnull(office.phone, '') AS phone,
                 cl.am_customer_num AS am_customer_num,
                 cl.client_id AS client_id,
                 CASE
                   WHEN isnull(clAddr.production_company, '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cl.client_name
                 END AS Client_Name,
                 cont_type.contract_type AS client_type,
                 REPLACE(#tmp_Concated_Fields.proj_name, '&amp;', '&') AS Proj_Name,
                 #tmp_Concated_Fields.job_number AS job_number,
                 ig.project_id AS project_id,
                 ps.project_employee_id AS project_employee_id,
                 ps.eor_employee_id AS eor_employee_id,
                 ps.ssn AS SSN,
                 concat('xxx-xx-', SUBSTRING(ps.ssn, 6, 4)) AS SSN_masked,
                 concat(isnull(concat(ps.last_name, ', '), ''), isnull(ps.first_name, ''), (isnull(concat(' ', ps.middle_initial), ''))) AS payee,
                 CASE
                   WHEN eor_emp_addr_mail.addr_line_1 IS NOT NULL THEN
                     concat(eor_emp_addr_mail.addr_line_1, (CASE
                                                              WHEN (isnull(LTRIM(eor_emp_addr_mail.addr_line_2), '') = '') THEN
                                                                ', '
                                                              ELSE
                                                                concat(' ', eor_emp_addr_mail.addr_line_2, ', ')
                                                            END), isnull(eor_emp_addr_mail.city, ''), ', ', isnull(eor_emp_addr_mail.state, ''), ' ', isnull(eor_emp_addr_mail.zip, ''), ' ', isnull(
                                                                           eor_emp_addr_mail.country, ''))
                   ELSE
                     (CASE
                        WHEN eor_emp_addr.addr_line_1 IS NOT NULL THEN
                          concat(eor_emp_addr.addr_line_1, (CASE
                                                              WHEN (isnull(LTRIM(eor_emp_addr.addr_line_2), '') = '') THEN
                                                                ', '
                                                              ELSE
                                                                concat(' ', eor_emp_addr.addr_line_2, ', ')
                                                            END), isnull(eor_emp_addr.city, ''), ', ', isnull(eor_emp_addr.state, ''), ' ', isnull(eor_emp_addr.zip, ''), ' ',
                          isnull(eor_emp_addr.country, ''))
                        ELSE
                          NULL
                      END)
                 END AS emp_address,
                 agent.agent_name AS agent_name,
                 CASE
                   WHEN agent.addr_line_1 IS NOT NULL THEN
                     concat(RTRIM(LTRIM(agent.addr_line_1)), (CASE
                                                                WHEN RTRIM(LTRIM(isnull(agent.addr_line_2, ''))) = '' THEN
                                                                  ', '
                                                                ELSE
                                                                  concat(' ', agent.addr_line_2, ', ')
                                                              END), isnull(agent.city, ''), ', ', isnull(agent.state, ''), ' ', isnull(agent.zip, ''), ' ', (
                     CASE
                       WHEN (isnull(agent.country, 'US') = 'US') THEN
                         ''
                       ELSE
                         agent.country
                     END))
                   ELSE
                     NULL
                 END AS agent_address,
                 loan_out.corp_name AS corp_name,
                 loan_out.fed_id AS fed_id,
                 CASE
                   WHEN loan_out.addr_line_1 IS NOT NULL THEN
                     concat(loan_out.addr_line_1, (CASE
                                                     WHEN (isnull(loan_out.addr_line_2, '') = '') THEN
                                                       ', '
                                                     ELSE
                                                       concat(' ', loan_out.addr_line_2, ', ')
                                                   END), isnull(loan_out.city, ''), ', ', isnull(loan_out.state, ''), ' ', isnull(loan_out.zip, ''), ' ', (
                     CASE
                       WHEN (isnull(loan_out.country, 'US') = 'US') THEN
                         ''
                       ELSE
                         loan_out.country
                     END))
                   ELSE
                     NULL
                 END AS corp_address,
                 CASE
                   WHEN ps.eor_loan_out_corp_id IS NULL THEN
                     0
                   ELSE
                     1
                 END AS is_corp,
                 eor_emp_addr.state AS res_state,
                 --w4lu.description AS filing_status,
				 CASE WHEN w4_fed.is_fwt_exempt = 1
                           AND w4_fed.exempt_expiry >= ps.pay_date THEN 'Exempt' ELSE w4lu.description end AS filing_status,
                 w4_fed.num_allowances AS num_allowances,
                 concat('<SPAN STYLE="white-space: pre">', REPLACE(Capspay.rpad('Res State:', 15, '^'), '^', '&nbsp;'), '<b>', REPLACE(Capspay.rpad(eor_emp_addr.state, 20, '^'), '^', '&nbsp;'), '</b>'
                 ,
                 w4_res.w4_parms, '</SPAN>') AS res_stateTaxFiling,
                 CASE
                   WHEN w4_non_res.state IS NULL THEN
                     NULL
                   ELSE
                     '<SPAN STYLE="white-space: pre">'
                     + STUFF(( SELECT DISTINCT concat('Oth State:', REPLICATE('&nbsp;', 5), '<b>', isnull(w4_non_res1.state, ''), REPLICATE('&nbsp;', 18), '</b>', isnull(w4_non_res1.w4_parms, ''),
                     '<br>')
                     FROM
                     #tmp_ig_employee_state_w42 w4_non_res1 WHERE eor_emp_addr.eor_employee_id = w4_non_res1.eor_employee_id AND eor_emp_addr.state != w4_non_res1.state FOR Xml Path(''),
                     Type).value('.',
                     'NVARCHAR(MAX)'), 1, 0, '')
                     + '</SPAN>'
                 END AS other_stateTaxFiling,
                 ps.pay_date AS check_date,
				 ig.Pay_Date AS pay_date,
                 ig.invoice_group_id AS invoice_group_id,
                 #tmp_Concated_Fields.invoices AS invoices,
                 #tmp_Concated_Fields.batches AS batches,
                 #tmp_Concated_Fields.occ_description AS occ_description,
                 ps.pay_frequency AS pay_frequency,
                 #tmp_Concated_Fields.unionlocal AS unionLocal,
                 #tmp_Concated_Fields.work_states AS work_states,
                 #tmp_Ps_Work_Dates.min_work_date AS min_work_date,
                 #tmp_Ps_Work_Dates.max_work_date AS max_work_date,
                 work_days.returnval AS Work_days,
                 CAST(NULL AS BIGINT) AS payment_number,
                 CAST(NULL AS CHAR(1)) AS payment_type,
                 CAST(NULL AS CHAR(40)) AS check_number,
                 CAST(NULL AS CHAR(1)) AS check_status,
                 #tmp_Check_Dd_Amount.check_amount,
                 #tmp_Check_Dd_Amount.dd_amount,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(ig.invoice_group_id AS CHAR)
                   WHEN @P_Aggregate_By = 'Project' THEN
                     proj.job_number
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     ps.ssn
                   ELSE
                     inv.invoice_num
                 END AS aggregate_by,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(ig.invoice_group_id AS CHAR)
                   WHEN @P_Aggregate_By = 'Project' THEN
                     proj.job_number
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     concat((isnull(concat(ps.last_name, ', '), '')), isnull(ps.first_name, ''), (isnull(concat(' ', ps.middle_initial), '')))
                   ELSE
                     'a1'
                 END AS order_by_1,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     concat((isnull(concat(ps.last_name, ', '), '')), isnull(ps.first_name, ''), (isnull(concat(' ', ps.middle_initial), '')))
                   WHEN @P_Aggregate_By = 'Project' THEN
                     CAST(ig.invoice_group_id AS CHAR)
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CAST(ps.pay_sheet_id AS CHAR)
                   ELSE
                     'a1'
                 END AS order_by_2,
                 @V_Eor_Name AS eor_name,
                 @V_Logo_Path AS logo_path,
                 @V_User_Name AS UserName
      INTO       #tmpcrregister
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpcrkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
                                             AND office.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON ps.eor_employee_w4_fed_id = w4_fed.eor_employee_w4_fed_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr_mail ON ps.eor_employee_address_mail_id = eor_emp_addr_mail.eor_employee_address_id
                                                                      AND eor_emp_addr_mail.is_mailing_active = 1
      LEFT JOIN  Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND w4lu.value = w4_fed.filing_status
      LEFT JOIN  Capspay.Ax_Union_Local unionLocal ON tcg.union_local_id = unionLocal.union_local_id
                                                      AND unionLocal.is_deleted = 0
      LEFT JOIN  (SELECT eor_employee_id,state,MAX(w4_parms) AS w4_parms FROM #tmp_ig_employee_state_w4
	             GROUP BY eor_employee_id,state) w4_res ON eor_emp_addr.eor_employee_id = w4_res.eor_employee_id
                                                     AND eor_emp_addr.state = w4_res.state
      LEFT JOIN  #tmp_ig_employee_state_w42 w4_non_res ON eor_emp_addr.eor_employee_id = w4_non_res.eor_employee_id
                                                          AND eor_emp_addr.state != w4_non_res.state
      LEFT JOIN  Capspay.Ax_Agent agent ON ps.agent_id = agent.agent_id
                                           AND ps.is_pay_to_agent = 1
                                           AND agent.is_deleted = 0
      LEFT JOIN  #generic_dates_stuff4 work_days ON work_days.pay_sheet_id = #tmpcrkeys.pay_sheet_id
      LEFT JOIN  #tmp_check_dd_amount ON #tmp_Check_Dd_Amount.pay_sheet_id = #tmpcrkeys.pay_sheet_id
      LEFT JOIN  #tmp_ps_work_dates ON #tmp_Ps_Work_Dates.pay_sheet_id = ps.pay_sheet_id
      LEFT JOIN  #tmp_concated_fields ON #tmp_Concated_Fields.pay_sheet_id = #tmpcrkeys.pay_sheet_id
      LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
                                                       AND cont_type.is_deleted = 0

      --  payments (much better perf. as a separate update)
      --	primary payment for each pay_sheet
      UPDATE #tmpcrregister
      SET    payment_number = isnull(payment.payment_number, 1),
             payment_type = payment.payment_type,
             check_number = payment.check_number,
             check_status = payment.payment_status
      FROM   #tmpcrregister reg
             INNER JOIN #tmpcrkeys tmpKeys ON reg.pay_sheet_id = tmpKeys.pay_sheet_id
             INNER JOIN Capspay.Ps_Payment payment ON tmpKeys.pay_sheet_id_payment = payment.pay_sheet_id
                                                      AND tmpKeys.sheet_check_number = payment.check_number
                                                      AND payment.is_deleted = 0
                                                      AND (payment.ps_payment_void_from_id IS NULL
                                                            OR payment.payment_status = 'V');

      --  additional payments
      SELECT     #tmpcrregister.pay_sheet_id,
                 aggregate_by,
                 order_by_1,
                 order_by_2,
                 ssn,
                 payee,
                 pay_date,
                 payment.payment_number,
                 payment.payment_type,
                 payment.check_number,
                 payment.payment_status AS check_status,
                 payment.amount AS check_amount,
				 check_date
      INTO       #tmpcrpayments
      FROM       #tmpcrregister
      INNER JOIN #tmpcrkeys tmpKeys ON #tmpcrregister.pay_sheet_id = tmpKeys.pay_sheet_id
      INNER JOIN Capspay.Ps_Payment payment ON tmpKeys.pay_sheet_id_payment = payment.pay_sheet_id
                                               AND payment.is_deleted = 0
      WHERE      payment.check_number != #tmpcrregister.check_number
                 AND payment.ps_payment_void_from_id IS NULL
                 AND payment.payment_type = 'C';

      INSERT #tmpcrregister
             (pay_sheet_id,
              aggregate_by,
              order_by_1,
              order_by_2,
              ssn,
              payee,
              pay_date,
			  check_date,
              payment_number,
              payment_type,
              check_number,
              check_status,
              check_amount)
      SELECT pay_sheet_id,
             aggregate_by,
             order_by_1,
             order_by_2,
             ssn,
             payee,
             pay_date,
			 check_date,
             payment_number,
             payment_type,
             check_number,
             check_status,
             check_amount
      FROM   #tmpcrpayments;

      --  final resultset
      SELECT    #tmpcrregister.table_id AS idTable,
                #tmpcrregister.pay_sheet_id AS idpay_sheet,
                #tmpcrregister.is_feature AS is_feature,
                #tmpcrregister.process_center_name AS Process_Center_Name,
                #tmpcrregister.addr_line_1 AS Addr_Line_1,
                #tmpcrregister.addr_line_2 AS Addr_Line_2,
                #tmpcrregister.addr_city AS Addr_City,
                #tmpcrregister.addr_state AS Addr_State,
                #tmpcrregister.addr_zip AS Addr_Zip,
                #tmpcrregister.addr_country AS Addr_Country,
                #tmpcrregister.phone AS phone,
                #tmpcrregister.am_customer_num AS am_customer_num,
                #tmpcrregister.client_id AS idClient,
                #tmpcrregister.client_name AS Client_Name,
                #tmpcrregister.client_type AS client_type,
                #tmpcrregister.proj_name AS Proj_Name,
                #tmpcrregister.job_number AS job_number,
                #tmpcrregister.project_id AS idProject,
                #tmpcrregister.project_employee_id AS idproject_employee,
                #tmpcrregister.eor_employee_id AS ideor_employee,
                #tmpcrregister.ssn AS SSN,
                #tmpcrregister.ssn_masked AS SSN_masked,
                #tmpcrregister.payee AS payee,
                #tmpcrregister.emp_address AS emp_address,
                #tmpcrregister.agent_name AS agent_name,
                #tmpcrregister.agent_address AS agent_address,
                #tmpcrregister.corp_name AS corp_name,
                #tmpcrregister.fed_id AS fed_id,
                #tmpcrregister.corp_address AS corp_address,
                #tmpcrregister.is_corp AS is_corp,
                #tmpcrregister.res_state AS res_state,
                #tmpcrregister.filing_status AS filing_status,
                #tmpcrregister.num_allowances AS num_allowances,
                #tmpcrregister.res_statetaxfiling AS res_stateTaxFiling,
                #tmpcrregister.other_statetaxfiling AS other_stateTaxFiling,
                #tmpcrregister.pay_date AS pay_date,
				#tmpcrregister.check_date AS check_date,
                #tmpcrregister.invoice_group_id AS idInvoice_group,
                #tmpcrregister.invoices AS invoices,
                #tmpcrregister.batches AS batches,
                #tmpcrregister.occ_description AS occ_description,
                #tmpcrregister.pay_frequency AS pay_frequency,
                #tmpcrregister.unionlocal AS unionLocal,
                #tmpcrregister.work_states AS work_states,
                #tmpcrregister.min_work_date AS min_work_date,
                #tmpcrregister.max_work_date AS max_work_date,
                #tmpcrregister.work_days AS work_days,
                #tmpcrregister.payment_number AS payment_number,
                #tmpcrregister.payment_type AS payment_type,
                #tmpcrregister.check_number AS check_number,
                #tmpcrregister.check_status AS check_status,
                #tmpcrregister.check_amount AS check_amount,
                #tmpcrregister.dd_amount AS dd_amount,
                #tmpcrregister.aggregate_by AS aggregate_by,
                #tmpcrregister.order_by_1 AS order_by_1,
                #tmpcrregister.order_by_2 AS order_by_2,
                #tmpcrregister.eor_name AS eor_name,
                #tmpcrregister.logo_path AS logo_path,
                #tmpcrregister.username AS UserName,
                #tmpcrctab.pay_type_code,
                #tmpcrctab.pay_work_state,
                #tmpcrctab.pay_cost_code,
                #tmpcrctab.pay_units,
                #tmpcrctab.hour_units,
                #tmpcrctab.pay_rate,
                #tmpcrctab.pay_amount,
                #tmpcrctab.pay_taxable_gross,
                #tmpcrctab.pay_nontaxable_gross,
                #tmpcrctab.pay_taxable_units,
                #tmpcrctab.pay_nontaxable_units,
                #tmpcrctab.hour_taxable_units,
                #tmpcrctab.hour_nontaxable_units,
                #tmpcrctab.ded_type_code,
                #tmpcrctab.ded_cost_code,
                #tmpcrctab.ded_amount,
                #tmpcrctab.fr_type_code,
                #tmpcrctab.fr_cost_code,
                #tmpcrctab.fr_amount,
				@V_Print_Params AS Params
      FROM      #tmpcrregister
      LEFT JOIN #tmpcrctab ON #tmpcrregister.pay_sheet_id = #tmpcrctab.pay_sheet_id
                              AND #tmpcrregister.eor_employee_id != 0
      ORDER     BY
        #tmpcrregister.order_by_1,
        #tmpcrregister.order_by_2,
        CASE
          WHEN isnull(@P_Order_By, 'Check') = 'Check' THEN
            #tmpcrregister.check_number
          WHEN @P_Order_By = 'Employee Number' THEN
            #tmpcrregister.ssn
          ELSE
            #tmpcrregister.payee
        END,
        #tmpcrregister.pay_date,
        #tmpcrregister.pay_sheet_id,
        #tmpcrregister.payment_number,
        #tmpcrctab.rownum

      --  cleanup
      IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL
        DROP TABLE #tmpcrkeys;

      IF OBJECT_ID('tempdb..#tmpCRTx') IS NOT NULL
        DROP TABLE #tmpcrtx;

      IF OBJECT_ID('tempdb..#tmpCRTx2') IS NOT NULL
        DROP TABLE #tmpcrtx2;

      IF OBJECT_ID('tempdb..#tmpCRCTab') IS NOT NULL
        DROP TABLE #tmpcrctab;

      IF OBJECT_ID('tempdb..#tmpCRRegister') IS NOT NULL
        DROP TABLE #tmpcrregister;

      IF OBJECT_ID('tempdb..#tmpCRPayments') IS NOT NULL
        DROP TABLE #tmpcrpayments;

      IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w4') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w4;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

      IF OBJECT_ID('tempdb..#tmp_concated_fields') IS NOT NULL
        DROP TABLE #tmp_concated_fields

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_emp_work_dates

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_check_dd_amount') IS NOT NULL
        DROP TABLE #tmp_check_dd_amount

      IF OBJECT_ID('tempdb..#tmp_ps_work_dates') IS NOT NULL
        DROP TABLE #tmp_ps_work_dates
  END; 




GO
