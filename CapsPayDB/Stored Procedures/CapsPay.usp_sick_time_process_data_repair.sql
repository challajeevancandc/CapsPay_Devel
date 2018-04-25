SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_process_data_repair] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                               @P_Rerun_Start_Date  VARCHAR(100),
                                                               @P_Rerun_End_Date    VARCHAR(100),
                                                               @P_SSN               VARCHAR(MAX),
                                                               @P_Client_Id         VARCHAR(1000),
                                                               @P_Is_Delete_Data    BIT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

<<<<<<< HEAD
<<<<<<< HEAD
  BEGIN
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE() -- Run_On - datetime
      );

      SET @P_SSN = '''' + REPLACE(@P_SSN, ',', ''',''') + '''';

      DECLARE @Sql NVARCHAR(MAX);

      IF OBJECT_ID('tempdb..#emp') IS NOT NULL
        DROP TABLE #emp;

      CREATE TABLE #emp
        (
           eor_employee_id BIGINT PRIMARY KEY
        );

		IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
			BEGIN
				INSERT INTO #emp
							SELECT DISTINCT eor_employee_id
							FROM   #tmp_impacted_employee_list;
							
							SET @P_SSN='Data Exist'
			END;
		ELSE
			BEGIN
				SET @Sql = 'INSERT INTO #emp SELECT distinct emp.Eor_Employee_Id
		FROM CapsPay.Eo_Eor_Employee emp
		JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		WHERE empm.SSN IN (' + @P_SSN + ')';
			END;


      EXEC sys.sp_executesql
        @Sql;

      CREATE TABLE #tmp_client_id
        (
           client_id BIGINT PRIMARY KEY
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sys.sp_executesql
        @Sql;

      IF (@P_Client_Id IS NOT NULL AND @P_SSN IS NULL)
        BEGIN
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            UPDATE tch
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
    BEGIN
        --Audit
        INSERT INTO CapsPay.Sick_Time_Audit (   invoice_groups ,
                                                rerun_start_date ,
                                                rerun_end_date ,
                                                run_on
                                            )
        VALUES (   @P_Invoice_Group_Ids , -- Invoice_Groups - nvarchar(max)
                   @P_Rerun_Start_Date ,  -- Rerun_Start_Date - nvarchar(100)
                   @P_Rerun_End_Date ,    -- Rerun_End_Date - nvarchar(100)
                   GETDATE()              -- Run_On - datetime
               );

||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
    BEGIN
        --Audit
        INSERT INTO CapsPay.Sick_Time_Audit (   invoice_groups ,
                                                rerun_start_date ,
                                                rerun_end_date ,
                                                run_on
                                            )
        VALUES (   @P_Invoice_Group_Ids , -- Invoice_Groups - nvarchar(max)
                   @P_Rerun_Start_Date ,  -- Rerun_Start_Date - nvarchar(100)
                   @P_Rerun_End_Date ,    -- Rerun_End_Date - nvarchar(100)
                   GETDATE()              -- Run_On - datetime
               );

=======
  BEGIN
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE() -- Run_On - datetime
      );

      SET @P_SSN = '''' + REPLACE(@P_SSN, ',', ''',''') + '''';

      DECLARE @Sql NVARCHAR(MAX);

      IF OBJECT_ID('tempdb..#emp') IS NOT NULL
        DROP TABLE #emp;

      CREATE TABLE #emp
        (
           eor_employee_id BIGINT
        );

      SET @Sql = 'INSERT INTO #emp SELECT emp.Eor_Employee_Id
FROM CapsPay.Eo_Eor_Employee emp
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
WHERE empm.SSN IN (' + @P_SSN + ')';

      EXEC sys.sp_executesql
        @Sql;

      CREATE TABLE #tmp_client_id
        (
           client_id BIGINT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sys.sp_executesql
        @Sql;

      IF (@P_Client_Id IS NOT NULL)
        BEGIN
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes

<<<<<<< HEAD

        BEGIN TRY
            IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
                DROP TABLE #tmp_emp_weekly_work_details;

            IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
                DROP TABLE #tmp_tch_id;

            IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
                DROP TABLE #tmp_paysheet;

            IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
                DROP TABLE #tmpyear;

            IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
                DROP TABLE #tmp_int_data;

            IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
                DROP TABLE #tmp_sick_data;

            IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
                DROP TABLE #tmp_invg_id;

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

            DECLARE @P_Start_Date DATETIME;
            DECLARE @P_End_Date DATETIME;
            DECLARE @P_Last_Run_Date DATETIME;
            DECLARE @V_Prev_Data BIT;
            DECLARE @V_Cur_Data BIT;

          SET @P_SSN=IIF((@P_SSN = ''
                           OR @P_SSN = ' '), NULL, @P_SSN);

            SET @P_Last_Run_Date = (   SELECT MAX(Last_Run_Date)
                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                                       WHERE  is_deleted = 0
                                   );

            IF @P_Rerun_Start_Date IS NOT NULL
               AND @P_Rerun_Start_Date != '0'
               AND @P_Rerun_Start_Date != ''
                SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

            IF @P_Rerun_End_Date IS NOT NULL
               AND @P_Rerun_End_Date != '0'
               AND @P_Rerun_End_Date != ''
                SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

				/*below if condition is for rerunning invoice groups and date range, required*/
            --IF (@P_Invoice_Group_Ids IS NULL
            --    AND @P_Start_Date IS NOT NULL
            --    AND @P_End_Date IS NULL)
            --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
            --  RETURN

            CREATE TABLE #tmp_invg_id
                (
                    invoice_group_id BIGINT
                );

            SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                       + REPLACE(
                                    @P_Invoice_Group_Ids ,
                                    ',' ,
                                    ' UNION ALL Select '
                                );

            EXEC sys.sp_executesql @Sql;

            CREATE TABLE #tmp_tch_id
                (
                    timecard_header_id BIGINT ,
                    invoice_group_id BIGINT ,
                    is_sick_time_processed BIT
                );

            DECLARE @V_Day_Number INT = 0;

            SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

            CREATE TABLE #tmp_paysheet
                (
                    pay_sheet_id BIGINT ,
                    eor_employee_id BIGINT ,
                    pay_date DATE ,
                    invoice_group_id BIGINT ,
                    Client_Id BIGINT ,
                    eor_id TINYINT ,
                    is_sick_time_processed BIT
                );



            INSERT INTO #tmp_paysheet
                        SELECT DISTINCT ps.Pay_Sheet_Id ,
                               ps.Eor_Employee_Id ,
                               ps.Pay_Date ,
                               ps.Invoice_Group_Id ,
                               invg.Client_Id ,
                               invg.Eor_Id ,
                               0 AS is_sick_time_processed
                        FROM   CapsPay.Ps_Pay_Sheet ps
                               INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                           AND invg.Is_Deleted = 0
                        WHERE  (   @P_Invoice_Group_Ids IS NULL
                                   AND (   (   @P_Start_Date IS NULL
                                               AND ( ps.Pay_Date
                               BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(
                                                                                         GETDATE() ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                   )
                                           )
                                           OR (   @P_Start_Date IS NOT NULL
                                                  AND ( ps.Pay_Date
                               BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(
                                                                                         @P_End_Date ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                      )
                                              )
                                       )
                               )
                               AND ps.Is_Deleted = 0
                               AND invg.Is_Sent_To_Accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
								   AND (@P_Client_Id IS NULL OR invg.Client_Id=@P_Client_Id)
							   
      UNION ALL
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,invg.Client_Id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.invoice_group_id IN (SELECT *
                                         FROM   #tmp_invg_id)
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
								   AND (@P_Client_Id IS NULL OR invg.Client_Id=@P_Client_Id)

            SELECT   sph.Client_Id ,
                     sph.Eor_Employee_Id ,sph.rule_id,
                     MAX(sph.Last_Worked_Date) AS Last_Worked_Date
            INTO     #tmp_hist
            FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sph
            WHERE    sph.is_deleted = 0
            GROUP BY sph.Client_Id ,
                     sph.Eor_Employee_Id,sph.rule_id;

            SELECT ISNULL(cur.Client_Id, hist.Client_Id) AS Client_Id ,
                   ISNULL(cur.Eor_Employee_Id, hist.Eor_Employee_Id) AS Eor_Employee_Id ,
                   ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date ,
                   hist.Last_Worked_Date ,cur.Rule_Id,
                   DATEDIFF(
                               DAY ,
                               hist.Last_Worked_Date,
                               ISNULL(
                                         cur.first_start_date ,
                                         CONVERT(DATE, GETDATE())
                                     )
                           ) AS dg
            INTO   #tmp_for_rehiregapcheck
            FROM   #tmp_hist AS hist
                   JOIN (   SELECT   ig.Client_Id ,
                                     ps.Eor_Employee_Id ,sickRule.Rule_Id,
                                     MIN(tcg.Work_Start_Date) AS first_start_date
                            FROM     CapsPay.Ps_Pay_Sheet ps
                                     JOIN #tmp_paysheet sheet ON ps.Pay_Sheet_Id = sheet.pay_sheet_id
                                     JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                         AND ig.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                            AND tch.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                           AND tcg.Is_Deleted = 0
               INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                 AND pb.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                                    AND cpl.Is_Deleted = 0
               INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = tch.Project_Employee_Id
                                                             AND epe.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Id = epe.Project_Id
                                                                             AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                             AND loc.Is_Deleted = 0
               LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                        AND loc.Zip
                                                                                        BETWEEN map.zip_from AND map.zip_to
                                                                                        AND ( tcg.Work_Start_Date >= map.effective_date )
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0
                                                                    AND sickRule.City = COALESCE(map.City, '')
                            WHERE    ps.Is_Deleted = 0
                                     AND ig.Is_Sent_To_Accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
								   AND (@P_Client_Id IS NULL OR invg.Client_Id=@P_Client_Id)
                            GROUP BY ig.Client_Id ,
                                     ps.Eor_Employee_Id,sickRule.Rule_Id
                        ) cur ON cur.Client_Id = hist.Client_Id
                                 AND cur.Eor_Employee_Id = hist.Eor_Employee_Id AND cur.Rule_Id = hist.rule_id;

            DECLARE @yeprocess BIT = 1;
            --SET @yeprocess=CASE WHEN YEAR(@P_Last_Run_Date)+1=YEAR(GETDATE()) THEN 1 ELSE 0 END
            /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/

            IF @yeprocess = 1
                BEGIN
                    UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                    SET    Last_Run_Date = GETDATE() ,
                           prev_year_sick_time_available = IIF(
                                                               t2.Is_Balance_Carry_Over = 1
                                                               AND t2.Balance_Carry_Over_Cap > 0
                                                               AND (   ( CASE WHEN pt.dg IS NULL
                                                                                   AND YEAR(hist.Last_Worked_Date) = YEAR(GETDATE())
                                                                                                                     - 1 THEN
                                                                                  DATEDIFF(
                                                                                              DAY ,
                                                                                              hist.Last_Worked_Date,
                                                                                              CONVERT(
                                                                                                         DATE ,
                                                                                                         GETDATE()
                                                                                                     )
                                                                                          )
                                                                              ELSE
                                                                                  ISNULL(
                                                                                            pt.dg ,
                                                                                            t2.Rehired_Days
                                                                                            + 1
                                                                                        )
                                                                         END <= t2.Rehired_Days
                                                                       )
                                                                       OR t2.Is_Carry_On_Rehire = 0
                                                                   ) ,
                                                               ( CASE WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Max_Accrual_Per_Year THEN
                                                                          IIF(
                                                                              t2.Max_Accrual_Per_Year >= t2.Balance_Carry_Over_Cap ,
                                                                              t2.Balance_Carry_Over_Cap,
                                                                              t2.Max_Accrual_Per_Year)
                                                                      WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Balance_Carry_Over_Cap THEN
                                                                          t2.Balance_Carry_Over_Cap
                                                                      ELSE
                                                               ( t1.Total_Sick_Time_Availble
                                                                 + t1.prev_year_sick_time_available
                                                                 - t1.Total_Sick_Time_Taken
                                                               )
                                                                 END
                                                               ) ,
                                                               0) ,
                           Total_Worked_Hours = 0 ,
                           Total_Sick_Time_Availble = 0 ,
                           Total_Sick_Time_Taken = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.Rule_Id
                           LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.Eor_Employee_Id = t1.Eor_Employee_Id
                                                                      AND pt.Client_Id = t1.Client_Id
																	  AND pt.Rule_Id = t1.rule_id
                           LEFT JOIN #tmp_hist hist ON hist.Client_Id = t1.Client_Id
                                                       AND hist.Eor_Employee_Id = t1.Eor_Employee_Id
                                                       AND t2.Is_Deleted = 0
                                                       AND t1.is_deleted = 0
                WHERE  EXISTS(SELECT 1
                              FROM   capspay.Eo_Eor_Employee emp
                              JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                            AND empm.is_deleted = 0
                              WHERE  t1.eor_employee_id = emp.eor_employee_id
                                     AND emp.is_deleted = 0
                                     AND (@P_SSN IS NULL
                                           OR empm.ssn = @P_SSN))
										   AND (@P_Client_Id IS NULL OR t1.Client_Id=@P_Client_Id)



                    UPDATE sickproc
                    SET    sickproc.Is_Eligible = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                           JOIN (   SELECT DISTINCT sp.Client_Id ,
                                           sp.Eor_Employee_Id ,
                                           sp.rule_id
                                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                                           JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id
                                    WHERE  NOT EXISTS (   SELECT 1
                                                          FROM   #tmp_for_rehiregapcheck ps
                                                          WHERE  sp.Eor_Employee_Id = ps.eor_employee_id
														  AND ps.Rule_Id=sp.rule_id
                                                      )
                                           AND DATEDIFF(
                                                           DAY ,
                                                           sp.Last_Worked_Date,
                                                           ISNULL(
                                                                     IIF(
                                                                         YEAR(@P_End_Date) = YEAR(GETDATE()) ,
                                                                         GETDATE(),
                                                                         @P_End_Date) ,
                                                                     CONVERT(
                                                                                DATE ,
                                                                                GETDATE()
                                                                            )
                                                                 )
                                                       ) > sr.Rehired_Days
                                    AND EXISTS(SELECT 1
                                               FROM   capspay.Eo_Eor_Employee emp
                                               JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                                             AND empm.is_deleted = 0
                                               WHERE  sp.eor_employee_id = emp.eor_employee_id
                                                      AND emp.is_deleted = 0
                                                      AND (@P_SSN IS NULL
                                                            OR empm.ssn = @P_SSN)
															)
															AND (@P_Client_Id IS NULL OR sp.Client_Id=@P_Client_Id)
                                ) AS a ON a.Client_Id = sickproc.Client_Id
                                          AND a.Eor_Employee_Id = sickproc.Eor_Employee_Id
                                          AND a.rule_id = sickproc.rule_id
										  WHERE sickproc.Is_Eligible=1;
                END;





            INSERT INTO #tmp_tch_id
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               ps.invoice_group_id ,
                               tch.Is_Sick_Time_Processed
                        FROM   CapsPay.Tc_Timecard_Header tch
                               JOIN #tmp_paysheet ps ON ps.pay_sheet_id = tch.Pay_Sheet_Id
                                                        AND ps.eor_employee_id = tch.Eor_Employee_Id
                        WHERE  tch.Is_Deleted = 0;

            /*
			UPDATE tch
=======
  BEGIN
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE() -- Run_On - datetime
      );

      SET @P_SSN = '''' + REPLACE(@P_SSN, ',', ''',''') + '''';

      DECLARE @Sql NVARCHAR(MAX);

      IF OBJECT_ID('tempdb..#emp') IS NOT NULL
        DROP TABLE #emp;

      CREATE TABLE #emp
        (
           eor_employee_id BIGINT
        );

      SET @Sql = 'INSERT INTO #emp SELECT emp.Eor_Employee_Id
FROM CapsPay.Eo_Eor_Employee emp
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
WHERE empm.SSN IN (' + @P_SSN + ')';

      EXEC sys.sp_executesql
        @Sql;

      CREATE TABLE #tmp_client_id
        (
           client_id BIGINT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sys.sp_executesql
        @Sql;

      IF (@P_Client_Id IS NOT NULL)
        BEGIN
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;

            UPDATE tch
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes

        BEGIN TRY
            IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
                DROP TABLE #tmp_emp_weekly_work_details;

            IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
                DROP TABLE #tmp_tch_id;

            IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
                DROP TABLE #tmp_paysheet;

            IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
                DROP TABLE #tmpyear;

            IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
                DROP TABLE #tmp_int_data;

            IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
                DROP TABLE #tmp_sick_data;

            IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
                DROP TABLE #tmp_invg_id;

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

            DECLARE @P_Start_Date DATETIME;
            DECLARE @P_End_Date DATETIME;
            DECLARE @P_Last_Run_Date DATETIME;
            DECLARE @V_Prev_Data BIT;
            DECLARE @V_Cur_Data BIT;

          SET @P_SSN=IIF((@P_SSN = ''
                           OR @P_SSN = ' '), NULL, @P_SSN);

            SET @P_Last_Run_Date = (   SELECT MAX(Last_Run_Date)
                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                                       WHERE  is_deleted = 0
                                   );

            IF @P_Rerun_Start_Date IS NOT NULL
               AND @P_Rerun_Start_Date != '0'
               AND @P_Rerun_Start_Date != ''
                SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

            IF @P_Rerun_End_Date IS NOT NULL
               AND @P_Rerun_End_Date != '0'
               AND @P_Rerun_End_Date != ''
                SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

				/*below if condition is for rerunning invoice groups and date range, required*/
            --IF (@P_Invoice_Group_Ids IS NULL
            --    AND @P_Start_Date IS NOT NULL
            --    AND @P_End_Date IS NULL)
            --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
            --  RETURN

            CREATE TABLE #tmp_invg_id
                (
                    invoice_group_id BIGINT
                );

            SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                       + REPLACE(
                                    @P_Invoice_Group_Ids ,
                                    ',' ,
                                    ' UNION ALL Select '
                                );

            EXEC sys.sp_executesql @Sql;

            CREATE TABLE #tmp_tch_id
                (
                    timecard_header_id BIGINT ,
                    invoice_group_id BIGINT ,
                    is_sick_time_processed BIT
                );

            DECLARE @V_Day_Number INT = 0;

            SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

            CREATE TABLE #tmp_paysheet
                (
                    pay_sheet_id BIGINT ,
                    eor_employee_id BIGINT ,
                    pay_date DATE ,
                    invoice_group_id BIGINT ,
                    Client_Id BIGINT ,
                    eor_id TINYINT ,
                    is_sick_time_processed BIT
                );



            INSERT INTO #tmp_paysheet
                        SELECT DISTINCT ps.Pay_Sheet_Id ,
                               ps.Eor_Employee_Id ,
                               ps.Pay_Date ,
                               ps.Invoice_Group_Id ,
                               invg.Client_Id ,
                               invg.Eor_Id ,
                               0 AS is_sick_time_processed
                        FROM   CapsPay.Ps_Pay_Sheet ps
                               INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                           AND invg.Is_Deleted = 0
                        WHERE  (   @P_Invoice_Group_Ids IS NULL
                                   AND (   (   @P_Start_Date IS NULL
                                               AND ( ps.Pay_Date
                               BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(
                                                                                         GETDATE() ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                   )
                                           )
                                           OR (   @P_Start_Date IS NOT NULL
                                                  AND ( ps.Pay_Date
                               BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(
                                                                                         @P_End_Date ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                      )
                                              )
                                       )
                               )
                               AND ps.Is_Deleted = 0
                               AND invg.Is_Sent_To_Accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
								   AND (@P_Client_Id IS NULL OR invg.Client_Id=@P_Client_Id)
							   
      UNION ALL
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,invg.Client_Id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.invoice_group_id IN (SELECT *
                                         FROM   #tmp_invg_id)
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
								   AND (@P_Client_Id IS NULL OR invg.Client_Id=@P_Client_Id)

            SELECT   sph.Client_Id ,
                     sph.Eor_Employee_Id ,sph.rule_id,
                     MAX(sph.Last_Worked_Date) AS Last_Worked_Date
            INTO     #tmp_hist
            FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sph
            WHERE    sph.is_deleted = 0
            GROUP BY sph.Client_Id ,
                     sph.Eor_Employee_Id,sph.rule_id;

            SELECT ISNULL(cur.Client_Id, hist.Client_Id) AS Client_Id ,
                   ISNULL(cur.Eor_Employee_Id, hist.Eor_Employee_Id) AS Eor_Employee_Id ,
                   ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date ,
                   hist.Last_Worked_Date ,cur.Rule_Id,
                   DATEDIFF(
                               DAY ,
                               hist.Last_Worked_Date,
                               ISNULL(
                                         cur.first_start_date ,
                                         CONVERT(DATE, GETDATE())
                                     )
                           ) AS dg
            INTO   #tmp_for_rehiregapcheck
            FROM   #tmp_hist AS hist
                   JOIN (   SELECT   ig.Client_Id ,
                                     ps.Eor_Employee_Id ,sickRule.Rule_Id,
                                     MIN(tcg.Work_Start_Date) AS first_start_date
                            FROM     CapsPay.Ps_Pay_Sheet ps
                                     JOIN #tmp_paysheet sheet ON ps.Pay_Sheet_Id = sheet.pay_sheet_id
                                     JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                         AND ig.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                            AND tch.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                           AND tcg.Is_Deleted = 0
               INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                 AND pb.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                                    AND cpl.Is_Deleted = 0
               INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = tch.Project_Employee_Id
                                                             AND epe.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Id = epe.Project_Id
                                                                             AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                             AND loc.Is_Deleted = 0
               LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                        AND loc.Zip
                                                                                        BETWEEN map.zip_from AND map.zip_to
                                                                                        AND ( tcg.Work_Start_Date >= map.effective_date )
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0
                                                                    AND sickRule.City = COALESCE(map.City, '')
                            WHERE    ps.Is_Deleted = 0
                                     AND ig.Is_Sent_To_Accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
								   AND (@P_Client_Id IS NULL OR invg.Client_Id=@P_Client_Id)
                            GROUP BY ig.Client_Id ,
                                     ps.Eor_Employee_Id,sickRule.Rule_Id
                        ) cur ON cur.Client_Id = hist.Client_Id
                                 AND cur.Eor_Employee_Id = hist.Eor_Employee_Id AND cur.Rule_Id = hist.rule_id;

            DECLARE @yeprocess BIT = 1;
            --SET @yeprocess=CASE WHEN YEAR(@P_Last_Run_Date)+1=YEAR(GETDATE()) THEN 1 ELSE 0 END
            /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/

            IF @yeprocess = 1
                BEGIN
                    UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                    SET    Last_Run_Date = GETDATE() ,
                           prev_year_sick_time_available = IIF(
                                                               t2.Is_Balance_Carry_Over = 1
                                                               AND t2.Balance_Carry_Over_Cap > 0
                                                               AND (   ( CASE WHEN pt.dg IS NULL
                                                                                   AND YEAR(hist.Last_Worked_Date) = YEAR(GETDATE())
                                                                                                                     - 1 THEN
                                                                                  DATEDIFF(
                                                                                              DAY ,
                                                                                              hist.Last_Worked_Date,
                                                                                              CONVERT(
                                                                                                         DATE ,
                                                                                                         GETDATE()
                                                                                                     )
                                                                                          )
                                                                              ELSE
                                                                                  ISNULL(
                                                                                            pt.dg ,
                                                                                            t2.Rehired_Days
                                                                                            + 1
                                                                                        )
                                                                         END <= t2.Rehired_Days
                                                                       )
                                                                       OR t2.Is_Carry_On_Rehire = 0
                                                                   ) ,
                                                               ( CASE WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Max_Accrual_Per_Year THEN
                                                                          IIF(
                                                                              t2.Max_Accrual_Per_Year >= t2.Balance_Carry_Over_Cap ,
                                                                              t2.Balance_Carry_Over_Cap,
                                                                              t2.Max_Accrual_Per_Year)
                                                                      WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Balance_Carry_Over_Cap THEN
                                                                          t2.Balance_Carry_Over_Cap
                                                                      ELSE
                                                               ( t1.Total_Sick_Time_Availble
                                                                 + t1.prev_year_sick_time_available
                                                                 - t1.Total_Sick_Time_Taken
                                                               )
                                                                 END
                                                               ) ,
                                                               0) ,
                           Total_Worked_Hours = 0 ,
                           Total_Sick_Time_Availble = 0 ,
                           Total_Sick_Time_Taken = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.Rule_Id
                           LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.Eor_Employee_Id = t1.Eor_Employee_Id
                                                                      AND pt.Client_Id = t1.Client_Id
																	  AND pt.Rule_Id = t1.rule_id
                           LEFT JOIN #tmp_hist hist ON hist.Client_Id = t1.Client_Id
                                                       AND hist.Eor_Employee_Id = t1.Eor_Employee_Id
                                                       AND t2.Is_Deleted = 0
                                                       AND t1.is_deleted = 0
                WHERE  EXISTS(SELECT 1
                              FROM   capspay.Eo_Eor_Employee emp
                              JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                            AND empm.is_deleted = 0
                              WHERE  t1.eor_employee_id = emp.eor_employee_id
                                     AND emp.is_deleted = 0
                                     AND (@P_SSN IS NULL
                                           OR empm.ssn = @P_SSN))
										   AND (@P_Client_Id IS NULL OR t1.Client_Id=@P_Client_Id)



                    UPDATE sickproc
                    SET    sickproc.Is_Eligible = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                           JOIN (   SELECT DISTINCT sp.Client_Id ,
                                           sp.Eor_Employee_Id ,
                                           sp.rule_id
                                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                                           JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id
                                    WHERE  NOT EXISTS (   SELECT 1
                                                          FROM   #tmp_for_rehiregapcheck ps
                                                          WHERE  sp.Eor_Employee_Id = ps.eor_employee_id
														  AND ps.Rule_Id=sp.rule_id
                                                      )
                                           AND DATEDIFF(
                                                           DAY ,
                                                           sp.Last_Worked_Date,
                                                           ISNULL(
                                                                     IIF(
                                                                         YEAR(@P_End_Date) = YEAR(GETDATE()) ,
                                                                         GETDATE(),
                                                                         @P_End_Date) ,
                                                                     CONVERT(
                                                                                DATE ,
                                                                                GETDATE()
                                                                            )
                                                                 )
                                                       ) > sr.Rehired_Days
                                    AND EXISTS(SELECT 1
                                               FROM   capspay.Eo_Eor_Employee emp
                                               JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                                             AND empm.is_deleted = 0
                                               WHERE  sp.eor_employee_id = emp.eor_employee_id
                                                      AND emp.is_deleted = 0
                                                      AND (@P_SSN IS NULL
                                                            OR empm.ssn = @P_SSN)
															)
															AND (@P_Client_Id IS NULL OR sp.Client_Id=@P_Client_Id)
                                ) AS a ON a.Client_Id = sickproc.Client_Id
                                          AND a.Eor_Employee_Id = sickproc.Eor_Employee_Id
                                          AND a.rule_id = sickproc.rule_id
										  WHERE sickproc.Is_Eligible=1;
                END;





            INSERT INTO #tmp_tch_id
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               ps.invoice_group_id ,
                               tch.Is_Sick_Time_Processed
                        FROM   CapsPay.Tc_Timecard_Header tch
                               JOIN #tmp_paysheet ps ON ps.pay_sheet_id = tch.Pay_Sheet_Id
                                                        AND ps.eor_employee_id = tch.Eor_Employee_Id
                        WHERE  tch.Is_Deleted = 0;

            /*
			UPDATE tch
=======
            UPDATE tch
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
            SET    tch.Is_Sick_Time_Processed = 0
            FROM   CapsPay.Tc_Timecard_Header tch
<<<<<<< HEAD
<<<<<<< HEAD
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
            WHERE  tch.is_sick_time_processed = 1
                   AND proj.client_id IN (SELECT *
                                          FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;
        END;
      ELSE IF (@P_Client_Id IS NOT NULL AND @P_SSN IS NOT NULL)
        BEGIN
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
				and eor_employee_id IN (SELECT *
                            FROM   #emp)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
				and eor_employee_id IN (SELECT *
                            FROM   #emp)
                   AND @P_Is_Delete_Data = 1;

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
				and eor_employee_id IN (SELECT *
                            FROM   #emp)
                   AND @P_Is_Delete_Data = 1;

||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
                   JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/


            SET @V_Prev_Data = CASE WHEN EXISTS (   SELECT 1
                                                    FROM   #tmp_tch_id tch
                                                           JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                 AND tcg.Is_Deleted = 0
                                                           JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                           AND ps.Is_Deleted = 0
                                                    WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                      @P_Start_Date ,
                                                                                                      ps.Pay_Date
                                                                                                  )
                                                                                           )
                                                                                       - 1
                                                           AND YEAR(ISNULL(
                                                                              @P_Start_Date ,
                                                                              ps.Pay_Date
                                                                          )
                                                                   )
                                                               - 1 >= 2014
                                                ) THEN 1
                                    ELSE 0
                               END;

            SET @V_Cur_Data = CASE WHEN EXISTS (   SELECT 1
                                                   FROM   #tmp_tch_id tch
                                                          JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                AND tcg.Is_Deleted = 0
                                                          JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                          AND ps.Is_Deleted = 0
                                                   WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                     @P_Start_Date ,
                                                                                                     ps.Pay_Date
                                                                                                 )
                                                                                          )
                                               ) THEN 1
                                   ELSE 0
                              END;


            SELECT MIN(ps.Pay_Date) AS minpaiddate ,
                   MAX(ps.Pay_Date) AS maxpaiddate
            INTO   #tmp_igpaydates
            FROM   #tmp_paysheet tch
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                   AND ps.Is_Deleted = 0;


            DECLARE @minpaiddate DATE;
            DECLARE @maxpaiddate DATE;

            SELECT @minpaiddate = minpaiddate ,
                   @maxpaiddate = maxpaiddate
            FROM   #tmp_igpaydates;
            DECLARE @i INT = 1;

            CREATE TABLE #tmpyear
                (
                    curyear INT ,
                    preyear INT ,
                    iteration INT ,
                    prev_data BIT
                );


            IF ( @V_Prev_Data = 1 )
                BEGIN
                    WHILE ( @i <= CASE WHEN @V_Prev_Data = 1
                                            AND @V_Cur_Data = 1 THEN 2
                                       ELSE 1
                                  END
                          )
                        BEGIN
                            INSERT #tmpyear
                                   SELECT YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @maxpaiddate
                                                     )
                                              ) ,
                                          YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @minpaiddate
                                                     )
                                              ) - 1 ,
                                          @i ,
                                          1;

                            -- Load weekly data
                            EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                             @P_Rerun_Start_Date ,
                                                                                             @P_Rerun_End_Date;

                            EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                           @P_Rerun_Start_Date ,
                                                                           @P_Rerun_End_Date;
                            TRUNCATE TABLE #tmpyear;
                            SET @i = @i + 1;
                        END;
                END;
            ELSE
                BEGIN
                    INSERT #tmpyear
                           SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)) ,
                                  YEAR(ISNULL(@P_Start_Date, @minpaiddate))
                                  - 1 ,
                                  2 ,
                                  0; --sending iteration as 2 by default as the data is of current year

                    -- Load weekly data
                    EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                     @P_Rerun_Start_Date ,
                                                                                     @P_Rerun_End_Date;

                    EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                   @P_Rerun_Start_Date ,
                                                                   @P_Rerun_End_Date;
                END;

            -- Make Weekly data as processed
            UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            SET    Is_Processed = 1
            WHERE  Is_Processed = 0
                   AND is_deleted = 0;

            -- Make TC as processed
=======
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
            WHERE  tch.is_sick_time_processed = 1
                   AND proj.client_id IN (SELECT *
                                          FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;
        END;
      ELSE
        BEGIN
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
                   JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/


            SET @V_Prev_Data = CASE WHEN EXISTS (   SELECT 1
                                                    FROM   #tmp_tch_id tch
                                                           JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                 AND tcg.Is_Deleted = 0
                                                           JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                           AND ps.Is_Deleted = 0
                                                    WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                      @P_Start_Date ,
                                                                                                      ps.Pay_Date
                                                                                                  )
                                                                                           )
                                                                                       - 1
                                                           AND YEAR(ISNULL(
                                                                              @P_Start_Date ,
                                                                              ps.Pay_Date
                                                                          )
                                                                   )
                                                               - 1 >= 2014
                                                ) THEN 1
                                    ELSE 0
                               END;

            SET @V_Cur_Data = CASE WHEN EXISTS (   SELECT 1
                                                   FROM   #tmp_tch_id tch
                                                          JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                AND tcg.Is_Deleted = 0
                                                          JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                          AND ps.Is_Deleted = 0
                                                   WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                     @P_Start_Date ,
                                                                                                     ps.Pay_Date
                                                                                                 )
                                                                                          )
                                               ) THEN 1
                                   ELSE 0
                              END;


            SELECT MIN(ps.Pay_Date) AS minpaiddate ,
                   MAX(ps.Pay_Date) AS maxpaiddate
            INTO   #tmp_igpaydates
            FROM   #tmp_paysheet tch
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                   AND ps.Is_Deleted = 0;


            DECLARE @minpaiddate DATE;
            DECLARE @maxpaiddate DATE;

            SELECT @minpaiddate = minpaiddate ,
                   @maxpaiddate = maxpaiddate
            FROM   #tmp_igpaydates;
            DECLARE @i INT = 1;

            CREATE TABLE #tmpyear
                (
                    curyear INT ,
                    preyear INT ,
                    iteration INT ,
                    prev_data BIT
                );


            IF ( @V_Prev_Data = 1 )
                BEGIN
                    WHILE ( @i <= CASE WHEN @V_Prev_Data = 1
                                            AND @V_Cur_Data = 1 THEN 2
                                       ELSE 1
                                  END
                          )
                        BEGIN
                            INSERT #tmpyear
                                   SELECT YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @maxpaiddate
                                                     )
                                              ) ,
                                          YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @minpaiddate
                                                     )
                                              ) - 1 ,
                                          @i ,
                                          1;

                            -- Load weekly data
                            EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                             @P_Rerun_Start_Date ,
                                                                                             @P_Rerun_End_Date;

                            EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                           @P_Rerun_Start_Date ,
                                                                           @P_Rerun_End_Date;
                            TRUNCATE TABLE #tmpyear;
                            SET @i = @i + 1;
                        END;
                END;
            ELSE
                BEGIN
                    INSERT #tmpyear
                           SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)) ,
                                  YEAR(ISNULL(@P_Start_Date, @minpaiddate))
                                  - 1 ,
                                  2 ,
                                  0; --sending iteration as 2 by default as the data is of current year

                    -- Load weekly data
                    EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                     @P_Rerun_Start_Date ,
                                                                                     @P_Rerun_End_Date;

                    EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                   @P_Rerun_Start_Date ,
                                                                   @P_Rerun_End_Date;
                END;

            -- Make Weekly data as processed
            UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            SET    Is_Processed = 1
            WHERE  Is_Processed = 0
                   AND is_deleted = 0;

            -- Make TC as processed
=======
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
            WHERE  tch.is_sick_time_processed = 1
                   AND proj.client_id IN (SELECT *
                                          FROM   #tmp_client_id)
                   AND @P_Is_Delete_Data = 1;
        END;
      ELSE
        BEGIN
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
            UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 0
            FROM   CapsPay.Tc_Timecard_Header tch
<<<<<<< HEAD
<<<<<<< HEAD
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
            WHERE  tch.is_sick_time_processed = 1
                   AND proj.client_id IN (SELECT *
                                          FROM   #tmp_client_id)
				   AND ps.Eor_Employee_Id IN (SELECT *
                            FROM   #emp)
                   AND @P_Is_Delete_Data = 1;
        END;
      ELSE
        BEGIN
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
            WHERE  @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR eor_employee_id IN (SELECT *
                                                FROM   #emp));

            UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 0
            FROM   CapsPay.Tc_Timecard_Header tch
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
            WHERE  tch.is_sick_time_processed = 1
                   AND @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR ps.eor_employee_id IN (SELECT *
                                                   FROM   #emp));
        END;

      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
            DROP TABLE #tmp_paysheet;

          IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
            DROP TABLE #tmpyear;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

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

          DECLARE @P_Start_Date DATETIME;
          DECLARE @P_End_Date DATETIME;
          DECLARE @P_Last_Run_Date DATETIME;
          DECLARE @V_Prev_Data BIT;
          DECLARE @V_Cur_Data BIT;

          SET @P_SSN = IIF((@P_SSN = ''
                             OR @P_SSN = ' '), NULL, @P_SSN);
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

      /*below if condition is for rerunning invoice groups and date range, required*/
          --IF (@P_Invoice_Group_Ids IS NULL
          --    AND @P_Start_Date IS NOT NULL
          --    AND @P_End_Date IS NULL)
          --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
          --  RETURN
          CREATE TABLE #tmp_invg_id
            (
               invoice_group_id BIGINT
            );

          SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                     + REPLACE( @P_Invoice_Group_Ids, ',', ' UNION ALL Select ' );

          EXEC sys.sp_executesql
            @Sql;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            );

			CREATE INDEX IX_#tmp_tch_id ON #tmp_tch_id(timecard_header_id,invoice_group_id) INCLUDE(is_sick_time_processed)

          DECLARE @V_Day_Number INT = 0;

          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

          CREATE TABLE #tmp_paysheet
            (
               pay_sheet_id           BIGINT,
               eor_employee_id        BIGINT,
               pay_date               DATE,
               invoice_group_id       BIGINT,
               client_id              BIGINT,
               eor_id                 TINYINT,
               is_sick_time_processed BIT
            );

          INSERT INTO #tmp_paysheet
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER LOOP JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      (@P_Invoice_Group_Ids IS NULL
                      AND ((@P_Start_Date IS NULL
                            AND (ps.pay_date BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(GETDATE(), 'yyyy-MM-dd')))
                            OR (@P_Start_Date IS NOT NULL
                                AND (ps.pay_date BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(@P_End_Date, 'yyyy-MM-dd')))))
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.eor_employee_id IN (SELECT *
                                                     FROM   #emp))
                     AND (@P_Client_Id IS NULL
                           OR invg.client_id IN (SELECT *
                                                 FROM   #tmp_client_id))												 
          UNION ALL
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      ps.invoice_group_id IN (SELECT *
                                             FROM   #tmp_invg_id)
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.eor_employee_id IN (SELECT *
                                                     FROM   #emp))
                     AND (@P_Client_Id IS NULL
                           OR invg.client_id IN (SELECT *
                                                 FROM   #tmp_client_id));

IF OBJECT_ID('tempdb..#tmp_sick_accrual_rule') IS NOT NULL
DROP TABLE #tmp_sick_accrual_rule

SELECT * 
INTO #tmp_sick_accrual_rule
FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Deleted=0 AND Is_Active=1

IF OBJECT_ID('tempdb..#tmp_client_cap') IS NOT NULL
DROP TABLE #tmp_client_cap

SELECT Client_Id,Am_Customer_Num,25 AS Accrual_Min_Hours,80 AS Max_Accrual_Per_Year,80 AS Balance_Carry_Over_Cap, 1 AS Rule_Id,'CA' AS Work_State, '' AS City
INTO #tmp_client_cap
FROM CapsPay.Cl_Client WHERE Am_Customer_Num='warn23'

          SELECT sph.client_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sph
          WHERE  sph.is_deleted = 0
          GROUP  BY
            sph.client_id,
            sph.eor_employee_id,
            sph.rule_id;

			CREATE INDEX IX_#tmp_hist_client_eor_employee_id_rule_id_last_worked_date ON #tmp_hist(Client_Id,Eor_Employee_Id,rule_id) INCLUDE(Last_Worked_Date)

          SELECT *
          INTO   #tmp_prev_hours
          FROM   (SELECT sp.client_id,
                         sp.rule_id,
                         ps.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                  JOIN   #tmp_paysheet ps ON ps.eor_employee_id = sp.eor_employee_id
                                             AND ps.client_id = sp.client_id
                  WHERE  sp.total_worked_hours != 0
                  UNION ALL
                  SELECT sp.client_id,
                         a.rule_id,
                         a.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
                  JOIN   (SELECT spw.client_id,
                                 spw.eor_employee_id,
                                 sr.rule_id,
                                 MAX(spw.accrual_data_id) AS Accrual_Data_Id
                          FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data spw
                          JOIN   #tmp_paysheet ps ON ps.client_id = spw.client_id
                                                     AND ps.eor_employee_id = spw.eor_employee_id
                          JOIN   #tmp_sick_accrual_rule sr ON sr.state = spw.work_state
                                                                      AND sr.city = spw.city AND sr.Is_Deleted = 0 AND sr.Is_Active=1
                          JOIN   CapsPay.Sick_Time_Accrual_Processed_Data spa ON spa.eor_employee_id = spw.eor_employee_id
                                                                                 AND spa.client_id = spw.client_id
                                                                                 AND spa.rule_id = sr.rule_id
                          WHERE  spa.total_worked_hours = 0
                                 AND spw.total_worked_hours != 0
                          GROUP  BY
                           spw.client_id,
                           spw.eor_employee_id,
                           sr.rule_id) AS a ON a.accrual_data_id = sp.accrual_data_id) AS b;

				 SELECT     ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id,
                             MIN(tcg.work_start_date) AS first_start_date
							 INTO #tmp_cur_first_start_date
                  FROM       CapsPay.Ps_Pay_Sheet ps
                  JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                  JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
				  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
				  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                                       AND cpl.is_deleted = 0
                  INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                                AND epe.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                                AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                                AND loc.is_deleted = 0
                  LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                            AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                            AND (tcg.work_start_date >= map.effective_date)
                  LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                                        AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
                                                                        AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                              OR ISNULL(sickRule.city, '') = '')
                  WHERE      ps.is_deleted = 0
                             AND ig.is_sent_to_accounting = 1 AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
                             AND (@P_SSN IS NULL
                                   OR ps.eor_employee_id IN (SELECT *
                                                             FROM   #emp))
                             AND (@P_Client_Id IS NULL
                                   OR cpl.client_id IN (SELECT *
                                                        FROM   #tmp_client_id))
                  GROUP      BY
                   ig.client_id,
                   ps.eor_employee_id,
                   sickRule.rule_id
CREATE INDEX IX_#tmp_cur_first_start_date ON #tmp_cur_first_start_date(Client_Id,Eor_Employee_Id,Rule_Id) INCLUDE(first_start_date);

          SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
                 ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 ISNULL(DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))), 0) AS dg,
				 CONVERT(BIT,0) AS is_new
          INTO   #tmp_for_rehiregapcheck
          FROM   #tmp_hist AS hist
          JOIN   #tmp_cur_first_start_date cur ON cur.client_id = hist.client_id
                                            AND cur.eor_employee_id = hist.eor_employee_id
                                            AND cur.rule_id = hist.rule_id;

        IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
            DROP TABLE #employee_work_days;

			SELECT   client_id ,
					 eor_employee_id ,
					 Batch_Id ,
					 Timecard_Header_Id ,
					 Work_State ,
					 CONVERT(DATE, NULL) AS Prev_Work_End_Date ,
					 Work_Start_Date ,
					 Work_End_Date ,
					 SUM(   CASE WHEN Is_Sick_Time_Processed = 0 THEN
									 CASE WHEN is_negative_line = 1 THEN
							( DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1 ) * -1
										  ELSE
											  DATEDIFF(DAY, Work_Start_Date, Work_End_Date)
											  + 1
									 END
								 ELSE 0
							END
						) AS numberOfWorkDays ,
					 SUM(   CASE WHEN is_negative_line = 1 THEN
							( DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1 ) * -1
								 ELSE DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1
							END
						) AS totalNumberOfWorkDays ,
					 city,
					 a.Timecard_Header_Adjusted_From_Id,a.is_negative_line,a.Timecard_Header_Adjusted_To_Id
			INTO     #employee_work_days
			FROM     (   SELECT DISTINCT ig.Client_Id AS client_id ,
								sheet.Eor_Employee_Id AS eor_employee_id ,
								tch.Batch_Id ,
								tch.Timecard_Header_Id ,
								tcg.Work_State ,
								IIF(pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ) ,
									NULL ,
									tcg.Work_Start_Date) AS Work_Start_Date ,
								IIF(pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ) ,
									NULL ,
									tcg.Work_End_Date) AS Work_End_Date ,
								ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative_line ,
								ISNULL(zip.City,'') AS city ,
								tch.Is_Sick_Time_Processed,tch.Timecard_Header_Adjusted_From_Id,NULL AS Timecard_Header_Adjusted_To_Id
						 FROM   CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
								INNER JOIN #tmp_paysheet ps ON ps.eor_employee_id = sheet.eor_employee_id
								INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id AND ps.client_id=ig.client_id
								INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
								--AND tch.Is_Sick_Time_Processed = 0
								LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
																						AND tcha.Is_Deleted = 0
								--AND tcha.Is_Negative_Adjustment = 1
								INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
								INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
																	 AND pt.Is_Deleted = 0
								INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
																							  AND loc.Is_Deleted = 0
								LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.State = loc.State
																						 AND (   loc.Zip
																						 BETWEEN zip.zip_from AND zip.zip_to
																								 OR ISNULL(
																											  zip.City ,
																											  ''
																										  ) = ''
																							 )
						 WHERE  sheet.Is_Deleted = 0
								AND ig.Is_Deleted = 0
								AND tch.Is_Deleted = 0
								AND tcg.Is_Deleted = 0
								AND ig.Is_Sent_To_Accounting = 1
								AND sheet.Pay_Date<=ps.pay_date
								AND sheet.Pay_Date >= '2014-01-01'
								AND tcg.Work_Start_Date >= '2014-01-01'
								AND NOT EXISTS (   SELECT 1
												   FROM   CapsPay.Sick_Time_Accrual_Processed_Data sw
												   WHERE  sw.Eor_Employee_Id = sheet.Eor_Employee_Id
														  AND ps.client_id = sw.Client_Id
														  AND sw.Work_State = tcg.Work_State
														  AND sw.City = zip.City
											   )
						 UNION ALL
						 SELECT DISTINCT ig.Client_Id AS client_id ,
								sheet.Eor_Employee_Id AS eor_employee_id ,
								tch.Batch_Id ,
								tch.Timecard_Header_Id ,
								tcg.Work_State ,
								IIF(pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ) ,
									NULL ,
									tcg.Work_Start_Date) AS Work_Start_Date ,
								IIF(pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ) ,
									NULL ,
									tcg.Work_End_Date) AS Work_End_Date ,
								ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative_line ,
								ISNULL(zip.City,'')AS city ,
								tch.Is_Sick_Time_Processed,tch.Timecard_Header_Adjusted_From_Id,NULL AS Timecard_Header_Adjusted_To_Id
						 FROM   CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
								INNER JOIN #tmp_paysheet ps ON ps.eor_employee_id = sheet.eor_employee_id
								INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id AND ps.client_id=ig.client_id
								INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
								--AND tch.Is_Sick_Time_Processed = 0
								LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
																						AND tcha.Is_Deleted = 0
								--AND tcha.Is_Negative_Adjustment = 1
								INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
								INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
																	 AND pt.Is_Deleted = 0
								INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
																							  AND loc.Is_Deleted = 0
								INNER JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.State = loc.State
																						 AND (   loc.Zip
																						 BETWEEN zip.zip_from AND zip.zip_to
																								 OR ISNULL(
																											  zip.City ,
																											  ''
																										  ) = ''
																							 )																							 
						 JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON    sp.Eor_Employee_Id = sheet.Eor_Employee_Id
													  AND ps.client_id = sp.Client_Id
													  AND sp.Work_State = tcg.Work_State
													  AND sp.City = zip.City
													  AND (   sp.Rehire_Date IS NULL
															  OR tcg.Work_Start_Date >= sp.Rehire_Date
														  )
						 WHERE  sheet.Is_Deleted = 0
								AND ig.Is_Deleted = 0
								AND tch.Is_Deleted = 0
								AND tcg.Is_Deleted = 0
								AND ig.Is_Sent_To_Accounting = 1
								AND sheet.Pay_Date >= '2014-01-01'
								AND tcg.Work_Start_Date >= '2014-01-01'
					 ) AS a
			GROUP BY client_id ,
					 eor_employee_id ,
					 Batch_Id ,
					 Timecard_Header_Id ,
					 Work_Start_Date ,
					 Work_End_Date ,
					 Work_State ,
					 city,a.Timecard_Header_Adjusted_From_Id,a.is_negative_line,a.Timecard_Header_Adjusted_To_Id

					 UPDATE empd SET empd.Timecard_Header_Adjusted_To_Id=tchto.Timecard_Header_Id
					 FROM #employee_work_days empd
					 JOIN CapsPay.Tc_Timecard_Header tch ON empd.Timecard_Header_Id=tch.Timecard_Header_Id AND tch.Is_Deleted=0
					 JOIN CapsPay.Tc_Timecard_Header tchto ON tchto.Timecard_Header_Adjusted_From_Id=tch.Timecard_Header_Id AND tchto.Is_Deleted=0																						 

		UPDATE ed
		SET    ed.Prev_Work_End_Date = a.pwe
		FROM   #employee_work_days ed
			   JOIN (   SELECT * ,
							   LAG(Work_End_Date) OVER (PARTITION BY client_id,eor_employee_id,Work_State,city ORDER BY Work_End_Date ) AS pwe
						FROM   #employee_work_days
						WHERE is_negative_line=0 AND Timecard_Header_Adjusted_To_Id IS NULL
					) AS a ON a.Timecard_Header_Id = ed.Timecard_Header_Id
							  AND a.Work_Start_Date = ed.Work_Start_Date
							  AND a.Work_End_Date = ed.Work_End_Date;


SELECT ROW_NUMBER()OVER(PARTITION BY oewd.client_id,oewd.eor_employee_id,oewd.Work_State,oewd.city ORDER BY oewd.Work_End_Date) AS rownum,  oewd.*,(CASE WHEN sickrule.is_carry_on_rehire=1 AND DATEDIFF(DAY,oewd.Prev_Work_End_Date,oewd.Work_Start_Date)>sickrule.rehired_days THEN 1
ELSE 0 END) AS is_rehire,0 AS is_deleted
INTO #employee_work_days_final
FROM #employee_work_days oewd
JOIN #tmp_sick_accrual_rule sickrule ON sickrule.state=oewd.work_state AND sickrule.city=oewd.city
WHERE oewd.is_negative_line=0 AND NOT EXISTS(

SELECT 1
FROM #employee_work_days ewd
INNER JOIN #employee_work_days newd ON ewd.Timecard_Header_Adjusted_From_Id=newd.Timecard_Header_Id AND ewd.is_negative_line=1
WHERE oewd.Timecard_Header_Id=newd.Timecard_Header_Id)


UPDATE ed SET ed.Is_Deleted=1
FROM #employee_work_days_final ed
INNER JOIN (SELECT client_id,eor_employee_id,Work_State,city,MAX(Prev_Work_End_Date) AS Prev_Work_End_Date
FROM 
#employee_work_days_final
WHERE #employee_work_days_final.is_rehire=1
GROUP BY client_id,eor_employee_id,Work_State,city) od ON od.client_id = ed.client_id AND od.eor_employee_id = ed.eor_employee_id AND od.Work_State = ed.Work_State
AND ed.city=od.city
AND ed.Work_Start_Date<=od.Prev_Work_End_Date

SELECT oewd.client_id,oewd.eor_employee_id,oewd.Work_State,oewd.city,MIN(oewd.Work_Start_Date) AS Work_Start_Date,MAX(oewd.Work_End_Date) AS Work_End_Date
INTO #first_work_date_empwd
FROM #employee_work_days_final oewd
JOIN #tmp_sick_accrual_rule sickrule ON sickrule.state=oewd.work_state AND sickrule.city=oewd.city
WHERE oewd.is_negative_line=0 AND NOT EXISTS(

SELECT 1
FROM #employee_work_days_final ewd
INNER JOIN #employee_work_days_final newd ON ewd.Timecard_Header_Adjusted_From_Id=newd.Timecard_Header_Id AND ewd.is_negative_line=1
WHERE oewd.Timecard_Header_Id=newd.Timecard_Header_Id)
AND oewd.Is_Deleted=0
GROUP BY oewd.client_id,oewd.eor_employee_id,oewd.Work_State,oewd.city

CREATE NONCLUSTERED INDEX IX_#employee_work_days_Timecard_Header_Id_Work_Start_Date_Work_End_Date
ON [dbo].[#employee_work_days] ([Timecard_Header_Id],[Work_Start_Date],[Work_End_Date])

          DECLARE @yeprocess BIT = 1;

          IF @yeprocess = 1
            BEGIN
                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = IIF(t2.is_balance_carry_over = 1
                                                           AND ISNULL(warncap.Balance_Carry_Over_Cap,t2.balance_carry_over_cap) > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END <= t2.rehired_days)
                                                                 OR t2.is_carry_on_rehire = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= ISNULL(warncap.Max_Accrual_Per_Year,t2.max_accrual_per_year)
                                                                                                        AND ISNULL(warncap.Max_Accrual_Per_Year,t2.max_accrual_per_year) > 0 THEN
                                                                                                     IIF(ISNULL(warncap.Max_Accrual_Per_Year,t2.max_accrual_per_year) >= ISNULL(warncap.Balance_Carry_Over_Cap,t2.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,t2.balance_carry_over_cap),
                                                                                                     ISNULL(warncap.Max_Accrual_Per_Year,t2.max_accrual_per_year))
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= ISNULL(warncap.Balance_Carry_Over_Cap,t2.balance_carry_over_cap)
                                                                                                 THEN
                                                                                                     ISNULL(warncap.Balance_Carry_Over_Cap,t2.balance_carry_over_cap)
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0,
					   partial_hours=0,
					   Is_Eligible=IIF(((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END > t2.rehired_days)
                                                                 and t2.is_carry_on_rehire = 1),0,Is_Eligible),
					   Num_Worked_Days=IIF(((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END > t2.rehired_days)
                                                                 and t2.is_carry_on_rehire = 1),0,Num_Worked_Days)
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                       INNER JOIN #tmp_sick_accrual_rule t2 ON t1.rule_id = t2.rule_id AND t2.Is_Deleted=0 AND t2.Is_Active=1
					   LEFT JOIN #tmp_client_cap warncap ON warncap.Client_Id = t1.Client_Id AND warncap.Rule_Id = t1.rule_id					   
                       LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                  AND pt.client_id = t1.client_id
                                                                  AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist hist ON hist.client_id = t1.client_id
                                                   AND hist.eor_employee_id = t1.eor_employee_id AND hist.rule_id = t1.rule_id
                                                   AND t2.is_deleted = 0
                                                   AND t1.is_deleted = 0
                WHERE  EXISTS (SELECT 1
                               FROM   CapsPay.Eo_Eor_Employee emp
                               JOIN   CapsPay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                             AND empm.is_deleted = 0
                               WHERE  t1.eor_employee_id = emp.eor_employee_id
                                      AND emp.is_deleted = 0
                                      AND (@P_SSN IS NULL
                                            OR emp.eor_employee_id IN (SELECT *
                                                                       FROM   #emp)))
                       AND (@P_Client_Id IS NULL
                             OR t1.client_id IN (SELECT *
                                                 FROM   #tmp_client_id));

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                             JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, ISNULL(IIF(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > sr.rehired_days
                                    AND sr.is_carry_on_rehire = 1
                                    AND EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee emp
                                                JOIN   CapsPay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                                              AND empm.is_deleted = 0
                                                WHERE  sp.eor_employee_id = emp.eor_employee_id
                                                       AND emp.is_deleted = 0
                                                       AND (@P_SSN IS NULL
                                                             OR emp.eor_employee_id IN (SELECT *
                                                                                        FROM   #emp)))
                                    AND (@P_Client_Id IS NULL
                                          OR sp.client_id IN (SELECT *
                                                              FROM   #tmp_client_id))) AS a ON a.client_id = sickproc.client_id
                                                                                               AND a.eor_employee_id = sickproc.eor_employee_id
                                                                                               AND a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;
            END;

          INSERT INTO #tmp_tch_id
          SELECT DISTINCT
                 tch.timecard_header_id,
                 ps.invoice_group_id,
                 tch.is_sick_time_processed
          FROM   CapsPay.Tc_Timecard_Header tch
          JOIN   #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                     AND ps.eor_employee_id = tch.eor_employee_id
          WHERE  tch.is_deleted = 0;
		  


          SET @V_Prev_Data = 1/*CASE
                               WHEN EXISTS (SELECT 1
                                            FROM   #tmp_tch_id tch
                                            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcg.is_deleted = 0
                                            JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                              AND ps.is_deleted = 0
                                            WHERE  YEAR(tcg.work_start_date) < YEAR(ISNULL(@P_Start_Date, ps.pay_date)) 
                                                   AND YEAR(ISNULL(@P_Start_Date, ps.pay_date))  >= 2014) THEN
                                 1
                               ELSE
                                 0
                             END;*/
          SET @V_Cur_Data = 1/*CASE
                              WHEN EXISTS (SELECT 1
                                           FROM   #tmp_tch_id tch
                                           JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                   AND tcg.is_deleted = 0
                                           JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                             AND ps.is_deleted = 0
                                           WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date))
										   AND YEAR(ISNULL(@P_Start_Date, ps.pay_date)) >= 2014) THEN
                                1
                              ELSE
                                0
                            END;*/

          SELECT MIN(tcg.Work_Start_Date) AS minworkeddate,
                 @P_End_Date AS maxworkeddate
          INTO   #tmp_igpaydates
          FROM   #tmp_tch_id tc
		  JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tc.timecard_header_id AND tch.Is_Deleted=0
          JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
		  WHERE tcg.Work_Start_Date>='01/01/2014'

          DECLARE @minworkeddate DATE;
          DECLARE @maxworkeddate DATE;

          SELECT @minworkeddate = minworkeddate,
                 @maxworkeddate = maxworkeddate
          FROM   #tmp_igpaydates;

          DECLARE @i INT = 1;
		  DECLARE @prevyearscount INT=DATEDIFF(YEAR,@minworkeddate,@maxworkeddate)
		  DECLARE @p INT=1;


          CREATE TABLE #tmpyear
            (
               curyear   INT,
               preyear   INT,
               iteration INT,
               prev_data BIT
            );

			CREATE INDEX IX_#tmpyear_iteration ON #tmpyear(iteration) INCLUDE(curyear,preyear,prev_data)

		IF (@V_Prev_Data = 1 AND @prevyearscount>1)
		BEGIN
			WHILE(@p<@prevyearscount+1)
				BEGIN				
                      INSERT #tmpyear
                      SELECT YEAR(DATEADD(YEAR,1,@minworkeddate)),
                             YEAR(@minworkeddate),
                             1,
                             1;
							 
                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;
						

                      TRUNCATE TABLE #tmpyear;
					  SET @p=@p+1;
					  SET @minworkeddate=DATEADD(YEAR,1,@minworkeddate);
					
				END
				TRUNCATE TABLE #tmpyear;
                INSERT #tmpyear
                SELECT YEAR(ISNULL(@P_Start_Date, @maxworkeddate)),
                       YEAR(ISNULL(@P_Start_Date, @minworkeddate)) - 1,
                       2,
                       1; --sending iteration as 2 by default as the data is of current year
					   
                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;	
								
		END
          ELSE IF (@V_Prev_Data = 1)
            BEGIN
                WHILE (@i <= CASE
                               WHEN @V_Prev_Data = 1
                                    AND @V_Cur_Data = 1 THEN
                                 2
                               ELSE
                                 1
                             END)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(ISNULL(@P_Start_Date, @maxworkeddate)),
                             YEAR(ISNULL(@P_Start_Date, @minworkeddate)) - 1,
                             @i,
                             1;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      TRUNCATE TABLE #tmpyear;

                      SET @i = @i + 1;
                  END;
            END;
          ELSE
            BEGIN
                INSERT #tmpyear
                SELECT YEAR(ISNULL(@P_Start_Date, @maxworkeddate)),
                       YEAR(ISNULL(@P_Start_Date, @minworkeddate)) - 1,
                       2,
                       0; --sending iteration as 2 by default as the data is of current year
                -- Load weekly data
                EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;

                EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;
            END;

          -- Make Weekly data as processed
          UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
          SET    is_processed = 1
          WHERE  is_processed = 0
                 AND is_deleted = 0;

          -- Make TC as processed
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 1
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.timecard_header_id
          WHERE  tch.is_deleted = 0;
		
		IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
		DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

		IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
		DROP TABLE #employee_work_days
		
		IF OBJECT_ID('tempdb..#first_work_date_empwd') IS NOT NULL
		DROP TABLE #first_work_date_empwd
			
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;

GO 
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
                   JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.Timecard_Header_Id
            WHERE  tch.Is_Deleted = 0;

        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;


    END;
=======
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
            WHERE  tch.is_sick_time_processed = 1
                   AND @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR ps.eor_employee_id IN (SELECT *
                                                   FROM   #emp));
        END;

      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
            DROP TABLE #tmp_paysheet;

          IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
            DROP TABLE #tmpyear;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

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

          DECLARE @P_Start_Date DATETIME;
          DECLARE @P_End_Date DATETIME;
          DECLARE @P_Last_Run_Date DATETIME;
          DECLARE @V_Prev_Data BIT;
          DECLARE @V_Cur_Data BIT;

          SET @P_SSN = IIF((@P_SSN = ''
                             OR @P_SSN = ' '), NULL, @P_SSN);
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

      /*below if condition is for rerunning invoice groups and date range, required*/
          --IF (@P_Invoice_Group_Ids IS NULL
          --    AND @P_Start_Date IS NOT NULL
          --    AND @P_End_Date IS NULL)
          --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
          --  RETURN
          CREATE TABLE #tmp_invg_id
            (
               invoice_group_id BIGINT
            );

          SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                     + REPLACE( @P_Invoice_Group_Ids, ',', ' UNION ALL Select ' );

          EXEC sys.sp_executesql
            @Sql;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            );

          DECLARE @V_Day_Number INT = 0;

          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

          CREATE TABLE #tmp_paysheet
            (
               pay_sheet_id           BIGINT,
               eor_employee_id        BIGINT,
               pay_date               DATE,
               invoice_group_id       BIGINT,
               client_id              BIGINT,
               eor_id                 TINYINT,
               is_sick_time_processed BIT
            );

          INSERT INTO #tmp_paysheet
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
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
                     AND (@P_SSN IS NULL
                           OR ps.eor_employee_id IN (SELECT *
                                                     FROM   #emp))
                     AND (@P_Client_Id IS NULL
                           OR invg.client_id IN (SELECT *
                                                 FROM   #tmp_client_id))
          UNION ALL
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      ps.invoice_group_id IN (SELECT *
                                             FROM   #tmp_invg_id)
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.eor_employee_id IN (SELECT *
                                                     FROM   #emp))
                     AND (@P_Client_Id IS NULL
                           OR invg.client_id IN (SELECT *
                                                 FROM   #tmp_client_id));

          SELECT sph.client_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sph
          WHERE  sph.is_deleted = 0
          GROUP  BY
            sph.client_id,
            sph.eor_employee_id,
            sph.rule_id;

          SELECT *
          INTO   #tmp_prev_hours
          FROM   (SELECT sp.client_id,
                         sp.rule_id,
                         ps.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                  JOIN   #tmp_paysheet ps ON ps.eor_employee_id = sp.eor_employee_id
                                             AND ps.client_id = sp.client_id
                  WHERE  sp.total_worked_hours != 0
                  UNION ALL
                  SELECT sp.client_id,
                         a.rule_id,
                         a.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
                  JOIN   (SELECT spw.client_id,
                                 spw.eor_employee_id,
                                 sr.rule_id,
                                 MAX(spw.accrual_data_id) AS Accrual_Data_Id
                          FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data spw
                          JOIN   #tmp_paysheet ps ON ps.client_id = spw.client_id
                                                     AND ps.eor_employee_id = spw.eor_employee_id
                          JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.state = spw.work_state
                                                                      AND sr.city = spw.city
                          JOIN   CapsPay.Sick_Time_Accrual_Processed_Data spa ON spa.eor_employee_id = spw.eor_employee_id
                                                                                 AND spa.client_id = spw.client_id
                                                                                 AND spa.rule_id = sr.rule_id
                          WHERE  spa.total_worked_hours = 0
                                 AND spw.total_worked_hours != 0
                          GROUP  BY
                           spw.client_id,
                           spw.eor_employee_id,
                           sr.rule_id) AS a ON a.accrual_data_id = sp.accrual_data_id) AS b;

          SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
                 ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 ISNULL(DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))), 0) AS dg
          INTO   #tmp_for_rehiregapcheck
          FROM   #tmp_hist AS hist
          JOIN   (SELECT     ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id,
                             MIN(tcg.work_start_date) AS first_start_date
                  FROM       CapsPay.Ps_Pay_Sheet ps
                  JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                  JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
                  LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                            AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                            AND (tcg.work_start_date >= map.effective_date)
                  LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                                        AND sickRule.is_deleted = 0
                                                                        AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                              OR ISNULL(sickRule.city, '') = '')
                  WHERE      ps.is_deleted = 0
                             AND ig.is_sent_to_accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.eor_employee_id IN (SELECT *
                                                             FROM   #emp))
                             AND (@P_Client_Id IS NULL
                                   OR cpl.client_id IN (SELECT *
                                                        FROM   #tmp_client_id))
                  GROUP      BY
                   ig.client_id,
                   ps.eor_employee_id,
                   sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                            AND cur.eor_employee_id = hist.eor_employee_id
                                            AND cur.rule_id = hist.rule_id;

          DECLARE @yeprocess BIT = 1;

          IF @yeprocess = 1
            BEGIN
                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = IIF(t2.is_balance_carry_over = 1
                                                           AND t2.balance_carry_over_cap > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END <= t2.rehired_days)
                                                                 OR t2.is_carry_on_rehire = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year
                                                                                                        AND t2.max_accrual_per_year > 0 THEN
                                                                                                     IIF(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap,
                                                                                                     t2.max_accrual_per_year)
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap
                                                                                                 THEN
                                                                                                     t2.balance_carry_over_cap
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                       INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.rule_id
                       LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                  AND pt.client_id = t1.client_id
                                                                  AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist hist ON hist.client_id = t1.client_id
                                                   AND hist.eor_employee_id = t1.eor_employee_id
                                                   AND t2.is_deleted = 0
                                                   AND t1.is_deleted = 0
                WHERE  EXISTS (SELECT 1
                               FROM   CapsPay.Eo_Eor_Employee emp
                               JOIN   CapsPay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                             AND empm.is_deleted = 0
                               WHERE  t1.eor_employee_id = emp.eor_employee_id
                                      AND emp.is_deleted = 0
                                      AND (@P_SSN IS NULL
                                            OR emp.eor_employee_id IN (SELECT *
                                                                       FROM   #emp)))
                       AND (@P_Client_Id IS NULL
                             OR t1.client_id IN (SELECT *
                                                 FROM   #tmp_client_id));

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                             JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, ISNULL(IIF(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > sr.rehired_days
                                    AND sr.is_carry_on_rehire = 1
                                    AND EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee emp
                                                JOIN   CapsPay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                                              AND empm.is_deleted = 0
                                                WHERE  sp.eor_employee_id = emp.eor_employee_id
                                                       AND emp.is_deleted = 0
                                                       AND (@P_SSN IS NULL
                                                             OR emp.eor_employee_id IN (SELECT *
                                                                                        FROM   #emp)))
                                    AND (@P_Client_Id IS NULL
                                          OR sp.client_id IN (SELECT *
                                                              FROM   #tmp_client_id))) AS a ON a.client_id = sickproc.client_id
                                                                                               AND a.eor_employee_id = sickproc.eor_employee_id
                                                                                               AND a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;
            END;

          INSERT INTO #tmp_tch_id
          SELECT DISTINCT
                 tch.timecard_header_id,
                 ps.invoice_group_id,
                 tch.is_sick_time_processed
          FROM   CapsPay.Tc_Timecard_Header tch
          JOIN   #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                     AND ps.eor_employee_id = tch.eor_employee_id
          WHERE  tch.is_deleted = 0;

          /*
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 0
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/
          SET @V_Prev_Data = CASE
                               WHEN EXISTS (SELECT 1
                                            FROM   #tmp_tch_id tch
                                            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcg.is_deleted = 0
                                            JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                              AND ps.is_deleted = 0
                                            WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1
                                                   AND YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1 >= 2014) THEN
                                 1
                               ELSE
                                 0
                             END;
          SET @V_Cur_Data = CASE
                              WHEN EXISTS (SELECT 1
                                           FROM   #tmp_tch_id tch
                                           JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                   AND tcg.is_deleted = 0
                                           JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                             AND ps.is_deleted = 0
                                           WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date))) THEN
                                1
                              ELSE
                                0
                            END;

          SELECT MIN(ps.pay_date) AS minpaiddate,
                 MAX(ps.pay_date) AS maxpaiddate
          INTO   #tmp_igpaydates
          FROM   #tmp_paysheet tch
          JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                            AND ps.is_deleted = 0;

          DECLARE @minpaiddate DATE;
          DECLARE @maxpaiddate DATE;

          SELECT @minpaiddate = minpaiddate,
                 @maxpaiddate = maxpaiddate
          FROM   #tmp_igpaydates;

          DECLARE @i INT = 1;

          CREATE TABLE #tmpyear
            (
               curyear   INT,
               preyear   INT,
               iteration INT,
               prev_data BIT
            );

          IF (@V_Prev_Data = 1)
            BEGIN
                WHILE (@i <= CASE
                               WHEN @V_Prev_Data = 1
                                    AND @V_Cur_Data = 1 THEN
                                 2
                               ELSE
                                 1
                             END)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                             YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                             @i,
                             1;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      TRUNCATE TABLE #tmpyear;

                      SET @i = @i + 1;
                  END;
            END;
          ELSE
            BEGIN
                INSERT #tmpyear
                SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                       YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                       2,
                       0; --sending iteration as 2 by default as the data is of current year
                -- Load weekly data
                EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;

                EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;
            END;

          -- Make Weekly data as processed
          UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
          SET    is_processed = 1
          WHERE  is_processed = 0
                 AND is_deleted = 0;

          -- Make TC as processed
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 1
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.timecard_header_id
          WHERE  tch.is_deleted = 0;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;

GO 
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
                   JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.Timecard_Header_Id
            WHERE  tch.Is_Deleted = 0;

        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;


    END;
=======
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
            WHERE  tch.is_sick_time_processed = 1
                   AND @P_Is_Delete_Data = 1
                   AND (@P_SSN IS NULL
                         OR ps.eor_employee_id IN (SELECT *
                                                   FROM   #emp));
        END;

      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
            DROP TABLE #tmp_paysheet;

          IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
            DROP TABLE #tmpyear;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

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

          DECLARE @P_Start_Date DATETIME;
          DECLARE @P_End_Date DATETIME;
          DECLARE @P_Last_Run_Date DATETIME;
          DECLARE @V_Prev_Data BIT;
          DECLARE @V_Cur_Data BIT;

          SET @P_SSN = IIF((@P_SSN = ''
                             OR @P_SSN = ' '), NULL, @P_SSN);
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

      /*below if condition is for rerunning invoice groups and date range, required*/
          --IF (@P_Invoice_Group_Ids IS NULL
          --    AND @P_Start_Date IS NOT NULL
          --    AND @P_End_Date IS NULL)
          --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
          --  RETURN
          CREATE TABLE #tmp_invg_id
            (
               invoice_group_id BIGINT
            );

          SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                     + REPLACE( @P_Invoice_Group_Ids, ',', ' UNION ALL Select ' );

          EXEC sys.sp_executesql
            @Sql;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            );

          DECLARE @V_Day_Number INT = 0;

          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

          CREATE TABLE #tmp_paysheet
            (
               pay_sheet_id           BIGINT,
               eor_employee_id        BIGINT,
               pay_date               DATE,
               invoice_group_id       BIGINT,
               client_id              BIGINT,
               eor_id                 TINYINT,
               is_sick_time_processed BIT
            );

          INSERT INTO #tmp_paysheet
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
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
                     AND (@P_SSN IS NULL
                           OR ps.eor_employee_id IN (SELECT *
                                                     FROM   #emp))
                     AND (@P_Client_Id IS NULL
                           OR invg.client_id IN (SELECT *
                                                 FROM   #tmp_client_id))
          UNION ALL
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      ps.invoice_group_id IN (SELECT *
                                             FROM   #tmp_invg_id)
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.eor_employee_id IN (SELECT *
                                                     FROM   #emp))
                     AND (@P_Client_Id IS NULL
                           OR invg.client_id IN (SELECT *
                                                 FROM   #tmp_client_id));

          SELECT sph.client_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sph
          WHERE  sph.is_deleted = 0
          GROUP  BY
            sph.client_id,
            sph.eor_employee_id,
            sph.rule_id;

          SELECT *
          INTO   #tmp_prev_hours
          FROM   (SELECT sp.client_id,
                         sp.rule_id,
                         ps.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                  JOIN   #tmp_paysheet ps ON ps.eor_employee_id = sp.eor_employee_id
                                             AND ps.client_id = sp.client_id
                  WHERE  sp.total_worked_hours != 0
                  UNION ALL
                  SELECT sp.client_id,
                         a.rule_id,
                         a.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
                  JOIN   (SELECT spw.client_id,
                                 spw.eor_employee_id,
                                 sr.rule_id,
                                 MAX(spw.accrual_data_id) AS Accrual_Data_Id
                          FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data spw
                          JOIN   #tmp_paysheet ps ON ps.client_id = spw.client_id
                                                     AND ps.eor_employee_id = spw.eor_employee_id
                          JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.state = spw.work_state
                                                                      AND sr.city = spw.city
                          JOIN   CapsPay.Sick_Time_Accrual_Processed_Data spa ON spa.eor_employee_id = spw.eor_employee_id
                                                                                 AND spa.client_id = spw.client_id
                                                                                 AND spa.rule_id = sr.rule_id
                          WHERE  spa.total_worked_hours = 0
                                 AND spw.total_worked_hours != 0
                          GROUP  BY
                           spw.client_id,
                           spw.eor_employee_id,
                           sr.rule_id) AS a ON a.accrual_data_id = sp.accrual_data_id) AS b;

          SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
                 ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 ISNULL(DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))), 0) AS dg
          INTO   #tmp_for_rehiregapcheck
          FROM   #tmp_hist AS hist
          JOIN   (SELECT     ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id,
                             MIN(tcg.work_start_date) AS first_start_date
                  FROM       CapsPay.Ps_Pay_Sheet ps
                  JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                  JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
                  LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                            AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                            AND (tcg.work_start_date >= map.effective_date)
                  LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                                        AND sickRule.is_deleted = 0
                                                                        AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                              OR ISNULL(sickRule.city, '') = '')
                  WHERE      ps.is_deleted = 0
                             AND ig.is_sent_to_accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.eor_employee_id IN (SELECT *
                                                             FROM   #emp))
                             AND (@P_Client_Id IS NULL
                                   OR cpl.client_id IN (SELECT *
                                                        FROM   #tmp_client_id))
                  GROUP      BY
                   ig.client_id,
                   ps.eor_employee_id,
                   sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                            AND cur.eor_employee_id = hist.eor_employee_id
                                            AND cur.rule_id = hist.rule_id;

          DECLARE @yeprocess BIT = 1;

          IF @yeprocess = 1
            BEGIN
                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = IIF(t2.is_balance_carry_over = 1
                                                           AND t2.balance_carry_over_cap > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END <= t2.rehired_days)
                                                                 OR t2.is_carry_on_rehire = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year
                                                                                                        AND t2.max_accrual_per_year > 0 THEN
                                                                                                     IIF(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap,
                                                                                                     t2.max_accrual_per_year)
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap
                                                                                                 THEN
                                                                                                     t2.balance_carry_over_cap
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                       INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.rule_id
                       LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                  AND pt.client_id = t1.client_id
                                                                  AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist hist ON hist.client_id = t1.client_id
                                                   AND hist.eor_employee_id = t1.eor_employee_id
                                                   AND t2.is_deleted = 0
                                                   AND t1.is_deleted = 0
                WHERE  EXISTS (SELECT 1
                               FROM   CapsPay.Eo_Eor_Employee emp
                               JOIN   CapsPay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                             AND empm.is_deleted = 0
                               WHERE  t1.eor_employee_id = emp.eor_employee_id
                                      AND emp.is_deleted = 0
                                      AND (@P_SSN IS NULL
                                            OR emp.eor_employee_id IN (SELECT *
                                                                       FROM   #emp)))
                       AND (@P_Client_Id IS NULL
                             OR t1.client_id IN (SELECT *
                                                 FROM   #tmp_client_id));

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                             JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, ISNULL(IIF(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > sr.rehired_days
                                    AND sr.is_carry_on_rehire = 1
                                    AND EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee emp
                                                JOIN   CapsPay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                                              AND empm.is_deleted = 0
                                                WHERE  sp.eor_employee_id = emp.eor_employee_id
                                                       AND emp.is_deleted = 0
                                                       AND (@P_SSN IS NULL
                                                             OR emp.eor_employee_id IN (SELECT *
                                                                                        FROM   #emp)))
                                    AND (@P_Client_Id IS NULL
                                          OR sp.client_id IN (SELECT *
                                                              FROM   #tmp_client_id))) AS a ON a.client_id = sickproc.client_id
                                                                                               AND a.eor_employee_id = sickproc.eor_employee_id
                                                                                               AND a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;
            END;

          INSERT INTO #tmp_tch_id
          SELECT DISTINCT
                 tch.timecard_header_id,
                 ps.invoice_group_id,
                 tch.is_sick_time_processed
          FROM   CapsPay.Tc_Timecard_Header tch
          JOIN   #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                     AND ps.eor_employee_id = tch.eor_employee_id
          WHERE  tch.is_deleted = 0;

          /*
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 0
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/
          SET @V_Prev_Data = CASE
                               WHEN EXISTS (SELECT 1
                                            FROM   #tmp_tch_id tch
                                            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcg.is_deleted = 0
                                            JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                              AND ps.is_deleted = 0
                                            WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1
                                                   AND YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1 >= 2014) THEN
                                 1
                               ELSE
                                 0
                             END;
          SET @V_Cur_Data = CASE
                              WHEN EXISTS (SELECT 1
                                           FROM   #tmp_tch_id tch
                                           JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                   AND tcg.is_deleted = 0
                                           JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                             AND ps.is_deleted = 0
                                           WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date))) THEN
                                1
                              ELSE
                                0
                            END;

          SELECT MIN(ps.pay_date) AS minpaiddate,
                 MAX(ps.pay_date) AS maxpaiddate
          INTO   #tmp_igpaydates
          FROM   #tmp_paysheet tch
          JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                            AND ps.is_deleted = 0;

          DECLARE @minpaiddate DATE;
          DECLARE @maxpaiddate DATE;

          SELECT @minpaiddate = minpaiddate,
                 @maxpaiddate = maxpaiddate
          FROM   #tmp_igpaydates;

          DECLARE @i INT = 1;

          CREATE TABLE #tmpyear
            (
               curyear   INT,
               preyear   INT,
               iteration INT,
               prev_data BIT
            );

          IF (@V_Prev_Data = 1)
            BEGIN
                WHILE (@i <= CASE
                               WHEN @V_Prev_Data = 1
                                    AND @V_Cur_Data = 1 THEN
                                 2
                               ELSE
                                 1
                             END)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                             YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                             @i,
                             1;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      TRUNCATE TABLE #tmpyear;

                      SET @i = @i + 1;
                  END;
            END;
          ELSE
            BEGIN
                INSERT #tmpyear
                SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                       YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                       2,
                       0; --sending iteration as 2 by default as the data is of current year
                -- Load weekly data
                EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;

                EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;
            END;

          -- Make Weekly data as processed
          UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
          SET    is_processed = 1
          WHERE  is_processed = 0
                 AND is_deleted = 0;

          -- Make TC as processed
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 1
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.timecard_header_id
          WHERE  tch.is_deleted = 0;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;

GO 
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
