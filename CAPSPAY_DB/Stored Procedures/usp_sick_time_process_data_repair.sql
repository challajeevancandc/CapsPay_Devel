SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_process_data_repair]
    @P_Invoice_Group_Ids VARCHAR(MAX) ,
    @P_Rerun_Start_Date VARCHAR(100) ,
    @P_Rerun_End_Date VARCHAR(100),
	@P_SSN VARCHAR(20),
	@P_Client_Id VARCHAR(1000),
	@P_Is_Delete_Data BIT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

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

			   DECLARE @Sql NVARCHAR(MAX);

            CREATE TABLE #tmp_client_id
                (
                    client_id BIGINT
                );

            SET @Sql = 'INSERT INTO #tmp_client_id Select '
                       + REPLACE(
                                    @P_Client_Id ,
                                    ',' ,
                                    ' UNION ALL Select '
                                );

            EXEC sys.sp_executesql @Sql;

		IF ( @P_Client_Id IS NOT NULL )
			BEGIN
				DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
				WHERE Client_Id in (select * From #tmp_client_id) AND @P_Is_Delete_Data=1;
				DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
				WHERE Client_Id in (select * From #tmp_client_id) AND @P_Is_Delete_Data=1;
				DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
				WHERE Client_Id in (select * From #tmp_client_id) AND @P_Is_Delete_Data=1;

				UPDATE tch SET tch.Is_Sick_Time_Processed=0
				FROM CapsPay.Tc_Timecard_Header tch
				JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
				JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
				JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
				WHERE tch.Is_Sick_Time_Processed=1 AND proj.Client_Id in (select * From #tmp_client_id) AND @P_Is_Delete_Data=1;
			END;
		ELSE
			BEGIN
				DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data WHERE @P_Is_Delete_Data=1;
				DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data WHERE @P_Is_Delete_Data=1;
				DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised WHERE @P_Is_Delete_Data=1;

				UPDATE tch SET tch.Is_Sick_Time_Processed=0
				FROM CapsPay.Tc_Timecard_Header tch
				JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
				JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
				JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
				WHERE tch.Is_Sick_Time_Processed=1 AND @P_Is_Delete_Data=1;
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
								   AND (@P_Client_Id IS NULL OR invg.Client_Id in (select * From #tmp_client_id))
							   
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
								   AND (@P_Client_Id IS NULL OR invg.Client_Id in (select * From #tmp_client_id))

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
								   AND (@P_Client_Id IS NULL OR cpl.Client_Id in (select * From #tmp_client_id))
                            GROUP BY ig.Client_Id ,
                                     ps.Eor_Employee_Id,sickRule.Rule_Id
                        ) cur ON cur.Client_Id = hist.Client_Id
                                 AND cur.Eor_Employee_Id = hist.Eor_Employee_Id AND cur.Rule_Id = hist.rule_id;

            DECLARE @yeprocess BIT = 1;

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
										   AND (@P_Client_Id IS NULL OR t1.Client_Id in (select * From #tmp_client_id))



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
															AND (@P_Client_Id IS NULL OR sp.Client_Id in (select * From #tmp_client_id))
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
            SET    tch.Is_Sick_Time_Processed = 0
            FROM   CapsPay.Tc_Timecard_Header tch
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
                            EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
																							 @P_Invoice_Group_Ids ,
                                                                                             @P_Rerun_Start_Date ,
                                                                                             @P_Rerun_End_Date;

                            EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair] @P_Invoice_Group_Ids ,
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
                    EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair] @P_Invoice_Group_Ids ,
                                                                                     @P_Rerun_Start_Date ,
                                                                                     @P_Rerun_End_Date;

                    EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair] @P_Invoice_Group_Ids ,
                                                                   @P_Rerun_Start_Date ,
                                                                   @P_Rerun_End_Date;
                END;

            -- Make Weekly data as processed
            UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            SET    Is_Processed = 1
            WHERE  Is_Processed = 0
                   AND is_deleted = 0;

            -- Make TC as processed
            UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 1
            FROM   CapsPay.Tc_Timecard_Header tch
                   JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.Timecard_Header_Id
            WHERE  tch.Is_Deleted = 0;

        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;


    END;