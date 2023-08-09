
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

 create PROCEDURE [CapsPay].[usp_net_calc_error_validation]( @P_Invoice_Group_Id BIGINT,
        @P_User_Id INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      --	Development
      SET Nocount ON;

      --  Variables/Temp tables 
      -- Temp tables
      DROP TABLE IF EXISTS #tmp_scr
	  DROP TABLE IF EXISTS #tmp_scr_keys
	  DROP TABLE IF EXISTS #tmp_scr_keys_ps
	  DROP TABLE IF EXISTS #tmp_scr_gross
	  DROP TABLE IF EXISTS #tmp_scr_ded
	  DROP TABLE IF EXISTS #tmp_scr_chk
	  DROP TABLE IF EXISTS #tmp_scr_chk_dep
	  DROP TABLE IF EXISTS #tmp_scr_chk_seq
	  DROP TABLE IF EXISTS #tmp_wd
	  DROP TABLE IF EXISTS #tmp_gross_lines
	  DROP TABLE IF EXISTS #tmp_min_max_work_dates

      CREATE TABLE #tmp_scr_keys
        (
           table_id              BIGINT IDENTITY,
           invoice_group_id      BIGINT,
           pay_sheet_id          BIGINT,
           ps_payment_id         BIGINT,
           pay_sheet_reprint_id  BIGINT,
           reissued_check_detail VARCHAR(500),
           is_negative           SMALLINT DEFAULT 0,
           is_adjustment         SMALLINT DEFAULT 0,
           is_reissued_from      SMALLINT DEFAULT 0,
           is_reissued_to        SMALLINT DEFAULT 0,
		   Is_Paper_Less         TINYINT,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmp_scr_keys_ps
        (
           pay_sheet_id           BIGINT,
           pay_sheet_reprint_id   BIGINT,
           pay_sheet_id_coalesced BIGINT,
           is_adjustment          SMALLINT DEFAULT 0,
           PRIMARY KEY(pay_sheet_id)
        )

      CREATE INDEX Ix_tmpscrkeys_idpay_sheet
        ON #tmp_scr_keys(pay_sheet_id)

      CREATE INDEX Ix_tmpscrkeysps_idpay_sheet_reprint
        ON #tmp_scr_keys_ps(pay_sheet_reprint_id)

      CREATE INDEX Ix_tmpscrkeysps_idpay_sheet_coalesced
        ON #tmp_scr_keys_ps(pay_sheet_id_coalesced)
		
      --  Grab the keys
      INSERT #tmp_scr_keys
             (invoice_group_id,
              pay_sheet_id,
              ps_payment_id,
              pay_sheet_reprint_id,
              is_negative,
			  Is_Paper_Less)
      SELECT   DISTINCT  
                 Ig.invoice_group_id,
                 Ps.pay_sheet_id,
                 Pp.ps_payment_id,
                 Ps.pay_sheet_reprint_id,
                 CASE
                   WHEN RTRIM(LTRIM(pb.Batch_Type)) != 'REISSUE_CHECK' THEN
                     isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment),
					 (CASE WHEN Tchavoid.timecard_header_id IS NOT NULL THEN
                           1
                         ELSE
                           0
                       END))
                   ELSE
                     0
                 END AS Is_negative,
				 ISNULL(ps.Is_Paper_Less,0) AS Is_Paper_Less
       FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                        AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                        AND Pp.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                        AND Tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON tch.Batch_Id = Pb.Batch_Id
                                        AND Pb.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                        AND Tcha.is_deleted = 0
	  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tchavoid ON Tchavoid.timecard_header_id = tcha.timecard_header_id
                                         AND Tchavoid.is_deleted = 0
                                         AND Tchavoid.void_type = 'Void'
      WHERE     ig.invoice_group_id = @P_Invoice_Group_Id
                   AND Ig.is_deleted = 0
				 ORDER BY 1 DESC

      --	look for re-issue detail (reissue from...)	
      UPDATE #tmp_scr_keys
      SET    is_reissued_from = 1,
             reissued_check_detail = 'Re-issue of original check '
                                     + CAST(Sheetreprint.check_number AS VARCHAR)
                                     + ' dated '
                                     + isnull(format(Sheetreprint.pay_date, 'MM/dd/yyyy'), '')
      FROM   #tmp_scr_keys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint 
							ON #tmp_Scr_Keys.pay_sheet_reprint_id = Sheetreprint.pay_sheet_id
                                 AND Sheetreprint.is_deleted = 0

      --	look for re-issue detail (reissued to...)	
      UPDATE #tmp_scr_keys
      SET    is_reissued_to = 1,
             reissued_check_detail = 'Re-issued on check '
                                     + CAST(Sheetreprint.check_number AS VARCHAR)
                                     + ' dated '
                                     + isnull(format(Sheetreprint.pay_date, 'MM/dd/yyyy'), '')
      FROM   #tmp_scr_keys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint 
							ON #tmp_Scr_Keys.pay_sheet_id = Sheetreprint.pay_sheet_reprint_id
                                    AND Sheetreprint.is_deleted = 0

      --	pay sheet keys table
      INSERT #tmp_scr_keys_ps
             (pay_sheet_id,
              pay_sheet_reprint_id,
              pay_sheet_id_coalesced,
              is_adjustment)
      SELECT pay_sheet_id,
             MAX(pay_sheet_reprint_id) AS Pay_sheet_reprint_id,
             COALESCE(MAX(pay_sheet_reprint_id), pay_sheet_id) AS Pay_sheet_id_coalesced,
             MIN(is_negative) AS Is_adjustment
      FROM   #tmp_scr_keys
      GROUP  BY
        pay_sheet_id

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT     Tch.pay_sheet_id,--tch.Batch_Id,
                        NULL AS union_id,
                        isnull(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                        isnull(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                        Tcg.g_gross AS Pay_amount,
                        Tcg.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                       AND Tcd.is_deleted = 0
             INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                         AND Tcg.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT     Tch.pay_sheet_id,--tch.Batch_Id,
                        NULL AS union_id,
                        Tcg.work_start_date AS Work_start_date,
                        Tcg.work_end_date AS Work_end_date,
                        Tcg.g_gross AS Pay_amount,
                        Tcg.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
                        AND Tcg.timecard_day_id IS NULL
             --Expenses
             UNION ALL
             SELECT     Tch.pay_sheet_id,--tch.Batch_Id,
                        NULL AS union_id,
                        Tce.expense_date AS Work_start_date,
                        Tce.expense_date AS Work_end_date,
                        ROUND(Tce.expense_amount,2) AS Pay_amount,
                        Tce.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN CapsPay.vw_tc_expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                  AND Tce.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
                        AND isnull(Tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT     Tch.pay_sheet_id,--tch.Batch_Id,
                         NULL AS union_id,
                         Tco.other_pay_date AS Work_start_date,
                         Tco.other_pay_date AS Work_end_date,
                         Tco.other_pay_total_gross AS Pay_amount,
                         is_taxable AS Is_taxable,
                         isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                         isnull(Tcha.is_void_check, 0) AS Is_void_check
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
              INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                     AND Tco.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                       AND Tcha.is_deleted = 0
              WHERE      Tch.is_deleted = 0
                         AND isnull(Tch.timecard_type_id, 0) != 5) AS A

      --  Gross Pay by pay_sheet
      SELECT     Tcg.pay_sheet_id,--tcg.Batch_Id,
                 isnull(iif(Tcg.is_void_check > Tcg.is_negative_adjustment, Tcg.is_void_check, Tcg.is_negative_adjustment), 0) AS Is_negative,
                 null AS Union_id,
                 MIN(CASE
                       WHEN Tcg.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         Tcg.work_start_date
                     END) AS Min_work_date,
                 MAX(CASE
                       WHEN Tcg.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         Tcg.work_end_date
                     END) AS Max_work_date,
                 SUM(CASE
                       WHEN Emp_type.employee_type_id != 2
                            AND isnull(Tcg.is_taxable, 1) = 1 THEN
                         Tcg.pay_amount
                       ELSE
                         0
                     END) AS Taxable_gross,
                 SUM(CASE
                       WHEN isnull(Tcg.is_taxable, 1) = 0 THEN
                         Tcg.pay_amount
                       ELSE
                         0
                     END) AS Nontaxable_gross,
                 SUM(CASE
                       WHEN Emp_type.employee_type_id = 2
                            AND isnull(Tcg.is_taxable, 1) = 1 THEN
                         Tcg.pay_amount
                       ELSE
                         0
                     END) AS Corp_gross,
                 SUM(isnull(Tcg.pay_amount, 0)) AS Total_gross
      INTO       #tmp_scr_gross
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tcg.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                AND Emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
                                                      AND Emp_type.is_deleted = 0
      GROUP      BY
        Tcg.pay_sheet_id,--tcg.Batch_Id,
        isnull(iif(Tcg.is_void_check > Tcg.is_negative_adjustment, Tcg.is_void_check, Tcg.is_negative_adjustment), 0)

      --	pay sheet default work dates
      SELECT pay_sheet_id,
             MIN(min_work_date) AS Min_work_date,
             MAX(max_work_date) AS Max_work_date
      INTO   #tmp_wd
      FROM   #tmp_scr_gross
      GROUP  BY
        pay_sheet_id

      --  Deductions (taxes, deductions, garnishments) by pay_sheet
      --  emp taxes
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0) AS Is_negative,
                 'T' AS Ded_category,
                 CAST(CASE
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%FICA%' THEN
                          'tax_FICA'
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%MEDI%' THEN
                          'tax_MEDI'
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%FIT%' THEN
                          'tax_FIT'
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%SIT%' THEN
                          'tax_SIT'
                        WHEN isnull(Tax_type.is_local, 0) = 1 THEN
                          'tax_local'
                        ELSE
                          'tax_other'
                      END AS CHAR(20)) AS Ded_type,
                 CAST(SUM(isnull(Emp_tax.amount, 0)) AS DECIMAL(20, 2)) AS Ded_amount
      INTO       #tmp_scr_ded
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON Tch.timecard_header_id = Emp_tax.timecard_header_id
                                               AND Emp_tax.is_employee_tax = 1
                                               AND Emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON Emp_tax.tax_type_id = Tax_type.tax_type_id
                                                 AND Tax_type.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Emp_tax.timecard_header_void_id
                                                               AND Tcha.is_deleted = 0
      GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0),
        CAST(CASE
               WHEN isnull((Tax_type.tax_type), '') LIKE '%FICA%' THEN
                 'tax_FICA'
               WHEN isnull((Tax_type.tax_type), '') LIKE '%MEDI%' THEN
                 'tax_MEDI'
               WHEN isnull((Tax_type.tax_type), '') LIKE '%FIT%' THEN
                 'tax_FIT'
               WHEN isnull((Tax_type.tax_type), '') LIKE '%SIT%' THEN
                 'tax_SIT'
               WHEN isnull(Tax_type.is_local, 0) = 1 THEN
                 'tax_local'
               ELSE
                 'tax_other'
             END AS CHAR(20))

      --  emp deductions    
      INSERT #tmp_scr_ded
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0) AS Is_negative,
                 'D' AS Ded_category,
                 'Deductions' AS Ded_type,
                 SUM(isnull(Deduction.amount, 0)) AS Ded_amount
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced = Tch.pay_sheet_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON Tch.timecard_header_id = Deduction.timecard_header_id
                                                            AND Deduction.is_not_taken = 0
                                                            AND Deduction.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                               AND Tcha.is_deleted = 0
	 GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0)

      --  garnisments and trust funds
      INSERT #tmp_scr_ded
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 iif(Deduction.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) AS Is_negative,
                 'G' AS Ded_category,
                 'Deductions' AS Ded_type,
                 SUM(isnull(Deduction.amount, 0)) AS Ded_amount
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Ps_Deduction deduction ON #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced = Deduction.pay_sheet_id
                                                   AND Deduction.is_deleted = 0
      GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        iif(Deduction.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0)

      --  Payments - by pay_sheet
      SELECT     DISTINCT
                 #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), #tmp_Scr_Keys_Ps.is_adjustment) AS Is_negative,
                 CASE
                   WHEN #tmp_Scr_Keys_Ps.pay_sheet_reprint_id IS NOT NULL THEN
                     1
                   ELSE
                     0
                 END AS Is_reissue,
                 Payment.ps_payment_id AS Ps_payment_id,
                 isnull(Payment.payment_number, 1) AS Payment_number,
                 Payment.check_number AS Check_number,
                 Payment.payment_status AS Payment_status,
                 isnull(Payment.payment_type, 'C') AS Payment_type,
                 CASE
                   WHEN Payment.payment_type = 'C' THEN
                     isnull(Payment.amount, 0)
                   ELSE
                     0
                 END AS Check_amount,
                 CASE
                   WHEN Payment.payment_type = 'D' THEN
                     isnull(Payment.amount, 0)
                   ELSE
                     0
                 END AS Deposit_amount,
                 Tcha.void_type AS Void_type
      INTO       #tmp_scr_chk
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Ps_Payment payment ON #tmp_Scr_Keys_Ps.pay_sheet_id = Payment.pay_sheet_id
                                               AND Payment.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Payment.pay_sheet_id
                                                   AND Tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Payment.timecard_header_void_id
                                                               AND Tcha.is_deleted = 0
      WHERE      (isnull(Tcha.timecard_header_id, 0) = 0
                   OR Payment.payment_status = 'V')

      SELECT pay_sheet_id,
             is_negative,
             is_reissue AS Is_reissue,
             ps_payment_id AS Ps_payment_id,
             payment_number AS Payment_number,
             check_number,
             payment_status AS Payment_status,
             payment_type AS Payment_type,
             SUM(check_amount) AS Check_amount,
             SUM(deposit_amount) AS Deposit_amount,
             void_type AS Void_type
      INTO   #tmp_scr_chk_dep
      FROM   #tmp_scr_chk
      GROUP  BY
        pay_sheet_id,
        is_negative,
        is_reissue,
        ps_payment_id,
        payment_number,
        check_number,
        payment_status,
        payment_type,
        void_type

      --	first check for each pay_sheet (in case we have dup payment_number)
      SELECT #tmp_Scr_Chk_Dep.pay_sheet_id,
             MAX(iif(is_negative = 1, 1, 0)) AS Is_negative,
             isnull(MIN(payment_number), 1) AS Payment_number,
             MAX(#tmp_Scr_Chk_Dep.ps_payment_id) AS Ps_payment_id
      INTO   #tmp_scr_chk_seq
      FROM   #tmp_scr_chk_dep
      WHERE  is_reissue = 0
              OR (is_reissue = 1
                  AND ISNULL(payment_status,'') != 'V')
      GROUP  BY
        #tmp_Scr_Chk_Dep.pay_sheet_id,
        CASE
          WHEN void_type = 'Void' THEN
            void_type
          ELSE
            ''
        END -- ,	is_negative
      ORDER  BY
        MAX(check_number);

      SELECT    #tmp_Scr_Keys.pay_sheet_id, 
                MIN(isnull(#tmp_Scr_Gross.min_work_date, #tmp_Wd.min_work_date)) AS Min_work_date,
                MAX(isnull(#tmp_Scr_Gross.max_work_date, #tmp_Wd.max_work_date)) AS Max_work_date
      INTO      #tmp_min_max_work_dates
      FROM      #tmp_scr_keys
      LEFT JOIN #tmp_scr_gross ON #tmp_Scr_Gross.pay_sheet_id = #tmp_Scr_Keys.pay_sheet_id
      LEFT JOIN #tmp_wd ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Wd.pay_sheet_id
      GROUP     BY
        #tmp_Scr_Keys.pay_sheet_id

      --  Final resultset
      --  aggregate keys based on level of detail
      SELECT     DISTINCT
                 Ps.pay_sheet_id AS Idpay_sheet,--Batch_Id  AS batch_id,
                 iif(#tmp_Scr_Keys.is_negative = 1, 1, 0) AS Is_negative,
                 Ig.invoice_group_id AS Idinvoice_group,
                 'xxx-xx-' + SUBSTRING(Ps.ssn, 6, 4) AS Ssn_masked,
                 'xxx-xx-' + SUBSTRING(Ps.ssn, 6, 4) AS Employee_number,
                 (isnull(concat(Ps.last_name, ', '), '')) + isnull((Ps.first_name), '') + (isnull(concat(' ', Ps.middle_initial), '')) AS Payee,
                 #tmp_Scr_Gross.total_gross AS Total_gross,
                 isnull(Ded.tax_fica, 0) AS Tax_fica,
                 isnull(Ded.tax_medi, 0) AS Tax_medi,
                 isnull(Ded.tax_fit, 0) AS Tax_fit,
                 isnull(Ded.tax_sit, 0) AS Tax_sit,
                 isnull(Ded.tax_local, 0) AS Tax_local,
                 isnull(Ded.tax_other, 0) AS Tax_other,
                 isnull(Ded.deduction_amount, 0) AS Deduction_amount,
                 CASE
                   WHEN Chk.is_negative = #tmp_Scr_Keys.is_negative THEN
                     Chk.check_amount
                   ELSE
                     0
                 END AS Check_amount,
                 CASE
                   WHEN Chk.is_negative = #tmp_Scr_Keys.is_negative THEN
                     Chk.deposit_amount
                   ELSE
                     0
                 END AS Deposit_amount,
                 #tmp_Scr_Keys.is_reissued_to AS Is_reissued_to,
                 Chk.payment_type AS Payment_type,
                 Chk.payment_status AS Payment_status
      INTO       #tmp_scr
      FROM       #tmp_scr_keys
      LEFT JOIN  (SELECT pay_sheet_id,
                         is_negative AS Is_negative,
                         ps_payment_id,
                         payment_status AS Payment_status,
                         payment_number,
                         check_number AS Check_number,
                         SUM(check_amount) AS Check_amount,
                         SUM(deposit_amount) AS Deposit_amount,
                         payment_type AS Payment_type
                  FROM   #tmp_scr_chk_dep
                  GROUP  BY
                   pay_sheet_id,
                   is_negative,
                   ps_payment_id,
                   payment_status,
                   payment_number,
                   check_number,
                   payment_type) chk ON #tmp_Scr_Keys.pay_sheet_id = Chk.pay_sheet_id
                                        AND #tmp_Scr_Keys.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmp_scr_chk_seq ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Scr_Chk_Seq.pay_sheet_id
                                     AND #tmp_Scr_Chk_Seq.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmp_scr_gross ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Scr_Gross.pay_sheet_id
                                   AND #tmp_Scr_Keys.is_negative = #tmp_Scr_Gross.is_negative
                                   AND #tmp_Scr_Chk_Seq.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmp_wd ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Wd.pay_sheet_id
      LEFT JOIN  #tmp_min_max_work_dates ON #tmp_Min_Max_Work_Dates.pay_sheet_id = #tmp_Scr_Keys.pay_sheet_id
      LEFT JOIN  (SELECT pay_sheet_id,
                         is_negative,
                         SUM(CASE
                               WHEN ded_type = 'tax_FICA' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_fica,
                         SUM(CASE
                               WHEN ded_type = 'tax_MEDI' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_medi,
                         SUM(CASE
                               WHEN ded_type = 'tax_FIT' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_fit,
                         SUM(CASE
                               WHEN ded_type = 'tax_SIT' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_sit,
                         SUM(CASE
                               WHEN ded_type = 'tax_local' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_local,
                         SUM(CASE
                               WHEN ded_type = 'tax_other' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_other,
                         SUM(CASE
                               WHEN ded_type = 'deductions' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Deduction_amount
                  FROM   #tmp_scr_ded
                  GROUP  BY
                   pay_sheet_id,
                   is_negative) Ded ON #tmp_Scr_Keys.pay_sheet_id = Ded.pay_sheet_id
                                       AND #tmp_Scr_Keys.is_negative = Ded.is_negative
                                       AND #tmp_Scr_Chk_Seq.ps_payment_id = Chk.ps_payment_id
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmp_Scr_Keys.invoice_group_id = Ig.invoice_group_id
                                                AND Ig.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Scr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      WHERE      (isnull(#tmp_Scr_Gross.total_gross, 0) + CASE WHEN Chk.is_negative = #tmp_Scr_Keys.is_negative THEN (Chk.check_amount+Chk.deposit_amount) ELSE 0 END != 0)
      

		

      UPDATE #tmp_scr
      SET  #tmp_scr.check_amount = 0,
             #tmp_scr.total_gross = 0,
             #tmp_scr.tax_fica = 0,
             #tmp_scr.tax_medi = 0,
             #tmp_scr.tax_fit = 0,
             #tmp_scr.tax_sit = 0,
             #tmp_scr.tax_local = 0,
             #tmp_scr.tax_other = 0,
             #tmp_scr.deduction_amount = 0
      WHERE  #tmp_Scr.is_reissued_to = 0
             AND #tmp_Scr.payment_status = 'V'
             AND #tmp_Scr.check_amount = 0
		     -- AND Payment_type='C'
		   DROP TABLE IF EXISTS #tmp_calc_net

SELECT Idinvoice_group AS invoiceGroupId,
	  --batch_id AS batchId,
	  Payment_status AS paymentStatus,
	  Payment_type AS paymentType,
	  Check_amount AS checkAmount,
	  Deposit_amount AS depositAmount,
	  (tax_MEDI+tax_FIT+tax_SIT+tax_local+tax_other+deduction_amount+tax_FICA) AS deductions,
	  CASE when(payment_status ='V')
	then iif ((check_amount< 0 or  deposit_amount< 0), 0,
			CASE WHEN ( payment_type='C') 
			THEN check_amount  
			ELSE deposit_amount END ) 
ELSE (check_amount+deposit_amount )-
(ISNULL(total_gross,0)-
         (tax_MEDI+tax_FIT+tax_SIT+tax_local+tax_other+deduction_amount+tax_FICA )
)END  AS netCheck,
IIF (((check_amount = null and  deposit_amount= null) or 
        (payment_status='v' and ( check_amount< 0  or  deposit_amount< 0))) ,0,
		case when  (payment_status='v')
		  then
			 iif(payment_type='c' ,check_amount-(isnull(total_gross,0)-(tax_FICA+tax_MEDI+tax_FIT+tax_SIT+tax_local+tax_other+deduction_amount))
			 , deposit_amount-( isnull(total_gross,0)- (tax_FICA+tax_MEDI+tax_FIT+tax_SIT+tax_local+tax_other+deduction_amount ))
			)
		  else (check_amount+deposit_amount)-(isnull(total_gross,0)- (tax_FICA+tax_MEDI+tax_FIT+tax_SIT+tax_local+tax_other+deduction_amount ))
    END ) AS netPsCalc
	INTO #tmp_calc_net  
 FROM #tmp_scr

 SELECT  TOP 1 
        invoiceGroupId,
        --batchId,
        --paymentStatus,
        paymentType,
        checkAmount,
        depositAmount,
        deductions,
        netCheck,
        netPsCalc
 FROM #tmp_calc_net
 --INSERT INTO CapsPay.Pr_Invoice_Messages
 --(
 --    Invoice_Id,
 --    Invoice_Sheet_Id,
 --    Message_Type,
 --    Message,
 --    Is_Deleted,
 --    Created_On,
 --    Created_By,
 --    Invoice_Group_Id,
 --    Severity
 --)
 --SELECT DISTINCT NULL,    -- Invoice_Id - bigint
 --    NULL,    -- Invoice_Sheet_Id - int
 --    NULL,    -- Message_Type - varchar(50)
 --    CONCAT('Batch #',tcalc.batch_id,' has net calc error(s) and cannot be finalized.'),    -- Message - varchar(255)
 --    0, -- Is_Deleted - bit
 --    GETDATE(), -- Created_On - datetime
 --    10347,    -- Created_By - int
 --    @P_Invoice_Group_Id,    -- Invoice_Group_Id - bigint
 --    'E'     -- Severity - varchar(3)
 --    FROM #tmp_calc_net tcalc
 --WHERE tcalc.check_net!=0 AND tcalc.ps_calc_net!=0
	
      -- Temp tables
      
        DROP TABLE IF EXISTS #tmp_scr
		DROP TABLE IF EXISTS #tmp_scr_keys
        DROP TABLE IF EXISTS #tmp_scr_keys_ps
        DROP TABLE IF EXISTS #tmp_scr_gross
        DROP TABLE IF EXISTS #tmp_scr_ded
        DROP TABLE IF EXISTS #tmp_scr_chk
        DROP TABLE IF EXISTS #tmp_scr_chk_dep
        DROP TABLE IF EXISTS #tmp_scr_chk_seq
        DROP TABLE IF EXISTS #tmp_wd
        DROP TABLE IF EXISTS #tmp_min_max_work_dates
  END

GO


