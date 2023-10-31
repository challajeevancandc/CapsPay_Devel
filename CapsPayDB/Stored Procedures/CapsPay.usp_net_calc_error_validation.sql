SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_net_calc_error_validation]
(
  @P_Invoice_Group_Id BIGINT,
    @P_User_Id INT
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
IF ISNULL(@P_User_Id,0)=0
        SET @P_User_Id = (SELECT Updated_By
		FROM CapsPay.Pr_Invoice_Group 
		WHERE Invoice_Group_Id=@P_Invoice_Group_Id
		)

	INSERT INTO CapsPay.Pr_Gtn_Invoice_Log
	(
	    Invoice_Group_Id,
	    Process_Type,
	    Process_Start_Time,
	    Updated_By,
	    Check_Print_Date,
	    Approval_Status
	)
	VALUES
	(   @P_Invoice_Group_Id, -- Invoice_Group_Id - bigint
	    'Netcalcvalidation -Start', -- Process_Type - varchar(30)
	    GETDATE(), -- Process_Start_Time - datetime
	    @P_User_Id, -- Updated_By - int
	    NULL, -- Check_Print_Date - date
	    NULL  -- Approval_Status - tinyint
	    )

    -- Temp tables
    DROP TABLE IF EXISTS #tmp_scr;
    DROP TABLE IF EXISTS #tmp_scr_keys;
    DROP TABLE IF EXISTS #tmp_scr_keys_ps;
    DROP TABLE IF EXISTS #tmp_scr_gross;
    DROP TABLE IF EXISTS #tmp_scr_ded;
    DROP TABLE IF EXISTS #tmp_scr_chk;
    DROP TABLE IF EXISTS #tmp_scr_chk_dep;
    DROP TABLE IF EXISTS #tmp_scr_chk_seq;
    DROP TABLE IF EXISTS #tmp_wd;
    DROP TABLE IF EXISTS #tmp_gross_lines;
    DROP TABLE IF EXISTS #tmp_min_max_work_dates;

    CREATE TABLE #tmp_scr_keys
    (
        table_id BIGINT IDENTITY,
        invoice_group_id BIGINT,
        pay_sheet_id BIGINT,
        ps_payment_id BIGINT,
        pay_sheet_reprint_id BIGINT,
        reissued_check_detail VARCHAR(500),
        is_negative SMALLINT
            DEFAULT 0,
        is_adjustment SMALLINT
            DEFAULT 0,
        is_reissued_from SMALLINT
            DEFAULT 0,
        is_reissued_to SMALLINT
            DEFAULT 0,
        Is_Paper_Less TINYINT,
        PRIMARY KEY (table_id)
    );

    CREATE TABLE #tmp_scr_keys_ps
    (
        pay_sheet_id BIGINT,
        pay_sheet_reprint_id BIGINT,
        pay_sheet_id_coalesced BIGINT,
        is_adjustment SMALLINT
            DEFAULT 0,
        PRIMARY KEY (pay_sheet_id)
    );

    CREATE INDEX Ix_tmpscrkeys_idpay_sheet ON #tmp_scr_keys (pay_sheet_id);

    CREATE INDEX Ix_tmpscrkeysps_idpay_sheet_reprint
    ON #tmp_scr_keys_ps (pay_sheet_reprint_id);

    CREATE INDEX Ix_tmpscrkeysps_idpay_sheet_coalesced
    ON #tmp_scr_keys_ps (pay_sheet_id_coalesced);

    --  Grab the keys
    INSERT #tmp_scr_keys
    (
        invoice_group_id,
        pay_sheet_id,
        ps_payment_id,
        pay_sheet_reprint_id,
        is_negative,
        Is_Paper_Less
    )
    SELECT DISTINCT
           ig.Invoice_Group_Id,
           ps.Pay_Sheet_Id,
           pp.Ps_Payment_Id,
           ps.Pay_Sheet_Reprint_Id,
           CASE
               WHEN RTRIM(LTRIM(pb.Batch_Type)) != 'REISSUE_CHECK' THEN
                   ISNULL(
                             IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment,
                           tcha.Is_Void_Check,
                           tcha.Is_Negative_Adjustment),
                             (CASE
                                  WHEN tchavoid.Timecard_Header_Id IS NOT NULL THEN
                                      1
                                  ELSE
                                      0
                              END
                             )
                         )
               ELSE
                   0
           END AS Is_negative,
           ISNULL(ps.Is_Paper_Less, 0) AS Is_Paper_Less
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Payment pp
            ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND pp.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON tch.Batch_Id = pb.Batch_Id
               AND pb.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tchavoid
            ON tchavoid.Timecard_Header_Id = tcha.Timecard_Header_Id
               AND tchavoid.Is_Deleted = 0
               AND tchavoid.Void_Type = 'Void'
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0
          AND NOT (ISNULL(tcha.Is_Void_Check, 0) = 1)
    ORDER BY 1 DESC;

    --	look for re-issue detail (reissue from...)	
    UPDATE #tmp_scr_keys
    SET is_reissued_from = 1,
        reissued_check_detail = 'Re-issue of original check ' + CAST(sheetReprint.Check_Number AS VARCHAR) + ' dated '
                                + ISNULL(FORMAT(sheetReprint.Pay_Date, 'MM/dd/yyyy'), '')
    FROM #tmp_scr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet sheetReprint
            ON #tmp_scr_keys.pay_sheet_reprint_id = sheetReprint.Pay_Sheet_Id
               AND sheetReprint.Is_Deleted = 0;

    --	look for re-issue detail (reissued to...)	
    UPDATE #tmp_scr_keys
    SET is_reissued_to = 1,
        reissued_check_detail = 'Re-issued on check ' + CAST(sheetReprint.Check_Number AS VARCHAR) + ' dated '
                                + ISNULL(FORMAT(sheetReprint.Pay_Date, 'MM/dd/yyyy'), '')
    FROM #tmp_scr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet sheetReprint
            ON #tmp_scr_keys.pay_sheet_id = sheetReprint.Pay_Sheet_Reprint_Id
               AND sheetReprint.Is_Deleted = 0;

    --	pay sheet keys table
    INSERT #tmp_scr_keys_ps
    (
        pay_sheet_id,
        pay_sheet_reprint_id,
        pay_sheet_id_coalesced,
        is_adjustment
    )
    SELECT pay_sheet_id,
           MAX(pay_sheet_reprint_id) AS Pay_sheet_reprint_id,
           COALESCE(MAX(pay_sheet_reprint_id), pay_sheet_id) AS Pay_sheet_id_coalesced,
           MIN(is_negative) AS Is_adjustment
    FROM #tmp_scr_keys
    GROUP BY pay_sheet_id;

    SELECT *
    INTO #tmp_gross_lines
    FROM
    (
        --Gross
        SELECT tch.Pay_Sheet_Id, --tch.Batch_Id,
               NULL AS union_id,
               ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_start_date,
               ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_end_date,
               tcg.G_Gross AS Pay_amount,
               tcg.Is_Taxable,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_negative_adjustment,
               ISNULL(tcha.Is_Void_Check, 0) AS Is_void_check
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_scr_keys_ps ps
                ON ps.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
        UNION ALL
        --Hour card expenses with no timecard day
        SELECT tch.Pay_Sheet_Id, --tch.Batch_Id,
               NULL AS union_id,
               tcg.Work_Start_Date AS Work_start_date,
               tcg.Work_End_Date AS Work_end_date,
               tcg.G_Gross AS Pay_amount,
               tcg.Is_Taxable,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_negative_adjustment,
               ISNULL(tcha.Is_Void_Check, 0) AS Is_void_check
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_scr_keys_ps ps
                ON ps.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND tcg.Timecard_Day_Id IS NULL
        --Expenses
        UNION ALL
        SELECT tch.Pay_Sheet_Id, --tch.Batch_Id,
               NULL AS union_id,
               tce.Expense_Date AS Work_start_date,
               tce.Expense_Date AS Work_end_date,
               ROUND(tce.Expense_Amount, 2) AS Pay_amount,
               tce.Is_Taxable,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_negative_adjustment,
               ISNULL(tcha.Is_Void_Check, 0) AS Is_void_check
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_scr_keys_ps ps
                ON ps.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.vw_Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
        --Other Pay
        UNION ALL
        SELECT tch.Pay_Sheet_Id, --tch.Batch_Id,
               NULL AS union_id,
               tco.Other_Pay_Date AS Work_start_date,
               tco.Other_Pay_Date AS Work_end_date,
               tco.Other_Pay_Total_Gross AS Pay_amount,
               Is_Taxable AS Is_taxable,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_negative_adjustment,
               ISNULL(tcha.Is_Void_Check, 0) AS Is_void_check
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_scr_keys_ps ps
                ON ps.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
    ) AS A;

    --  Gross Pay by pay_sheet
    SELECT tcg.Pay_Sheet_Id, --tcg.Batch_Id,
           ISNULL(IIF(tcg.Is_void_check > tcg.Is_negative_adjustment, tcg.Is_void_check, tcg.Is_negative_adjustment), 0) AS Is_negative,
           NULL AS Union_id,
           MIN(   CASE
                      WHEN tcg.Is_negative_adjustment = 1 THEN
                          NULL
                      ELSE
                          tcg.Work_start_date
                  END
              ) AS Min_work_date,
           MAX(   CASE
                      WHEN tcg.Is_negative_adjustment = 1 THEN
                          NULL
                      ELSE
                          tcg.Work_end_date
                  END
              ) AS Max_work_date,
           SUM(   CASE
                      WHEN ISNULL(emp_type.Employee_Type_Id,0) != 2
                           AND ISNULL(tcg.Is_Taxable, 1) = 1 THEN
                          tcg.Pay_amount
                      ELSE
                          0
                  END
              ) AS Taxable_gross,
           SUM(   CASE
                      WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN
                          tcg.Pay_amount
                      ELSE
                          0
                  END
              ) AS Nontaxable_gross,
           SUM(   CASE
                      WHEN emp_type.Employee_Type_Id = 2
                           AND ISNULL(tcg.Is_Taxable, 1) = 1 THEN
                          tcg.Pay_amount
                      ELSE
                          0
                  END
              ) AS Corp_gross,
           SUM(ISNULL(tcg.Pay_amount, 0)) AS Total_gross
    INTO #tmp_scr_gross
    FROM #tmp_gross_lines tcg
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tcg.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        INNER JOIN CapsPay.Aa_Employee_Type emp_type
            ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
               AND emp_type.Is_Deleted = 0
    GROUP BY tcg.Pay_Sheet_Id, --tcg.Batch_Id,
             ISNULL(
                       IIF(tcg.Is_void_check > tcg.Is_negative_adjustment,
                           tcg.Is_void_check,
                           tcg.Is_negative_adjustment),
                       0
                   );

    --	pay sheet default work dates
    SELECT Pay_Sheet_Id,
           MIN(Min_work_date) AS Min_work_date,
           MAX(Max_work_date) AS Max_work_date
    INTO #tmp_wd
    FROM #tmp_scr_gross
    GROUP BY Pay_Sheet_Id;

    --  Deductions (taxes, deductions, garnishments) by pay_sheet
    --  emp taxes
    SELECT #tmp_scr_keys_ps.pay_sheet_id,
           ISNULL(
                     IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment,
                         tcha.Is_Void_Check,
                         tcha.Is_Negative_Adjustment),
                     0
                 ) AS Is_negative,
           'T' AS Ded_category,
           CAST(CASE
                    WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%FICA%' THEN
                        'tax_FICA'
                    WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%MEDI%' THEN
                        'tax_MEDI'
                    WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%FIT%' THEN
                        'tax_FIT'
                    WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%SIT%' THEN
                        'tax_SIT'
                    WHEN ISNULL(tax_type.Is_Local, 0) = 1 THEN
                        'tax_local'
                    ELSE
                        'tax_other'
                END AS CHAR(20)) AS Ded_type,
           CAST(SUM(ISNULL(emp_tax.Amount, 0)) AS DECIMAL(20, 2)) AS Ded_amount
    INTO #tmp_scr_ded
    FROM #tmp_scr_keys_ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = #tmp_scr_keys_ps.pay_sheet_id_coalesced
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Eor_Tax emp_tax
            ON tch.Timecard_Header_Id = emp_tax.Timecard_Header_Id
               AND emp_tax.Is_Employee_Tax = 1
               AND emp_tax.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type tax_type
            ON emp_tax.Tax_Type_Id = tax_type.Tax_Type_Id
               AND tax_type.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = emp_tax.Timecard_Header_Void_Id
               AND tcha.Is_Deleted = 0
    GROUP BY #tmp_scr_keys_ps.pay_sheet_id,
             ISNULL(
                       IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment,
                           tcha.Is_Void_Check,
                           tcha.Is_Negative_Adjustment),
                       0
                   ),
             CAST(CASE
                      WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%FICA%' THEN
                          'tax_FICA'
                      WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%MEDI%' THEN
                          'tax_MEDI'
                      WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%FIT%' THEN
                          'tax_FIT'
                      WHEN ISNULL((tax_type.Tax_Type), '') LIKE '%SIT%' THEN
                          'tax_SIT'
                      WHEN ISNULL(tax_type.Is_Local, 0) = 1 THEN
                          'tax_local'
                      ELSE
                          'tax_other'
                  END AS CHAR(20));

    --  emp deductions    
    INSERT #tmp_scr_ded
    SELECT #tmp_scr_keys_ps.pay_sheet_id,
           ISNULL(
                     IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment,
                         tcha.Is_Void_Check,
                         tcha.Is_Negative_Adjustment),
                     0
                 ) AS Is_negative,
           'D' AS Ded_category,
           'Deductions' AS Ded_type,
           SUM(ISNULL(deduction.Amount, 0)) AS Ded_amount
    FROM #tmp_scr_keys_ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON #tmp_scr_keys_ps.pay_sheet_id_coalesced = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Deduction deduction
            ON tch.Timecard_Header_Id = deduction.Timecard_Header_Id
               AND deduction.Is_Not_Taken = 0
               AND deduction.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    GROUP BY #tmp_scr_keys_ps.pay_sheet_id,
             ISNULL(
                       IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment,
                           tcha.Is_Void_Check,
                           tcha.Is_Negative_Adjustment),
                       0
                   );

    --  garnisments and trust funds
    INSERT #tmp_scr_ded
    SELECT #tmp_scr_keys_ps.pay_sheet_id,
           IIF(deduction.Ps_Deduction_Adjustment_From_Id IS NOT NULL, 1, 0) AS Is_negative,
           'G' AS Ded_category,
           'Deductions' AS Ded_type,
           SUM(ISNULL(deduction.Amount, 0)) AS Ded_amount
    FROM #tmp_scr_keys_ps
        INNER JOIN CapsPay.Ps_Deduction deduction
            ON #tmp_scr_keys_ps.pay_sheet_id_coalesced = deduction.Pay_Sheet_Id
               AND deduction.Is_Deleted = 0
    GROUP BY #tmp_scr_keys_ps.pay_sheet_id,
             IIF(deduction.Ps_Deduction_Adjustment_From_Id IS NOT NULL, 1, 0);

    --  Payments - by pay_sheet
    SELECT DISTINCT
           #tmp_scr_keys_ps.pay_sheet_id,
           ISNULL(
                     IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment, tcha.Is_Void_Check, tcha.Is_Negative_Adjustment),
                     #tmp_scr_keys_ps.is_adjustment
                 ) AS Is_negative,
           CASE
               WHEN #tmp_scr_keys_ps.pay_sheet_reprint_id IS NOT NULL THEN
                   1
               ELSE
                   0
           END AS Is_reissue,
           payment.Ps_Payment_Id AS Ps_payment_id,
           ISNULL(payment.Payment_Number, 1) AS Payment_number,
           payment.Check_Number AS Check_number,
           payment.Payment_Status AS Payment_status,
           ISNULL(payment.Payment_Type, 'C') AS Payment_type,
           CASE
               WHEN payment.Payment_Type = 'C' THEN
                   ISNULL(payment.Amount, 0)
               ELSE
                   0
           END AS Check_amount,
           CASE
               WHEN payment.Payment_Type = 'D' THEN
                   ISNULL(payment.Amount, 0)
               ELSE
                   0
           END AS Deposit_amount,
           tcha.Void_Type AS Void_type
    INTO #tmp_scr_chk
    FROM #tmp_scr_keys_ps
        INNER JOIN CapsPay.Ps_Payment payment
            ON #tmp_scr_keys_ps.pay_sheet_id = payment.Pay_Sheet_Id
               AND payment.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = payment.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = payment.Timecard_Header_Void_Id
               AND tcha.Is_Deleted = 0
    WHERE (
              ISNULL(tcha.Timecard_Header_Id, 0) = 0
              OR payment.Payment_Status = 'V'
          );

    SELECT pay_sheet_id,
           Is_negative,
           Is_reissue AS Is_reissue,
           Ps_payment_id AS Ps_payment_id,
           Payment_number AS Payment_number,
           Check_number,
           Payment_status AS Payment_status,
           Payment_type AS Payment_type,
           SUM(ISNULL(Check_amount,0)) AS Check_amount,
           SUM(ISNULL(Deposit_amount,0)) AS Deposit_amount,
           Void_type AS Void_type
    INTO #tmp_scr_chk_dep
    FROM #tmp_scr_chk
    GROUP BY pay_sheet_id,
             Is_negative,
             Is_reissue,
             Ps_payment_id,
             Payment_number,
             Check_number,
             Payment_status,
             Payment_type,
             Void_type;

    --	first check for each pay_sheet (in case we have dup payment_number)
    SELECT #tmp_scr_chk_dep.pay_sheet_id,
           MAX(IIF(Is_negative = 1, 1, 0)) AS Is_negative
           --ISNULL(MIN(Payment_number), 1) AS Payment_number,
           --MAX(#tmp_scr_chk_dep.Ps_payment_id) AS Ps_payment_id
    INTO #tmp_scr_chk_seq
    FROM #tmp_scr_chk_dep
    WHERE Is_reissue = 0
          --OR
          --(
          --    Is_reissue = 1
          --    AND ISNULL(Payment_status, '') != 'V'
          --)
    GROUP BY #tmp_scr_chk_dep.pay_sheet_id
             --CASE
             --    WHEN Void_type = 'Void' THEN
             --        Void_type
             --    ELSE
             --        ''
             --END -- ,	is_negative
    --ORDER BY MAX(Check_number)
	;

    SELECT #tmp_scr_keys.pay_sheet_id,
           MIN(ISNULL(#tmp_scr_gross.Min_work_date, #tmp_wd.Min_work_date)) AS Min_work_date,
           MAX(ISNULL(#tmp_scr_gross.Max_work_date, #tmp_wd.Max_work_date)) AS Max_work_date
    INTO #tmp_min_max_work_dates
    FROM #tmp_scr_keys
        LEFT JOIN #tmp_scr_gross
            ON #tmp_scr_gross.Pay_Sheet_Id = #tmp_scr_keys.pay_sheet_id
        LEFT JOIN #tmp_wd
            ON #tmp_scr_keys.pay_sheet_id = #tmp_wd.Pay_Sheet_Id
    GROUP BY #tmp_scr_keys.pay_sheet_id;

    --  Final resultset
    --  aggregate keys based on level of detail
    SELECT DISTINCT
           ps.Pay_Sheet_Id AS Idpay_sheet, --Batch_Id  AS batch_id,
           IIF(#tmp_scr_keys.is_negative = 1, 1, 0) AS Is_negative,
           ig.Invoice_Group_Id AS Idinvoice_group,
           'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4) AS Ssn_masked,
           'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4) AS Employee_number,
           (ISNULL(CONCAT(ps.Last_Name, ', '), '')) + ISNULL((ps.First_Name), '')
           + (ISNULL(CONCAT(' ', ps.Middle_Initial), '')) AS Payee,
           #tmp_scr_gross.Total_gross AS Total_gross,
           ISNULL(Ded.Tax_fica, 0) AS Tax_fica,
           ISNULL(Ded.Tax_medi, 0) AS Tax_medi,
           ISNULL(Ded.Tax_fit, 0) AS Tax_fit,
           ISNULL(Ded.Tax_sit, 0) AS Tax_sit,
           ISNULL(Ded.Tax_local, 0) AS Tax_local,
           ISNULL(Ded.Tax_other, 0) AS Tax_other,
           ISNULL(Ded.Deduction_amount, 0) AS Deduction_amount,
           CASE
               WHEN chk.Is_negative = #tmp_scr_keys.is_negative THEN
                   chk.Check_amount
               ELSE
                   0
           END AS Check_amount,
           CASE
               WHEN chk.Is_negative = #tmp_scr_keys.is_negative THEN
                   chk.Deposit_amount
               ELSE
                   0
           END AS Deposit_amount,
           #tmp_scr_keys.is_reissued_to AS Is_reissued_to
           --chk.Payment_type AS Payment_type,
           --chk.Payment_status AS Payment_status
    INTO #tmp_scr
    FROM #tmp_scr_keys
        LEFT JOIN
        (
            SELECT pay_sheet_id,
                   Is_negative AS Is_negative,
                   --Ps_payment_id,
                   --Payment_status AS Payment_status,
                   --Payment_number,
                   --Check_number AS Check_number,
                   SUM(ISNULL(Check_amount,0)) AS Check_amount,
                   SUM(ISNULL(Deposit_amount,0)) AS Deposit_amount
                   --Payment_type AS Payment_type
            FROM #tmp_scr_chk_dep
            GROUP BY pay_sheet_id,
                     Is_negative
                     --Ps_payment_id,
                     --Payment_status,
                     --Payment_number,
                     --Check_number
                     --Payment_type
        ) chk
            ON #tmp_scr_keys.pay_sheet_id = chk.pay_sheet_id
			AND chk.Is_negative = #tmp_scr_keys.is_negative
               --AND #tmp_scr_keys.ps_payment_id = chk.Ps_payment_id
        LEFT JOIN #tmp_scr_chk_seq
            ON #tmp_scr_keys.pay_sheet_id = #tmp_scr_chk_seq.pay_sheet_id
			AND #tmp_scr_chk_seq.Is_negative = #tmp_scr_keys.is_negative
               --AND #tmp_scr_chk_seq.Ps_payment_id = chk.Ps_payment_id
        LEFT JOIN #tmp_scr_gross
            ON #tmp_scr_keys.pay_sheet_id = #tmp_scr_gross.Pay_Sheet_Id
               AND #tmp_scr_keys.is_negative = #tmp_scr_gross.Is_negative
               --AND #tmp_scr_chk_seq.Ps_payment_id = chk.Ps_payment_id
        LEFT JOIN #tmp_wd
            ON #tmp_scr_keys.pay_sheet_id = #tmp_wd.Pay_Sheet_Id
        LEFT JOIN #tmp_min_max_work_dates
            ON #tmp_min_max_work_dates.pay_sheet_id = #tmp_scr_keys.pay_sheet_id
        LEFT JOIN
        (
            SELECT pay_sheet_id,
                   Is_negative,
                   SUM(   CASE
                              WHEN Ded_type = 'tax_FICA' THEN
                                  Ded_amount
                              ELSE
                                  0
                          END
                      ) AS Tax_fica,
                   SUM(   CASE
                              WHEN Ded_type = 'tax_MEDI' THEN
                                  Ded_amount
                              ELSE
                                  0
                          END
                      ) AS Tax_medi,
                   SUM(   CASE
                              WHEN Ded_type = 'tax_FIT' THEN
                                  Ded_amount
                              ELSE
                                  0
                          END
                      ) AS Tax_fit,
                   SUM(   CASE
                              WHEN Ded_type = 'tax_SIT' THEN
                                  Ded_amount
                              ELSE
                                  0
                          END
                      ) AS Tax_sit,
                   SUM(   CASE
                              WHEN Ded_type = 'tax_local' THEN
                                  Ded_amount
                              ELSE
                                  0
                          END
                      ) AS Tax_local,
                   SUM(   CASE
                              WHEN Ded_type = 'tax_other' THEN
                                  Ded_amount
                              ELSE
                                  0
                          END
                      ) AS Tax_other,
                   SUM(   CASE
                              WHEN Ded_type = 'deductions' THEN
                                  Ded_amount
                              ELSE
                                  0
                          END
                      ) AS Deduction_amount
            FROM #tmp_scr_ded
            GROUP BY pay_sheet_id,
                     Is_negative
        ) Ded
            ON #tmp_scr_keys.pay_sheet_id = Ded.pay_sheet_id
               AND #tmp_scr_keys.is_negative = Ded.Is_negative
               --AND #tmp_scr_chk_seq.Ps_payment_id = chk.Ps_payment_id
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON #tmp_scr_keys.invoice_group_id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_scr_keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
    WHERE (ISNULL(#tmp_scr_gross.Total_gross, 0) + CASE
                                                       WHEN chk.Is_negative = #tmp_scr_keys.is_negative THEN
        (ISNULL(chk.Check_amount,0) + ISNULL(chk.Deposit_amount,0))
                                                       ELSE
                                                           0
                                                   END != 0
          );




    --UPDATE #tmp_scr
    --SET #tmp_scr.Check_amount = 0,
    --    #tmp_scr.Total_gross = 0,
    --    #tmp_scr.Tax_fica = 0,
    --    #tmp_scr.Tax_medi = 0,
    --    #tmp_scr.Tax_fit = 0,
    --    #tmp_scr.Tax_sit = 0,
    --    #tmp_scr.Tax_local = 0,
    --    #tmp_scr.Tax_other = 0,
    --    #tmp_scr.Deduction_amount = 0
    --WHERE #tmp_scr.Is_reissued_to = 0
    --      AND #tmp_scr.Payment_status = 'V'
    --      AND #tmp_scr.Check_amount = 0;
    -- AND Payment_type='C'


    DROP TABLE IF EXISTS #tmp_calc_net;

    SELECT Idinvoice_group AS invoiceGroupId,
           --batch_id AS batchId,
           Ssn_masked,
           Payee,
           --Payment_status AS paymentStatus,
           --Payment_type AS paymentType,
           Check_amount AS checkAmount,
           Deposit_amount AS depositAmount,
           (Tax_medi + Tax_fit + Tax_sit + Tax_local + Tax_other + Deduction_amount + Tax_fica) AS deductions,
           --CASE
           --    WHEN (Payment_status = 'V') THEN
           --        IIF(
           --            (
           --                Check_amount < 0
           --                OR Deposit_amount < 0
           --            ),
           --            0,
           --            CASE
           --                WHEN (Payment_type = 'C') THEN
           --                    Check_amount
           --                ELSE
           --                    Deposit_amount
           --            END)
           --    ELSE
           (ISNULL(Check_amount,0) + ISNULL(Deposit_amount,0))
           - (ISNULL(Total_gross, 0)
              - ( ISNULL(Tax_medi,0) + ISNULL(Tax_fit,0) + ISNULL(Tax_sit,0) + ISNULL(Tax_local,0) + ISNULL(Tax_other,0) + ISNULL(Deduction_amount,0) + ISNULL(Tax_fica,0))
             )
           --END 
		   AS netCheck,
           --IIF(
           --    (
           --        (
           --            Check_amount = NULL
           --            AND Deposit_amount = NULL
           --        )
           --        OR
           --        (
           --            Payment_status = 'v'
           --            AND
           --            (
           --                Check_amount < 0
           --                OR Deposit_amount < 0
           --            )
           --        )
           --    ),
           --    0,
           --    CASE
           --        WHEN (Payment_status = 'v') THEN
           --            IIF(Payment_type = 'c',
           --                Check_amount
           --                - (ISNULL(Total_gross, 0)
           --                   - (Tax_fica + Tax_medi + Tax_fit + Tax_sit + Tax_local + Tax_other + Deduction_amount)
           --                  ),
           --                Deposit_amount
           --                - (ISNULL(Total_gross, 0)
           --                   - (Tax_fica + Tax_medi + Tax_fit + Tax_sit + Tax_local + Tax_other + Deduction_amount)
           --                  ))
           --        ELSE
               (ISNULL(Check_amount,0) + ISNULL(Deposit_amount,0))
               - (ISNULL(Total_gross, 0)
                  - (ISNULL(Tax_fica,0) + ISNULL(Tax_medi,0) + ISNULL(Tax_fit,0) + ISNULL(Tax_sit,0) + ISNULL(Tax_local,0) + ISNULL(Tax_other,0) + ISNULL(Deduction_amount,0))
                 )
               --END) 
			   AS netPsCalc
    INTO #tmp_calc_net
    FROM #tmp_scr;

	DROP TABLE IF EXISTS #tmpResults
	SELECT invoiceGroupId,
           --batchId,
           Ssn_masked,
           Payee,
           --paymentType,
           SUM(isnull(checkAmount,0)) AS checkAmount,
           SUM(isnull(depositAmount,0)) AS depositAmount,
           SUM(isnull(deductions,0)) AS deductions,
           SUM(isnull(netCheck,0)) AS netCheck,
           SUM(isnull(netPsCalc,0)) AS netPsCalc
		   INTO #tmpResults
    FROM #tmp_calc_net
    GROUP BY invoiceGroupId,
             --paymentType,
             Ssn_masked,
             Payee
			 HAVING SUM(ISNULL(netCheck,0))!=0
			 AND SUM(ISNULL(netPsCalc,0))!=0

			 BEGIN TRY
	BEGIN TRANSACTION preDelete;

	UPDATE invm
	SET invm.Is_Deleted=1
	FROM CapsPay.Pr_Invoice_Messages invm
	WHERE invm.Message LIKE '%HAS A NET CALC ERROR%' 
	AND invm.Is_Deleted=0
	AND invm.Invoice_Group_Id=@P_Invoice_Group_Id;

	UPDATE invmg
	SET invmg.Is_Deleted=1
	FROM CapsPay.Pr_Invoice_Messages invmg
	WHERE  invmg.Message LIKE '%REGENERATE REPORTS TO DISPLAY NET CALC MESSAGE IN BATCH ENTRY AUDIT%'
	AND invmg.Is_Deleted=0
	AND invmg.Invoice_Group_Id=@P_Invoice_Group_Id;

	COMMIT TRANSACTION preDelete;


    BEGIN TRANSACTION Net_calc_Error;
    INSERT INTO CapsPay.Pr_Invoice_Messages
    (
        Invoice_Id,
        Invoice_Sheet_Id,
        Message_Type,
        Message,
        Is_Deleted,
        Created_On,
        Created_By,
        Invoice_Group_Id,
        Severity
    )
	SELECT DISTINCT
           NULL AS Invoice_Id,
           NULL AS Invoice_Sheet_Id,
           'GTN' AS Message_Type,
           CONCAT(Ssn_masked, ' - ', Payee, ' - ', 'HAS A NET CALC ERROR') AS Message,
           0 AS Is_Deleted,
           GETDATE() AS Created_On,
           @P_User_Id AS Created_By,
           @P_Invoice_Group_Id AS Invoice_Group_Id,
           'E' AS Severity
    FROM #tmpResults t
	where not EXISTS
    (
        SELECT 1
        FROM CapsPay.Pr_Invoice_Messages invt
        WHERE invt.Invoice_Group_Id= t.invoiceGroupId
		AND invt.Message LIKE '%HAS A NET CALC ERROR%'
		AND invt.Is_Deleted=0
		AND invt.Invoice_Group_Id=@P_Invoice_Group_Id
    )
		 INSERT INTO CapsPay.Pr_Invoice_Messages
    (
        Invoice_Id,
        Invoice_Sheet_Id,
        Message_Type,
        Message,
        Is_Deleted,
        Created_On,
        Created_By,
        Invoice_Group_Id,
        Severity
    )
		SELECT  DISTINCT NULL AS  Invoice_Id ,
               NULL AS Invoice_Sheet_Id,
               'GTN' as Message_Type ,
              'REGENERATE REPORTS TO DISPLAY NET CALC MESSAGE IN BATCH ENTRY AUDIT' AS Message,
               0 AS  Is_Deleted ,
               GETDATE() AS   Created_On ,
               @P_User_Id  AS  Created_By ,
               @P_Invoice_Group_Id AS  Invoice_Group_Id,
               'E' AS  Severity 
			   FROM #tmpResults t1
	where not EXISTS
    (
        SELECT 1
        FROM CapsPay.Pr_Invoice_Messages invt
        WHERE invt.Message LIKE 'REGENERATE REPORTS TO DISPLAY NET CALC MESSAGE IN BATCH ENTRY AUDIT'
		AND invt.Is_Deleted=0 AND invt.Invoice_Group_Id=t1.invoiceGroupId
		AND invt.Invoice_Group_Id=@P_Invoice_Group_Id
    )



	UPDATE ig
	SET ig.is_net_calc_error=1
	FROM CapsPay.Pr_Invoice_Group ig
	WHERE ig.Invoice_Group_Id=@P_Invoice_Group_Id
	AND EXISTS
		  (
		  SELECT 1
        FROM #tmpResults t1
		WHERE t1.invoiceGroupId=ig.Invoice_Group_Id
		  )

	UPDATE ig
	SET ig.is_net_calc_error=0
	FROM CapsPay.Pr_Invoice_Group ig
	WHERE ig.Invoice_Group_Id=@P_Invoice_Group_Id
	AND NOT EXISTS
		  (
		  SELECT 1
        FROM #tmpResults t1
		WHERE t1.invoiceGroupId=ig.Invoice_Group_Id
		  )
	COMMIT TRANSACTION Net_calc_Error;
	
         END TRY
         BEGIN CATCH
			 ROLLBACK TRANSACTION preDelete;
             ROLLBACK TRANSACTION Net_calc_Error;
             THROW;
         END CATCH;

	INSERT INTO CapsPay.Pr_Gtn_Invoice_Log
	(
	    Invoice_Group_Id,
	    Process_Type,
	    Process_Start_Time,
	    Updated_By,
	    Check_Print_Date,
	    Approval_Status
	)
	VALUES
	(   @P_Invoice_Group_Id, -- Invoice_Group_Id - bigint
	    'Netcalcvalidation -End', -- Process_Type - varchar(30)
	    GETDATE(), -- Process_Start_Time - datetime
	    @P_User_Id, -- Updated_By - int
		NULL, -- Check_Print_Date - date
		NULL  -- Approval_Status - tinyint
    )

	
    ---- Temp tables

    DROP TABLE IF EXISTS #tmp_scr;
    DROP TABLE IF EXISTS #tmp_scr_keys;
    DROP TABLE IF EXISTS #tmp_scr_keys_ps;
    DROP TABLE IF EXISTS #tmp_scr_gross;
    DROP TABLE IF EXISTS #tmp_scr_ded;
    DROP TABLE IF EXISTS #tmp_scr_chk;
    DROP TABLE IF EXISTS #tmp_scr_chk_dep;
    DROP TABLE IF EXISTS #tmp_scr_chk_seq;
    DROP TABLE IF EXISTS #tmp_wd;
    DROP TABLE IF EXISTS #tmp_min_max_work_dates
	
END;

GO