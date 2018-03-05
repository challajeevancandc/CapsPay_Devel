SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                                          @P_Rerun_Start_Date  VARCHAR(100),
                                                                          @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;

  BEGIN
      IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
        DROP TABLE #tmp_processed_data;

      IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
        DROP TABLE #tmp_history_data;

      IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
        DROP TABLE #tmp_old_data;

      IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
        DROP TABLE #tmp_weekly_final_data;

      IF ISNULL(@P_Invoice_Group_Ids, '0') = '0'
          OR @P_Invoice_Group_Ids = ''
        SET @P_Invoice_Group_Ids = NULL;

      DECLARE @Sql NVARCHAR(MAX);
      DECLARE @V_Week_number INT;
      DECLARE @P_Start_Date DATETIME;
      DECLARE @P_End_Date DATETIME;
      DECLARE @P_Last_Run_Date DATETIME;

      SET @P_Last_Run_Date = (SELECT MAX(last_run_date)
                              FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                              WHERE  is_deleted = 0);

      IF @P_Rerun_Start_Date IS NOT NULL
         AND @P_Rerun_Start_Date != '0'
         AND @P_Rerun_Start_Date != ''
        SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

      IF @P_Rerun_End_Date IS NOT NULL
         AND @P_Rerun_End_Date != '0'
         AND @P_Rerun_End_Date != ''
        SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

<<<<<<< HEAD
      /*
<<<<<<< HEAD
||||||| parent of 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
      IF (@P_Invoice_Group_Ids IS NULL
          AND @P_Start_Date IS NOT NULL
          AND @P_End_Date IS NULL)
          OR (FORMAT(@P_End_Date, 'yyyy-MM-dd') < FORMAT(@P_Last_Run_Date, 'yyyy-MM-dd'))
        RETURN

      CREATE TABLE #tmp_invg_id
        (
           invoice_group_id BIGINT
        )

      SET @Sql='INSERT INTO #tmp_invg_id Select '
               + REPLACE(@P_Invoice_Group_Ids, ',', ' UNION ALL Select ')

      EXEC sys.sp_executesql
        @Sql

      DECLARE @paysheet TABLE
        (
           pay_sheet_id           BIGINT,
           eor_employee_id        BIGINT,
           pay_date               DATE,
           invoice_group_id       BIGINT,
           eor_id                 TINYINT,
           is_sick_time_processed BIT
        );

      INSERT INTO @paysheet
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      (@P_Invoice_Group_Ids IS NULL
                  AND ((@P_Start_Date IS NULL
                        AND (ps.pay_date BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(GETDATE(), 'yyyy-MM-dd')))
                        OR (@P_Start_Date IS NOT NULL
                            AND (ps.pay_date BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(@P_End_Date, 'yyyy-MM-dd')))))
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1
      --AND ps.Eor_Employee_Id = 1549315
      --AND invg.Client_Id = 6581
      UNION ALL
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.invoice_group_id IN (SELECT *
                                         FROM   #tmp_invg_id)
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1

      --AND ps.Eor_Employee_Id = 1549315
      --AND invg.Client_Id = 6581;
      INSERT INTO #tmp_tch_id
      SELECT DISTINCT
             tch.timecard_header_id,
             ps.invoice_group_id,
             tch.is_sick_time_processed
      FROM   CapsPay.Tc_Timecard_Header tch
      JOIN   @paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                             AND ps.eor_employee_id = tch.eor_employee_id
      WHERE  tch.is_deleted = 0

=======
      IF (@P_Invoice_Group_Ids IS NULL
          AND @P_Start_Date IS NOT NULL
          AND @P_End_Date IS NULL)
          OR (FORMAT(@P_End_Date, 'yyyy-MM-dd') < FORMAT(@P_Last_Run_Date, 'yyyy-MM-dd'))
        RETURN

      CREATE TABLE #tmp_invg_id
        (
           invoice_group_id BIGINT
        )

      SET @Sql='INSERT INTO #tmp_invg_id Select '
               + REPLACE(@P_Invoice_Group_Ids, ',', ' UNION ALL Select ')

      EXEC sys.sp_executesql
        @Sql

      DECLARE @paysheet TABLE
        (
           pay_sheet_id           BIGINT,
           eor_employee_id        BIGINT,
           pay_date               DATE,
           invoice_group_id       BIGINT,
           eor_id                 TINYINT,
           is_sick_time_processed BIT
        );

      INSERT INTO @paysheet
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      (@P_Invoice_Group_Ids IS NULL
                  AND ((@P_Start_Date IS NULL
                        AND (ps.pay_date BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(GETDATE(), 'yyyy-MM-dd')))
                        OR (@P_Start_Date IS NOT NULL
                            AND (ps.pay_date BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(@P_End_Date, 'yyyy-MM-dd')))))
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1
      --AND ps.Eor_Employee_Id = 1549315
      --AND invg.Client_Id = 6581
      UNION ALL
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.invoice_group_id IN (SELECT *
                                         FROM   #tmp_invg_id)
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1

      --AND ps.Eor_Employee_Id = 1549315
      --AND invg.Client_Id = 6581;
      INSERT INTO #tmp_tch_id
      SELECT DISTINCT
             tch.timecard_header_id,
             ps.invoice_group_id,
             tch.is_sick_time_processed
      FROM   CapsPay.Tc_Timecard_Header tch
      JOIN   @paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                             AND ps.eor_employee_id = tch.eor_employee_id
      WHERE  tch.is_deleted = 0

>>>>>>> 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
      IF (@P_Invoice_Group_Ids IS NOT NULL
          AND EXISTS (SELECT *
                      FROM   #tmp_tch_id
                      WHERE  is_sick_time_processed = 1))
          OR (@P_Start_Date IS NOT NULL
              AND @P_Invoice_Group_Ids IS NULL)
        BEGIN
            DECLARE @V_Row_Count INT = 0
            DECLARE @V_Hist_Count INT = 0
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
      IF (@P_Invoice_Group_Ids IS NOT NULL
          AND EXISTS (SELECT *
                      FROM   #tmp_tch_id
                      WHERE  is_sick_time_processed = 1))
          OR (@P_Start_Date IS NOT NULL
              AND @P_Invoice_Group_Ids IS NULL)
        BEGIN
            DECLARE @V_Row_Count INT = 0
            DECLARE @V_Hist_Count INT = 0
      
            UPDATE Ps
            SET    is_sick_time_processed = 1
            FROM   #tmp_paysheet ps
                   JOIN #tmp_tch_id tch ON ps.invoice_group_id = tch.invoice_group_id
                                           AND tch.is_sick_time_processed = 1
      
            SELECT DISTINCT
                   ps.eor_employee_id,
                   invg.client_id,
                   pdata.rule_id,
                   pdata.work_state,
                   pdata.city,
                   pdata.last_paid_date,
                   pdata.employee_accrual_id
            INTO   #tmp_processed_data
            FROM   #tmp_paysheet ps
            JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                    AND invg.is_deleted = 0
                                                    AND ps.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Header tch ON tch.eor_employee_id = ps.eor_employee_id
                                                     AND tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND tch.is_deleted = 0
                                                     AND tch.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
            JOIN   CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.eor_employee_id = ps.eor_employee_id
                                                                     AND pdata.client_id = invg.client_id
                                                                     AND pdata.work_state = tcg.work_state
                                                                     AND pdata.last_paid_date = ps.pay_date
      
            SELECT DISTINCT
                   hdata.processeed_history_id,
                   hdata.eor_employee_id,
                   hdata.client_id,
                   hdata.rule_id,
                   hdata.work_state,
                   hdata.city,
                   MAX(hdata.last_paid_date) AS last_paid_date,
                   ROW_NUMBER()
                     OVER(
                       PARTITION BY hdata.eor_employee_id, hdata.client_id, hdata.rule_id, hdata.work_state, hdata.city
                       ORDER BY processeed_history_id DESC) AS rowNumber
            INTO   #tmp_old_data
            FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
            JOIN   #tmp_processed_data pdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                AND hdata.last_paid_date <= pdata.last_paid_date
                                                AND pdata.client_id = hdata.client_id
                                                AND pdata.rule_id = hdata.rule_id
                                                AND pdata.work_state = hdata.work_state
                                                AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
            WHERE  hdata.is_deleted = 0
            GROUP  BY
              hdata.eor_employee_id,
              hdata.client_id,
              hdata.rule_id,
              hdata.work_state,
              hdata.city,
              hdata.processeed_history_id
      
            SET @V_Hist_Count = (SELECT COUNT(*)
                                 FROM   #tmp_old_data)
      
            SELECT *
            INTO   #tmp_history_data
            FROM   #tmp_old_data
            WHERE  ((1 = (CASE
                            WHEN @V_Hist_Count > 1
                                 AND rownumber = 2 THEN
                              1
                            ELSE
                              0
                          END)
                     AND @P_Invoice_Group_Ids IS NOT NULL)
                     OR (@P_Invoice_Group_Ids IS NULL
                         AND last_paid_date >= @P_Start_Date))
      
            IF NOT EXISTS (SELECT *
                           FROM   #tmp_history_data)
              BEGIN
                  UPDATE hdata
                  SET    hdata.Is_Deleted = 1
                  FROM   #tmp_processed_data tmpdata
                         JOIN CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.employee_accrual_id = tmpdata.employee_accrual_id
                                                                                AND pdata.is_deleted = 0
                         JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                                                        AND hdata.last_paid_date = pdata.last_paid_date
                                                                                        AND pdata.client_id = hdata.client_id
                                                                                        AND pdata.rule_id = hdata.rule_id
                                                                                        AND pdata.work_state = hdata.work_state
                                                                                        AND pdata.total_worked_hours = hdata.total_worked_hours
                                                                                        AND hdata.total_sick_time_availble = pdata.total_sick_time_availble
                                                                                        AND hdata.total_sick_time_taken = pdata.total_sick_time_taken
                                                                                        AND hdata.last_run_date = pdata.last_run_date
                                                                                        --AND hdata.processed_week_number = pdata.processed_week_number
                                                                                        AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
                  WHERE  hdata.is_deleted = 0
              END
      
            UPDATE pdata
            SET    pdata.Total_Worked_Hours = ISNULL(hdata.total_worked_hours, 0),
                   pdata.Total_Sick_Time_Availble = ISNULL(hdata.total_sick_time_availble, 0),
                   pdata.Total_Sick_Time_Taken = ISNULL(hdata.total_sick_time_taken, 0),
                   pdata.Last_Worked_Date = hdata.last_worked_date,
                   pdata.Last_Paid_Date = hdata.last_paid_date,
                   pdata.Last_Run_Date = ISNULL(hdata.last_run_date, GETDATE()),
                   pdata.Num_Worked_Days = ISNULL(hdata.num_worked_days, 0),
                   pdata.Is_Eligible = ISNULL(hdata.is_eligible, 0),
                   pdata.prev_year_sick_time_available = ISNULL(hdata.prev_year_sick_time_available, 0),
                   pdata.partial_hours = ISNULL(hdata.partial_hours, 0),
                   is_deleted = (CASE
                                   WHEN hdata.processeed_history_id IS NULL THEN
                                     1
                                   ELSE
                                     0
                                 END)
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data pdata
                   JOIN #tmp_processed_data tpdata ON tpdata.employee_accrual_id = pdata.employee_accrual_id
                   LEFT JOIN #tmp_history_data thdata ON thdata.eor_employee_id = tpdata.eor_employee_id
                                                         AND thdata.rule_id = pdata.rule_id
                                                         AND thdata.client_id = tpdata.client_id
                                                         AND thdata.work_state = tpdata.work_state
                                                         AND thdata.city = tpdata.city
                   LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON hdata.processeed_history_id = thdata.processeed_history_id
                                                                                       AND hdata.is_deleted = 0
                                                                                       AND ((@P_Invoice_Group_Ids IS NULL
                                                                                             AND hdata.last_paid_date <= @P_Start_Date)
                                                                                             OR @P_Invoice_Group_Ids IS NOT NULL)
            WHERE  NOT EXISTS(SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1)
      
            SET @V_Row_Count = @@ROWCOUNT
      
<<<<<<< HEAD
          SELECT DISTINCT
                 hdata.processeed_history_id,
                 hdata.eor_employee_id,
                 hdata.client_id,
                 hdata.rule_id,
                 hdata.work_state,
                 hdata.city,
                 MAX(hdata.last_paid_date) AS last_paid_date,
                 row_number()
                   OVER(
                     PARTITION BY hdata.eor_employee_id, hdata.client_id, hdata.rule_id, hdata.work_state, hdata.city
                     ORDER BY processeed_history_id DESC) AS rowNumber
          INTO   #tmp_old_data
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
          JOIN   #tmp_processed_data pdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                              AND hdata.last_paid_date <= pdata.last_paid_date
                                              AND pdata.client_id = hdata.client_id
                                              AND pdata.rule_id = hdata.rule_id
                                              AND pdata.work_state = hdata.work_state
                                              AND isnull(pdata.city, '') = isnull(hdata.city, '')
          WHERE  hdata.is_deleted = 0
          GROUP  BY
            hdata.eor_employee_id,
            hdata.client_id,
            hdata.rule_id,
            hdata.work_state,
            hdata.city,
            hdata.processeed_history_id
=======
      IF (@P_Invoice_Group_Ids IS NOT NULL
          AND EXISTS (SELECT *
                      FROM   #tmp_tch_id
                      WHERE  is_sick_time_processed = 1))
          OR (@P_Start_Date IS NOT NULL
              AND @P_Invoice_Group_Ids IS NULL)
        BEGIN
            DECLARE @V_Row_Count INT = 0
            DECLARE @V_Hist_Count INT = 0
      
            UPDATE Ps
            SET    is_sick_time_processed = 1
            FROM   #tmp_paysheet ps
                   JOIN #tmp_tch_id tch ON ps.invoice_group_id = tch.invoice_group_id
                                           AND tch.is_sick_time_processed = 1
      
            SELECT DISTINCT
                   ps.eor_employee_id,
                   invg.client_id,
                   pdata.rule_id,
                   pdata.work_state,
                   pdata.city,
                   pdata.last_paid_date,
                   pdata.employee_accrual_id
            INTO   #tmp_processed_data
            FROM   #tmp_paysheet ps
            JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                    AND invg.is_deleted = 0
                                                    AND ps.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Header tch ON tch.eor_employee_id = ps.eor_employee_id
                                                     AND tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND tch.is_deleted = 0
                                                     AND tch.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
            JOIN   CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.eor_employee_id = ps.eor_employee_id
                                                                     AND pdata.client_id = invg.client_id
                                                                     AND pdata.work_state = tcg.work_state
                                                                     AND pdata.last_paid_date = ps.pay_date
||||||| parent of f219e39a9a... re #3714 Added Transaction 
          SELECT DISTINCT
                 hdata.processeed_history_id,
                 hdata.eor_employee_id,
                 hdata.client_id,
                 hdata.rule_id,
                 hdata.work_state,
                 hdata.city,
                 MAX(hdata.last_paid_date) AS last_paid_date,
                 row_number()
                   OVER(
                     PARTITION BY hdata.eor_employee_id, hdata.client_id, hdata.rule_id, hdata.work_state, hdata.city
                     ORDER BY processeed_history_id DESC) AS rowNumber
          INTO   #tmp_old_data
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
          JOIN   #tmp_processed_data pdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                              AND hdata.last_paid_date <= pdata.last_paid_date
                                              AND pdata.client_id = hdata.client_id
                                              AND pdata.rule_id = hdata.rule_id
                                              AND pdata.work_state = hdata.work_state
                                              AND isnull(pdata.city, '') = isnull(hdata.city, '')
          WHERE  hdata.is_deleted = 0
          GROUP  BY
            hdata.eor_employee_id,
            hdata.client_id,
            hdata.rule_id,
            hdata.work_state,
            hdata.city,
            hdata.processeed_history_id
=======
            IF @V_Row_Count > 0
              BEGIN
                  UPDATE tch
                  SET    tch.Is_Sick_Time_Processed = 0
                  FROM   CapsPay.Tc_Timecard_Header tch
                         JOIN #tmp_tch_id tmp ON tmp.timecard_header_id = tch.timecard_header_id
                  WHERE  tmp.is_sick_time_processed = 1
                         AND tch.is_deleted = 0
>>>>>>> f219e39a9a... re #3714 Added Transaction 
      
<<<<<<< HEAD
            SELECT DISTINCT
                   hdata.processeed_history_id,
                   hdata.eor_employee_id,
                   hdata.client_id,
                   hdata.rule_id,
                   hdata.work_state,
                   hdata.city,
                   MAX(hdata.last_paid_date) AS last_paid_date,
                   ROW_NUMBER()
                     OVER(
                       PARTITION BY hdata.eor_employee_id, hdata.client_id, hdata.rule_id, hdata.work_state, hdata.city
                       ORDER BY processeed_history_id DESC) AS rowNumber
            INTO   #tmp_old_data
            FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
            JOIN   #tmp_processed_data pdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                AND hdata.last_paid_date <= pdata.last_paid_date
                                                AND pdata.client_id = hdata.client_id
                                                AND pdata.rule_id = hdata.rule_id
                                                AND pdata.work_state = hdata.work_state
                                                AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
            WHERE  hdata.is_deleted = 0
            GROUP  BY
              hdata.eor_employee_id,
              hdata.client_id,
              hdata.rule_id,
              hdata.work_state,
              hdata.city,
              hdata.processeed_history_id
||||||| parent of f219e39a9a... re #3714 Added Transaction 
=======
                  UPDATE hdata
                  SET    Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
                         JOIN #tmp_old_data hdt ON hdt.processeed_history_id = hdata.processeed_history_id
                         INNER JOIN #tmp_history_data tmp ON tmp.eor_employee_id = hdata.eor_employee_id
                  WHERE  hdata.is_deleted = 0
                         AND ((@P_Invoice_Group_Ids IS NULL
                               AND hdt.last_paid_date BETWEEN @P_Start_Date AND @P_End_Date)
                               OR (@P_Invoice_Group_Ids IS NOT NULL
                                   AND ISNULL(hdt.rownumber, 0) = 1))
>>>>>>> f219e39a9a... re #3714 Added Transaction 
      
<<<<<<< HEAD
            SET @V_Hist_Count = (SELECT COUNT(*)
                                 FROM   #tmp_old_data)
      
            SELECT *
            INTO   #tmp_history_data
            FROM   #tmp_old_data
            WHERE  ((1 = (CASE
                            WHEN @V_Hist_Count > 1
                                 AND rownumber = 2 THEN
                              1
                            ELSE
                              0
                          END)
                     AND @P_Invoice_Group_Ids IS NOT NULL)
                     OR (@P_Invoice_Group_Ids IS NULL
                         AND last_paid_date >= @P_Start_Date))
      
            IF NOT EXISTS (SELECT *
                           FROM   #tmp_history_data)
              BEGIN
                  UPDATE hdata
                  SET    hdata.Is_Deleted = 1
                  FROM   #tmp_processed_data tmpdata
                         JOIN CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.employee_accrual_id = tmpdata.employee_accrual_id
                                                                                AND pdata.is_deleted = 0
                         JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                                                        AND hdata.last_paid_date = pdata.last_paid_date
                                                                                        AND pdata.client_id = hdata.client_id
                                                                                        AND pdata.rule_id = hdata.rule_id
                                                                                        AND pdata.work_state = hdata.work_state
                                                                                        AND pdata.total_worked_hours = hdata.total_worked_hours
                                                                                        AND hdata.total_sick_time_availble = pdata.total_sick_time_availble
                                                                                        AND hdata.total_sick_time_taken = pdata.total_sick_time_taken
                                                                                        AND hdata.last_run_date = pdata.last_run_date
                                                                                        --AND hdata.processed_week_number = pdata.processed_week_number
                                                                                        AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
                  WHERE  hdata.is_deleted = 0
              END
      
            UPDATE pdata
            SET    pdata.Total_Worked_Hours = ISNULL(hdata.total_worked_hours, 0),
                   pdata.Total_Sick_Time_Availble = ISNULL(hdata.total_sick_time_availble, 0),
                   pdata.Total_Sick_Time_Taken = ISNULL(hdata.total_sick_time_taken, 0),
                   pdata.Last_Worked_Date = hdata.last_worked_date,
                   pdata.Last_Paid_Date = hdata.last_paid_date,
                   pdata.Last_Run_Date = ISNULL(hdata.last_run_date, GETDATE()),
                   pdata.Num_Worked_Days = ISNULL(hdata.num_worked_days, 0),
                   pdata.Is_Eligible = ISNULL(hdata.is_eligible, 0),
                   pdata.prev_year_sick_time_available = ISNULL(hdata.prev_year_sick_time_available, 0),
                   pdata.partial_hours = ISNULL(hdata.partial_hours, 0),
                   is_deleted = (CASE
                                   WHEN hdata.processeed_history_id IS NULL THEN
                                     1
                                   ELSE
                                     0
                                 END)
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data pdata
                   JOIN #tmp_processed_data tpdata ON tpdata.employee_accrual_id = pdata.employee_accrual_id
                   LEFT JOIN #tmp_history_data thdata ON thdata.eor_employee_id = tpdata.eor_employee_id
                                                         AND thdata.rule_id = pdata.rule_id
                                                         AND thdata.client_id = tpdata.client_id
                                                         AND thdata.work_state = tpdata.work_state
                                                         AND thdata.city = tpdata.city
                   LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON hdata.processeed_history_id = thdata.processeed_history_id
                                                                                       AND hdata.is_deleted = 0
                                                                                       AND ((@P_Invoice_Group_Ids IS NULL
                                                                                             AND hdata.last_paid_date <= @P_Start_Date)
                                                                                             OR @P_Invoice_Group_Ids IS NOT NULL)
            WHERE  NOT EXISTS(SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1)
      
            SET @V_Row_Count = @@ROWCOUNT
      
            IF @V_Row_Count > 0
              BEGIN
                  UPDATE tch
                  SET    tch.Is_Sick_Time_Processed = 0
                  FROM   CapsPay.Tc_Timecard_Header tch
                         JOIN #tmp_tch_id tmp ON tmp.timecard_header_id = tch.timecard_header_id
                  WHERE  tmp.is_sick_time_processed = 1
                         AND tch.is_deleted = 0
>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
      
<<<<<<< HEAD
            UPDATE Ps
            SET    is_sick_time_processed = 1
            FROM   #tmp_paysheet ps
                   JOIN #tmp_tch_id tch ON ps.invoice_group_id = tch.invoice_group_id
                                           AND tch.is_sick_time_processed = 1
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
=======
                  UPDATE hdata
                  SET    Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
                         JOIN #tmp_old_data hdt ON hdt.processeed_history_id = hdata.processeed_history_id
                         INNER JOIN #tmp_history_data tmp ON tmp.eor_employee_id = hdata.eor_employee_id
                  WHERE  hdata.is_deleted = 0
                         AND ((@P_Invoice_Group_Ids IS NULL
                               AND hdt.last_paid_date BETWEEN @P_Start_Date AND @P_End_Date)
                               OR (@P_Invoice_Group_Ids IS NOT NULL
                                   AND ISNULL(hdt.rownumber, 0) = 1))
>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
      
<<<<<<< HEAD
            SELECT DISTINCT
                   ps.eor_employee_id,
                   invg.client_id,
                   pdata.rule_id,
                   pdata.work_state,
                   pdata.city,
                   pdata.last_paid_date,
                   pdata.employee_accrual_id
            INTO   #tmp_processed_data
            FROM   #tmp_paysheet ps
            JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                    AND invg.is_deleted = 0
                                                    AND ps.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Header tch ON tch.eor_employee_id = ps.eor_employee_id
                                                     AND tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND tch.is_deleted = 0
                                                     AND tch.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
            JOIN   CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.eor_employee_id = ps.eor_employee_id
                                                                     AND pdata.client_id = invg.client_id
                                                                     AND pdata.work_state = tcg.work_state
                                                                     AND pdata.last_paid_date = ps.pay_date
      
            SELECT DISTINCT
                   hdata.processeed_history_id,
                   hdata.eor_employee_id,
                   hdata.client_id,
                   hdata.rule_id,
                   hdata.work_state,
                   hdata.city,
                   MAX(hdata.last_paid_date) AS last_paid_date,
                   ROW_NUMBER()
                     OVER(
                       PARTITION BY hdata.eor_employee_id, hdata.client_id, hdata.rule_id, hdata.work_state, hdata.city
                       ORDER BY processeed_history_id DESC) AS rowNumber
            INTO   #tmp_old_data
            FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
            JOIN   #tmp_processed_data pdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                AND hdata.last_paid_date <= pdata.last_paid_date
                                                AND pdata.client_id = hdata.client_id
                                                AND pdata.rule_id = hdata.rule_id
                                                AND pdata.work_state = hdata.work_state
                                                AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
            WHERE  hdata.is_deleted = 0
            GROUP  BY
              hdata.eor_employee_id,
              hdata.client_id,
              hdata.rule_id,
              hdata.work_state,
              hdata.city,
              hdata.processeed_history_id
      
            SET @V_Hist_Count = (SELECT COUNT(*)
                                 FROM   #tmp_old_data)
      
            SELECT *
            INTO   #tmp_history_data
            FROM   #tmp_old_data
            WHERE  ((1 = (CASE
                            WHEN @V_Hist_Count > 1
                                 AND rownumber = 2 THEN
                              1
                            ELSE
                              0
                          END)
                     AND @P_Invoice_Group_Ids IS NOT NULL)
                     OR (@P_Invoice_Group_Ids IS NULL
                         AND last_paid_date >= @P_Start_Date))
      
            IF NOT EXISTS (SELECT *
                           FROM   #tmp_history_data)
              BEGIN
                  UPDATE hdata
                  SET    hdata.Is_Deleted = 1
                  FROM   #tmp_processed_data tmpdata
                         JOIN CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.employee_accrual_id = tmpdata.employee_accrual_id
                                                                                AND pdata.is_deleted = 0
                         JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                                                        AND hdata.last_paid_date = pdata.last_paid_date
                                                                                        AND pdata.client_id = hdata.client_id
                                                                                        AND pdata.rule_id = hdata.rule_id
                                                                                        AND pdata.work_state = hdata.work_state
                                                                                        AND pdata.total_worked_hours = hdata.total_worked_hours
                                                                                        AND hdata.total_sick_time_availble = pdata.total_sick_time_availble
                                                                                        AND hdata.total_sick_time_taken = pdata.total_sick_time_taken
                                                                                        AND hdata.last_run_date = pdata.last_run_date
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                                                                                        --AND hdata.processed_week_number = pdata.processed_week_number
||||||| parent of ef6e8e9ed6... re #3711 Changes recommitted
                                                                                        --AND hdata.processed_week_number = pdata.processed_week_number
=======
>>>>>>> ef6e8e9ed6... re #3711 Changes recommitted
                                                                                        AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
||||||| parent of 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
                                                                                        AND hdata.processed_week_number = pdata.processed_week_number
                                                                                        AND isnull(pdata.city, '') = isnull(hdata.city, '')
=======
                                                                                        AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
>>>>>>> 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
||||||| parent of 351ab0a1f8... re #3711 Implemented Client Sick time Rule for Employee Count
                                                                                        AND hdata.processed_week_number = pdata.processed_week_number
                                                                                        AND isnull(pdata.city, '') = isnull(hdata.city, '')
=======
||||||| parent of 58f94ce045... re #3711 Changes recommitted
                                                                                        --AND hdata.processed_week_number = pdata.processed_week_number
=======
>>>>>>> 58f94ce045... re #3711 Changes recommitted
                                                                                        AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
>>>>>>> 351ab0a1f8... re #3711 Implemented Client Sick time Rule for Employee Count
                  WHERE  hdata.is_deleted = 0
              END
      
            UPDATE pdata
            SET    pdata.Total_Worked_Hours = ISNULL(hdata.total_worked_hours, 0),
                   pdata.Total_Sick_Time_Availble = ISNULL(hdata.total_sick_time_availble, 0),
                   pdata.Total_Sick_Time_Taken = ISNULL(hdata.total_sick_time_taken, 0),
                   pdata.Last_Worked_Date = hdata.last_worked_date,
                   pdata.Last_Paid_Date = hdata.last_paid_date,
                   pdata.Last_Run_Date = ISNULL(hdata.last_run_date, GETDATE()),
                   pdata.Num_Worked_Days = ISNULL(hdata.num_worked_days, 0),
                   pdata.Is_Eligible = ISNULL(hdata.is_eligible, 0),
                   pdata.prev_year_sick_time_available = ISNULL(hdata.prev_year_sick_time_available, 0),
                   pdata.partial_hours = ISNULL(hdata.partial_hours, 0),
                   is_deleted = (CASE
                                   WHEN hdata.processeed_history_id IS NULL THEN
                                     1
                                   ELSE
                                     0
                                 END)
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data pdata
                   JOIN #tmp_processed_data tpdata ON tpdata.employee_accrual_id = pdata.employee_accrual_id
                   LEFT JOIN #tmp_history_data thdata ON thdata.eor_employee_id = tpdata.eor_employee_id
                                                         AND thdata.rule_id = pdata.rule_id
                                                         AND thdata.client_id = tpdata.client_id
                                                         AND thdata.work_state = tpdata.work_state
                                                         AND thdata.city = tpdata.city
                   LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON hdata.processeed_history_id = thdata.processeed_history_id
                                                                                       AND hdata.is_deleted = 0
                                                                                       AND ((@P_Invoice_Group_Ids IS NULL
                                                                                             AND hdata.last_paid_date <= @P_Start_Date)
                                                                                             OR @P_Invoice_Group_Ids IS NOT NULL)
            WHERE  NOT EXISTS(SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1)
      
            SET @V_Row_Count = @@ROWCOUNT
      
            IF @V_Row_Count > 0
              BEGIN
                  UPDATE tch
                  SET    tch.Is_Sick_Time_Processed = 0
                  FROM   CapsPay.Tc_Timecard_Header tch
                         JOIN #tmp_tch_id tmp ON tmp.timecard_header_id = tch.timecard_header_id
                  WHERE  tmp.is_sick_time_processed = 1
                         AND tch.is_deleted = 0
      
                  UPDATE hdata
                  SET    Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
                         JOIN #tmp_old_data hdt ON hdt.processeed_history_id = hdata.processeed_history_id
                         INNER JOIN #tmp_history_data tmp ON tmp.eor_employee_id = hdata.eor_employee_id
                  WHERE  hdata.is_deleted = 0
                         AND ((@P_Invoice_Group_Ids IS NULL
                               AND hdt.last_paid_date BETWEEN @P_Start_Date AND @P_End_Date)
                               OR (@P_Invoice_Group_Ids IS NOT NULL
<<<<<<< HEAD
<<<<<<< HEAD
                                   AND ISNULL(hdt.rownumber, 0) = 1))
      
||||||| parent of 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
                                   AND isnull(hdt.rownumber, 0) = 1))
||||||| parent of 351ab0a1f8... re #3711 Implemented Client Sick time Rule for Employee Count
                                   AND isnull(hdt.rownumber, 0) = 1))
=======
                                   AND ISNULL(hdt.rownumber, 0) = 1))
>>>>>>> 351ab0a1f8... re #3711 Implemented Client Sick time Rule for Employee Count

=======
                                   AND ISNULL(hdt.rownumber, 0) = 1))

>>>>>>> 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
                  UPDATE wdata
                  SET    wdata.Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sdata
                         JOIN #tmp_processed_data pdata ON pdata.employee_accrual_id = sdata.employee_accrual_id
                         JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata ON sdata.eor_employee_id = wdata.eor_employee_id
                                                                                  AND sdata.last_paid_date = wdata.last_paid_date
                                                                                  --AND (sdata.last_paid_date = wdata.last_paid_date OR (sdata.last_paid_date IS NULL AND sdata.Is_Deleted = 1)) 
                                                                                  AND sdata.client_id = wdata.client_id
                                                                                  AND sdata.work_state = wdata.work_state
                                                                                  AND sdata.city = wdata.city
                                                                                  AND wdata.last_run_date = sdata.last_run_date
              END
        END*/
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
      
          SET @V_Hist_Count = (SELECT COUNT(*)
                               FROM   #tmp_old_data)
      
          SELECT *
          INTO   #tmp_history_data
          FROM   #tmp_old_data
          WHERE  ((1 = (CASE
                          WHEN @V_Hist_Count > 1
                               AND rownumber = 2 THEN
                            1
                          ELSE
                            0
                        END)
                   AND @P_Invoice_Group_Ids IS NOT NULL)
                   OR (@P_Invoice_Group_Ids IS NULL
                       AND last_paid_date >= @P_Start_Date))
      
          IF NOT EXISTS (SELECT *
                         FROM   #tmp_history_data)
            BEGIN
                UPDATE hdata
                SET    hdata.Is_Deleted = 1
                FROM   #tmp_processed_data tmpdata
                       JOIN CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.employee_accrual_id = tmpdata.employee_accrual_id
                                                                              AND pdata.is_deleted = 0
                       JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                                                      AND hdata.last_paid_date = pdata.last_paid_date
                                                                                      AND pdata.client_id = hdata.client_id
                                                                                      AND pdata.rule_id = hdata.rule_id
                                                                                      AND pdata.work_state = hdata.work_state
                                                                                      AND pdata.total_worked_hours = hdata.total_worked_hours
                                                                                      AND hdata.total_sick_time_availble = pdata.total_sick_time_availble
                                                                                      AND hdata.total_sick_time_taken = pdata.total_sick_time_taken
                                                                                      AND hdata.last_run_date = pdata.last_run_date
                                                                                      --AND hdata.processed_week_number = pdata.processed_week_number
                                                                                      AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
                WHERE  hdata.is_deleted = 0
            END
      
          UPDATE pdata
          SET    pdata.Total_Worked_Hours = isnull(hdata.total_worked_hours, 0),
                 pdata.Total_Sick_Time_Availble = isnull(hdata.total_sick_time_availble, 0),
                 pdata.Total_Sick_Time_Taken = isnull(hdata.total_sick_time_taken, 0),
                 pdata.Last_Worked_Date = hdata.last_worked_date,
                 pdata.Last_Paid_Date = hdata.last_paid_date,
                 pdata.Last_Run_Date = isnull(hdata.last_run_date, GETDATE()),
                 pdata.Num_Worked_Days = isnull(hdata.num_worked_days, 0),
                 pdata.Is_Eligible = isnull(hdata.is_eligible, 0),
                 pdata.prev_year_sick_time_available = isnull(hdata.prev_year_sick_time_available, 0),
                 pdata.partial_hours = isnull(hdata.partial_hours, 0),
                 is_deleted = (CASE
                                 WHEN hdata.processeed_history_id IS NULL THEN
                                   1
                                 ELSE
                                   0
                               END)
          FROM   CapsPay.Sick_Time_Accrual_Processed_Data pdata
                 JOIN #tmp_processed_data tpdata ON tpdata.employee_accrual_id = pdata.employee_accrual_id
                 LEFT JOIN #tmp_history_data thdata ON thdata.eor_employee_id = tpdata.eor_employee_id
                                                       AND thdata.rule_id = pdata.rule_id
                                                       AND thdata.client_id = tpdata.client_id
                                                       AND thdata.work_state = tpdata.work_state
                                                       AND thdata.city = tpdata.city
                 LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON hdata.processeed_history_id = thdata.processeed_history_id
                                                                                     AND hdata.is_deleted = 0
                                                                                     AND ((@P_Invoice_Group_Ids IS NULL
                                                                                           AND hdata.last_paid_date <= @P_Start_Date)
                                                                                           OR @P_Invoice_Group_Ids IS NOT NULL)
      WHERE NOT EXISTS(SELECT 1 FROM #tmpyear WHERE iteration=1 AND prev_data=1)
      
          SET @V_Row_Count = @@ROWCOUNT
      
          IF @V_Row_Count > 0
            BEGIN		  
      
                UPDATE tch
                SET    tch.Is_Sick_Time_Processed = 0
                FROM   CapsPay.Tc_Timecard_Header tch
                       JOIN #tmp_tch_id tmp ON tmp.timecard_header_id = tch.timecard_header_id
                WHERE  tmp.is_sick_time_processed = 1
                       AND tch.is_deleted = 0
      
                UPDATE hdata
                SET    Is_Deleted = 1
                FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
                       JOIN #tmp_old_data hdt ON hdt.processeed_history_id = hdata.processeed_history_id
                       INNER JOIN #tmp_history_data tmp ON tmp.eor_employee_id = hdata.eor_employee_id
                WHERE  hdata.is_deleted = 0
                       AND ((@P_Invoice_Group_Ids IS NULL
                             AND hdt.last_paid_date BETWEEN @P_Start_Date AND @P_End_Date)
                             OR (@P_Invoice_Group_Ids IS NOT NULL
                                 AND isnull(hdt.rownumber, 0) = 1))
      
                UPDATE wdata
                SET    wdata.Is_Deleted = 1
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data sdata
                       JOIN #tmp_processed_data pdata ON pdata.employee_accrual_id = sdata.employee_accrual_id
                       JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata ON sdata.eor_employee_id = wdata.eor_employee_id
                                                                                AND sdata.last_paid_date = wdata.last_paid_date
                                                                                --AND (sdata.last_paid_date = wdata.last_paid_date OR (sdata.last_paid_date IS NULL AND sdata.Is_Deleted = 1)) 
                                                                                AND sdata.client_id = wdata.client_id
                                                                                AND sdata.work_state = wdata.work_state
                                                                                AND sdata.city = wdata.city
                                                                                AND wdata.last_run_date = sdata.last_run_date
            END
      END
      */
=======
                  UPDATE wdata
                  SET    wdata.Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sdata
                         JOIN #tmp_processed_data pdata ON pdata.employee_accrual_id = sdata.employee_accrual_id
                         JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata ON sdata.eor_employee_id = wdata.eor_employee_id
                                                                                  AND sdata.last_paid_date = wdata.last_paid_date
                                                                                  --AND (sdata.last_paid_date = wdata.last_paid_date OR (sdata.last_paid_date IS NULL AND sdata.Is_Deleted = 1)) 
                                                                                  AND sdata.client_id = wdata.client_id
                                                                                  AND sdata.work_state = wdata.work_state
                                                                                  AND sdata.city = wdata.city
                                                                                  AND wdata.last_run_date = sdata.last_run_date
              END
        END*/
>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
||||||| parent of f219e39a9a... re #3714 Added Transaction 
      
          SET @V_Hist_Count = (SELECT COUNT(*)
                               FROM   #tmp_old_data)
      
          SELECT *
          INTO   #tmp_history_data
          FROM   #tmp_old_data
          WHERE  ((1 = (CASE
                          WHEN @V_Hist_Count > 1
                               AND rownumber = 2 THEN
                            1
                          ELSE
                            0
                        END)
                   AND @P_Invoice_Group_Ids IS NOT NULL)
                   OR (@P_Invoice_Group_Ids IS NULL
                       AND last_paid_date >= @P_Start_Date))
      
          IF NOT EXISTS (SELECT *
                         FROM   #tmp_history_data)
            BEGIN
                UPDATE hdata
                SET    hdata.Is_Deleted = 1
                FROM   #tmp_processed_data tmpdata
                       JOIN CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.employee_accrual_id = tmpdata.employee_accrual_id
                                                                              AND pdata.is_deleted = 0
                       JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                                                      AND hdata.last_paid_date = pdata.last_paid_date
                                                                                      AND pdata.client_id = hdata.client_id
                                                                                      AND pdata.rule_id = hdata.rule_id
                                                                                      AND pdata.work_state = hdata.work_state
                                                                                      AND pdata.total_worked_hours = hdata.total_worked_hours
                                                                                      AND hdata.total_sick_time_availble = pdata.total_sick_time_availble
                                                                                      AND hdata.total_sick_time_taken = pdata.total_sick_time_taken
                                                                                      AND hdata.last_run_date = pdata.last_run_date
                                                                                      --AND hdata.processed_week_number = pdata.processed_week_number
                                                                                      AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
                WHERE  hdata.is_deleted = 0
            END
      
          UPDATE pdata
          SET    pdata.Total_Worked_Hours = isnull(hdata.total_worked_hours, 0),
                 pdata.Total_Sick_Time_Availble = isnull(hdata.total_sick_time_availble, 0),
                 pdata.Total_Sick_Time_Taken = isnull(hdata.total_sick_time_taken, 0),
                 pdata.Last_Worked_Date = hdata.last_worked_date,
                 pdata.Last_Paid_Date = hdata.last_paid_date,
                 pdata.Last_Run_Date = isnull(hdata.last_run_date, GETDATE()),
                 pdata.Num_Worked_Days = isnull(hdata.num_worked_days, 0),
                 pdata.Is_Eligible = isnull(hdata.is_eligible, 0),
                 pdata.prev_year_sick_time_available = isnull(hdata.prev_year_sick_time_available, 0),
                 pdata.partial_hours = isnull(hdata.partial_hours, 0),
                 is_deleted = (CASE
                                 WHEN hdata.processeed_history_id IS NULL THEN
                                   1
                                 ELSE
                                   0
                               END)
          FROM   CapsPay.Sick_Time_Accrual_Processed_Data pdata
                 JOIN #tmp_processed_data tpdata ON tpdata.employee_accrual_id = pdata.employee_accrual_id
                 LEFT JOIN #tmp_history_data thdata ON thdata.eor_employee_id = tpdata.eor_employee_id
                                                       AND thdata.rule_id = pdata.rule_id
                                                       AND thdata.client_id = tpdata.client_id
                                                       AND thdata.work_state = tpdata.work_state
                                                       AND thdata.city = tpdata.city
                 LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON hdata.processeed_history_id = thdata.processeed_history_id
                                                                                     AND hdata.is_deleted = 0
                                                                                     AND ((@P_Invoice_Group_Ids IS NULL
                                                                                           AND hdata.last_paid_date <= @P_Start_Date)
                                                                                           OR @P_Invoice_Group_Ids IS NOT NULL)
      WHERE NOT EXISTS(SELECT 1 FROM #tmpyear WHERE iteration=1 AND prev_data=1)
      
          SET @V_Row_Count = @@ROWCOUNT
      
          IF @V_Row_Count > 0
            BEGIN		  
      
                UPDATE tch
                SET    tch.Is_Sick_Time_Processed = 0
                FROM   CapsPay.Tc_Timecard_Header tch
                       JOIN #tmp_tch_id tmp ON tmp.timecard_header_id = tch.timecard_header_id
                WHERE  tmp.is_sick_time_processed = 1
                       AND tch.is_deleted = 0
      
                UPDATE hdata
                SET    Is_Deleted = 1
                FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
                       JOIN #tmp_old_data hdt ON hdt.processeed_history_id = hdata.processeed_history_id
                       INNER JOIN #tmp_history_data tmp ON tmp.eor_employee_id = hdata.eor_employee_id
                WHERE  hdata.is_deleted = 0
                       AND ((@P_Invoice_Group_Ids IS NULL
                             AND hdt.last_paid_date BETWEEN @P_Start_Date AND @P_End_Date)
                             OR (@P_Invoice_Group_Ids IS NOT NULL
                                 AND isnull(hdt.rownumber, 0) = 1))
      
                UPDATE wdata
                SET    wdata.Is_Deleted = 1
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data sdata
                       JOIN #tmp_processed_data pdata ON pdata.employee_accrual_id = sdata.employee_accrual_id
                       JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata ON sdata.eor_employee_id = wdata.eor_employee_id
                                                                                AND sdata.last_paid_date = wdata.last_paid_date
                                                                                --AND (sdata.last_paid_date = wdata.last_paid_date OR (sdata.last_paid_date IS NULL AND sdata.Is_Deleted = 1)) 
                                                                                AND sdata.client_id = wdata.client_id
                                                                                AND sdata.work_state = wdata.work_state
                                                                                AND sdata.city = wdata.city
                                                                                AND wdata.last_run_date = sdata.last_run_date
            END
      END
      */
=======
                  UPDATE wdata
                  SET    wdata.Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sdata
                         JOIN #tmp_processed_data pdata ON pdata.employee_accrual_id = sdata.employee_accrual_id
                         JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata ON sdata.eor_employee_id = wdata.eor_employee_id
                                                                                  AND sdata.last_paid_date = wdata.last_paid_date
                                                                                  --AND (sdata.last_paid_date = wdata.last_paid_date OR (sdata.last_paid_date IS NULL AND sdata.Is_Deleted = 1)) 
                                                                                  AND sdata.client_id = wdata.client_id
                                                                                  AND sdata.work_state = wdata.work_state
                                                                                  AND sdata.city = wdata.city
                                                                                  AND wdata.last_run_date = sdata.last_run_date
              END
        END*/
>>>>>>> f219e39a9a... re #3714 Added Transaction 
      IF OBJECT_ID('tempdb..#zz_hourly_cards_list') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list;

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date))
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date))
>>>>>>> 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date))
>>>>>>> fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of e600a90018... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                        AND (tch.rate_units = 'H'
                              OR hso.description NOT LIKE '%EXEMPT%') THEN
                     tcg.g_hours
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date))
||||||| parent of ef6e8e9ed6... re #3711 Changes recommitted
                   WHEN tcg.work_start_date >= sickRule.effective_date
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)
>>>>>>> ef6e8e9ed6... re #3711 Changes recommitted
||||||| parent of 58f94ce045... re #3711 Changes recommitted
                   WHEN tcg.work_start_date >= sickRule.effective_date
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)
>>>>>>> 58f94ce045... re #3711 Changes recommitted
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date))
>>>>>>> 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date))
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date))
>>>>>>> fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of 6d1cc0819a... re #3714 Changes for Client Employee Sick time
                   WHEN tcg.work_start_date >= sickRule.effective_date
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)
>>>>>>> 6d1cc0819a... re #3714 Changes for Client Employee Sick time
||||||| parent of fbf17ea1e5... re #3714 Changes for Client Employee Sick time
                   WHEN tcg.work_start_date >= sickRule.effective_date
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)
>>>>>>> fbf17ea1e5... re #3714 Changes for Client Employee Sick time
||||||| parent of e600a90018... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date))
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                        AND (tch.rate_units = 'D'
                              OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND ((hso.description LIKE '%EXEMPT%'
                              AND hso.description NOT LIKE '%NON EXEMPT%')
                              OR sheet.eor_id = 3) THEN
                     tcg.g_hours * 8
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
>>>>>>> 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
>>>>>>> fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of e600a90018... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                     tcg.g_hours
                   ELSE
                     0
                 END AS worked_hours,
                 CASE
                   WHEN (tch.rate_units = 'H'
                          OR hso.description NOT LIKE '%EXEMPT%') THEN
                     tcg.g_hours
                   WHEN (tch.rate_units = 'D'
                          OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND ((hso.description LIKE '%EXEMPT%'
                              AND hso.description NOT LIKE '%NON EXEMPT%')
                              OR sheet.eor_id = 3) THEN
                     tcg.g_hours * 8
                   ELSE
                     tcg.g_hours
                 END AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 0 AS woe_worked_hours,
                 0 AS woe_total_worked_hours,
                 CASE
                   WHEN (tch.rate_units = 'D'
                          OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%'
                        AND hso.description NOT LIKE '%NON EXEMPT%' THEN
                     0
                   ELSE
                     1
                 END AS is_exempt
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
<<<<<<< HEAD
<<<<<<< HEAD
                                                            AND sickRule.is_deleted = 0
                                                            AND sickRule.is_active = 1
||||||| parent of e600a90018... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickRule.Is_Active=1
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickRule.Is_Active=1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                                                            AND sickRule.city = COALESCE(map.city, '')
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
<<<<<<< HEAD
                                                                AND csRle.client_id = cpl.client_id
                                                                AND csRle.is_active = 1
||||||| parent of ef6e8e9ed6... re #3711 Changes recommitted
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> ef6e8e9ed6... re #3711 Changes recommitted
||||||| parent of 58f94ce045... re #3711 Changes recommitted
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
<<<<<<< HEAD
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> 58f94ce045... re #3711 Changes recommitted
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
=======
                                                                AND csRle.client_id = cpl.client_id
                                                                AND csRle.is_active = 1
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
=======
                                                                AND csRle.client_id = cpl.client_id
                                                                AND csRle.is_active = 1
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 6d1cc0819a... re #3714 Changes for Client Employee Sick time
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> 6d1cc0819a... re #3714 Changes for Client Employee Sick time
||||||| parent of fbf17ea1e5... re #3714 Changes for Client Employee Sick time
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> fbf17ea1e5... re #3714 Changes for Client Employee Sick time
||||||| parent of e600a90018... re #3714 client sick time changes
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
      WHERE      pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
||||||| parent of ef6e8e9ed6... re #3711 Changes recommitted
                   WHEN tcg.work_start_date >= sickRule.effective_date THEN
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date) THEN
>>>>>>> ef6e8e9ed6... re #3711 Changes recommitted
||||||| parent of 58f94ce045... re #3711 Changes recommitted
                   WHEN tcg.work_start_date >= sickRule.effective_date THEN
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date) THEN
>>>>>>> 58f94ce045... re #3711 Changes recommitted
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
>>>>>>> 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date)) THEN
=======
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
>>>>>>> fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of 6d1cc0819a... re #3714 Changes for Client Employee Sick time
                   WHEN tcg.work_start_date >= sickRule.effective_date THEN
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date) THEN
>>>>>>> 6d1cc0819a... re #3714 Changes for Client Employee Sick time
||||||| parent of fbf17ea1e5... re #3714 Changes for Client Employee Sick time
                   WHEN tcg.work_start_date >= sickRule.effective_date THEN
=======
                   WHEN tcg.work_start_date >= ISNULL(csRle.effective_date, sickRule.effective_date) THEN
>>>>>>> fbf17ea1e5... re #3714 Changes for Client Employee Sick time
||||||| parent of e600a90018... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
=======
                   WHEN (tcg.work_start_date >= ISNULL(csRle.effective_date,sickRule.effective_date)) THEN
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                     COALESCE(tcg.sick_time_hours, 0)
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 0 AS woe_worked_hours,
                 0 AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     0
                   ELSE
                     1
                 END AS is_exempt
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
<<<<<<< HEAD
<<<<<<< HEAD
                                                            AND sickRule.is_deleted = 0
                                                            AND sickrule.is_active = 1
||||||| parent of e600a90018... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                                                            AND sickRule.city = COALESCE(map.city, '')
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id
                                                                AND csRle.is_active = 1
||||||| parent of ef6e8e9ed6... re #3711 Changes recommitted
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
<<<<<<< HEAD
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> ef6e8e9ed6... re #3711 Changes recommitted
||||||| parent of 58f94ce045... re #3711 Changes recommitted
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
<<<<<<< HEAD
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> 58f94ce045... re #3711 Changes recommitted
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
=======
                                                                AND csRle.client_id = cpl.client_id
                                                                AND csRle.is_active = 1
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
=======
                                                                AND csRle.client_id = cpl.client_id
                                                                AND csRle.is_active = 1
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 6d1cc0819a... re #3714 Changes for Client Employee Sick time
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> 6d1cc0819a... re #3714 Changes for Client Employee Sick time
||||||| parent of fbf17ea1e5... re #3714 Changes for Client Employee Sick time
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id
>>>>>>> fbf17ea1e5... re #3714 Changes for Client Employee Sick time
||||||| parent of e600a90018... re #3714 client sick time changes
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id AND csRle.Is_Active = 1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3)
                        AND (tcg.work_start_date >= sickRule.effective_date) THEN
                     (CASE
                        WHEN DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date) > 0
                             AND tcg.g_hours = 1 THEN
                          tcg.g_hours * 8 * (DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                             + 1)
                        WHEN tcg.g_hours <= 1 THEN
                          tcg.g_hours * 8
                        ELSE
                          tcg.g_hours
                      END)
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     (CASE
                        WHEN DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date) > 0
                             AND tcg.g_hours = 1 THEN
                          tcg.g_hours * 8 * (DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                             + 1)
                        WHEN tcg.g_hours <= 1 THEN
                          tcg.g_hours * 8
                        ELSE
                          tcg.g_hours
                      END)
                   ELSE
                     tcg.g_hours
                 END AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
<<<<<<< HEAD
<<<<<<< HEAD
                 0 AS is_worked_hours,
                 CASE
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt
||||||| parent of 9d2fa9192d... re #3711 Changes for Total sick time taken (Prod Hot fix)
                 0 AS is_worked_hours
=======
                 0 AS is_worked_hours,
                 CASE
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt
>>>>>>> 9d2fa9192d... re #3711 Changes for Total sick time taken (Prod Hot fix)
||||||| parent of 75679b9a7f... re #3711 Changes for Total sick time taken (Prod Hot fix)
                 0 AS is_worked_hours
=======
                 0 AS is_worked_hours,
                 CASE
                   WHEN ((csRle.effective_date IS NOT NULL
                          AND tcg.work_start_date >= csRle.effective_date)
                          OR (tcg.work_start_date >= sickRule.effective_date)) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt
>>>>>>> 75679b9a7f... re #3711 Changes for Total sick time taken (Prod Hot fix)
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
<<<<<<< HEAD
<<<<<<< HEAD
                                                            AND sickRule.is_deleted = 0
                                                            AND sickrule.is_active = 1
||||||| parent of e600a90018... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                                                            AND sickRule.city = COALESCE(map.city, '')
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRle ON csRle.sick_time_rule_id = sickRule.rule_id
                                                                AND csRle.is_deleted = 0
                                                                AND csRle.client_id = cpl.client_id
                                                                AND csRle.is_active = 1
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0);

      /*Below Update statement is to fix for exempt employees if pay units more than one on the same day*/
      UPDATE T
      SET    t.worked_hours = T.woe_worked_hours,
             t.total_worked_hours = T.woe_total_worked_hours
      FROM   #zz_hourly_cards_list t
             JOIN (SELECT eor_employee_id,
                          work_start_date
                   FROM   #zz_hourly_cards_list
                   WHERE  is_worked_hours = 0
                          AND is_exempt = 1
                   GROUP  BY
                    eor_employee_id,
                    work_start_date
                   HAVING
                    COUNT(*) > 1) AS a ON a.eor_employee_id = t.eor_employee_id
                                          AND a.work_start_date = t.work_start_date
      WHERE  T.is_worked_hours = 0
             AND T.is_exempt = 1
             AND T.woe_worked_hours != T.worked_hours

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
<<<<<<< HEAD
        DROP TABLE #tmp_final_data;

<<<<<<< HEAD
<<<<<<< HEAD
      SELECT    timecard_header_id,
                batch_id,
                t.client_id,
                project_id,
                union_local_id,
                eor_employee_id,
                work_start_date,
                work_end_date,
                ISNULL(LAG(work_end_date)
                         OVER (
                           PARTITION BY eor_employee_id
                           ORDER BY work_end_date ), work_start_date) AS prev_work_end_date,
                DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                       OVER (
                                         PARTITION BY eor_employee_id
                                         ORDER BY work_end_date ), work_start_date), work_start_date) AS daysgap,
                ROW_NUMBER()
                  OVER (
                    PARTITION BY eor_employee_id
                    ORDER BY work_end_date ) AS rownum,
                schedule_occupation_id,
                pay_type_code,
                actual_work_hours,
                worked_hours,
                total_worked_hours,
                location_id,
                t.city,
                t.zip,
                t.work_state,
                pay_date,
                timecard_type_id,
                t.is_worked_hours,
                ISNULL(csrle.rehired_days, sa.rehired_days) AS rehired_days,
                ISNULL(csrle.is_carry_on_rehire, sa.is_carry_on_rehire) AS is_carry_on_rehire,
                0 AS is_delete
      INTO      #tmp_final_data
      FROM      #zz_hourly_cards_list t
      JOIN      CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                     AND sa.city = t.city
                                                     AND sa.is_active = 1
                                                     AND sa.is_deleted = 0
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sa.rule_id
                                                               AND csrle.client_id = t.client_id
                                                               AND csrle.is_deleted = 0
                                                               AND csrle.is_active = 1;
||||||| parent of 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
        DROP TABLE #tmp_final_data

      SELECT timecard_header_id,
             batch_id,
             client_id,
             project_id,
             union_local_id,
             eor_employee_id,
             work_start_date,
             work_end_date,
             ISNULL(LAG(work_end_date)
                      OVER(
                        PARTITION BY eor_employee_id
                        ORDER BY work_end_date), work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                    OVER(
                                      PARTITION BY eor_employee_id
                                      ORDER BY work_end_date), work_start_date), work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER(
                 PARTITION BY eor_employee_id
                 ORDER BY work_end_date) AS rownum,
             schedule_occupation_id,
             pay_type_code,
             actual_work_hours,
             worked_hours,
             total_worked_hours,
             location_id,
             t.city,
             t.zip,
             work_state,
             pay_date,
             timecard_type_id,
             is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                  AND sa.city = t.city
=======
        DROP TABLE #tmp_final_data

      SELECT timecard_header_id,
             batch_id,
             client_id,
             project_id,
             union_local_id,
             eor_employee_id,
             work_start_date,
             work_end_date,
             ISNULL(LAG(work_end_date)
                      OVER(
                        PARTITION BY eor_employee_id
                        ORDER BY work_end_date), work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                    OVER(
                                      PARTITION BY eor_employee_id
                                      ORDER BY work_end_date), work_start_date), work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER(
                 PARTITION BY eor_employee_id
                 ORDER BY work_end_date) AS rownum,
             schedule_occupation_id,
             pay_type_code,
             actual_work_hours,
             worked_hours,
             total_worked_hours,
             location_id,
             t.city,
             t.zip,
             work_state,
             pay_date,
             timecard_type_id,
             is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                  AND sa.city = t.city
>>>>>>> 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
      SELECT timecard_header_id,
             batch_id,
             client_id,
             project_id,
             union_local_id,
             eor_employee_id,
             work_start_date,
             work_end_date,
             ISNULL(LAG(work_end_date)
                      OVER (
                        PARTITION BY eor_employee_id
                        ORDER BY work_end_date ), work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                    OVER (
                                      PARTITION BY eor_employee_id
                                      ORDER BY work_end_date ), work_start_date), work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY eor_employee_id
                 ORDER BY work_end_date ) AS rownum,
             schedule_occupation_id,
             pay_type_code,
             actual_work_hours,
             worked_hours,
             total_worked_hours,
             location_id,
             t.city,
             t.zip,
             work_state,
             pay_date,
             timecard_type_id,
             is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
<<<<<<< HEAD
                                                  AND sa.city = t.city AND sa.Is_Active=1
                                                  AND sa.is_deleted = 0;
=======
      SELECT    timecard_header_id,
                batch_id,
                t.client_id,
                project_id,
                union_local_id,
                eor_employee_id,
                work_start_date,
                work_end_date,
                ISNULL(LAG(work_end_date)
                         OVER (
                           PARTITION BY eor_employee_id
                           ORDER BY work_end_date ), work_start_date) AS prev_work_end_date,
                DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                       OVER (
                                         PARTITION BY eor_employee_id
                                         ORDER BY work_end_date ), work_start_date), work_start_date) AS daysgap,
                ROW_NUMBER()
                  OVER (
                    PARTITION BY eor_employee_id
                    ORDER BY work_end_date ) AS rownum,
                schedule_occupation_id,
                pay_type_code,
                actual_work_hours,
                worked_hours,
                total_worked_hours,
                location_id,
                t.city,
                t.zip,
                t.work_state,
                pay_date,
                timecard_type_id,
                t.is_worked_hours,
                ISNULL(csrle.rehired_days, sa.rehired_days) AS rehired_days,
                ISNULL(csrle.is_carry_on_rehire, sa.is_carry_on_rehire) AS is_carry_on_rehire,
                0 AS is_delete
      INTO      #tmp_final_data
      FROM      #zz_hourly_cards_list t
      JOIN      CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                     AND sa.city = t.city
                                                     AND sa.is_active = 1
                                                     AND sa.is_deleted = 0
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sa.rule_id
                                                               AND csrle.client_id = t.client_id
                                                               AND csrle.is_deleted = 0
                                                               AND csrle.is_active = 1;
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
      SELECT timecard_header_id,
             batch_id,
             client_id,
             project_id,
             union_local_id,
             eor_employee_id,
             work_start_date,
             work_end_date,
             ISNULL(LAG(work_end_date)
                      OVER (
                        PARTITION BY eor_employee_id
                        ORDER BY work_end_date ), work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                    OVER (
                                      PARTITION BY eor_employee_id
                                      ORDER BY work_end_date ), work_start_date), work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY eor_employee_id
                 ORDER BY work_end_date ) AS rownum,
             schedule_occupation_id,
             pay_type_code,
             actual_work_hours,
             worked_hours,
             total_worked_hours,
             location_id,
             t.city,
             t.zip,
             work_state,
             pay_date,
             timecard_type_id,
             is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                  AND sa.city = t.city AND sa.Is_Active=1
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                                                  AND sa.city = t.city
=======
                                                  AND sa.city = t.city AND sa.Is_Active=1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                                                  AND sa.is_deleted = 0;
=======
      SELECT    timecard_header_id,
                batch_id,
                t.client_id,
                project_id,
                union_local_id,
                eor_employee_id,
                work_start_date,
                work_end_date,
                ISNULL(LAG(work_end_date)
                         OVER (
                           PARTITION BY eor_employee_id
                           ORDER BY work_end_date ), work_start_date) AS prev_work_end_date,
                DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                       OVER (
                                         PARTITION BY eor_employee_id
                                         ORDER BY work_end_date ), work_start_date), work_start_date) AS daysgap,
                ROW_NUMBER()
                  OVER (
                    PARTITION BY eor_employee_id
                    ORDER BY work_end_date ) AS rownum,
                schedule_occupation_id,
                pay_type_code,
                actual_work_hours,
                worked_hours,
                total_worked_hours,
                location_id,
                t.city,
                t.zip,
                t.work_state,
                pay_date,
                timecard_type_id,
                t.is_worked_hours,
                ISNULL(csrle.rehired_days, sa.rehired_days) AS rehired_days,
                ISNULL(csrle.is_carry_on_rehire, sa.is_carry_on_rehire) AS is_carry_on_rehire,
                0 AS is_delete
      INTO      #tmp_final_data
      FROM      #zz_hourly_cards_list t
      JOIN      CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                     AND sa.city = t.city
                                                     AND sa.is_active = 1
                                                     AND sa.is_deleted = 0
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sa.rule_id
                                                               AND csrle.client_id = t.client_id
                                                               AND csrle.is_deleted = 0
                                                               AND csrle.is_active = 1;
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.eor_employee_id = t.eor_employee_id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 MIN(t1.work_start_date) AS work_start_date,
                 MAX(t1.work_end_date) AS work_end_date,
                 SUM(CASE
                       WHEN t1.is_worked_hours = 1 THEN
                         t1.total_worked_hours
                       ELSE
                         0
                     END) AS total_worked_hours,
                 SUM(CASE
                       WHEN t1.is_worked_hours = 1 THEN
                         t1.worked_hours
                       ELSE
                         0
                     END) AS worked_hours,
                 SUM(CASE
                       WHEN t1.is_worked_hours = 0 THEN
                         t1.worked_hours
                       ELSE
                         0
                     END) AS sick_time_applied_hours,
                 t1.work_state,
                 t1.city,
                 MAX(t1.pay_date) AS pay_date
      INTO       #zz_hourly_cards_list_final
      FROM       #tmp_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                                      AND t1.work_state = t2.state
                                                      AND t2.is_deleted = 0
                                                      AND t2.is_active = 1
      WHERE      t1.is_delete = 0
      GROUP      BY
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
        t1.city;

      IF EXISTS(SELECT 1
                FROM   #tmp_final_data tcf
                JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                     AND tcha.is_deleted = 0
                WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                         AND tcf.work_state = t2.state
                                                                         AND t2.is_deleted = 0
                                                                         AND t2.is_active = 1
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '')
        END

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;

      SELECT     ig.client_id AS client_id,
                 sheet.eor_employee_id AS eor_employee_id,
                 tch.batch_id,
                 tch.timecard_header_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 CASE
                   WHEN MAX(ISNULL(tcha.timecard_header_adjustment_id, 0)) != 0 THEN
                     (DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                      + 1) * -1
                   ELSE
                     DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                     + 1
                 END AS numberOfWorkDays,
                 zip.city AS city
      INTO       #employee_work_days
      FROM       CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
      INNER JOIN #tmp_paysheet ps ON ps.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN #zz_hourly_cards_list_final t1 ON t1.eor_employee_id = sheet.eor_employee_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN (SELECT DISTINCT
                         client_id,
                         work_state
                  FROM   #zz_hourly_cards_list_final) tf1 ON tf1.client_id = ig.client_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
                                                               AND tcha.is_negative_adjustment = 1
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.work_start_date >= t1.work_start_date
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
<<<<<<< HEAD
<<<<<<< HEAD
                                                            AND sickRule.is_deleted = 0
                                                            AND sickrule.is_active = 1
||||||| parent of e600a90018... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
>>>>>>> e600a90018... re #3714 client sick time changes
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                                                            AND sickRule.is_deleted = 0
=======
                                                            AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.state = loc.state
                                                                AND (loc.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                      OR ISNULL(zip.city, '') = '')
      WHERE      sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcg.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND sheet.pay_date >= '2014-01-01'
                 AND tcg.work_start_date >= '2014-01-01'
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
      GROUP      BY
        ig.client_id,
        sheet.eor_employee_id,
        tch.batch_id,
        tch.timecard_header_id,
        tcg.work_start_date,
        tcg.work_end_date,
        tcg.work_state,
        zip.city;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city

      SELECT     DISTINCT
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 ISNULL(prev.work_start_date, t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
<<<<<<< HEAD
<<<<<<< HEAD
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
=======
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
<<<<<<< HEAD
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
      LEFT JOIN  (SELECT MIN(wdata.first_worked_date) AS work_start_date,
                         wdata.eor_employee_id,
                         wdata.client_id,
                         wdata.work_state,
                         wdata.city
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                  JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                              AND wdata.client_id = fdata.client_id
                                                              AND wdata.work_state = fdata.work_state
                                                              AND wdata.city = fdata.city
                                                              AND wdata.is_deleted = 0
                  GROUP  BY
                   wdata.eor_employee_id,
                   wdata.client_id,
                   wdata.work_state,
                   wdata.city) AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                          AND prev.client_id = t1.client_id
                                          AND prev.work_state = t1.work_state
                                          AND prev.city = t1.city
=======
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
<<<<<<< HEAD
      LEFT JOIN  (SELECT MIN(wdata.first_worked_date) AS work_start_date,
                         wdata.eor_employee_id,
                         wdata.client_id,
                         wdata.work_state,
                         wdata.city
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                  JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                              AND wdata.client_id = fdata.client_id
                                                              AND wdata.work_state = fdata.work_state
                                                              AND wdata.city = fdata.city
                                                              AND wdata.is_deleted = 0
                  GROUP  BY
                   wdata.eor_employee_id,
                   wdata.client_id,
                   wdata.work_state,
                   wdata.city) AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                          AND prev.client_id = t1.client_id
                                          AND prev.work_state = t1.work_state
                                          AND prev.city = t1.city
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 26b04df8c7... re 3711 Changes Moving From Stage 
      LEFT JOIN  (SELECT MIN(wdata.first_worked_date) AS work_start_date,
                         wdata.eor_employee_id,
                         wdata.client_id,
                         wdata.work_state,
                         wdata.city
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                  JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                              AND wdata.client_id = fdata.client_id
                                                              AND wdata.work_state = fdata.work_state
                                                              AND wdata.city = fdata.city
                                                              AND wdata.is_deleted = 0
                  GROUP  BY
                   wdata.eor_employee_id,
                   wdata.client_id,
                   wdata.work_state,
                   wdata.city) AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                          AND prev.client_id = t1.client_id
                                          AND prev.work_state = t1.work_state
                                          AND prev.city = t1.city
=======
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
>>>>>>> 26b04df8c7... re 3711 Changes Moving From Stage 
||||||| parent of 4b7acbd1f0... re 3711 Changes Moving From Stage 
      LEFT JOIN  (SELECT MIN(wdata.first_worked_date) AS work_start_date,
                         wdata.eor_employee_id,
                         wdata.client_id,
                         wdata.work_state,
                         wdata.city
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                  JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                              AND wdata.client_id = fdata.client_id
                                                              AND wdata.work_state = fdata.work_state
                                                              AND wdata.city = fdata.city
                                                              AND wdata.is_deleted = 0
                  GROUP  BY
                   wdata.eor_employee_id,
                   wdata.client_id,
                   wdata.work_state,
                   wdata.city) AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                          AND prev.client_id = t1.client_id
                                          AND prev.work_state = t1.work_state
                                          AND prev.city = t1.city
=======
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
>>>>>>> 4b7acbd1f0... re 3711 Changes Moving From Stage 
      LEFT JOIN  (SELECT client_id,
                         eor_employee_id,
                         SUM(numberofworkdays) AS numberOfWorkDays,
                         work_state,
                         city
                  FROM   #employee_work_days
                  GROUP  BY
                   client_id,
                   eor_employee_id,
                   work_state,
                   city) t3 ON t3.client_id = t1.client_id
                               AND t3.eor_employee_id = t1.eor_employee_id
                               AND t1.work_state = t3.work_state
                               AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
      WHERE      ee.is_deleted = 0;

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
													   AND sr.is_deleted = 0 AND sr.Is_Active=1
=======
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
													   AND sr.is_deleted = 0 AND sr.Is_Active=1
=======
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 461af6e6a9... re #3714 client sick time changes
=======
													   AND sr.is_deleted = 0 AND sr.Is_Active=1
>>>>>>> 461af6e6a9... re #3714 client sick time changes
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                                                AND sr.is_deleted = 0
      WHERE  sr.is_carry_on_rehire = 1
             AND rg.dg > sr.rehired_days
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                                                
=======
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                                                
=======
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 

||||||| parent of 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                                                AND sr.is_deleted = 0
=======
                                                
>>>>>>> 461af6e6a9... re #3714 client sick time changes

      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours)
=======
||||||| parent of 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id

=======
>>>>>>> 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours)
>>>>>>> 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours)
=======
      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
													   AND sr.is_deleted = 0 AND sr.Is_Active=1
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
<<<<<<< HEAD
                                                AND sr.is_deleted = 0
      WHERE  sr.is_carry_on_rehire = 1
             AND rg.dg > sr.rehired_days
||||||| parent of e600a90018... re #3714 client sick time changes
                                                AND sr.is_deleted = 0
=======
                                                
>>>>>>> e600a90018... re #3714 client sick time changes

>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours)
=======
      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
                                                AND sr.is_deleted = 0
      WHERE  sr.is_carry_on_rehire = 1
             AND rg.dg > sr.rehired_days

>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = t1.work_state
                                                            AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                                  OR ISNULL(sickRule.city, '') = '')
                                                            AND sickRule.is_active = 1
<<<<<<< HEAD
                                                            AND sickRule.is_deleted = 0;
<<<<<<< HEAD
<<<<<<< HEAD

      UPDATE Sw
      SET    sw.first_worked_date = prev.work_start_date
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #tmp_prev_work_start_date prev ON prev.client_id = sw.client_id
                                                    AND prev.eor_employee_id = sw.eor_employee_id
                                                    AND prev.work_state = sw.work_state
                                                    AND prev.city = sw.city
      WHERE  Sw.work_state = 'CA'
             AND Sw.first_worked_date != prev.work_start_date
             AND Sw.city = ''
||||||| parent of 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count
                                                            AND sickRule.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule clsRule ON clsRule.sick_time_rule_id = sickRule.rule_id
                                                                  AND clsRule.client_id = t1.client_id
                                                                  AND clsRule.is_active = 1
                                                                  AND clsRule.is_deleted = 0
  /*
  #3711 -- We do not require the following fields to affect sick time calculation: Min Weekly Work Hours, Min Employee Count, Max Employee Count.  
  If we require functionality in the future, we will create a separate ticket. Thanks!
  
  WHERE      (t1.number_of_employees <= COALESCE(clsRule.max_employee_count, sickRule.max_employee_count, 0)
        OR COALESCE(clsRule.max_employee_count, sickRule.max_employee_count, 0) = 0)
      AND (t1.number_of_employees >= COALESCE(clsRule.min_employees_count, sickRule.min_employees_count, 0)
            OR COALESCE(clsRule.min_employees_count, sickRule.min_employees_count, 0) = 0)
    */
  END;
=======
                                                            AND sickRule.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule clsRule ON clsRule.sick_time_rule_id = sickRule.rule_id
                                                                  AND clsRule.client_id = t1.client_id
                                                                  AND clsRule.is_active = 1
                                                                  AND clsRule.is_deleted = 0
  /*
  #3711 -- We do not require the following fields to affect sick time calculation: Min Weekly Work Hours, Min Employee Count, Max Employee Count.  
  If we require functionality in the future, we will create a separate ticket. Thanks!
  
  WHERE      (t1.number_of_employees <= COALESCE(clsRule.max_employee_count, sickRule.max_employee_count, 0)
        OR COALESCE(clsRule.max_employee_count, sickRule.max_employee_count, 0) = 0)
      AND (t1.number_of_employees >= COALESCE(clsRule.min_employees_count, sickRule.min_employees_count, 0)
            OR COALESCE(clsRule.min_employees_count, sickRule.min_employees_count, 0) = 0)
    */
  END;
>>>>>>> 2159ba0249... re #3711 Implemented Client Sick time Rule for Employee Count

      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours)
      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             worked_hours,
             sick_time_applied_hours,
             work_end_date,
             eor_hire_date,
             rehire_date,
             pay_date,
             number_of_employees,
             numberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
=======

      UPDATE Sw
      SET    sw.first_worked_date = prev.work_start_date
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #tmp_prev_work_start_date prev ON prev.client_id = sw.client_id
                                                    AND prev.eor_employee_id = sw.eor_employee_id
                                                    AND prev.work_state = sw.work_state
                                                    AND prev.city = sw.city
      WHERE  Sw.work_state = 'CA'
             AND Sw.first_worked_date != prev.work_start_date
             AND Sw.city = ''

      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours)
      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             worked_hours,
             sick_time_applied_hours,
             work_end_date,
             eor_hire_date,
             rehire_date,
             pay_date,
             number_of_employees,
             numberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
=======

      UPDATE Sw
      SET    sw.first_worked_date = prev.work_start_date
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #tmp_prev_work_start_date prev ON prev.client_id = sw.client_id
                                                    AND prev.eor_employee_id = sw.eor_employee_id
                                                    AND prev.work_state = sw.work_state
                                                    AND prev.city = sw.city
      WHERE  Sw.work_state = 'CA'
             AND Sw.first_worked_date != prev.work_start_date
             AND Sw.city = ''

      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours)
      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             worked_hours,
             sick_time_applied_hours,
             work_end_date,
             eor_hire_date,
             rehire_date,
             pay_date,
             number_of_employees,
             numberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
  END; 
