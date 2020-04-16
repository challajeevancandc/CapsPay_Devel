SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_fui_stats] (@P_Quarter_Start_Date DATETIME,
                                                       @P_Quarter_End_Date   DATETIME,
                                                       @P_E_Mail_List        VARCHAR(Max),
                                                       @P_User_Id            BIGINT)
AS
  BEGIN
  /* step #3 
  */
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

      PRINT concat('100   : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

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

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#fui_stats') IS NOT NULL
        DROP TABLE #fui_stats

      IF NOT EXISTS(SELECT 1
                    FROM   Information_schema.Tables
                    WHERE  table_schema = 'zz_tables'
                           AND table_name = 'fui_stats')
        BEGIN
            CREATE TABLE [zz_tables].[Fui_Stats]
              (
                 [eor_id]                 [BIGINT] NOT NULL,
                 [mastertax_eor]          [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]        [BIGINT] NOT NULL,
                 [ssn]                    [VARCHAR](10) NOT NULL,
                 [pay_year]               [INT] NULL DEFAULT (NULL),
                 [month_1]                [INT] NOT NULL DEFAULT ('0'),
                 [month_2]                [INT] NOT NULL DEFAULT ('0'),
                 [month_3]                [INT] NOT NULL DEFAULT ('0'),
                 [month_4]                [INT] NOT NULL DEFAULT ('0'),
                 [month_5]                [INT] NOT NULL DEFAULT ('0'),
                 [month_6]                [INT] NOT NULL DEFAULT ('0'),
                 [month_7]                [INT] NOT NULL DEFAULT ('0'),
                 [month_8]                [INT] NOT NULL DEFAULT ('0'),
                 [month_9]                [INT] NOT NULL DEFAULT ('0'),
                 [month_10]               [INT] NOT NULL DEFAULT ('0'),
                 [month_11]               [INT] NOT NULL DEFAULT ('0'),
                 [month_12]               [INT] NOT NULL DEFAULT ('0'),
                 [month_1_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_2_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_3_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_4_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_5_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_6_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_7_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_8_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_9_day_12]         [INT] NOT NULL DEFAULT ('0'),
                 [month_10_day_12]        [INT] NOT NULL DEFAULT ('0'),
                 [month_11_day_12]        [INT] NOT NULL DEFAULT ('0'),
                 [month_12_day_12]        [INT] NOT NULL DEFAULT ('0'),
                 [month_1_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_2_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_3_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_4_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_5_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_6_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_7_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_8_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_9_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_10_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_11_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_12_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT ('0.00'),
                 [month_1_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_2_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_3_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_4_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_5_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_6_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_7_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_8_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_9_days]           [INT] NOT NULL DEFAULT ('0'),
                 [month_10_days]          [INT] NOT NULL DEFAULT ('0'),
                 [month_11_days]          [INT] NOT NULL DEFAULT ('0'),
                 [month_12_days]          [INT] NOT NULL DEFAULT ('0'),
                 [month_1_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_2_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_3_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_4_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_5_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_6_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_7_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_8_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_9_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_10_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_11_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_12_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_1_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_2_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_3_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_4_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_5_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_6_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_7_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_8_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_9_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_10_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_11_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00'),
                 [month_12_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT ('0.00')
              )
        END

      CREATE TABLE #fui_stats
        (
           [eor_id]          [BIGINT],
           [mastertax_eor]   [VARCHAR](10) DEFAULT (''),
           [eor_employee_id] [BIGINT] DEFAULT ('0'),
           [ssn]             [VARCHAR](10) DEFAULT (''),
           [pay_year]        [INT] DEFAULT (NULL),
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




      SELECT     inv_grp.eor_id,
                  MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                  eemast.ssn,
                  @Pay_Year AS cyear,
                  CASE
                    WHEN MAX(tt.timecard_type) = 'HRC'
                         AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date) THEN
                      DATEDIFF(Dy, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                      + 1
                    ELSE
                      COUNT(CASE
                              WHEN isnull(pcGross.actual_work_hours, 0) != 0
                                    OR (tcHeader.rate_units = 'H'
                                        AND isnull(pcGross.g_hours, 0) != 0) THEN
                                pcGross.work_start_date
                              ELSE
                                NULL
                            END)
                  END AS work_days,
                  SUM(isnull(pcGross.actual_work_hours, 0)) AS actual_work_hours,
                  SUM(CASE
                        WHEN MONTH(inv_grp.pay_date) = @Month1 THEN
                          1
                        ELSE
                          0
                      END) AS month_1,
                  SUM(CASE
                        WHEN pcGross.work_start_date BETWEEN @Month1_Day_7 AND @Month1_Day_17
                              OR pcGross.work_end_date BETWEEN @Month1_Day_7 AND @Month1_Day_17 THEN
                          1
                        ELSE
                          0
                      END) AS month_1_day_12
	   INTO #month_1_data
       FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
       INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                       AND inv.is_deleted = 0
                                                       AND inv_grp.is_deleted = 0
       INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON inv.invoice_id = batch.invoice_id
                                                       AND batch.is_deleted = 0
       INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader (Nolock) ON tcHeader.batch_id = batch.batch_id
                                                                    AND tcHeader.is_deleted = 0
       INNER JOIN [CapsPay].Tc_Timecard_Gross pcGross (Nolock) ON pcGross.timecard_header_id = tcHeader.timecard_header_id
                                                                  AND pcGross.is_deleted = 0
       INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tcheader.timecard_type_id = tt.timecard_type_id
                                                            AND tt.is_deleted = 0
       INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                           AND sheet.is_deleted = 0
       INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                           AND eor_tax.is_deleted = 0
       INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                                AND eor_emp.is_deleted = 0
       INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                      AND eemast.is_deleted = 0
       INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                            AND taxType.is_fed = 1
                                                            AND taxType.is_deleted = 0
       LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                  AND emp_type.is_deleted = 0
       WHERE      -- inv_grp.Eor_Id = '1' AND
        inv_grp.is_deleted = 0
        AND inv_grp.is_sent_to_accounting = 1
        AND taxType.is_fed = 1
        AND taxType.tax_type = @Taxsubtype
        AND inv_grp.pay_date BETWEEN @Month1_Start AND @Month1_End
        AND emp_type.employee_type != 'CORP'
       GROUP      BY
        inv_grp.eor_id,-- eor_emp.Eor_Employee_Id,
        eemast.ssn
		

SELECT     inv_grp.eor_id,
                  MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                  eemast.ssn,
                  @Pay_Year AS cyear,
                  CASE
                    WHEN MAX(tt.timecard_type) = 'HRC'
                         AND (MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date)) THEN
                      DATEDIFF(Dy, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                      + 1
                    -- 	COUNT(DISTINCT CASE WHEN ISNULL(pcGross.actual_work_hours,0) != 0 OR (pcGross.rate_units = 'H' AND ISNULL(pcGross.pay_units,0) != 0) THEN pcGross.work_start_date ELSE NULL END)
                    ELSE
                      COUNT(DISTINCT CASE
                                       WHEN isnull(pcGross.actual_work_hours, 0) != 0
                                             OR (tcHeader.rate_units = 'H'
                                                 AND isnull(pcGross.g_hours, 0) != 0) THEN
                                         pcGross.work_start_date
                                       ELSE
                                         NULL
                                     END)
                  END AS work_days,
                  SUM(isnull(pcGross.actual_work_hours, 0)) AS actual_work_hours,
                  SUM(CASE
                        WHEN MONTH(inv_grp.pay_date) = @Month2 THEN
                          1
                        ELSE
                          0
                      END) AS month_2,
                  SUM(CASE
                        WHEN pcGross.work_start_date BETWEEN @Month2_Day_7 AND @Month2_Day_17
                              OR pcGross.work_end_date BETWEEN @Month2_Day_7 AND @Month2_Day_17 THEN
                          1
                        ELSE
                          0
                      END) AS month_2_day_12
		INTO #month_2_data
       FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
       INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                       AND inv.is_deleted = 0
                                                       AND inv_grp.is_deleted = 0
       INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON inv.invoice_id = batch.invoice_id
                                                       AND batch.is_deleted = 0
       INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader (Nolock) ON batch.batch_id = tcHeader.batch_id
                                                                    AND tcheader.is_deleted = 0
       INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tcheader.timecard_type_id = tt.timecard_type_id
                                                            AND tt.is_deleted = 0
       INNER JOIN [CapsPay].Tc_Timecard_Gross pcGross (Nolock) ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                                  AND pcGross.is_deleted = 0
       INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                           AND sheet.is_deleted = 0
                                                           AND batch.batch_id = tcHeader.batch_id
                                                           AND batch.is_deleted = 0
                                                           AND tcHeader.is_deleted = 0
       INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                           AND eor_tax.is_deleted = 0
       INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                                AND eor_emp.is_deleted = 0
       INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                      AND eemast.is_deleted = 0
       INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                            AND taxType.is_fed = 1
                                                            AND taxType.is_deleted = 0
       LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                  AND emp_type.is_deleted = 0
       WHERE      -- inv_grp.Eor_Id = '1' AND 
        inv_grp.is_deleted = 0
        AND inv_grp.is_sent_to_accounting = 1
        AND taxType.is_fed = 1
        AND taxType.tax_type = @Taxsubtype
        AND inv_grp.pay_date BETWEEN @Month2_Start AND @Month2_End
        AND emp_type.employee_type != 'CORP'
       GROUP      BY
        inv_grp.eor_id,-- eor_emp.Eor_Employee_Id,
        eemast.ssn



SELECT     inv_grp.eor_id,
                  MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                  eemast.ssn,
                  @Pay_Year AS cyear,
                  CASE
                    WHEN MAX(tt.timecard_type) = 'HRC'
                         AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date) THEN
                      DATEDIFF(Dy, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                      + 1
                    ELSE -- COUNT(CASE WHEN ISNULL(pcGross.actual_work_hours,0) != 0 OR (pcGross.rate_units = 'H' AND ISNULL(pcGross.pay_units,0) != 0 THEN pcGross.work_start_date	ELSE NULL END)
                      COUNT(DISTINCT CASE
                                       WHEN isnull(pcGross.actual_work_hours, 0) != 0
                                             OR (tcHeader.rate_units = 'H'
                                                 AND isnull(pcGross.g_hours, 0) != 0) THEN
                                         pcGross.work_start_date
                                       ELSE
                                         NULL
                                     END)
                  END AS work_days,
                  SUM(isnull(pcGross.actual_work_hours, 0)) AS actual_work_hours,
                  SUM(CASE
                        WHEN MONTH(inv_grp.pay_date) = @Month3 THEN
                          1
                        ELSE
                          0
                      END) AS month_3,
                  SUM(CASE
                        WHEN pcGross.work_start_date BETWEEN @Month3_Day_7 AND @Month3_Day_17
                              OR pcGross.work_end_date BETWEEN @Month3_Day_7 AND @Month3_Day_17 THEN
                          1
                        ELSE
                          0
                      END) AS month_3_day_12
	   INTO #month_3_data
       FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
       INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                       AND inv.is_deleted = 0
                                                       AND inv_grp.is_deleted = 0
       INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON inv.invoice_id = batch.invoice_id
                                                       AND batch.is_deleted = 0
       INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader (Nolock) ON tcheader.batch_id = batch.batch_id
                                                                    AND tcHeader.is_deleted = 0
       INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tcheader.timecard_type_id = tt.timecard_type_id
                                                            AND tt.is_deleted = 0
       INNER JOIN [CapsPay].Tc_Timecard_Gross pcGross (Nolock) ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                                  AND pcGross.is_deleted = 0
       INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                           AND sheet.is_deleted = 0
                                                           AND tcHeader.batch_id = batch.batch_id
                                                           AND tcHeader.is_deleted = 0
       INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                           AND eor_tax.is_deleted = 0
       INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                                AND eor_emp.is_deleted = 0
       INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                      AND eemast.is_deleted = 0
       INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                            AND taxType.is_fed = 1
                                                            AND taxType.is_deleted = 0
       LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                  AND emp_type.is_deleted = 0
       WHERE      -- inv_grp.Eor_Id = '1'      AND 
        inv_grp.is_deleted = 0
        AND inv_grp.is_sent_to_accounting = 1
        AND taxType.is_fed = 1
        AND taxType.tax_type = @Taxsubtype
        AND inv_grp.pay_date BETWEEN @Month3_Start AND @Month3_End
        AND emp_type.employee_type != 'CORP'
       GROUP      BY
        inv_grp.eor_id,-- eor_emp.Eor_Employee_Id,
        eemast.ssn



      INSERT INTO #fui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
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
      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 eemast.ssn,
                 @Pay_Year AS cyear,
                 SUM(isnull(month_1_data.work_days, 0)) AS month_1_work_days,
                 SUM(isnull(month_1_data.actual_work_hours, 0)) AS month_1_hours,
                 CASE
                   WHEN SUM(isnull(month_1_data.month_1, 0)) > 0 THEN
                     1
                   ELSE
                     0
                 END AS month_1,
                 CASE
                   WHEN SUM(isnull(month_1_data.month_1_day_12, 0)) > 0 THEN
                     1
                   ELSE
                     0
                 END AS month_1_day_12,
                 SUM(isnull(month_2_data.work_days, 0)) AS month_2_work_days,
                 SUM(isnull(month_2_data.actual_work_hours, 0)) AS month_2_hours,
                 CASE
                   WHEN SUM(isnull(month_2_data.month_2, 0)) > 0 THEN
                     1
                   ELSE
                     0
                 END AS month_2,
                 CASE
                   WHEN SUM(isnull(month_2_data.month_2_day_12, 0)) > 0 THEN
                     1
                   ELSE
                     0
                 END AS month_2_day_12,
                 SUM(isnull(month_3_data.work_days, 0)) AS month_3_work_days,
                 SUM(isnull(month_3_data.actual_work_hours, 0)) AS month_3_hours,
                 CASE
                   WHEN SUM(isnull(month_3_data.month_3, 0)) > 0 THEN
                     1
                   ELSE
                     0
                 END AS month_3,
                 CASE
                   WHEN SUM(isnull(month_3_data.month_3_day_12, 0)) > 0 THEN
                     1
                   ELSE
                     0
                 END AS month_3_day_12
      FROM       [CapsPay].Ps_Eor_Tax eor_tax (Nolock)
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader (Nolock) ON eor_tax.timecard_header_id = tcHeader.timecard_header_id
                                                                   AND eor_tax.is_deleted = 0
                                                                   AND tcHeader.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_fed = 1
                                                           AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                                AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                      AND inv.is_deleted = 0
                                                      AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      LEFT JOIN  -- month 1 data
		#month_1_data AS month_1_data ON inv_grp.eor_id = month_1_data.eor_id
                                      AND eor_emp.eor_employee_id = month_1_data.eor_employee_id
      LEFT JOIN  -- month 2 data
        #month_2_data AS month_2_data ON inv_grp.eor_id = month_2_data.eor_id
                                       AND eor_emp.eor_employee_id = month_2_data.eor_employee_id
      LEFT JOIN  -- month 3 data
        #month_3_data AS month_3_data ON inv_grp.eor_id = month_3_data.eor_id
                                       AND eor_emp.eor_employee_id = month_3_data.eor_employee_id
      WHERE
        -- inv_grp.Eor_Id = '1' AND 
        inv_grp.is_deleted = 0
        AND inv_grp.is_sent_to_accounting = 1
        AND taxType.is_fed = 1
        AND taxType.tax_type = @Taxsubtype
        AND sheet.pay_date BETWEEN @Month1_Start AND @Month3_End
        AND emp_type.employee_type != 'CORP'
      GROUP      BY
        inv_grp.eor_id,-- eor_emp.Eor_Employee_Id,
        eemast.ssn,
        Aa_Eor.mastertax_code
      ORDER      BY
        inv_grp.eor_id,
        eemast.ssn

      PRINT concat('120   : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      IF @Which_Quarter = 1
        INSERT INTO Zz_tables.Fui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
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
               month_3_day_12
        FROM   #fui_stats
      ELSE IF @Which_Quarter = 2
        INSERT INTO Zz_tables.Fui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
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
               month_3_day_12
        FROM   #fui_stats;
      ELSE IF @Which_Quarter = 3
        INSERT INTO Zz_tables.Fui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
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
               month_3_day_12
        FROM   #fui_stats;
      ELSE IF @Which_Quarter = 4
        INSERT INTO Zz_tables.Fui_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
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
               month_3_day_12
        FROM   #fui_stats;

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

      IF OBJECT_ID('tempdb..#fui_stats') IS NOT NULL
        DROP TABLE #fui_stats

      PRINT concat('120  all done : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
  END 

