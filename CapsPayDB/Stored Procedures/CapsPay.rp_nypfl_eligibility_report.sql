SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE CapsPay.rp_nypfl_eligibility_report @P_Corp_Id          VARCHAR(10),
                                                    @P_Check_Start_Date DATE,
                                                    @P_Check_End_Date   DATE,
                                                    @P_SSN_From         VARCHAR(20),
                                                    @P_SSN_TO           VARCHAR(20),
                                                    @P_Opt_Out_Emp_Only VARCHAR(10),
                                                    @P_Rpt_Format       VARCHAR(50),
                                                    @P_User_Id          VARCHAR(10),
                                                    @P_Eor_Id           TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Eor_Id TINYINT = @P_Corp_Id;
      DECLARE @V_Check_Start_Date DATE = @P_Check_Start_Date;
      DECLARE @V_Check_End_Date DATE = isnull(@P_Check_End_Date, @P_Check_Start_Date);
      DECLARE @V_Opt_Out_Emp_Only BIT = iif(@P_Opt_Out_Emp_Only = 'true', 1, 0);
      DECLARE @V_SSN_From VARCHAR(20) = @P_SSN_From;
      DECLARE @V_SSN_TO VARCHAR(20) = isnull(@P_SSN_TO, @P_SSN_From);

      IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;

      IF OBJECT_ID('tempdb..#employee_work_days1') IS NOT NULL
        DROP TABLE #employee_work_days1;

      CREATE TABLE #tmp
        (
           corp_code          VARCHAR(10),
           ssn                VARCHAR(20),
           eor_employee_id    INT,
           timecard_header_id BIGINT,
           last_name          VARCHAR(50),
           first_name         VARCHAR(50)
        );

      INSERT INTO #tmp
                  (corp_code,
                   ssn,
                   eor_employee_id,
                   last_name,
                   first_name)
      SELECT DISTINCT
             a.corp_code,
             a.ssn,
             a.eor_employee_id,
             a.last_name,
             a.first_name
      FROM   (SELECT DISTINCT
                     eor.corp_code,
                     ps.ssn,
                     tch.timecard_header_id,
                     ps.eor_employee_id,
                     ps.last_name,
                     ps.first_name,
                     tcg.work_start_date,
                     tcg.work_end_date
              FROM   CapsPay.Ps_Pay_Sheet ps
              JOIN   CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
              JOIN   CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                      AND tcg.is_deleted = 0
              JOIN   CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
              JOIN   CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
              WHERE  ps.is_deleted = 0
                     AND tcg.work_state = 'NY'
                     AND ig.is_sent_to_accounting = 1
                     AND ig.eor_id = @V_Eor_Id
                     AND ((@V_Check_Start_Date IS NOT NULL
                           AND (ps.pay_date BETWEEN @P_Check_Start_Date AND @P_Check_End_Date))
                           OR (@V_Check_Start_Date IS NULL
                               AND ps.pay_date >= DATEADD(MONTH, -12, GETDATE())))
                     AND (@V_SSN_From IS NULL
                           OR ps.ssn BETWEEN @V_SSN_From AND @V_SSN_TO)
                     AND ((isnull(@V_Opt_Out_Emp_Only, 0) = 1
                           AND EXISTS (SELECT 1
                                       FROM   CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out emphto
                                       WHERE  ps.eor_employee_id = emphto.eor_employee_id
                                              AND emphto.is_deleted = 0
											  AND emphto.InActive = 0
											  ))
                           OR isnull(@V_Opt_Out_Emp_Only, 0) = 0)) AS a;

      SELECT eor_employee_id,
             work_state,
             work_start_date,
             work_end_date,
             a.is_negative_line,
             a.timecard_day_id
      INTO   #employee_work_days
      FROM   (SELECT     DISTINCT
                         ig.client_id AS client_id,
                         sheet.eor_employee_id AS eor_employee_id,
                         tch.batch_id,
                         tcg.work_state,
                         tcg.work_start_date AS Work_Start_Date,
                         tcg.work_end_date AS Work_End_Date,
                         isnull(tcha.is_negative_adjustment, 0) AS is_negative_line,
                         tcg.timecard_day_id
              FROM       CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
              INNER JOIN #tmp ps ON ps.eor_employee_id = sheet.eor_employee_id
              INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
              INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee eor WITH ( NOLOCK ) ON eor.eor_employee_id = tch.eor_employee_id
                                                                        AND eor.is_deleted = 0
              LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              INNER JOIN CapsPay.tc_timecard_gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                          AND tcg.is_deleted = 0
              LEFT JOIN  CapsPay.Tc_Timecard_Header tchto ON tchto.timecard_header_adjusted_from_id = tch.timecard_header_id
                                                             AND tchto.is_deleted = 0
              WHERE      pb.batch_type != 'Reissue-Checks'
                         AND sheet.is_deleted = 0
                         AND ig.is_deleted = 0
                         AND ig.is_sent_to_accounting = 1
                         AND tcg.work_state = 'NY'
                         AND tcg.work_start_date >= eor.eor_hire_date) AS a
      GROUP  BY
        eor_employee_id,
        work_start_date,
        work_end_date,
        work_state,
        a.is_negative_line,
        a.timecard_day_id

      SELECT eor_employee_id,
             work_state,
             SUM(CASE
                   WHEN is_negative_line = 1 THEN
                     (DATEDIFF(DAY, work_start_date, work_end_date)
                      + 1) * -1
                   ELSE
                     DATEDIFF(DAY, work_start_date, work_end_date)
                     + 1
                 END) AS totalNumberOfWorkDays
      INTO   #employee_work_days1
      FROM   #employee_work_days
      GROUP  BY
        eor_employee_id,
        work_state

      SELECT concat('EOR', ',', 'SSN', ',', 'Employee Last Name', ',', 'Employee First Name', ',', 'Number of Days Worked', ',', 'Eligible?', ',', 'Opted Out?', ',', 'Opt Out Effective Date')
      UNION ALL
      SELECT    concat(t.corp_code, ',', t.ssn, ',', REPLACE(t.last_name, ',', ' '), ',', REPLACE(t.first_name, ',', ' '), ',', CONVERT(VARCHAR(100), SUM(wdays.totalnumberofworkdays)), ',',
                          CONVERT(VARCHAR(1), iif(SUM(wdays.totalnumberofworkdays) >= 175, 'Y', 'N')), ',', CONVERT(VARCHAR(1), iif(MAX(emphto.eor_employee_head_tax_opt_out_id) IS NOT NULL, 'Y', 'N'))
                ,
                ',',
                CONVERT(
                          VARCHAR(30), MAX(emphto.effective_date)))
      FROM      #tmp t
      JOIN      #employee_work_days1 wdays ON wdays.eor_employee_id = t.eor_employee_id
      LEFT JOIN CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out emphto ON emphto.eor_employee_id = t.eor_employee_id
                                                                   AND emphto.is_deleted = 0
																   AND emphto.InActive = 0
      LEFT JOIN CapsPay.Pr_Tax_Non_Symmetry ptn ON ptn.tax_non_symmetry_id = emphto.tax_non_symmetry_id
                                                   AND ptn.is_deleted = 0
      LEFT JOIN CapsPay.Pr_Tax_Type pt ON pt.tax_type_id = ptn.tax_type_id
                                          AND pt.is_deleted = 0
                                          AND pt.description = 'NY Paid Family Leave'
      GROUP     BY
        t.corp_code,
        t.ssn,
        t.eor_employee_id,
        t.last_name,
        t.first_name;

      IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;

      IF OBJECT_ID('tempdb..#employee_work_days1') IS NOT NULL
        DROP TABLE #employee_work_days1;
  END; 
