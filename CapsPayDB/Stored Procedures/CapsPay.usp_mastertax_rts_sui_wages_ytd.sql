SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_sui_wages_ytd] (@P_Quarter_Start_Date DATETIME,
                                                              @P_Quarter_End_Date   DATETIME,
                                                              @P_E_Mail_List        VARCHAR(Max),
                                                              @P_User_Id            BIGINT)
AS
  BEGIN
      /* step #6 */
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

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      SET @Taxsubtype = 'SIT-000';
      SET @Taxsubtype = '%SIT%';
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
      SET @Month1_Start = concat(@Pay_Year, '-01-01 00:00:00');

      PRINT concat('110 starting now  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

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

      IF OBJECT_ID('tempdb..#local_stats') IS NOT NULL
        DROP TABLE #local_stats

      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.state,
                 taxType.mastertax_code,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 eemast.ssn
      INTO       #allemps
      FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                          AND inv_grp.is_deleted = 0
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                              AND tch.is_deleted = 0
                                                              AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      WHERE      eor_tax.is_deleted = 0
                 AND inv_grp.is_sent_to_accounting = 1
                 AND (taxType.tax_type LIKE '%SUTA-0%'
                       OR taxType.mastertax_code LIKE '%SIT%')
                 AND sheet.pay_date BETWEEN @Month1_Start AND @Month3_End
                 AND emp_type.employee_type != 'CORP'
      GROUP      BY
        inv_grp.eor_id,
        Aa_Eor.mastertax_code,
        taxType.state,
        taxType.mastertax_code,
        eemast.ssn

      SELECT DISTINCT
             eor_employee_id
      INTO   #tmpkeys
      FROM   #allemps (Nolock);

      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.mastertax_code AS mastertax_code,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 eemast.ssn,
                 taxType.state,
                 MIN(emp_type.employee_type) employee_type,
                 SUM(eor_tax.taxable_amount) AS suta_taxable_wages,
                 SUM(eor_tax.amount_calculated_on) AS suta_calculated_on,
                 SUM(eor_tax.amount) AS suta_tax
      INTO       #suta_data
      FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                          AND inv_grp.is_deleted = 0
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                              AND tch.is_deleted = 0
                                                              AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
                                                           AND taxType.mastertax_code LIKE '%SUTA%'
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      JOIN       #tmpkeys (Nolock) ON eor_emp.eor_employee_id = #tmpkeys.eor_employee_id
      WHERE      eor_tax.is_deleted = 0
                 AND inv_grp.is_sent_to_accounting = 1
                 AND sheet.pay_date BETWEEN @Month1_Start AND @Month3_End
                 AND emp_type.employee_type != 'CORP'
      GROUP      BY
        inv_grp.eor_id,
        Aa_Eor.mastertax_code,
        taxType.mastertax_code,
        eor_tax.tax_type,
        taxType.tax_type,
        taxType.state,
        eemast.ssn

      SELECT     inv_grp.eor_id,
                 eemast.ssn,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.mastertax_code AS mastertax_code,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 taxType.state,
                 SUM(eor_tax.taxable_amount) AS SIT_taxable_wages,
                 SUM(eor_tax.amount_calculated_on) AS SIT_calculated_on,
                 SUM(eor_tax.amount) AS SIT_tax
      INTO       #sit_data
      FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                          AND inv_grp.is_deleted = 0
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                              AND tch.is_deleted = 0
                                                              AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
                                                           AND taxType.mastertax_code LIKE '%SIT%'
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      JOIN       [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      JOIN       #tmpkeys (Nolock) ON eor_emp.eor_employee_id = #tmpkeys.eor_employee_id
      WHERE      eor_tax.is_deleted = 0
                 AND inv_grp.is_sent_to_accounting = 1
                 AND sheet.pay_date BETWEEN @Month1_Start AND @Month3_End
                 AND emp_type.employee_type != 'CORP'
      GROUP      BY
        inv_grp.eor_id,
        Aa_Eor.mastertax_code,
        taxType.mastertax_code,
        taxType.tax_type,
        taxType.state,
        eemast.ssn
--  select * from Zz_tables.Sui_Wages_Ytd
-- truncate table Zz_tables.Sui_Wages_Ytd
      INSERT INTO Zz_tables.Sui_Wages_Ytd
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   state,
                   pay_year,
                   ssn,
                   ytd_gross_sui_wages,
                   ytd_taxable_sui_wages,
                   ytd_suta_tax,
                   ytd_gross_sit_wages,
                   ytd_taxable_sit_wages,
                   ytd_sit_tax)
      SELECT eor_id,
             mastertax_eor,
             eor_employee_id,
             state,
             @Pay_Year,
             ssn,
             SUM(isnull(suta_taxable_wages, 0)) AS suta_taxable_wages,
             SUM(isnull(suta_calculated_on, 0)) AS suta_calculated_on,
             SUM(isnull(suta_tax, 0)) AS suta_tax,
             SUM(isnull(sit_taxable_wages, 0)) AS sit_taxable_wages,
             SUM(isnull(sit_calculated_on, 0)) AS sit_calculated_on,
             SUM(isnull(sit_tax, 0)) AS sit_tax
      FROM   (SELECT eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     state,
                     ssn,
                     suta_taxable_wages,
                     suta_calculated_on,
                     suta_tax,
                     0 AS sit_taxable_wages,
                     0 AS sit_calculated_on,
                     0 AS sit_tax
              FROM   #suta_data (Nolock)
              UNION ALL
              SELECT eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     state,
                     ssn,
                     0 AS suta_taxable_wages,
                     0 AS suta_calculated_on,
                     0 AS suta_tax,
                     sit_taxable_wages,
                     sit_calculated_on,
                     sit_tax
              FROM   #sit_data (Nolock)) t_out
      GROUP  BY
        t_out.eor_id,
        t_out.eor_employee_id,
        t_out.mastertax_eor,
        t_out.ssn,
        t_out.state;

      PRINT concat('300 finished at  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys
  END 

GO
GRANT EXECUTE ON  [CapsPay].[usp_mastertax_rts_sui_wages_ytd] TO [db_executor]
GO
