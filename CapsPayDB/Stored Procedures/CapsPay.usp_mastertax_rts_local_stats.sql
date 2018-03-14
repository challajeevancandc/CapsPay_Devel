SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_local_stats] (@P_Quarter_Start_Date DATETIME,
                                                            @P_Quarter_End_Date   DATETIME,
                                                            @P_E_Mail_List        VARCHAR(Max),
                                                            @P_User_Id            BIGINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
      /*   step #4 */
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
      SET @Month1_Start = @P_Quarter_Start_Date -- set this to the first date of the quarter
      SET @Eor = NULL; -- SET TO NULL to run both Caps and PALLC at the same time
      SET @Work_State = NULL; -- SET TO 'IL' when running Illinois monthly

      /* ---------------[ end ]------------------- */
      SELECT @Mastercode = mastertax_code
      FROM   [CapsPay].Aa_Eor (Nolock)
      WHERE  eor_id = @Eor;

      SET @Taxsubtype = '00-000-0000-FIT-000';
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

      PRINT concat('110 now  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('115 month 1 start  : ', format(@Month1_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('120 month 1 end    : ', format(@Month1_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('125 month 2 start  : ', format(@Month2_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('130 month 2 end    : ', format(@Month2_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('135 month 3 start  : ', format(@Month3_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('140 month 3 end    : ', format(@Month3_End, 'yyyy-MM-dd HH:mm:ss'));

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

      IF OBJECT_ID('tempdb..#keys') IS NOT NULL
        DROP TABLE #keys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#local_stats') IS NOT NULL
        DROP TABLE #local_stats

      CREATE TABLE #local_stats
        (
           [eor_id]          [BIGINT],
           [mastertax_eor]   [VARCHAR](10) DEFAULT (''),
           [state]           [VARCHAR](2) DEFAULT (''),
           [mastertax_code]  [VARCHAR](10) DEFAULT (''),
           [pay_year]        [INT] DEFAULT (NULL),
           [eor_employee_id] [BIGINT] DEFAULT ('0'),
           [ssn]             [VARCHAR](10) DEFAULT (''),
           month_1_days      [INT] DEFAULT ('0'),
           month_1_hours     DECIMAL (20, 2) DEFAULT ('0.00'),
           month_1           [INT] DEFAULT ('0'),
           month_1_day_12    [INT] DEFAULT ('0'),
           month_2_days      [INT] DEFAULT ('0'),
           month_2_hours     DECIMAL (20, 2) DEFAULT ('0.00'),
           month_2           [INT] DEFAULT ('0'),
           month_2_day_12    [INT] DEFAULT ('0'),
           month_3_days      [INT] DEFAULT ('0'),
           month_3_hours     DECIMAL (20, 2) DEFAULT ('0.00'),
           month_3           [INT] DEFAULT ('0'),
           month_3_day_12    [INT] DEFAULT ('0')
        );

      SELECT     DISTINCT
                 inv_grp.eor_id,
                 inv_grp.invoice_group_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.state,
                 taxType.mastertax_code,
                 @Pay_Year AS cyear,
                 sheet.pay_date,
                 MONTH(sheet.pay_date) AS pay_month,
                 sheet.eor_employee_id,
                 eemast.ssn,
                 sheet.pay_sheet_id
      INTO       #keys
      FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                          AND inv_grp.is_deleted = 0
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                              AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_local = 1
                                                           AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      JOIN       [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      WHERE      inv_grp.is_deleted = 0
                 AND inv_grp.is_sent_to_accounting = 1
                 AND taxType.is_local = '1'
                 AND sheet.pay_date BETWEEN @Month1_Start AND @Month3_End
                 AND emp_type.employee_type != 'CORP'

      CREATE INDEX Keys_idx
        ON #keys (invoice_group_id, pay_month, pay_sheet_id);

      INSERT INTO #local_stats
                  ([eor_id],
                   [mastertax_eor],
                   [state],
                   [mastertax_code],
                   [pay_year],
                   [eor_employee_id],
                   [ssn],
                   month_1_days,
                   month_1_hours,
                   month_1,
                   month_1_day_12)
      SELECT     #keys.eor_id,
                 LEFT(#keys.mastertax_eor, 10),
                 LEFT(#keys.state, 2),
                 LEFT(#keys.mastertax_code, 10),
                 CONVERT(INT, #keys.cyear),
                 #keys.eor_employee_id,
                 LEFT(#keys.ssn, 10),
                 CASE
                   WHEN MAX(tt.timecard_type) = 'HRC'
                        AND MAX(pcg.work_end_date) != MIN(pcg.work_start_date) THEN
                     DATEDIFF(Dy, MIN(pcg.work_start_date), MAX(pcg.work_end_date))
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN isnull(pcg.actual_work_hours, 0) != 0
                                            OR (tch.rate_units = 'H'
                                                AND isnull(pcg.g_hours, 0) != 0) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS month_1_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS month_1_hours,
                 SUM(CASE
                       WHEN #keys.pay_month = @Month1 THEN
                         1
                       ELSE
                         0
                     END) AS month_1,
                 SUM(CASE
                       WHEN (pcg.work_start_date BETWEEN @Month1_Day_7 AND @Month1_Day_17
                              OR pcg.work_end_date BETWEEN @Month1_Day_7 AND @Month1_Day_17) THEN
                         1
                       ELSE
                         0
                     END) AS month_1_day_12
      FROM       #keys (Nolock)
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = #keys.pay_sheet_id
                                                              AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Type tt (Nolock) ON tt.timecard_type_id = tch.timecard_type_id
                                                           AND tt.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Gross pcg (Nolock) ON tch.timecard_header_id = pcg.timecard_header_id
                                                             AND pcg.is_deleted = 0
      WHERE      pay_month = @Month1
      GROUP      BY
        #keys.eor_id,
        #keys.mastertax_eor,
        #keys.state,
        #keys.mastertax_code,
        #keys.cyear,
        #keys.pay_month,
        #keys.eor_employee_id,
        #keys.ssn;

      INSERT INTO #local_stats
                  ([eor_id],
                   [mastertax_eor],
                   [state],
                   [mastertax_code],
                   [pay_year],
                   [eor_employee_id],
                   [ssn],
                   month_2_days,
                   month_2_hours,
                   month_2,
                   month_2_day_12)
      SELECT     #keys.eor_id,
                 LEFT(#keys.mastertax_eor, 10),
                 LEFT(#keys.state, 2),
                 LEFT(#keys.mastertax_code, 10),
                 CONVERT(INT, #keys.cyear),
                 #keys.eor_employee_id,
                 LEFT(#keys.ssn, 10),
                 CASE
                   WHEN MAX(tt.timecard_type) = 'HRC'
                        AND MAX(pcg.work_end_date) != MIN(pcg.work_start_date) THEN
                     DATEDIFF(Dy, MIN(pcg.work_start_date), MAX(pcg.work_end_date))
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN isnull(pcg.actual_work_hours, 0) != 0
                                            OR (tch.rate_units = 'H'
                                                AND isnull(pcg.g_hours, 0) != 0) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS month_2_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS month_2_hours,
                 SUM(CASE
                       WHEN #keys.pay_month = @Month2 THEN
                         1
                       ELSE
                         0
                     END) AS month_2,
                 SUM(CASE
                       WHEN (pcg.work_start_date BETWEEN @Month2_Day_7 AND @Month2_Day_17
                              OR pcg.work_end_date BETWEEN @Month2_Day_7 AND @Month2_Day_17) THEN
                         1
                       ELSE
                         0
                     END) AS month_2_day_12
      FROM       #keys (Nolock)
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = #keys.pay_sheet_id
                                                              AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Type tt (Nolock) ON tt.timecard_type_id = tch.timecard_type_id
                                                           AND tt.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Gross pcg (Nolock) ON pcg.timecard_header_id = tch.timecard_header_id
                                                             AND pcg.is_deleted = 0
      WHERE      pay_month = @Month2
      GROUP      BY
        #keys.eor_id,
        #keys.mastertax_eor,
        #keys.state,
        #keys.mastertax_code,
        #keys.cyear,
        #keys.pay_month,
        #keys.eor_employee_id,
        #keys.ssn;

      INSERT INTO #local_stats
                  ([eor_id],
                   [mastertax_eor],
                   [state],
                   [mastertax_code],
                   [pay_year],
                   [eor_employee_id],
                   [ssn],
                   month_3_days,
                   month_3_hours,
                   month_3,
                   month_3_day_12)
      SELECT     #keys.eor_id,
                 LEFT(#keys.mastertax_eor, 10),
                 LEFT(#keys.state, 2),
                 LEFT(#keys.mastertax_code, 10),
                 CONVERT(INT, #keys.cyear),
                 #keys.eor_employee_id,
                 LEFT(#keys.ssn, 10),
                 CASE
                   WHEN MAX(tt.timecard_type) = 'HRC'
                        AND MAX(pcg.work_end_date) != MIN(pcg.work_start_date) THEN
                     DATEDIFF(Dy, MIN(pcg.work_start_date), MAX(pcg.work_end_date))
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN isnull(pcg.actual_work_hours, 0) != 0
                                            OR (tch.rate_units = 'H'
                                                AND isnull(pcg.g_hours, 0) != 0) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS month_3_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS month_3_hours,
                 SUM(CASE
                       WHEN #keys.pay_month = @Month3 THEN
                         1
                       ELSE
                         0
                     END) AS month_3,
                 SUM(CASE
                       WHEN (pcg.work_start_date BETWEEN @Month3_Day_7 AND @Month3_Day_17
                              OR pcg.work_end_date BETWEEN @Month3_Day_7 AND @Month3_Day_17) THEN
                         1
                       ELSE
                         0
                     END) AS month_3_day_12
      FROM       #keys (Nolock)
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = #keys.pay_sheet_id
                                                              AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Type tt (Nolock) ON tt.timecard_type_id = tch.timecard_type_id
                                                           AND tt.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Gross pcg (Nolock) ON tch.timecard_header_id = pcg.timecard_header_id
                                                             AND pcg.is_deleted = 0
      WHERE      pay_month = @Month3
      GROUP      BY
        #keys.eor_id,
        #keys.mastertax_eor,
        #keys.state,
        #keys.mastertax_code,
        #keys.cyear,
        #keys.pay_month,
        #keys.eor_employee_id,
        #keys.ssn;

      IF @Which_Quarter = 1
        INSERT INTO Zz_tables.Local_Stats
                    (eor_id,
                     mastertax_eor,
                     state,
                     mastertax_code,
                     pay_year,
                     eor_employee_id,
                     ssn,
                     month_1,
                     month_1_day_12,
                     month_1_days,
                     month_1_hours,
                     month_2,
                     month_2_day_12,
                     month_2_days,
                     month_2_hours,
                     month_3,
                     month_3_day_12,
                     month_3_days,
                     month_3_hours)
        SELECT eor_id,
               mastertax_eor,
               state,
               mastertax_code,
               pay_year,
               eor_employee_id,
               ssn,
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_1_day_12),
               SUM(month_1_days),
               SUM(month_1_hours),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_2_day_12),
               SUM(month_2_days),
               SUM(month_2_hours),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_3_day_12),
               SUM(month_3_days),
               SUM(month_3_hours)
        FROM   #local_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          state,
          mastertax_code,
          pay_year,
          eor_employee_id,
          ssn
      ELSE IF @Which_Quarter = 2
        INSERT INTO Zz_tables.Local_Stats
                    (eor_id,
                     mastertax_eor,
                     state,
                     mastertax_code,
                     pay_year,
                     eor_employee_id,
                     ssn,
                     month_4,
                     month_4_day_12,
                     month_4_days,
                     month_4_hours,
                     month_5,
                     month_5_day_12,
                     month_5_days,
                     month_5_hours,
                     month_6,
                     month_6_day_12,
                     month_6_days,
                     month_6_hours)
        SELECT eor_id,
               mastertax_eor,
               state,
               mastertax_code,
               pay_year,
               eor_employee_id,
               ssn,
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_1_day_12),
               SUM(month_1_days),
               SUM(month_1_hours),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_2_day_12),
               SUM(month_2_days),
               SUM(month_2_hours),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_3_day_12),
               SUM(month_3_days),
               SUM(month_3_hours)
        FROM   #local_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          state,
          mastertax_code,
          pay_year,
          eor_employee_id,
          ssn;
      ELSE IF @Which_Quarter = 3
        INSERT INTO Zz_tables.Local_Stats
                    (eor_id,
                     mastertax_eor,
                     state,
                     mastertax_code,
                     pay_year,
                     eor_employee_id,
                     ssn,
                     month_7,
                     month_7_day_12,
                     month_7_days,
                     month_7_hours,
                     month_8,
                     month_8_day_12,
                     month_8_days,
                     month_8_hours,
                     month_9,
                     month_9_day_12,
                     month_9_days,
                     month_9_hours)
        SELECT eor_id,
               mastertax_eor,
               state,
               mastertax_code,
               pay_year,
               eor_employee_id,
               ssn,
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_1_day_12),
               SUM(month_1_days),
               SUM(month_1_hours),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_2_day_12),
               SUM(month_2_days),
               SUM(month_2_hours),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_3_day_12),
               SUM(month_3_days),
               SUM(month_3_hours)
        FROM   #local_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          state,
          mastertax_code,
          pay_year,
          eor_employee_id,
          ssn
      ELSE IF @Which_Quarter = 4
        INSERT INTO Zz_tables.Local_Stats
                    (eor_id,
                     mastertax_eor,
                     state,
                     mastertax_code,
                     pay_year,
                     eor_employee_id,
                     ssn,
                     month_10,
                     month_10_day_12,
                     month_10_days,
                     month_10_hours,
                     month_11,
                     month_11_day_12,
                     month_11_days,
                     month_11_hours,
                     month_12,
                     month_12_day_12,
                     month_12_days,
                     month_12_hours)
        SELECT eor_id,
               mastertax_eor,
               state,
               mastertax_code,
               pay_year,
               eor_employee_id,
               ssn,
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_1_day_12),
               SUM(month_1_days),
               SUM(month_1_hours),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_2_day_12),
               SUM(month_2_days),
               SUM(month_2_hours),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(month_3_day_12),
               SUM(month_3_days),
               SUM(month_3_hours)
        FROM   #local_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          state,
          mastertax_code,
          pay_year,
          eor_employee_id,
          ssn;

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

      IF OBJECT_ID('tempdb..#keys') IS NOT NULL
        DROP TABLE #keys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#local_stats') IS NOT NULL
        DROP TABLE #local_stats
  END 

GO
GRANT EXECUTE ON  [CapsPay].[usp_mastertax_rts_local_stats] TO [db_executor]
GO
