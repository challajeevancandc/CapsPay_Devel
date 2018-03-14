SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_ny_sui_wages_ytd] (@P_Quarter_Start_Date DATETIME,
                                                                 @P_Quarter_End_Date   DATETIME,
                                                                 @P_E_Mail_List        VARCHAR(Max),
                                                                 @P_User_Id            BIGINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      /* step #7 */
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
      DECLARE @Month12_End DATETIME;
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
      SET @Month3_End = concat(@Pay_Year, '-12-31 23:59:59');
      SET @Month12_End = concat(@Pay_Year, '-12-31 23:59:59');

      PRINT concat('110 starting now  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('115 month 1 start  : ', format(@Month1_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('120 month 1 end    : ', format(@Month1_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('125 month 2 start  : ', format(@Month2_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('130 month 2 end    : ', format(@Month2_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('135 month 3 start  : ', format(@Month3_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('140 month 3 end    : ', format(@Month3_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('145 month 12 end    : ', format(@Month12_End, 'yyyy-MM-dd HH:mm:ss'));

      INSERT INTO Zz_tables.Ny_Sui_Wages_Ytd
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   state,
                   pay_year,
                   ssn,
                   ytd_federal_wages,
                   ytd_ny_sit_tax,
                   ytd_nyc_tax,
                   ytd_yon_tax)
      SELECT eor_id,
             mastertax_eor,
             eor_employee_id,
             'NY' AS state,
             @Pay_Year AS pay_year,
             ssn,
             federal_wages,
             ny_sit_tax,
             nyc_tax,
             yon_tax
      FROM   (SELECT    allemps.eor_id,
                        allemps.mastertax_eor,
                        allemps.eor_employee_id,
                        allemps.ssn,
                        CASE
                          WHEN allemps.taxable_wages IS NULL THEN
                            0
                          ELSE
                            allemps.taxable_wages
                        END AS federal_wages,
                        CASE
                          WHEN ny_sit_data.tax IS NULL THEN
                            0
                          ELSE
                            ny_sit_data.tax
                        END AS ny_sit_tax,
                        CASE
                          WHEN nyc_data.tax IS NULL THEN
                            0
                          ELSE
                            nyc_data.tax
                        END AS nyc_tax,
                        CASE
                          WHEN yon_data.tax IS NULL THEN
                            0
                          ELSE
                            yon_data.tax
                        END AS yon_tax
              FROM      (SELECT     inv_grp.eor_id,
                                    Aa_Eor.mastertax_code AS mastertax_eor,
                                    eor_emp.eor_employee_id,
                                    eemast.ssn,
                                    SUM(eor_tax.taxable_amount) AS taxable_wages
                         FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
                         INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                                             AND sheet.is_deleted = 0
                                                                             AND inv_grp.is_deleted = 0
                         JOIN       [CapsPay].Tc_Timecard_Header tch (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                                 AND tch.is_deleted = 0
                         INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                                             AND eor_tax.is_deleted = 0
                         INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                                              AND taxType.is_fed = 1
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
                                    AND taxType.mastertax_code = 'FIT                 '
                                    AND sheet.pay_date BETWEEN @Month1_Start AND @Month12_End
                                    AND emp_type.employee_type != 'CORP'
                         GROUP      BY
                          inv_grp.eor_id,
                          Aa_Eor.mastertax_code,
                          eor_emp.eor_employee_id,
                          eemast.ssn) allemps
              LEFT JOIN (SELECT     inv_grp.eor_id,
                                    Aa_Eor.mastertax_code AS mastertax_eor,
                                    taxType.tax_type,
                                    isnull(taxType.mastertax_code, taxType.tax_type) AS mastertax_code,
                                    eor_emp.eor_employee_id,
                                    eemast.ssn,
                                    emp_type.employee_type,
                                    SUM(eor_tax.amount) AS tax
                         FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
                         INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                                             AND sheet.is_deleted = 0
                                                                             AND inv_grp.is_deleted = 0
                         JOIN       [CapsPay].Tc_Timecard_Header tch (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                                 AND tch.is_deleted = 0
                         INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                                             AND eor_tax.is_deleted = 0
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
                                    AND SUBSTRING(taxType.mastertax_code, 1, 5) = 'NYSIT'
                                    AND sheet.pay_date BETWEEN @Month1_Start AND @Month12_End
                                    AND emp_type.employee_type != 'CORP'
                         GROUP      BY
                          inv_grp.eor_id,
                          taxType.tax_type,
                          taxType.mastertax_code,
                          Aa_Eor.mastertax_code,
                          eor_emp.eor_employee_id,
                          eemast.ssn,
                          emp_type.employee_type) AS ny_sit_data ON allemps.mastertax_eor = ny_sit_data.mastertax_eor
                                                                    AND allemps.eor_employee_id = ny_sit_data.eor_employee_id
              LEFT JOIN (SELECT     inv_grp.eor_id,
                                    Aa_Eor.mastertax_code AS mastertax_eor,
                                    taxType.tax_type,
                                    isnull(taxType.mastertax_code, taxType.tax_type) AS mastertax_code,
                                    eor_emp.eor_employee_id,
                                    eemast.ssn,
                                    SUM(eor_tax.amount) AS tax
                         FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
                         INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                                             AND sheet.is_deleted = 0
                                                                             AND inv_grp.is_deleted = 0
                         JOIN       [CapsPay].Tc_Timecard_Header tch (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                                 AND tch.is_deleted = 0
                         INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                                             AND eor_tax.is_deleted = 0
                         INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                                              AND taxType.is_local = 1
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
                                    AND SUBSTRING(taxType.mastertax_code, 1, 5) = 'NYNYC'
                                    AND sheet.pay_date BETWEEN @Month1_Start AND @Month12_End
                                    AND emp_type.employee_type != 'CORP'
                         GROUP      BY
                          inv_grp.eor_id,
                          Aa_Eor.mastertax_code,
                          taxType.tax_type,
                          eor_emp.eor_employee_id,
                          eemast.ssn,
                          taxType.mastertax_code) AS nyc_data ON allemps.mastertax_eor = nyc_data.mastertax_eor
                                                                 AND allemps.eor_employee_id = nyc_data.eor_employee_id
              LEFT JOIN (SELECT     inv_grp.eor_id,
                                    Aa_Eor.mastertax_code AS mastertax_eor,
                                    taxType.tax_type,
                                    isnull(taxType.mastertax_code, taxType.tax_type) AS mastertax_code,
                                    eor_emp.eor_employee_id,
                                    eemast.ssn,
                                    SUM(eor_tax.amount) AS tax
                         FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
                         INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                                             AND sheet.is_deleted = 0
                                                                             AND inv_grp.is_deleted = 0
                         JOIN       [CapsPay].Tc_Timecard_Header tch (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                                 AND tch.is_deleted = 0
                         INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                                             AND eor_tax.is_deleted = 0
                         INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                                              AND taxType.is_local = 1
                                                                              AND taxType.is_deleted = 0
                         INNER JOIN [CapsPay].Aa_Eor ON inv_grp.eor_id = Aa_Eor.eor_id
                                                        AND Aa_Eor.is_deleted = 0
                         INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                                                  AND eor_emp.is_deleted = 0
                         INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                        AND eemast.is_deleted = 0
                         LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                                    AND emp_type.is_deleted = 0
                         WHERE      eor_tax.is_deleted = 0
                                    AND inv_grp.is_sent_to_accounting = 1
                                    AND SUBSTRING(taxType.mastertax_code, 1, 5) = 'NYNYY'
                                    AND sheet.pay_date BETWEEN @Month1_Start AND @Month12_End
                                    AND emp_type.employee_type != 'CORP'
                         GROUP      BY
                          inv_grp.eor_id,
                          Aa_Eor.mastertax_code,
                          taxType.mastertax_code,
                          taxType.tax_type,
                          eor_emp.eor_employee_id,
                          eemast.ssn) AS yon_data ON allemps.mastertax_eor = yon_data.mastertax_eor
                                                     AND allemps.eor_employee_id = yon_data.eor_employee_id) rec601_ny
      ORDER  BY
        eor_id,
        ssn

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
GRANT EXECUTE ON  [CapsPay].[usp_mastertax_rts_ny_sui_wages_ytd] TO [db_executor]
GO
