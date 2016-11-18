CREATE PROCEDURE [CapsPay].[rp_union_new] @P_Office              TINYINT,
                                      @P_Client_Id           VARCHAR(Max),
                                      @P_Project_Id          VARCHAR(Max),
                                      @P_Invoice_Group_From  BIGINT,
                                      @P_Invoice_Group_To    BIGINT,
                                      @P_Invoice_From        BIGINT,
                                      @P_Invoice_To          BIGINT,
                                      @P_Batch_From          BIGINT,
                                      @P_Batch_To            BIGINT,
                                      @P_Union_Local_Id_From VARCHAR(Max),
                                      @P_Union_Local_Id_To   VARCHAR(Max),
                                      @P_Contract_Id_From    VARCHAR(Max),
                                      @P_Contract_Id_To      VARCHAR(Max),
                                      @P_Work_State_From     VARCHAR(Max),
                                      @P_Work_State_To       VARCHAR(Max),
                                      @P_Rate_Group_From     VARCHAR(Max),
                                      @P_Rate_Group_To       VARCHAR(Max),
                                      @P_Invoice_Date_From   DATE,
                                      @P_Invoice_Date_To     DATE,
                                      @P_Check_Date_From     DATE,
                                      @P_Check_Date_To       DATE,
                                      @P_Work_Date_From      DATE,
                                      @P_Work_Date_To        DATE,
                                      @P_Sort_By             VARCHAR(50),
                                      @P_Aggregate_By        VARCHAR(50),
                                      @P_Show_Adjustment     SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                      @P_Print_Params        VARCHAR(1),
                                      @P_Eor_Id              TINYINT,
                                      @P_User_Id             INT
AS
BEGIN
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

    DECLARE @Swgv_Paramstr VARCHAR(8000)
    DECLARE @P_Office_From VARCHAR(100)
    DECLARE @P_Office_To VARCHAR(100)
    DECLARE @P_Union_From VARCHAR(100)
    DECLARE @P_Union_To VARCHAR(100)
    DECLARE @Swgv_Username VARCHAR(200)
    DECLARE @Swgv_Logo_Path VARCHAR(8000)
    DECLARE @Swgv_Corp_Name VARCHAR(200)
    DECLARE @Swgv_Reporttitle VARCHAR(200)
    DECLARE @Swgv_Emptystring VARCHAR(100)
    DECLARE @Sql NVARCHAR(Max);

    IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application (or DB verify)
      BEGIN
          SET @P_Eor_Id = '57'
          SET @P_Office = NULL
          SET @P_Client_Id = NULL
          SET @P_Project_Id = NULL
          SET @P_Invoice_Group_From = NULL
          SET @P_Invoice_Group_To = NULL
          SET @P_Invoice_From = NULL
          SET @P_Invoice_To = NULL
          SET @P_Batch_From = '87420'
          SET @P_Batch_To = '87420'
          SET @P_Union_Local_Id_From = NULL
          SET @P_Union_Local_Id_To = NULL
          SET @P_Contract_Id_From = NULL
          SET @P_Contract_Id_To = NULL
          SET @P_Work_State_From = NULL
          SET @P_Work_State_To = NULL
          SET @P_Rate_Group_From = NULL
          SET @P_Rate_Group_To = NULL
          SET @P_Invoice_Date_From = NULL
          SET @P_Invoice_Date_To = NULL
          SET @P_Check_Date_From = NULL
          SET @P_Check_Date_To = NULL
          SET @P_Work_Date_From = NULL
          SET @P_Work_Date_To = NULL
          SET @P_Sort_By = 'SSN'
          SET @P_Show_Adjustment = 1
          SET @P_Aggregate_By = 'Invoice'
          SET @P_User_Id =(SELECT security_user_id
                           FROM   Capspay.Sys_Security_User
                           WHERE  user_id = 'manusd'
                                  AND is_deleted = 0)
      END

    IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
      DROP TABLE #tmp_gross_lines

    IF OBJECT_ID('tempdb..#tmp_tch_keys') IS NOT NULL
      DROP TABLE #tmp_tch_keys

    IF OBJECT_ID('tempdb..#tmp_fringes') IS NOT NULL
      DROP TABLE #tmp_fringes

    IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
      DROP TABLE #tmp_pre_results

    --Handling empty string and zeoroes
    IF @P_Office = ''
      SET @P_Office = NULL;

    IF @P_Client_Id = ''
      SET @P_Client_Id = NULL;

    IF @P_Project_Id = ''
      SET @P_Project_Id = NULL;

    IF @P_Invoice_Group_From = ''
      SET @P_Invoice_Group_From = NULL;

    IF @P_Invoice_Group_To = ''
      SET @P_Invoice_Group_To = NULL;

    IF @P_Invoice_From = ''
      SET @P_Invoice_From = NULL;

    IF @P_Invoice_To = ''
      SET @P_Invoice_To = NULL;

    IF @P_Batch_From = ''
      SET @P_Batch_From = NULL;

    IF @P_Batch_To = ''
      SET @P_Batch_To = NULL;

    IF @P_Union_Local_Id_From = ''
      SET @P_Union_Local_Id_From = NULL;

    IF @P_Union_Local_Id_To = ''
      SET @P_Union_Local_Id_To = NULL;

    IF @P_Contract_Id_From = ''
      SET @P_Contract_Id_From = NULL;

    IF @P_Contract_Id_To = ''
      SET @P_Contract_Id_To = NULL;

    IF @P_Work_State_From = ''
      SET @P_Work_State_From = NULL;

    IF @P_Work_State_To = ''
      SET @P_Work_State_To = NULL;

    IF @P_Rate_Group_From = ''
      SET @P_Rate_Group_From = NULL;

    IF @P_Rate_Group_To = ''
      SET @P_Rate_Group_To = NULL;

    IF @P_Invoice_Date_From = ''
      SET @P_Invoice_Date_From = NULL;

    IF @P_Invoice_Date_To = ''
      SET @P_Invoice_Date_To = NULL;

    IF @P_Check_Date_From = ''
      SET @P_Check_Date_From = NULL;

    IF @P_Check_Date_To = ''
      SET @P_Check_Date_To = NULL;

    IF @P_Work_Date_From = ''
      SET @P_Work_Date_From = NULL;

    IF @P_Work_Date_To = ''
      SET @P_Work_Date_To = NULL;

    --Handling empty to parameter
    IF @P_Invoice_Group_To IS NULL
      SET @P_Invoice_Group_To=@P_Invoice_Group_From

    IF @P_Invoice_To IS NULL
      SET @P_Invoice_To=@P_Invoice_From

    IF @P_Batch_To IS NULL
      SET @P_Batch_To=@P_Batch_From

    --  -----------------------------------
    --  check for valid parameters/set defaults
    --  -----------------------------------
    IF @P_Sort_By IS NULL
      SET @P_Sort_By = 'SSN'

    IF @P_Aggregate_By IS NULL
      SET @P_Aggregate_By = 'Invoice'

    IF @P_Show_Adjustment IS NULL
      SET @P_Show_Adjustment = 0 -- include

    --  -----------------------------------
    --  Parameter/criteria string
    --  -----------------------------------
    SET @Swgv_Paramstr = ''

    IF @P_Office IS NOT NULL
      BEGIN
          SELECT @P_Office_From = process_center_name
          FROM   Capspay.Ax_Office
          WHERE  office_id = @P_Office;

          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Office: ', CONVERT(VARCHAR(Max), @P_Office_From))
          --IF @P_Office_To IS NOT NULL
          --   AND @P_Office_To != @P_Office_From
          --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(MAX), @P_Office_To), ';    ')
          --ELSE
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Client_Id IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', CONVERT(VARCHAR(Max), @P_Client_Id))
          --IF @P_Client_Id_To IS NOT NULL
          --   AND @P_Client_Id_To != @P_Client_Id
          --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Client_Id_To, ';    ')
          --ELSE
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Project_Id IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Project: ', @P_Project_Id)
          --IF @P_Project_Id_To IS NOT NULL
          --   AND @P_Project_Id_To != @P_Project_Id
          --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Project_Id_To, ';    ')
          --ELSE
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Invoice_Group_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Group: ', CONVERT(VARCHAR(Max), @P_Invoice_Group_From))

          IF @P_Invoice_Group_To IS NOT NULL
             AND @P_Invoice_Group_To != @P_Invoice_Group_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(Max), @P_Invoice_Group_To), ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Invoice_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice: ', CONVERT(VARCHAR(Max), @P_Invoice_From))

          IF @P_Invoice_To IS NOT NULL
             AND @P_Invoice_To != @P_Invoice_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(Max), @P_Invoice_To), ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Batch_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Batch: ', CONVERT(VARCHAR(Max), @P_Batch_From))

          IF @P_Batch_To IS NOT NULL
             AND @P_Batch_To != @P_Batch_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(Max), @P_Batch_To), ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Union_Local_Id_From IS NOT NULL
      BEGIN
          -- SELECT @P_Union_From =Union_Id FROM CapsPay.ax_union_local WHERE Union_Local_Id = @P_Union_Local_Id_From;
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Union: ', CONVERT(VARCHAR(Max), @P_Union_Local_Id_From))

          IF @P_Union_Local_Id_To IS NOT NULL
             AND @P_Union_Local_Id_To != @P_Union_Local_Id_From
            BEGIN
                SELECT @P_Union_To = union_id
                FROM   Capspay.Ax_Union_Local
                WHERE  union_local_id = @P_Union_Local_Id_To;

                SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(Max), @P_Union_Local_Id_To), ';    ')
            END
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Contract_Id_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Contract: ', CONVERT(VARCHAR(Max), @P_Contract_Id_From))

          IF @P_Contract_Id_To IS NOT NULL
             AND @P_Contract_Id_To != @P_Contract_Id_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(Max), @P_Contract_Id_To), ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Work_State_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work State: ', @P_Work_State_From)

          IF @P_Work_State_To IS NOT NULL
             AND @P_Work_State_To != @P_Work_State_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Work_State_To, ';    ')
          ELSE
            SET @Swgv_Paramstr =concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Rate_Group_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Rate Group: ', @P_Rate_Group_From)

          IF @P_Rate_Group_To IS NOT NULL
             AND @P_Rate_Group_To != @P_Rate_Group_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Rate_Group_To, ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Invoice_Date_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'))

          IF @P_Invoice_Date_To IS NOT NULL
             AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Check_Date_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'))

          IF @P_Check_Date_To IS NOT NULL
             AND @P_Check_Date_To != @P_Check_Date_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Work_Date_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'))

          IF @P_Work_Date_To IS NOT NULL
             AND @P_Work_Date_To != @P_Work_Date_From
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
          ELSE
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
      END

    IF @P_Sort_By IS NOT NULL
      SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Sort By: ', @P_Sort_By)
    ELSE
      SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')

    IF @P_Aggregate_By IS NOT NULL
      SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

    IF @P_Show_Adjustment IS NOT NULL
      SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                      WHEN 0 THEN
                                                                        'Exclude'
                                                                      WHEN 1 THEN
                                                                        'Include'
                                                                      WHEN 2 THEN
                                                                        'Adjustments only'
                                                                    END), ';    ')

    --	---------------------------
    -- 	Temporary tables/globals
    --	---------------------------
    SET @Swgv_Username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
    SET @Swgv_Logo_Path = (SELECT logo_path
                           FROM   Capspay.Aa_Eor
                           WHERE  eor_id = @P_Eor_Id
                                  AND is_deleted = 0)
    SET @Swgv_Corp_Name = (SELECT corp_name
                           FROM   Capspay.Aa_Eor
                           WHERE  eor_id = @P_Eor_Id
                                  AND is_deleted = 0)
    SET @Swgv_Reporttitle = 'Monthly Union Report'
    SET @Swgv_Emptystring = SPACE(20)

    ----------------------------------------------------------------------------------------------------
    -- Temp tables
    --	tables created in called SP
    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
      DROP TABLE #tmp_client_id

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
      DROP TABLE #tmp_project_id

    IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
      DROP TABLE #tmp_union_local_id

    IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
      DROP TABLE #tmp_contract_id

    IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
      DROP TABLE #tmp_work_state_id

    IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
      DROP TABLE #tmp_rate_group_id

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

    CREATE TABLE #tmp_union_local_id
      (
         union_local_id INT
      )

    SET @Sql='INSERT INTO #tmp_union_local_id Select '
             + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

    EXEC sp_executesql
      @Sql

    CREATE TABLE #tmp_contract_id
      (
         contract_id INT
      )

    SET @Sql='INSERT INTO #tmp_contract_id Select '
             + REPLACE(@P_Contract_Id_From, ',', ' UNION ALL Select ')

    EXEC sp_executesql
      @Sql

    CREATE TABLE #tmp_work_state_id
      (
         work_state_id VARCHAR(20)
      )

    SET @Sql='INSERT INTO #tmp_work_state_id Select '
             + ''''
             + REPLACE(@P_Work_State_From, ',', ''' UNION ALL SELECT ''')
             + ''''

    EXEC sp_executesql
      @Sql

    CREATE TABLE #tmp_rate_group_id
      (
         rate_group_id CHAR(20)
      )

    SET @Sql='INSERT INTO #tmp_rate_group_id Select '
             + ''''
             + REPLACE(@P_Rate_Group_From, ',', ''' UNION ALL SELECT ''')
             + ''''

    EXEC sp_executesql
      @Sql

    SELECT *,ROW_NUMBER()OVER(ORDER BY timecard_header_id) AS row_num
    INTO   #tmp_gross_lines
    FROM   (
           --Gross 
           SELECT     inv.invoice_num,
                      pb.batch_id,
                      proj.job_number,
                      cont_type.contract_type,
                      un.Union_Local_Id,
				  un.description,
                      un.union_id,
				  cont.contract_id,
                      cont.contract_name,
                      eor.corp_name,
                      cl.client_name,
                      proj.proj_name,
                      ig.pay_date,
                      ofc.process_center_name,
                      cl.fein_number,
                      tch.eor_employee_id,
                      emp_m.ssn,
                      concat(emp_m.last_name, ', ', emp_m.first_name) AS employee_name,
                      sched_occ.schedule_occupation_id,
                      sched_occ.description AS job_desc,
                      tcg.g_hours,
                      tcg.g_gross,
                      loc.fed_id,
                      loc.corp_name AS loan_out_corp_name,
                      tcg.work_start_date,
                      tcg.work_end_date,
                      tt.timecard_type,
                      iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                      tch.timecard_header_id,
                      isnull(ROUND(tcg.g_pension_hours, 1), 0) AS Pension_Hours,
                      iif(isnull(pt.is_fringeable, 0) = 1, isnull(tcg.g_gross, 0), 0) AS pension_gross,
                      iif(tt.timecard_type = 'HRC'
                          AND tcg.work_end_date != tcg.work_start_date, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                        + 1, 0) AS hrc_range_work_days,
                      iif(((tt.timecard_type = 'HRC'
                            AND tcg.work_end_date = tcg.work_start_date)
                            OR tt.timecard_type != 'HRC'), iif(isnull(tcg.actual_work_hours, 0) != 0, tcg.work_start_date, NULL), NULL) AS non_range_work_days,
                      iif(tt.timecard_type = 'HRC'
                          AND tcg.work_end_date != tcg.work_start_date
                          AND isnull(tcg.is_pensionable, 0) = 1, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                 + 1, 0) AS hrc_range_pension_days,
                      iif(((tt.timecard_type = 'HRC'
                            AND tcg.work_end_date = tcg.work_start_date)
                            OR tt.timecard_type != 'HRC')
                          AND isnull(tcg.is_pensionable, 0) = 1, iif(isnull(tcg.is_pensionable, 0) = 1, tcg.work_start_date, NULL), NULL) AS non_range_pension_days,
					 pt.is_fringeable,
				  0 is_union_ded,
				  CONVERT(VARCHAR(100),NULL) AS rate_group,
				  CONVERT(VARCHAR(100),NULL) AS benefit_group
           FROM       Capspay.Pr_Invoice_Group ig
           INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                AND inv.is_deleted = 0
           INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                             AND pb.is_deleted = 0
           INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                        AND tch.is_deleted = 0
           INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                     AND tcd.is_deleted = 0
           INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                       AND tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
           INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
           INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = COALESCE(tcg.contract_id, tch.contract_id)
                                                  AND cont.is_deleted = 0
           INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = COALESCE(tcg.union_local_id, tch.union_local_id)
                                                   AND un.is_deleted = 0
           LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                            AND cont_type.is_deleted = 0
           INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                            AND eor.is_deleted = 0
           INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                               AND ofc.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
           INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                   AND occ.is_deleted = 0
           INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                  AND sched_occ.is_deleted = 0
           INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
           LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                          AND loc.is_deleted = 0
           INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
           LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                     AND tt.is_deleted = 0
           WHERE      ig.eor_id = @P_Eor_Id
                      AND (@P_Invoice_Group_From IS NULL
                            OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                AND ig.invoice_group_id <= @P_Invoice_Group_To))
                      AND (@P_Invoice_From IS NULL
                            OR (inv.invoice_num >= @P_Invoice_From
                                AND inv.invoice_num <= @P_Invoice_To))
                      AND (@P_Batch_To IS NULL
                            OR (pb.batch_id >= @P_Batch_To
                                AND pb.batch_id <= @P_Batch_To))
                      AND (@P_Office IS NULL
                            OR (ofc.office_id = @P_Office))
                      AND (@P_Client_Id IS NULL
                            OR (cl.client_id IN (SELECT client_id
                                                 FROM   #tmp_client_id)))
                      AND (@P_Project_Id IS NULL
                            OR (proj.project_id IN (SELECT project_id
                                                    FROM   #tmp_project_id)))
                      AND (@P_Invoice_Date_From IS NULL
                            OR (ig.pay_date >= @P_Invoice_Date_From
                                AND ig.pay_date <= @P_Invoice_Date_To))
                      AND (@P_Work_Date_From IS NULL
                            OR (tcg.work_start_date >= @P_Work_Date_From
                                AND tcg.work_start_date <= @P_Work_Date_To))
                      AND (@P_Check_Date_From IS NULL
                            OR (ps.pay_date >= @P_Check_Date_From
                                AND ps.pay_date <= @P_Check_Date_To))
                      AND (@P_Union_Local_Id_From IS NULL
                            OR (un.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                      AND (@P_Work_State_From IS NULL
                            OR (tcg.work_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                      AND (@P_Contract_Id_From IS NULL
                            OR (cont.contract_id IN (SELECT contract_id
                                                     FROM   #tmp_contract_id)))
                      AND ((@P_Show_Adjustment = 0
                            AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                            OR (@P_Show_Adjustment = 2
                                AND pb.batch_type = 'Adjustment') -- adjustments only
                            OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                          )
                      AND (ig.is_sent_to_accounting = 1
                            OR ((@P_Invoice_Group_From IS NOT NULL
                                 AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                 OR (@P_Invoice_From IS NOT NULL
                                     AND @P_Invoice_From = @P_Invoice_To)
                                 OR (@P_Batch_To IS NOT NULL
                                     AND @P_Batch_To = @P_Batch_To)))
           --Gross with timecard day null
           UNION ALL
           SELECT     inv.invoice_num,
                      pb.batch_id,
                      proj.job_number,
                      cont_type.contract_type,
                      un.Union_Local_Id,
				  un.description,
                      un.union_id,
				  cont.contract_id,
                      cont.contract_name,
                      eor.corp_name,
                      cl.client_name,
                      proj.proj_name,
                      ig.pay_date,
                      ofc.process_center_name,
                      cl.fein_number,
                      tch.eor_employee_id,
                      emp_m.ssn,
                      concat(emp_m.last_name, ', ', emp_m.first_name) AS employee_name,
                      sched_occ.schedule_occupation_id,
                      sched_occ.description AS job_desc,
                      tcg.g_hours,
                      tcg.g_gross,
                      loc.fed_id,
                      loc.corp_name,
                      tcg.work_start_date,
                      tcg.work_end_date,
                      tt.timecard_type,
                      iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                      tch.timecard_header_id,
                      isnull(ROUND(tcg.g_pension_hours, 1), 0) AS Pension_Hours,
                      iif(isnull(pt.is_fringeable, 0) = 1, isnull(tcg.g_gross, 0), 0) AS pension_gross,
                      iif(tt.timecard_type = 'HRC'
                          AND tcg.work_end_date != tcg.work_start_date, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                        + 1, 0) AS hrc_range_work_days,
                      iif(((tt.timecard_type = 'HRC'
                            AND tcg.work_end_date = tcg.work_start_date)
                            OR tt.timecard_type != 'HRC'), iif(isnull(tcg.actual_work_hours, 0) != 0, tcg.work_start_date, NULL), NULL) AS non_range_work_days,
                      iif(tt.timecard_type = 'HRC'
                          AND tcg.work_end_date != tcg.work_start_date
                          AND isnull(tcg.is_pensionable, 0) = 1, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                 + 1, 0) AS hrc_range_pension_days,
                      iif(((tt.timecard_type = 'HRC'
                            AND tcg.work_end_date = tcg.work_start_date)
                            OR tt.timecard_type != 'HRC')
                          AND isnull(tcg.is_pensionable, 0) = 1, iif(isnull(tcg.is_pensionable, 0) = 1, tcg.work_start_date, NULL), NULL) AS non_range_pension_days,
					 pt.is_fringeable,
				  0 is_union_ded,
				  CONVERT(VARCHAR(100),NULL) AS rate_group,
				  CONVERT(VARCHAR(100),NULL) AS benefit_group
           FROM       Capspay.Pr_Invoice_Group ig
           INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                AND inv.is_deleted = 0
           INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                             AND pb.is_deleted = 0
           INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                        AND tch.is_deleted = 0
           INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
           INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
           INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = COALESCE(tcg.contract_id, tch.contract_id)
                                                  AND cont.is_deleted = 0
           INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = COALESCE(tcg.union_local_id, tch.union_local_id)
                                                   AND un.is_deleted = 0
           LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                            AND cont_type.is_deleted = 0
           INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                            AND eor.is_deleted = 0
           INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                               AND ofc.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
           INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                   AND occ.is_deleted = 0
           INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                  AND sched_occ.is_deleted = 0
           INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
           LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                          AND loc.is_deleted = 0
           INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
           LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                     AND tt.is_deleted = 0
           WHERE      tcg.timecard_day_id IS NULL
                      AND ig.eor_id = @P_Eor_Id
                      AND (@P_Invoice_Group_From IS NULL
                            OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                AND ig.invoice_group_id <= @P_Invoice_Group_To))
                      AND (@P_Invoice_From IS NULL
                            OR (inv.invoice_num >= @P_Invoice_From
                                AND inv.invoice_num <= @P_Invoice_To))
                      AND (@P_Batch_To IS NULL
                            OR (pb.batch_id >= @P_Batch_To
                                AND pb.batch_id <= @P_Batch_To))
                      AND (@P_Office IS NULL
                            OR (ofc.office_id = @P_Office))
                      AND (@P_Client_Id IS NULL
                            OR (cl.client_id IN (SELECT client_id
                                                 FROM   #tmp_client_id)))
                      AND (@P_Project_Id IS NULL
                            OR (proj.project_id IN (SELECT project_id
                                                    FROM   #tmp_project_id)))
                      AND (@P_Invoice_Date_From IS NULL
                            OR (ig.pay_date >= @P_Invoice_Date_From
                                AND ig.pay_date <= @P_Invoice_Date_To))
                      AND (@P_Work_Date_From IS NULL
                            OR (tcg.work_start_date >= @P_Work_Date_From
                                AND tcg.work_start_date <= @P_Work_Date_To))
                      AND (@P_Check_Date_From IS NULL
                            OR (ps.pay_date >= @P_Check_Date_From
                                AND ps.pay_date <= @P_Check_Date_To))
                      AND (@P_Union_Local_Id_From IS NULL
                            OR (un.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                      AND (@P_Work_State_From IS NULL
                            OR (tcg.work_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                      AND (@P_Contract_Id_From IS NULL
                            OR (cont.contract_id IN (SELECT contract_id
                                                     FROM   #tmp_contract_id)))
                      AND ((@P_Show_Adjustment = 0
                            AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                            OR (@P_Show_Adjustment = 2
                                AND pb.batch_type = 'Adjustment') -- adjustments only
                            OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                          )
                      AND (ig.is_sent_to_accounting = 1
                            OR ((@P_Invoice_Group_From IS NOT NULL
                                 AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                 OR (@P_Invoice_From IS NOT NULL
                                     AND @P_Invoice_From = @P_Invoice_To)
                                 OR (@P_Batch_To IS NOT NULL
                                     AND @P_Batch_To = @P_Batch_To)))
           --Expenses
           UNION ALL
           SELECT     inv.invoice_num,
                      pb.batch_id,
                      proj.job_number,
                      cont_type.contract_type,
                      un.Union_Local_Id,
				  un.description,
                      un.union_id,
				  cont.contract_id,
                      cont.contract_name,
                      eor.corp_name,
                      cl.client_name,
                      proj.proj_name,
                      ig.pay_date,
                      ofc.process_center_name,
                      cl.fein_number,
                      tch.eor_employee_id,
                      emp_m.ssn,
                      concat(emp_m.last_name, ', ', emp_m.first_name) AS employee_name,
                      sched_occ.schedule_occupation_id,
                      sched_occ.description AS job_desc,
                      tcg.expense_quantity,
                      tcg.expense_amount,
                      loc.fed_id,
                      loc.corp_name,
                      tcg.expense_date,
                      tcg.expense_date,
                      tt.timecard_type,
                      iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                      tch.timecard_header_id,
                      isnull(ROUND(iif(tcg.is_fringeable = 1, iif(tcg.expense_quantity = 0, 1.0, tcg.expense_quantity), 0), 1), 0) AS Pension_Hours,
                      iif(isnull(pt.is_fringeable, 0) = 1, isnull(tcg.expense_amount, 0), 0) AS pension_gross,
                      0 AS hrc_range_work_days,
                      tcg.expense_date AS non_range_work_days,
                      0 AS hrc_range_pension_days,
                      iif(isnull(tcg.is_fringeable, 0) = 1, tcg.expense_date, NULL) AS non_range_pension_days,
				  pt.is_fringeable,
				  0 is_union_ded,
				  CONVERT(VARCHAR(100),NULL) AS rate_group,
				  CONVERT(VARCHAR(100),NULL) AS benefit_group
           FROM       Capspay.Pr_Invoice_Group ig
           INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                AND inv.is_deleted = 0
           INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                             AND pb.is_deleted = 0
           INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                        AND tch.is_deleted = 0
           INNER JOIN Capspay.Tc_Expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                AND tcg.is_deleted = 0
           INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
           INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                  AND cont.is_deleted = 0
           INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                   AND un.is_deleted = 0
           LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                            AND cont_type.is_deleted = 0
           INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                            AND eor.is_deleted = 0
           INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                               AND ofc.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
           INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                   AND occ.is_deleted = 0
           INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                  AND sched_occ.is_deleted = 0
           INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
           LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                          AND loc.is_deleted = 0
           INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
           LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                     AND tt.is_deleted = 0
           WHERE      ig.eor_id = @P_Eor_Id
                      AND (@P_Invoice_Group_From IS NULL
                            OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                AND ig.invoice_group_id <= @P_Invoice_Group_To))
                      AND (@P_Invoice_From IS NULL
                            OR (inv.invoice_num >= @P_Invoice_From
                                AND inv.invoice_num <= @P_Invoice_To))
                      AND (@P_Batch_To IS NULL
                            OR (pb.batch_id >= @P_Batch_To
                                AND pb.batch_id <= @P_Batch_To))
                      AND (@P_Office IS NULL
                            OR (ofc.office_id = @P_Office))
                      AND (@P_Client_Id IS NULL
                            OR (cl.client_id IN (SELECT client_id
                                                 FROM   #tmp_client_id)))
                      AND (@P_Project_Id IS NULL
                            OR (proj.project_id IN (SELECT project_id
                                                    FROM   #tmp_project_id)))
                      AND (@P_Invoice_Date_From IS NULL
                            OR (ig.pay_date >= @P_Invoice_Date_From
                                AND ig.pay_date <= @P_Invoice_Date_To))
                      AND (@P_Work_Date_From IS NULL
                            OR (tcg.expense_date >= @P_Work_Date_From
                                AND tcg.expense_date <= @P_Work_Date_To))
                      AND (@P_Check_Date_From IS NULL
                            OR (ps.pay_date >= @P_Check_Date_From
                                AND ps.pay_date <= @P_Check_Date_To))
                      AND (@P_Union_Local_Id_From IS NULL
                            OR (un.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                      AND (@P_Work_State_From IS NULL
                            OR (tcg.work_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                      AND (@P_Contract_Id_From IS NULL
                            OR (cont.contract_id IN (SELECT contract_id
                                                     FROM   #tmp_contract_id)))
                      AND ((@P_Show_Adjustment = 0
                            AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                            OR (@P_Show_Adjustment = 2
                                AND pb.batch_type = 'Adjustment') -- adjustments only
                            OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                          )
                      AND (ig.is_sent_to_accounting = 1
                            OR ((@P_Invoice_Group_From IS NOT NULL
                                 AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                 OR (@P_Invoice_From IS NOT NULL
                                     AND @P_Invoice_From = @P_Invoice_To)
                                 OR (@P_Batch_To IS NOT NULL
                                     AND @P_Batch_To = @P_Batch_To)))
           --Other Pay
           UNION ALL
           SELECT     inv.invoice_num,
                      pb.batch_id,
                      proj.job_number,
                      cont_type.contract_type,
                      un.Union_Local_Id,
				  un.description,
                      un.union_id,
				  cont.contract_id,
                      cont.contract_name,
                      eor.corp_name,
                      cl.client_name,
                      proj.proj_name,
                      ig.pay_date,
                      ofc.process_center_name,
                      cl.fein_number,
                      tch.eor_employee_id,
                      emp_m.ssn,
                      concat(emp_m.last_name, ', ', emp_m.first_name) AS employee_name,
                      sched_occ.schedule_occupation_id,
                      sched_occ.description AS job_desc,
                      tcg.other_pay_quantity,
                      tcg.other_pay_total_gross,
                      loc.fed_id,
                      loc.corp_name,
                      tcg.other_pay_date,
                      tcg.other_pay_date,
                      tt.timecard_type,
                      iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                      tch.timecard_header_id,
                      isnull(ROUND(iif(tcg.is_fringeable = 1, iif(tcg.other_pay_quantity = 0, 1.0, tcg.other_pay_quantity), 0), 1), 0) AS Pension_Hours,
                      iif(isnull(pt.is_fringeable, 0) = 1, isnull(tcg.other_pay_total_gross, 0), 0) AS pension_gross,
                      0 AS hrc_range_work_days,
                      tcg.other_pay_date AS non_range_work_days,
                      0 AS hrc_range_pension_days,
                      iif(isnull(tcg.is_fringeable, 0) = 1, tcg.other_pay_date, NULL) AS non_range_pension_days,
				  pt.is_fringeable,
				  0 is_union_ded,
				  CONVERT(VARCHAR(100),NULL) AS rate_group,
				  CONVERT(VARCHAR(100),NULL) AS benefit_group
           FROM       Capspay.Pr_Invoice_Group ig
           INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                AND inv.is_deleted = 0
           INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                             AND pb.is_deleted = 0
           INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                        AND tch.is_deleted = 0
           INNER JOIN Capspay.Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
           INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
           INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                  AND cont.is_deleted = 0
           INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                   AND un.is_deleted = 0
           LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                            AND cont_type.is_deleted = 0
           INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                            AND eor.is_deleted = 0
           INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                               AND ofc.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
           INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
           INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                   AND occ.is_deleted = 0
           INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                  AND sched_occ.is_deleted = 0
           INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
           LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                          AND loc.is_deleted = 0
           INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
           LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                     AND tt.is_deleted = 0
           WHERE      ig.eor_id = @P_Eor_Id
                      AND (@P_Invoice_Group_From IS NULL
                            OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                AND ig.invoice_group_id <= @P_Invoice_Group_To))
                      AND (@P_Invoice_From IS NULL
                            OR (inv.invoice_num >= @P_Invoice_From
                                AND inv.invoice_num <= @P_Invoice_To))
                      AND (@P_Batch_To IS NULL
                            OR (pb.batch_id >= @P_Batch_To
                                AND pb.batch_id <= @P_Batch_To))
                      AND (@P_Office IS NULL
                            OR (ofc.office_id = @P_Office))
                      AND (@P_Client_Id IS NULL
                            OR (cl.client_id IN (SELECT client_id
                                                 FROM   #tmp_client_id)))
                      AND (@P_Project_Id IS NULL
                            OR (proj.project_id IN (SELECT project_id
                                                    FROM   #tmp_project_id)))
                      AND (@P_Invoice_Date_From IS NULL
                            OR (ig.pay_date >= @P_Invoice_Date_From
                                AND ig.pay_date <= @P_Invoice_Date_To))
                      AND (@P_Work_Date_From IS NULL
                            OR (tcg.other_pay_date >= @P_Work_Date_From
                                AND tcg.other_pay_date <= @P_Work_Date_To))
                      AND (@P_Check_Date_From IS NULL
                            OR (ps.pay_date >= @P_Check_Date_From
                                AND ps.pay_date <= @P_Check_Date_To))
                      AND (@P_Union_Local_Id_From IS NULL
                            OR (un.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                      AND (@P_Work_State_From IS NULL
                            OR (tcg.work_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                      AND (@P_Contract_Id_From IS NULL
                            OR (cont.contract_id IN (SELECT contract_id
                                                     FROM   #tmp_contract_id)))
                      AND ((@P_Show_Adjustment = 0
                            AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                            OR (@P_Show_Adjustment = 2
                                AND pb.batch_type = 'Adjustment') -- adjustments only
                            OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                          )
                      AND (ig.is_sent_to_accounting = 1
                            OR ((@P_Invoice_Group_From IS NOT NULL
                                 AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                 OR (@P_Invoice_From IS NOT NULL
                                     AND @P_Invoice_From = @P_Invoice_To)
                                 OR (@P_Batch_To IS NOT NULL
                                     AND @P_Batch_To = @P_Batch_To)))) AS a

UPDATE tcg
SET tcg.is_union_ded=1
FROM #tmp_gross_lines tcg
            INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tcg.timecard_header_id AND tc_ded.Is_Deleted=0
                               Where tc_ded.deduction_type_id IN (535, 644, 755, 1166,
                                                         1167, 1201, 1213, 1229,
                                                         1235, 1277)
AND tcg.Is_Fringeable=0

DELETE FROM #tmp_gross_lines
WHERE Is_Fringeable=0 AND is_union_ded=0



SELECT ROW_NUMBER()OVER(PARTITION BY row_num ORDER BY rg.Effective_Date ASC) AS rg_rownum,tcg.row_num,rg.Rate_Group,bg.Benefit_Group
INTO #tmp_rg
FROM #tmp_gross_lines tcg
INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.Contract_Id = tcg.Contract_Id AND un_cont.Union_Local_Id = tcg.Union_Local_Id AND un_cont.Is_Deleted=0
INNER JOIN CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.Union_Contract_Id = un_cont.Union_Contract_Id AND rg.Is_Deleted=0
INNER JOIN CapsPay.Cc_Benefit_Group bg ON bg.Benefit_Group_Id = rg.Benefit_Group_Id AND bg.Is_Deleted=0
WHERE tcg.Work_Start_Date>=rg.Effective_Date
ORDER BY rg.effective_date ASC

UPDATE tcg
SET tcg.rate_group=rg.Rate_Group,
tcg.benefit_group=rg.Benefit_Group
FROM #tmp_gross_lines tcg
INNER JOIN (SELECT MIN(rg_rownum) AS rg_rownum,row_num,Rate_Group,Benefit_Group FROM #tmp_rg
GROUP BY row_num,Rate_Group,Benefit_Group) rg ON rg.row_num = tcg.row_num

    SELECT DISTINCT
           timecard_header_id
    INTO   #tmp_tch_keys
    FROM   #tmp_gross_lines


	 SELECT ROW_NUMBER()OVER(PARTITION BY record_type ORDER BY invoice_num,ssn,eor_employee_id,job_desc) AS row_order,*
	 INTO #tmp_pre_results
	 FROM (
    SELECT 
    '1-gross' AS record_type,
    invoice_num,
           batch_id,
           job_number,
           contract_type,
           description AS union_name,
           union_id,
           contract_name,
           corp_name,
           client_name,
           proj_name,
           pay_date AS check_date,
           process_center_name,
           fein_number,
           eor_employee_id,
           ssn,
           employee_name,
           schedule_occupation_id,
           job_desc,
           SUM(g_hours) AS pay_units,
           SUM(g_gross) AS pay_amount,
           fed_id,
           loan_out_corp_name,
           MIN(work_start_date) AS Work_start_date,
           MAX(work_end_date) AS Work_end_date,
           is_dga_vacation,
           CONVERT(VARCHAR(255), NULL) AS fringe_sub_type,
           CONVERT(VARCHAR(255), NULL) AS fringe_type_desc,
           CONVERT(VARCHAR(255), NULL) AS display_rate,
           CONVERT(VARCHAR(255), NULL) AS display_rate_type,
           SUM(isnull(hrc_range_work_days, 0))
           + COUNT(DISTINCT non_range_pension_days) AS pension_days,
           0 AS pension_hours,
           0 AS pension_gross,
		 0 AS fringe_quantity,
		 0 AS fringe_amount,
           0 AS dues,
           0 AS deductions_401k,
           0 AS IAP,
		 rate_group AS rate_group,
		 benefit_group AS benefit_group,
		 CONVERT(VARCHAR(MAX),NULL) AS work_dates
    FROM   #tmp_gross_lines
    GROUP  BY
      invoice_num,
      batch_id,
      job_number,
      contract_type,
      description,
      union_id,
      contract_name,
      corp_name,
      client_name,
      proj_name,
      pay_date,
      process_center_name,
      fein_number,
      eor_employee_id,
      ssn,
      employee_name,
      schedule_occupation_id,
      job_desc,
      fed_id,
      loan_out_corp_name,
      is_dga_vacation,
	 rate_group,
	 benefit_group
	 UNION ALL
SELECT     
'2-Fringe' AS record_type,-- Fringe or Union Deduction,
           inv.invoice_num,
           pb.batch_id,
           proj.job_number,
           cont_type.contract_type,
           un.description AS union_name,
           un.union_id,
           cont.contract_name,
           eor.corp_name,
           cl.client_name,
		 proj.Proj_Name,
           ig.pay_date,
		 ofc.process_center_name,
           cl.fein_number,		 
           emp.eor_employee_id,
           emp_m.ssn,
		 concat(emp_m.last_name, ', ', emp_m.first_name) AS employee_name,
           isnull(tcf.schedule_occupation_id, occ.schedule_occupation_id) AS Schedule_Occupation_Id,
           sched_occ.description AS job_desc,
           0 AS pay_units,
           0 AS pay_amount,
           loc.fed_id,
           loc.corp_name AS loan_out_corp_name,
           tcf.fringe_effective_date,
           tcf.fringe_effective_date,
           0 AS is_dga,
           fr_type.fringe_sub_type,
           fr_type.description AS fringe_type_desc,
           iif(tcf.calc_by = '%', tcf.fringe_rate * 100, tcf.fringe_rate) AS display_rate,
           isnull(lkp.description, tcf.calc_by) AS display_rate_type,
           SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Day', tcf.fringe_quantity, 0)) AS pension_days,
           SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, 0)) AS pension_hours,
           SUM(iif(isnull(lkp.description, tcf.calc_by) = '%', tcf.fringe_quantity, 0)) AS pension_gross,
           SUM(tcf.fringe_quantity) AS Fringe_Quantity,
           SUM(tcf.fringe_amount) AS fringe_amount,
           0 AS dues,
           SUM(IIF(fr_type.is_401k=1,tcf.Fringe_Amount,0)) AS deductions_401k,
           SUM(IIF(fr_type.fringe_sub_type LIKE '%IAP%', tcf.Fringe_Amount, 0)) AS IAP,
           CONVERT(VARCHAR(100), NULL) AS rate_group,
           CONVERT(VARCHAR(100), NULL) AS benefit_group,
           CONVERT(VARCHAR(Max), NULL) AS work_dates
FROM       Capspay.Pr_Invoice inv
INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                  AND pb.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                             AND tch.is_deleted = 0
INNER JOIN #tmp_tch_keys tchk ON tch.timecard_header_id = tchk.timecard_header_id
INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                    AND tcf.is_deleted = 0
INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                         AND frl.is_deleted = 0
INNER JOIN Capspay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                             AND fr_type.is_deleted = 0
LEFT JOIN  Capspay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                    AND lkp.lookup_name = 'RATE_TYPE'
                                    AND lkp.is_deleted = 0
INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                      AND ps.is_deleted = 0
INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                        AND occ.is_deleted = 0
INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                      AND proj.is_deleted = 0
INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                   AND cl.is_deleted = 0
INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                          AND ig.is_deleted = 0
INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tcf.schedule_occupation_id,tcd.Schedule_Occupation_Id)
                                                       AND sched_occ.is_deleted = 0
INNER JOIN CapsPay.Hg_Schedule sched ON sched.Schedule_Id = sched_occ.Schedule_Id AND sched.Is_Deleted=0
INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.Union_Contract_Id=sched.Union_Contract_Id AND un_cont.Is_Deleted=0

INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                       AND cont.is_deleted = 0
INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                        AND un.is_deleted = 0
INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                    AND ofc.is_deleted = 0
INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                          AND emp.is_deleted = 0
INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                   AND emp_m.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                          AND tt.is_deleted = 0
INNER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                 AND cont_type.is_deleted = 0
LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                               AND loc.is_deleted = 0
INNER JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id AND eor.Is_Deleted=0
GROUP      BY
  inv.invoice_num,
  pb.batch_id,
  proj.job_number,
  cont_type.contract_type,
  un.description,
  un.union_id,
  cont.contract_name,
  eor.corp_name,
  cl.client_name,
  proj.Proj_Name,
  ig.pay_date,
  cl.fein_number,
  ofc.process_center_name,
  emp.eor_employee_id,
  emp_m.ssn,
  concat(emp_m.last_name, ', ', emp_m.first_name),
  isnull(tcf.schedule_occupation_id, occ.schedule_occupation_id),
  sched_occ.description,
  loc.fed_id,
  loc.corp_name,
  tcf.fringe_effective_date,
  fr_type.fringe_sub_type,
  fr_type.description,
  ps.eor_employee_id,
  iif(tcf.calc_by = '%', tcf.fringe_rate * 100, tcf.fringe_rate),
  isnull(lkp.description, tcf.calc_by),
  fr_type.is_401k,
  iif(fr_type.fringe_sub_type LIKE '%IAP%', 1, 0)) AS a

  SELECT row_order,record_type,
invoice_num,
batch_id,
job_number,
contract_type,
union_name,
union_id,
contract_name,
corp_name,
client_name,
proj_name,
check_date,
process_center_name,
fein_number,
IIF(record_type='fringe',NULL,eor_employee_id) AS eor_employee_id,
IIF(record_type='fringe',NULL,ssn) AS ssn,
IIF(record_type='fringe',NULL,employee_name) AS employee_name,
IIF(record_type='fringe',NULL,schedule_occupation_id) AS schedule_occupation_id,
IIF(record_type='fringe',NULL,job_desc) AS job_desc,
IIF(record_type='fringe',NULL,pay_units) AS pay_units,
IIF(record_type='fringe',NULL,pay_amount) AS pay_amount,
IIF(record_type='fringe',NULL,fed_id) AS fed_id,
IIF(record_type='fringe',NULL,loan_out_corp_name) AS loan_out_corp_name,
IIF(record_type='fringe',NULL,Work_start_date) AS Work_start_date,
IIF(record_type='fringe',NULL,Work_end_date) AS Work_end_date,
is_dga_vacation,
fringe_sub_type,
fringe_type_desc,
display_rate,
display_rate_type,
pension_days,
pension_hours,
pension_gross,
fringe_quantity,
fringe_amount,
dues,
deductions_401k,
IAP,
rate_group,
benefit_group,
IIF(record_type='fringe',NULL,work_dates) AS work_dates
FROM #tmp_pre_results
  ORDER BY row_order
  --,IIF(record_type='Gross',1,2)
END 
