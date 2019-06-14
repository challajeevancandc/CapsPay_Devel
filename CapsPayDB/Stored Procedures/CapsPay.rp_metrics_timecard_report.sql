CREATE PROCEDURE CapsPay.rp_metrics_timecard_report @P_Product_Line_Id VARCHAR(MAX),
                                                    @P_Created_On_From DATE,
                                                    @P_Created_On_To   DATE,
													@P_Eor_Id		   TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

	  DECLARE @Sql NVARCHAR(MAX);

      IF @P_Created_On_To IS NULL
         AND @P_Created_On_From IS NOT NULL
        SET @P_Created_On_To=@P_Created_On_From

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_count') IS NOT NULL
        DROP TABLE #tmp_count

      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross

      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      IF OBJECT_ID('tempdb..#tmp_Product_Line_Id') IS NOT NULL
        DROP TABLE #tmp_Product_Line_Id


      CREATE TABLE #tmp_Product_Line_Id
        (
           Product_Line_Id INT
        )

      SET @Sql='INSERT INTO #tmp_Product_Line_Id Select '
               + REPLACE(@P_Product_Line_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_keys
        (
           timecard_header_id BIGINT PRIMARY KEY,
           office             INT,
           created_by         INT,
           week_ending        DATE,
           is_etc_batch       BIT
        )

      CREATE TABLE #tmp_count
        (
           week_ending               DATE,
           office                    INT,
           [internal timecard count] BIGINT,
           [external timecard count] BIGINT,
           [etc timecard count]      BIGINT
        )

      CREATE INDEX IX_week_ending_#tmp_count
        ON #tmp_count(week_ending)
        INCLUDE([Internal Timecard Count], [External Timecard Count], [ETC Timecard Count])

      CREATE TABLE #tmp_gross_details
        (
           week_ending               DATE,
           office                    INT,
           [internal timecard gross] DECIMAL(36, 2),
           [external timecard gross] DECIMAL(36, 2),
           [etc timecard gross]      DECIMAL(36, 2)
        )

      CREATE INDEX IX_week_ending_#tmp_gross_details
        ON #tmp_gross_details(week_ending)
        INCLUDE([Internal Timecard Gross], [External Timecard Gross], [ETC Timecard Gross])

      CREATE TABLE #tmp_gross
        (
           week_ending               DATE,
           office                    INT,
           [internal timecard gross] DECIMAL(36, 2),
           [external timecard gross] DECIMAL(36, 2),
           [etc timecard gross]      DECIMAL(36, 2)
        )

      CREATE INDEX IX_week_ending_#tmp_gross
        ON #tmp_gross(week_ending)
        INCLUDE([Internal Timecard Gross], [External Timecard Gross], [ETC Timecard Gross])

      INSERT INTO #tmp_keys
      SELECT     tch.timecard_header_id,
                 pb.office_id,
                 tch.created_by,
                 CONVERT(DATE, DATEADD(DAY, 7 - DATEPART(WEEKDAY, isnull(tch.created_on, tch.updated_on)), isnull(tch.created_on, tch.updated_on))),
                 pb.is_etc_batch
      FROM       CapsPay.Tc_Timecard_Header tch
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      WHERE      @P_Product_Line_Id IS NULL
				 AND cl.Eor_Id=@P_Eor_Id				 
                 AND (@P_Created_On_From IS NULL
                       OR (isnull(tch.created_on, tch.updated_on) >= @P_Created_On_From
                           AND isnull(tch.created_on, tch.updated_on) <= @P_Created_On_To))
                 AND pb.office_id IN (1, 3) /* As per ticket # 7222, this report data is limited to offices LA(Office ID 1) and NY(Office ID 3)*/
				 AND ISNULL(pb.Batch_Type,'')!='Adjustment'
				 AND ISNULL(pb.Batch_Type,'')!='Reissue-Checks'


      INSERT INTO #tmp_keys
      SELECT     tch.timecard_header_id,
                 pb.office_id,
                 tch.created_by,
                 CONVERT(DATE, DATEADD(DAY, 7 - DATEPART(WEEKDAY, isnull(tch.created_on, tch.updated_on)), isnull(tch.created_on, tch.updated_on))),
                 pb.is_etc_batch
      FROM       CapsPay.Tc_Timecard_Header tch
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN  CapsPay.Ax_Product_Line projprodline ON projprodline.product_line_id = proj.product_line_id
                                                         AND projprodline.is_deleted = 0
      LEFT JOIN  CapsPay.Ax_Product_Line clprodline ON clprodline.product_line_id = cl.product_line_id
                                                       AND clprodline.is_deleted = 0
      WHERE      @P_Product_Line_Id IS NOT NULL
				 AND cl.Eor_Id=@P_Eor_Id
                 AND COALESCE(projprodline.product_line_id, clprodline.product_line_id, 0) in (SELECT * FROM #tmp_Product_Line_Id)
                 AND (@P_Created_On_From IS NULL
                       OR (isnull(tch.created_on, tch.updated_on) >= @P_Created_On_From
                           AND isnull(tch.created_on, tch.updated_on) <= @P_Created_On_To))
                 AND pb.office_id IN (1, 3) /* As per ticket # 7222, this report data is limited to offices LA(Office ID 1) and NY(Office ID 3)*/
				 AND ISNULL(pb.Batch_Type,'')!='Adjustment'
				 AND ISNULL(pb.Batch_Type,'')!='Reissue-Checks'

      INSERT INTO #tmp_count
      SELECT     tk.week_ending,
                 tk.office,
                 SUM(CASE
                       WHEN usr.client_id IS NULL
                            AND tk.is_etc_batch = 0 THEN
                         1
                       ELSE
                         0
                     END) AS [Internal Timecard Count],
                 SUM(CASE
                       WHEN usr.client_id IS NOT NULL
                            AND tk.is_etc_batch = 0 THEN
                         1
                       ELSE
                         0
                     END) AS [External Timecard Count],
                 SUM(CASE
                       WHEN tk.is_etc_batch = 1 THEN
                         1
                       ELSE
                         0
                     END) AS [ETC Timecard Count]
      FROM       #tmp_keys tk
      INNER JOIN CapsPay.Sys_Security_User usr ON tk.created_by = usr.security_user_id
                                                  AND usr.is_deleted = 0
      GROUP      BY
        tk.week_ending,
        tk.office

      INSERT INTO #tmp_gross_details
      SELECT     tk.week_ending,
                 tk.office,
                 SUM(CASE
                       WHEN usr.client_id IS NULL
                            AND tk.is_etc_batch = 0 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END) AS [Internal Timecard Gross],
                 SUM(DISTINCT CASE
                                WHEN usr.client_id IS NOT NULL
                                     AND tk.is_etc_batch = 0 THEN
                                  tcg.g_gross
                                ELSE
                                  0
                              END) AS [External Timecard Gross],
                 SUM(DISTINCT CASE
                                WHEN tk.is_etc_batch = 1 THEN
                                  tcg.g_gross
                                ELSE
                                  0
                              END) AS [ETC Timecard Gross]
      FROM       #tmp_keys tk
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tk.timecard_header_id
                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Sys_Security_User usr ON tk.created_by = usr.security_user_id
                                                  AND usr.is_deleted = 0
      GROUP      BY
        tk.week_ending,
        tk.office
      UNION ALL
      SELECT     tk.week_ending,
                 tk.office,
                 SUM(CASE
                       WHEN usr.client_id IS NULL
                            AND tk.is_etc_batch = 0 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END) AS [Internal Timecard Gross],
                 SUM(CASE
                       WHEN usr.client_id IS NOT NULL
                            AND tk.is_etc_batch = 0 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END) AS [External Timecard Gross],
                 SUM(CASE
                       WHEN tk.is_etc_batch = 1 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END) AS [ETC Timecard Gross]
      FROM       #tmp_keys tk
      INNER JOIN CapsPay.Tc_Expense tcg ON tcg.timecard_header_id = tk.timecard_header_id
                                           AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Sys_Security_User usr ON tk.created_by = usr.security_user_id
                                                  AND usr.is_deleted = 0
      GROUP      BY
        tk.week_ending,
        tk.office
      UNION ALL
      SELECT     tk.week_ending,
                 tk.office,
                 SUM(CASE
                       WHEN usr.client_id IS NULL
                            AND tk.is_etc_batch = 0 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END) AS [Internal Timecard Gross],
                 SUM(CASE
                       WHEN usr.client_id IS NOT NULL
                            AND tk.is_etc_batch = 0 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END) AS [External Timecard Gross],
                 SUM(CASE
                       WHEN tk.is_etc_batch = 1 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END) AS [ETC Timecard Gross]
      FROM       #tmp_keys tk
      INNER JOIN CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = tk.timecard_header_id
                                             AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Sys_Security_User usr ON tk.created_by = usr.security_user_id
                                                  AND usr.is_deleted = 0
      GROUP      BY
        tk.week_ending,
        tk.office

      INSERT INTO #tmp_gross
      SELECT week_ending,
             office,
             SUM([internal timecard gross]) AS [Internal Timecard Gross],
             SUM([external timecard gross]) AS [External Timecard Gross],
             SUM([etc timecard gross]) AS [ETC Timecard Gross]
      FROM   #tmp_gross_details
      GROUP  BY
        week_ending,
        office

      SELECT     tc.week_ending AS weekEnding,
                 ofc.office_abrev AS officeAbbrev,
                 tc.[internal timecard count] AS internalTimecardCount,
                 tg.[internal timecard gross] AS internalTimecardGross,
                 tc.[external timecard count] AS externalTimecardCount,
                 tg.[external timecard gross] AS externalTimecardGross,
                 tc.[etc timecard count] AS etcTimecardCount,
                 tg.[etc timecard gross] AS etcTimecardGross
      INTO       #tmp_pre_results
      FROM       #tmp_count tc
      INNER JOIN #tmp_gross tg ON tg.week_ending = tc.week_ending
                                  AND tg.office = tc.office
      INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = tc.office

      CREATE TABLE #tmp_results
        (
           weekending              DATE,
           lainternaltimecardcount BIGINT,
           lainternaltimecardgross DECIMAL(36, 2),
           laexternaltimecardcount BIGINT,
           laexternaltimecardgross DECIMAL(36, 2),
           laetctimecardcount      BIGINT,
           laetctimecardgross      DECIMAL(36, 2),
           nyinternaltimecardcount BIGINT,
           nyinternaltimecardgross DECIMAL(36, 2),
           nyexternaltimecardcount BIGINT,
           nyexternaltimecardgross DECIMAL(36, 2),
           nyetctimecardcount      BIGINT,
           nyetctimecardgross      DECIMAL(36, 2)
        )

      INSERT INTO #tmp_results
                  (weekending)
      SELECT DISTINCT
             week_ending
      FROM   #tmp_count

      UPDATE Results
      SET    results.lainternaltimecardcount = preresults.internaltimecardcount,
             results.lainternaltimecardgross = internaltimecardgross,
             results.laexternaltimecardcount = externaltimecardcount,
             results.laexternaltimecardgross = externaltimecardgross,
             results.laetctimecardcount = etctimecardcount,
             results.laetctimecardgross = etctimecardgross
      FROM   #tmp_results results
             JOIN #tmp_pre_results preresults ON preresults.weekending = results.weekending
      WHERE  preresults.officeabbrev = 'LA'

      UPDATE Results
      SET    results.nyinternaltimecardcount = preresults.internaltimecardcount,
             results.nyinternaltimecardgross = internaltimecardgross,
             results.nyexternaltimecardcount = externaltimecardcount,
             results.nyexternaltimecardgross = externaltimecardgross,
             results.nyetctimecardcount = etctimecardcount,
             results.nyetctimecardgross = etctimecardgross
      FROM   #tmp_results results
             JOIN #tmp_pre_results preresults ON preresults.weekending = results.weekending
      WHERE  preresults.officeabbrev = 'NY'

      UPDATE Results
      SET    results.lainternaltimecardcount = isnull(Results.lainternaltimecardcount, 0),
             results.lainternaltimecardgross = isnull(Results.lainternaltimecardgross, 0),
             results.laexternaltimecardcount = isnull(Results.laexternaltimecardcount, 0),
             results.laexternaltimecardgross = isnull(Results.laexternaltimecardgross, 0),
             results.laetctimecardcount = isnull(Results.laetctimecardcount, 0),
             results.laetctimecardgross = isnull(Results.laetctimecardgross, 0),
             results.nyinternaltimecardcount = isnull(Results.nyinternaltimecardcount, 0),
             results.nyinternaltimecardgross = isnull(Results.nyinternaltimecardgross, 0),
             results.nyexternaltimecardcount = isnull(Results.nyexternaltimecardcount, 0),
             results.nyexternaltimecardgross = isnull(Results.nyexternaltimecardgross, 0),
             results.nyetctimecardcount = isnull(Results.nyetctimecardcount, 0),
             results.nyetctimecardgross = isnull(Results.nyetctimecardgross, 0)
      FROM   #tmp_results results

      SELECT *
      FROM   #tmp_results

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_count') IS NOT NULL
        DROP TABLE #tmp_count

      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross

      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results
  END