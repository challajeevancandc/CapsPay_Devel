SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_sui_stats] (@P_Quarter_Start_Date DATETIME,
                                                       @P_Quarter_End_Date   DATETIME,
                                                       @P_E_Mail_List        VARCHAR(Max),
                                                       @P_User_Id            BIGINT)
AS
  BEGIN
  /* step #2 */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE
        @Month1_Start  DATETIME,
        @Month1_End    DATETIME,
        @Month1_Day_7  DATETIME,
        @Month1_Day_17 DATETIME;
      DECLARE
        @Month2_Start  DATETIME,
        @Month2_End    DATETIME,
        @Month2_Day_7  DATETIME,
        @Month2_Day_17 DATETIME;
      DECLARE
        @Month3_Start  DATETIME,
        @Month3_End    DATETIME,
        @Month3_Day_7  DATETIME,
        @Month3_Day_17 DATETIME;
      DECLARE
        @Month1 SMALLINT,
        @Month2 SMALLINT,
        @Month3 SMALLINT;
      DECLARE
        @Eor        SMALLINT,
        @Mastercode VARCHAR(20),
        @Work_State VARCHAR(2);
      DECLARE
        @Taxsubtype    VARCHAR(50),
        @Which_Quarter INT,
        @Pay_Year      CHAR(4);

      /* ---------------[ begin: set these variables ]------------------- */
      SET @Month1_Start = @P_Quarter_Start_Date
      SET @Eor = NULL; -- SET TO NULL to run both Caps and PALLC at the same time
      SET @Work_State = NULL; -- SET TO 'IL' when running Illinois monthly

      /* ---------------[ end ]------------------- */
      SELECT @Mastercode = mastertax_code
      FROM   [CapsPay].Aa_Eor (Nolock)
      WHERE  eor_id = @Eor;

      SET @Taxsubtype = 'ER_SUTA-000';
      SET @Which_Quarter = DATEPART(Quarter, @Month1_Start);
      SET @Pay_Year = CONVERT(CHAR(4), DATEPART(Year, @Month1_Start));
      SET @Month1_Day_7 = DATEADD(Day, 6, @Month1_Start);
      SET @Month1_Day_17 = DATEADD(Day, 16, @Month1_Start);
      SET @Month1_End = DATEADD(M, 1, @Month1_Start);
      SET @Month1_End = DATEADD(Ms, -10, @Month1_End);
      SET @Month1 = MONTH(@Month1_Start);
      SET @Month2_Start = DATEADD(M, 1, @Month1_Start);
      SET @Month2_Day_7 = DATEADD(Day, 6, @Month2_Start);
      SET @Month2_Day_17 = DATEADD(Day, 16, @Month2_Start);
      SET @Month2_End = DATEADD(M, 1, @Month1_End);
      SET @Month2_End = DATEADD(Ms, -10, @Month2_End);
      SET @Month2 = MONTH(@Month2_Start);
      SET @Month3_Start = DATEADD(M, 2, @Month1_Start);
      SET @Month3_Day_7 = DATEADD(Day, 6, @Month3_Start);
      SET @Month3_Day_17 = DATEADD(Day, 16, @Month3_Start);
      SET @Month3_End = DATEADD(M, 2, @Month1_End);
      SET @Month3_End = DATEADD(Ms, -10, @Month3_End);
      SET @Month3 = MONTH(@Month3_Start);

      IF OBJECT_ID('tempdb..#zz_month1') IS NOT NULL
        DROP TABLE #zz_month1

      IF OBJECT_ID('tempdb..#zz_month2') IS NOT NULL
        DROP TABLE #zz_month2

      IF OBJECT_ID('tempdb..#zz_month3') IS NOT NULL
        DROP TABLE #zz_month3

      IF OBJECT_ID('tempdb..#zz_month1_final') IS NOT NULL
        DROP TABLE #zz_month1_final

      IF OBJECT_ID('tempdb..#zz_month2_final') IS NOT NULL
        DROP TABLE #zz_month2_final

      IF OBJECT_ID('tempdb..#zz_month3_final') IS NOT NULL
        DROP TABLE #zz_month3_final

      IF OBJECT_ID('tempdb..#zz_employee_list') IS NOT NULL
        DROP TABLE #zz_employee_list

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#sui_stats') IS NOT NULL
        DROP TABLE #sui_stats;

      CREATE TABLE #zz_month1
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           timecard_type     VARCHAR(5),
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT
        );

      CREATE TABLE #zz_month2
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           timecard_type     VARCHAR(5),
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT
        );

      CREATE TABLE #zz_month3
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           timecard_type     VARCHAR(5),
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT
        );

      CREATE TABLE #zz_month1_final
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT
        );

      CREATE TABLE #zz_month2_final
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT
        );

      CREATE TABLE #zz_month3_final
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT
        );

      CREATE TABLE #zz_employee_list
        (
           eor_employee_id BIGINT
        );

      CREATE TABLE #sui_stats
        (
           eor_id          BIGINT,
           mastertax_eor   VARCHAR(10),
           eor_employee_id BIGINT,
           ssn             VARCHAR(10),
           state           VARCHAR(2),
           pay_year        INT,
           month_1_days    INT,
           month_1_hours   DECIMAL(20, 2),
           month_1         INT,
           month_1_day_12  INT,
           month_2_days    INT,
           month_2_hours   DECIMAL(20, 2),
           month_2         INT,
           month_2_day_12  INT,
           month_3_days    INT,
           month_3_hours   DECIMAL(20, 2),
           month_3         INT,
           month_3_day_12  INT
        );

      INSERT INTO #zz_month1
      SELECT     ig.eor_id,
                 sheet.eor_employee_id,
                 tt.timecard_type,
                 -- SUBSTRING(taxType.mastertax_code, 1, 2) AS state,
                 tax.state,
                 CASE
                   WHEN (tt.timecard_type = 'HRC'
                         AND pcg.work_end_date != pcg.work_start_date) THEN
                     DATEDIFF(D, pcg.work_end_date, pcg.work_start_date)
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN (isnull(pcg.actual_work_hours, 0) != 0
                                             OR (tch.rate_units = 'H'
                                                 AND isnull(pcg.g_hours, 0) != 0)) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS work_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(CASE
                       WHEN pcg.work_start_date BETWEEN @Month1_Day_7 AND @Month1_Day_17
                             OR pcg.work_end_date BETWEEN @Month1_Day_7 AND @Month1_Day_17 THEN
                         1
                       ELSE
                         0
                     END) AS work_7_to_17
      FROM       [capspay].Ps_Pay_Sheet sheet (Nolock)
      LEFT JOIN  [CapsPay].Aa_Employee_Type (Nolock) et ON sheet.employee_type_id = et.employee_type_id
                                                           AND sheet.is_deleted = 0
                                                           AND et.is_deleted = 0
                                                           AND et.employee_type != 'CORP'
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = sheet.eor_employee_id
                                                          AND eo.is_deleted = 0
      INNER JOIN [capspay].Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
                                                           AND ig.is_deleted = 0
      INNER JOIN [capspay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                              AND tch.is_deleted = 0
      INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tch.timecard_type_id = tt.timecard_type_id
                                                           AND tt.is_deleted = 0
      INNER JOIN [capspay].Tc_Timecard_Gross pcg (Nolock) ON pcg.timecard_header_id = tch.timecard_header_id
                                                             AND pcg.is_deleted = 0
      INNER JOIN [capspay].Ps_Eor_Tax tax (Nolock) ON tch.timecard_header_id = tax.timecard_header_id
                                                      AND tax.is_deleted = 0
      INNER JOIN [capspay].Pr_Tax_Type taxType (Nolock) ON tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
                                                           AND (taxType.tax_type LIKE concat('%', @Taxsubtype, '%'))
      WHERE      sheet.is_deleted = 0
                 AND eo.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND pcg.is_deleted = 0
                 AND tax.is_deleted = 0
                 AND taxType.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND sheet.pay_date BETWEEN @Month1_Start AND @Month1_End
      -- AND SUBSTRING(taxType.tax_type, 13, 11) = @taxSubType
      -- AND ig.eor_id = 1
      --           AND eo.Employee_Type_Id != 2
      --           AND pcg.work_state = 'IL'
      GROUP      BY
        ig.eor_id,
        sheet.eor_employee_id,
        tt.timecard_type,
        -- SUBSTRING(taxType.mastertax_code, 1, 2),
        tax.state,
        pcg.work_start_date,
        pcg.work_end_date;

      -- Month 2 data
      INSERT INTO #zz_month2
      SELECT     ig.eor_id,
                 sheet.eor_employee_id,
                 tt.timecard_type,
                 -- SUBSTRING(taxType.mastertax_code, 1, 2) AS state,
                 tax.state,
                 CASE
                   WHEN (tt.timecard_type = 'HRC'
                         AND pcg.work_end_date != pcg.work_start_date) THEN
                     DATEDIFF(D, pcg.work_end_date, pcg.work_start_date)
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN (isnull(pcg.actual_work_hours, 0) != 0
                                             OR (tch.rate_units = 'H'
                                                 AND isnull(pcg.g_hours, 0) != 0)) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS work_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(CASE
                       WHEN pcg.work_start_date BETWEEN @Month2_Day_7 AND @Month2_Day_17
                             OR pcg.work_end_date BETWEEN @Month2_Day_7 AND @Month2_Day_17 THEN
                         1
                       ELSE
                         0
                     END) AS work_7_to_17
      FROM       [capspay].Ps_Pay_Sheet sheet (Nolock)
      LEFT JOIN  [CapsPay].Aa_Employee_Type et (Nolock) ON sheet.employee_type_id = et.employee_type_id
                                                           AND sheet.is_deleted = 0
                                                           AND et.is_deleted = 0
                                                           AND et.employee_type != 'CORP'
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = sheet.eor_employee_id
      INNER JOIN [capspay].Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN [capspay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tch.timecard_type_id = tt.timecard_type_id
      INNER JOIN [capspay].Tc_Timecard_Gross pcg (Nolock) ON pcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN [capspay].Ps_Eor_Tax tax (Nolock) ON tch.timecard_header_id = tax.timecard_header_id
      INNER JOIN [capspay].Pr_Tax_Type taxType (Nolock) ON tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND (taxType.tax_type LIKE concat('%', @Taxsubtype, '%'))
      WHERE      sheet.is_deleted = 0
                 AND eo.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND pcg.is_deleted = 0
                 AND tax.is_deleted = 0
                 AND taxType.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND ig.pay_date BETWEEN @Month2_Start AND @Month2_End
      --           AND SUBSTRING(taxType.tax_type, 13, 11) = @taxSubType
      -- AND ig.eor_id = 1
      --           AND eo.Employee_Type_Id != 2
      --           AND pcg.work_state = 'IL'
      GROUP      BY
        ig.eor_id,
        sheet.eor_employee_id,
        tt.timecard_type,
        -- SUBSTRING(taxType.mastertax_code, 1, 2),
        tax.state,
        pcg.work_start_date,
        pcg.work_end_date;

      -- Month 3 data
      INSERT INTO #zz_month3
      SELECT     ig.eor_id,
                 sheet.eor_employee_id,
                 tt.timecard_type,
                 -- SUBSTRING(taxType.mastertax_code, 1, 2) AS state,
                 tax.state,
                 CASE
                   WHEN (tt.timecard_type = 'HRC'
                         AND pcg.work_end_date != pcg.work_start_date) THEN
                     DATEDIFF(D, pcg.work_end_date, pcg.work_start_date)
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN (isnull(pcg.actual_work_hours, 0) != 0
                                             OR (tch.rate_units = 'H'
                                                 AND isnull(pcg.g_hours, 0) != 0)) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS work_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(CASE
                       WHEN pcg.work_start_date BETWEEN @Month3_Day_7 AND @Month3_Day_17
                             OR pcg.work_end_date BETWEEN @Month3_Day_7 AND @Month2_Day_17 THEN
                         1
                       ELSE
                         0
                     END) AS work_7_to_17
      FROM       [capspay].Ps_Pay_Sheet sheet (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = sheet.eor_employee_id
      INNER JOIN [capspay].Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN [capspay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tch.timecard_type_id = tt.timecard_type_id
      INNER JOIN [capspay].Tc_Timecard_Gross pcg (Nolock) ON pcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN [capspay].Ps_Eor_Tax tax (Nolock) ON tch.timecard_header_id = tax.timecard_header_id
      INNER JOIN [capspay].Pr_Tax_Type taxType (Nolock) ON tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND (taxType.tax_type LIKE concat('%', @Taxsubtype, '%'))
      WHERE      sheet.is_deleted = 0
                 AND eo.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND pcg.is_deleted = 0
                 AND tax.is_deleted = 0
                 AND taxType.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND ig.pay_date BETWEEN @Month3_Start AND @Month3_End
                 --           AND SUBSTRING(taxType.tax_type, 13, 11) = @taxSubType
                 -- AND ig.eor_id = 1
                 AND eo.employee_type_id != 2
      --           AND pcg.work_state = 'IL'
      GROUP      BY
        ig.eor_id,
        sheet.eor_employee_id,
        tt.timecard_type,
        -- SUBSTRING(taxType.mastertax_code, 1, 2),
        tax.state,
        pcg.work_start_date,
        pcg.work_end_date;

      -- Combine all timecards in each month
      INSERT INTO #zz_month1_final
      SELECT t1.eor_id,
             t1.eor_employee_id,
             t1.state,
             SUM(isnull(t1.work_days, 0)) AS work_days,
             SUM(isnull(t1.actual_work_hours, 0)) AS actual_work_hours,
             SUM(isnull(t1.work_7_to_17, 0)) AS work_7_to_17
      FROM   #zz_month1 t1 (Nolock)
      GROUP  BY
        t1.eor_id,
        t1.eor_employee_id,
        t1.state

      INSERT INTO #zz_month2_final
      SELECT t1.eor_id,
             t1.eor_employee_id,
             t1.state,
             SUM(isnull(t1.work_days, 0)) AS work_days,
             SUM(isnull(t1.actual_work_hours, 0)) AS actual_work_hours,
             SUM(isnull(t1.work_7_to_17, 0)) AS work_7_to_17
      FROM   #zz_month2 t1 (Nolock)
      GROUP  BY
        t1.eor_id,
        t1.eor_employee_id,
        t1.state

      INSERT INTO #zz_month3_final
      SELECT t1.eor_id,
             t1.eor_employee_id,
             t1.state,
             SUM(isnull(t1.work_days, 0)) AS work_days,
             SUM(isnull(t1.actual_work_hours, 0)) AS actual_work_hours,
             SUM(isnull(t1.work_7_to_17, 0)) AS work_7_to_17
      FROM   #zz_month3 t1 (Nolock)
      GROUP  BY
        t1.eor_id,
        t1.eor_employee_id,
        t1.state

      -- Get distinct employee from all 3 months
      INSERT INTO #zz_employee_list
      SELECT DISTINCT
             eor_employee_id
      FROM   (SELECT eor_employee_id
              FROM   #zz_month1_final t1 (Nolock)
              UNION
              SELECT eor_employee_id
              FROM   #zz_month2_final t2 (Nolock)
              UNION
              SELECT eor_employee_id
              FROM   #zz_month3_final t3 (Nolock)) t

      /* 2016-01-04 original code is below
      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_1_days,
                   month_1_hours,
                   month_1,
                   month_1_day_12,
                   month_2_days,
                   month_2_hours,
                   month_2,
                   month_2_day_12,
                   month_3_days,
                   month_3_hours,
                   month_3,
                   month_3_day_12)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eo.SSN,
                 coalesce(t3.state, t4.state, t5.state, '  ') AS state,
                 @pay_year AS pay_year,
                 isnull(t3.work_days, 0) AS month_1_days,
                 isnull(t3.actual_work_hours, 0) AS month_1_hours,
                 CASE
                   WHEN t3.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_1,
                 CASE
                   WHEN t3.work_7_to_17 IS NULL
                         OR t3.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_1_day_12,
                 isnull(t4.work_days, 0) AS month_2_days,
                 isnull(t4.actual_work_hours, 0) AS month_2_hours,
                 CASE
                   WHEN t4.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_2,
                 CASE
                   WHEN t4.work_7_to_17 IS NULL
                         OR t4.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_2_day_12,
                 isnull(t5.work_days, 0) AS month_3_days,
                 isnull(t5.actual_work_hours, 0) AS month_3_hours,
                 CASE
                   WHEN t5.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_3,
                 CASE
                   WHEN t5.work_7_to_17 IS NULL
                         OR t5.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_3_day_12
      FROM       #zz_employee_list t1
      INNER JOIN [capspay].eo_eor_employee eo ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].aa_eor aa ON aa.eor_id = eo.eor_id
      LEFT JOIN  #zz_month1_final t3 ON t3.eor_employee_id = t1.eor_employee_id
      LEFT JOIN  #zz_month2_final t4 ON t4.eor_employee_id = t1.eor_employee_id
      LEFT JOIN  #zz_month3_final t5 ON t5.eor_employee_id = t1.eor_employee_id
      WHERE      eo.Is_Deleted = 0
                 AND aa.Is_Deleted = 0
      ORDER      BY
        eo.ssn
      */
      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_1_days,
                   month_1_hours,
                   month_1,
                   month_1_day_12)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eemast.ssn,
                 isnull(t3.state, '  ') AS state,
                 @Pay_Year AS pay_year,
                 isnull(t3.work_days, 0) AS month_1_days,
                 isnull(t3.actual_work_hours, 0) AS month_1_hours,
                 CASE
                   WHEN t3.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_1,
                 CASE
                   WHEN t3.work_7_to_17 IS NULL
                         OR t3.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_1_day_12
      FROM       #zz_employee_list t1 (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eo.eor_employee_master_id = eemast.eor_employee_master_id
      INNER JOIN [capspay].Aa_Eor aa (Nolock) ON aa.eor_id = eo.eor_id
      INNER JOIN #zz_month1_final t3 (Nolock) ON t3.eor_employee_id = t1.eor_employee_id
      WHERE      eo.is_deleted = 0
                 AND aa.is_deleted = 0
      ORDER      BY
        eemast.ssn

      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_2_days,
                   month_2_hours,
                   month_2,
                   month_2_day_12)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eemast.ssn,
                 isnull(t4.state, '  ') AS state,
                 @Pay_Year AS pay_year,
                 isnull(t4.work_days, 0) AS month_2_days,
                 isnull(t4.actual_work_hours, 0) AS month_2_hours,
                 CASE
                   WHEN t4.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_2,
                 CASE
                   WHEN t4.work_7_to_17 IS NULL
                         OR t4.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_2_day_12
      FROM       #zz_employee_list t1 (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eo.eor_employee_master_id = eemast.eor_employee_master_id
      INNER JOIN [capspay].Aa_Eor aa (Nolock) ON aa.eor_id = eo.eor_id
      INNER JOIN #zz_month2_final t4 (Nolock) ON t4.eor_employee_id = t1.eor_employee_id
      WHERE      eo.is_deleted = 0
                 AND aa.is_deleted = 0
      ORDER      BY
        eemast.ssn

      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_3_days,
                   month_3_hours,
                   month_3,
                   month_3_day_12)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eemast.ssn,
                 isnull(t5.state, '  ') AS state,
                 @Pay_Year AS pay_year,
                 isnull(t5.work_days, 0) AS month_3_days,
                 isnull(t5.actual_work_hours, 0) AS month_3_hours,
                 CASE
                   WHEN t5.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_3,
                 CASE
                   WHEN t5.work_7_to_17 IS NULL
                         OR t5.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_3_day_12
      FROM       #zz_employee_list t1 (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eo.eor_employee_master_id = eemast.eor_employee_master_id
      INNER JOIN [capspay].Aa_Eor aa (Nolock) ON aa.eor_id = eo.eor_id
      INNER JOIN #zz_month3_final t5 (Nolock) ON t5.eor_employee_id = t1.eor_employee_id
      WHERE      eo.is_deleted = 0
                 AND aa.is_deleted = 0
      ORDER      BY
        eemast.ssn

      -- SELECT * from zz_tables.sui_stats where ssn = '887891482'
      IF @Which_Quarter = 1
        INSERT INTO Zz_tables.Sui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_1_days,
                     month_1_hours,
                     month_1,
                     month_1_day_12,
                     month_2_days,
                     month_2_hours,
                     month_2,
                     month_2_day_12,
                     month_3_days,
                     month_3_hours,
                     month_3,
                     month_3_day_12)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year;
      ELSE IF @Which_Quarter = 2
        INSERT INTO Zz_tables.Sui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_4_days,
                     month_4_hours,
                     month_4,
                     month_4_day_12,
                     month_5_days,
                     month_5_hours,
                     month_5,
                     month_5_day_12,
                     month_6_days,
                     month_6_hours,
                     month_6,
                     month_6_day_12)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year;
      ELSE IF @Which_Quarter = 3
        INSERT INTO Zz_tables.Sui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_7_days,
                     month_7_hours,
                     month_7,
                     month_7_day_12,
                     month_8_days,
                     month_8_hours,
                     month_8,
                     month_8_day_12,
                     month_9_days,
                     month_9_hours,
                     month_9,
                     month_9_day_12)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year;
      ELSE IF @Which_Quarter = 4
        INSERT INTO Zz_tables.Sui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_10_days,
                     month_10_hours,
                     month_10,
                     month_10_day_12,
                     month_11_days,
                     month_11_hours,
                     month_11,
                     month_11_day_12,
                     month_12_days,
                     month_12_hours,
                     month_12,
                     month_12_day_12)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year;

      IF OBJECT_ID('tempdb..#sui_stats') IS NOT NULL
        DROP TABLE #sui_stats

      IF OBJECT_ID('tempdb..#zz_month1') IS NOT NULL
        DROP TABLE #zz_month1

      IF OBJECT_ID('tempdb..#zz_month2') IS NOT NULL
        DROP TABLE #zz_month2

      IF OBJECT_ID('tempdb..#zz_month3') IS NOT NULL
        DROP TABLE #zz_month3

      IF OBJECT_ID('tempdb..#zz_month1_final') IS NOT NULL
        DROP TABLE #zz_month1_final

      IF OBJECT_ID('tempdb..#zz_month2_final') IS NOT NULL
        DROP TABLE #zz_month2_final

      IF OBJECT_ID('tempdb..#zz_month3_final') IS NOT NULL
        DROP TABLE #zz_month3_final

      IF OBJECT_ID('tempdb..#zz_employee_list') IS NOT NULL
        DROP TABLE #zz_employee_list

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#sui_stats') IS NOT NULL
        DROP TABLE #sui_stats;
  END 

GO
GRANT EXECUTE ON  [CapsPay].[usp_mastertax_rts_sui_stats] TO [db_executor]
GO
