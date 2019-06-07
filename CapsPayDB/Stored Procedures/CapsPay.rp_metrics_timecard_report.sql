CREATE PROCEDURE CapsPay.rp_metrics_timecard_report @P_Product_Line_Id INT,
                                                    @P_Created_On_From DATE,
                                                    @P_Created_On_To   DATE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_count') IS NOT NULL
        DROP TABLE #tmp_count

      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross

      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details

      CREATE TABLE #tmp_keys
        (
           timecard_header_id BIGINT PRIMARY KEY,
		   office			  INT,
           created_by         INT,
           week_ending        DATE,
           is_etc_batch       BIT
        )

      CREATE TABLE #tmp_count
        (
           week_ending               DATE,
		   office			  INT,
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
		   office			  INT,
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
		   office			  INT,
           [internal timecard gross] DECIMAL(36, 2),
           [external timecard gross] DECIMAL(36, 2),
           [etc timecard gross]      DECIMAL(36, 2)
        )

      CREATE INDEX IX_week_ending_#tmp_gross
        ON #tmp_gross(week_ending)
        INCLUDE([Internal Timecard Gross], [External Timecard Gross], [ETC Timecard Gross])

      INSERT INTO #tmp_keys
      SELECT     tch.timecard_header_id,pb.Office_Id,
                 tch.created_by,
                 CONVERT(DATE, DATEADD(DAY, 7 - DATEPART(WEEKDAY, ISNULL(tch.created_on,tch.Updated_On)), ISNULL(tch.created_on,tch.Updated_On))),
                 pb.is_etc_batch
      FROM       CapsPay.Tc_Timecard_Header tch
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      WHERE      @P_Product_Line_Id IS NULL
                 AND (@P_Created_On_From IS NULL
                       OR (ISNULL(tch.created_on,tch.Updated_On) >= @P_Created_On_From
                           AND ISNULL(tch.created_on,tch.Updated_On) <= @P_Created_On_To))

      INSERT INTO #tmp_keys
      SELECT     tch.timecard_header_id,pb.Office_Id,
                 tch.created_by,
                 CONVERT(DATE, DATEADD(DAY, 7 - DATEPART(WEEKDAY, ISNULL(tch.created_on,tch.Updated_On)), ISNULL(tch.created_on,tch.Updated_On))),
                 pb.is_etc_batch
      FROM       CapsPay.Tc_Timecard_Header tch
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  CapsPay.Ax_Product_Line clprodline ON clprodline.product_line_id = cl.product_line_id
                                                       AND clprodline.is_deleted = 0
      LEFT JOIN  CapsPay.Ax_Product_Line projprodline ON projprodline.product_line_id = cl.product_line_id
                                                         AND projprodline.is_deleted = 0
      WHERE      @P_Product_Line_Id IS NOT NULL
                 AND COALESCE(projprodline.product_line_id, clprodline.product_line_id, 0) = @P_Product_Line_Id
                 AND (@P_Created_On_From IS NULL
                       OR (ISNULL(tch.created_on,tch.Updated_On) >= @P_Created_On_From
                           AND ISNULL(tch.created_on,tch.Updated_On) <= @P_Created_On_To))

      INSERT INTO #tmp_count
      SELECT     tk.week_ending,tk.office,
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
        tk.week_ending,tk.office

      INSERT INTO #tmp_gross_details
      SELECT     tk.week_ending,tk.office,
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
        tk.week_ending,tk.office
      UNION ALL
      SELECT     tk.week_ending,tk.office,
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
        tk.week_ending,tk.office
      UNION ALL
      SELECT     tk.week_ending,tk.office,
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
        tk.week_ending,tk.office

      INSERT INTO #tmp_gross
      SELECT week_ending,office,
             SUM([internal timecard gross]) AS [Internal Timecard Gross],
             SUM([external timecard gross]) AS [External Timecard Gross],
             SUM([etc timecard gross]) AS [ETC Timecard Gross]
      FROM   #tmp_gross_details
      GROUP  BY
        week_ending,office

      SELECT     tc.week_ending AS weekEnding,ofc.Office_Abrev AS officeAbbrev,
                 tc.[internal timecard count] AS internalTimecardCount,
                 tg.[internal timecard gross] AS internalTimecardGross,
                 tc.[external timecard count] AS externalTimecardCount,
                 tg.[external timecard gross] AS externalTimecardGross,
                 tc.[etc timecard count] AS etcTimecardCount,
                 tg.[etc timecard gross] AS etcTimecardGross
      FROM       #tmp_count tc
      INNER JOIN #tmp_gross tg ON tg.week_ending = tc.week_ending AND tg.office = tc.office
	  INNER JOIN CapsPay.Ax_Office ofc ON ofc.Office_Id=tc.office

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_count') IS NOT NULL
        DROP TABLE #tmp_count

      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross

      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details
  END 
