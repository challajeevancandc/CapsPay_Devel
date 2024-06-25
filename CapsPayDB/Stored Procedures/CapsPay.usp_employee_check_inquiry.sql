SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_employee_check_inquiry]
    @P_Eor_Employee_Id INT,
    @P_Check_Num INT,
    @P_Show_All_Ck_Dates INT,
    @P_Ck_Date_From VARCHAR(12),
    @P_Ck_Date_To VARCHAR(12),
    @P_Tax_Year INT,
    @P_Quarter INT,
    @P_Check_Status VARCHAR(5),
    @P_Order_By VARCHAR(100),
    @P_Pageoffset SMALLINT,
    @P_Pagelimit SMALLINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets;

    IF OBJECT_ID('tempdb..#tmp_pay_sheets2') IS NOT NULL
        DROP TABLE #tmp_pay_sheets2;

    IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

    IF OBJECT_ID('tempdb..#tmp_pre_result') IS NOT NULL
        DROP TABLE #tmp_pre_result;

    BEGIN TRY
        DECLARE @Sql NVARCHAR(4000);
        DECLARE @V_Pay_Period_Q INT;

        SET @V_Pay_Period_Q = CONCAT(@P_Tax_Year, FORMAT(@P_Quarter, '00'));

        DROP TABLE IF EXISTS #FilteredPaySheets;
        SELECT DISTINCT
               ps.Pay_Sheet_Id,
               pp.Check_Number
        INTO #FilteredPaySheets
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Ps_Payment pp
                ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND pp.Is_Deleted = 0
                   AND
                   (
                       ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       OR @P_Eor_Employee_Id IS NULL
                   )
                   AND
                   (
                       ps.Check_Number = @P_Check_Num
                       OR @P_Check_Num IS NULL
                   )
        WHERE ps.Is_Deleted = 0
              AND
              (
                  @P_Show_All_Ck_Dates = 1
                  OR
                  (
                      @P_Ck_Date_From IS NOT NULL
                      AND ps.Pay_Date
              BETWEEN @P_Ck_Date_From AND @P_Ck_Date_To
                  )
              )
              AND
              (
                  @P_Tax_Year IS NULL
                  OR ps.Pay_Year = @P_Tax_Year
              )
              AND
              (
                  @P_Quarter = 5
                  OR ps.Pay_Period_Q = @V_Pay_Period_Q
              )
              AND
              (
                  @P_Check_Status = 'A'
                  OR
                  (
                      @P_Check_Status = 'C'
                      AND
                      (
                          @P_Check_Status = pp.Payment_Status
                          OR pp.Payment_Status = ''
                      )
                      AND pp.Cleared_Datetime IS NULL
                  )
                  OR
                  (
                      @P_Check_Status = 'V'
                      AND @P_Check_Status = pp.Payment_Status
                  )
              );
        SELECT DISTINCT
               cte.Pay_Sheet_Id,
               cte.Check_Number,
               pb.Batch_Type,
               pb.Batch_Id,
               inv.Invoice_Num AS invoice_id
        INTO #tmp_pay_sheets
        FROM #FilteredPaySheets cte
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = cte.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND inv.Is_Deleted = 0;

        CREATE INDEX Ix_#tmp_pay_sheets_pay_sheet_id
        ON #tmp_pay_sheets (Pay_Sheet_Id);

        SELECT DISTINCT
               Pay_Sheet_Id,
               Check_Number,
               STUFF(
               (
                   SELECT DISTINCT
                          CONCAT(',', Batch_Type)
                   FROM #tmp_pay_sheets i
                   WHERE O.Pay_Sheet_Id = i.Pay_Sheet_Id
                   FOR XML PATH('')
               ),
               1,
               1,
               ''
                    ) AS Batch_type,
               STUFF(
               (
                   SELECT DISTINCT
                          CONCAT(',', Batch_Id)
                   FROM #tmp_pay_sheets i
                   WHERE O.Pay_Sheet_Id = i.Pay_Sheet_Id
                   FOR XML PATH('')
               ),
               1,
               1,
               ''
                    ) AS Batch_id,
               STUFF(
               (
                   SELECT DISTINCT
                          CONCAT(',', invoice_id)
                   FROM #tmp_pay_sheets i
                   WHERE O.Pay_Sheet_Id = i.Pay_Sheet_Id
                   FOR XML PATH('')
               ),
               1,
               1,
               ''
                    ) AS Invoice_id
        INTO #tmp_pay_sheets2
        FROM #tmp_pay_sheets o;

        CREATE INDEX Ix_#tmp_pay_sheets2_pay_sheet_id
        ON #tmp_pay_sheets2 (Pay_Sheet_Id);

        WITH Pay_sheet_gross_tax_non_tax (pay_sheet_id, check_number, taxamount, nontaxamount, startdate, enddate)
        AS (SELECT ps.Pay_Sheet_Id,
                   ps.Check_Number,
                   SUM(IIF(tcg.Is_Taxable = 1, ISNULL(tcg.G_Gross, 0), 0)) AS taxAmount,
                   SUM(IIF(tcg.Is_Taxable = 0, ISNULL(tcg.G_Gross, 0), 0)) AS nontaxAmount,
                   MIN(tcg.Work_Start_Date) AS startDate,
                   MAX(tcg.Work_End_Date) AS endDate
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Tc_Timecard_Day tcd
                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
                       AND
                       (
                           @P_Check_Num IS NULL
                           OR ps.Check_Number = @P_Check_Num
                       )
                INNER JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                       AND ig.Is_Checks_Printed = 1
                LEFT OUTER JOIN
                (
                    SELECT DISTINCT
                           pp.Pay_Sheet_Id
                    FROM CapsPay.Ps_Payment pp
                        INNER JOIN #tmp_pay_sheets zz
                            ON zz.Pay_Sheet_Id = pp.Pay_Sheet_Id
                    WHERE pp.Is_Deleted = 0
                ) pp
                    ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
            WHERE (
                      @P_Eor_Employee_Id IS NULL
                      OR ps.Eor_Employee_Id = @P_Eor_Employee_Id
                  )
                  AND
                  (
                      @P_Check_Num IS NULL
                      OR pp.Pay_Sheet_Id IS NOT NULL
                  )
            GROUP BY ps.Pay_Sheet_Id,
                     ps.Check_Number),
             Pay_sheet_expense_tax_non_tax (pay_sheet_id, check_number, expense_taxamount, expense_nontaxamount)
        AS (SELECT Ps.Pay_Sheet_Id,
                   Ps.Check_Number,
                   SUM(IIF(Exp_def.Is_Taxable = 1, ISNULL(Tce.Expense_Amount, 0), 0)) AS Expense_taxamount,
                   SUM(IIF(Exp_def.Is_Taxable = 0, ISNULL(Tce.Expense_Amount, 0), 0)) AS Expense_nontaxamount
            FROM CapsPay.Tc_Timecard_Header Tch
                INNER JOIN CapsPay.vw_Tc_Expense Tce
                    ON Tce.Timecard_Header_Id = Tch.Timecard_Header_Id
                       AND Tce.Is_Deleted = 0
                INNER JOIN CapsPay.As_Expense_Definition Exp_def
                    ON Exp_def.Expense_Definition_Id = Tce.Expense_Definition_Id
                       AND Exp_def.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet Ps
                    ON Ps.Pay_Sheet_Id = Tch.Pay_Sheet_Id
                       AND Ps.Is_Deleted = 0
                       AND
                       (
                           @P_Check_Num IS NULL
                           OR Ps.Check_Number = @P_Check_Num
                       )
                INNER JOIN CapsPay.Pr_Invoice_Group Ig
                    ON Ig.Invoice_Group_Id = Ps.Invoice_Group_Id
                       AND Ig.Is_Deleted = 0
                       AND Ig.Is_Checks_Printed = 1
                LEFT OUTER JOIN
                (
                    SELECT DISTINCT
                           pp.Pay_Sheet_Id
                    FROM CapsPay.Ps_Payment pp
                        INNER JOIN #tmp_pay_sheets zz
                            ON zz.Pay_Sheet_Id = pp.Pay_Sheet_Id
                    WHERE pp.Is_Deleted = 0
                ) pp
                    ON pp.Pay_Sheet_Id = Ps.Pay_Sheet_Id
            WHERE (
                      @P_Eor_Employee_Id IS NULL
                      OR Ps.Eor_Employee_Id = @P_Eor_Employee_Id
                  )
                  AND
                  (
                      @P_Check_Num IS NULL
                      OR pp.Pay_Sheet_Id IS NOT NULL
                  )
            GROUP BY Ps.Pay_Sheet_Id,
                     Ps.Check_Number),
             Pay_sheet_other_pay_tax_non_tax (pay_sheet_id, check_number, other_pay_taxable_amount)
        AS (SELECT Ps.Pay_Sheet_Id,
                   Ps.Check_Number,
                   SUM(ISNULL(Tco.Other_Pay_Total_Gross, 0)) AS Other_pay_taxable_amount
            FROM CapsPay.Tc_Timecard_Header Tch
                INNER JOIN CapsPay.vw_Tc_Other_Pay Tco
                    ON Tco.Timecard_Header_Id = Tch.Timecard_Header_Id
                       AND Tco.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet Ps
                    ON Ps.Pay_Sheet_Id = Tch.Pay_Sheet_Id
                       AND Ps.Is_Deleted = 0
                       AND
                       (
                           @P_Check_Num IS NULL
                           OR Ps.Check_Number = @P_Check_Num
                       )
                INNER JOIN CapsPay.Pr_Invoice_Group Ig
                    ON Ig.Invoice_Group_Id = Ps.Invoice_Group_Id
                       AND Ig.Is_Deleted = 0
                       AND Ig.Is_Checks_Printed = 1
                LEFT OUTER JOIN
                (
                    SELECT DISTINCT
                           pp.Pay_Sheet_Id
                    FROM CapsPay.Ps_Payment pp
                        INNER JOIN #tmp_pay_sheets zz
                            ON zz.Pay_Sheet_Id = pp.Pay_Sheet_Id
                    WHERE pp.Is_Deleted = 0
                ) pp
                    ON pp.Pay_Sheet_Id = Ps.Pay_Sheet_Id
            WHERE (
                      @P_Eor_Employee_Id IS NULL
                      OR Ps.Eor_Employee_Id = @P_Eor_Employee_Id
                  )
                  AND
                  (
                      @P_Check_Num IS NULL
                      OR pp.Pay_Sheet_Id IS NOT NULL
                  )
            GROUP BY Ps.Pay_Sheet_Id,
                     Ps.Check_Number),
             Pay_sheet_deductions (pay_sheet_id, check_number, pd_amount)
        AS (SELECT tch.Pay_Sheet_Id,
                   zz.Check_Number,
                   SUM(tc_ded.Amount) AS pd_amount
            FROM #tmp_pay_sheets zz
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id = zz.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded
                    ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
                       AND tc_ded.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Deduction_Type ded_type
                    ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
                       AND ded_type.Is_Deleted = 0
                       AND ded_type.Deduction_Type = 'OSET'
            GROUP BY tch.Pay_Sheet_Id,
                     zz.Check_Number),
             Pay_sheet_pay_status (pay_sheet_id, check_number, payment_status, pay_date)
        AS (SELECT DISTINCT
                   zz.Pay_Sheet_Id,
                   zz.Check_Number,
                   ppv.Payment_Status,
                   psv.Pay_Date
            FROM #tmp_pay_sheets zz
                INNER JOIN CapsPay.Ps_Payment pt
                    ON pt.Pay_Sheet_Id = zz.Pay_Sheet_Id
                       AND pt.Is_Deleted = 0
                       AND pt.Check_Number = zz.Check_Number
                INNER JOIN CapsPay.Ps_Payment ppv
                    ON ppv.Ps_Payment_Void_From_Id = pt.Ps_Payment_Id
                       AND ppv.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet psv
                    ON ppv.Pay_Sheet_Id = psv.Pay_Sheet_Id
                       AND psv.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice_Group igv
                    ON igv.Invoice_Group_Id = psv.Invoice_Group_Id
                       AND igv.Is_Deleted = 0),
             Pay_sheet_min_max_payment_type (pay_sheet_id, check_number, max_payment_type, min_payment_type)
        AS (SELECT pp.Pay_Sheet_Id,
                   tps.Check_Number,
                   MAX(pp.Payment_Type) AS max_payment_type,
                   MIN(pp.Payment_Type) AS min_payment_type
            FROM CapsPay.Ps_Payment pp
                JOIN #tmp_pay_sheets tps
                    ON tps.Pay_Sheet_Id = pp.Pay_Sheet_Id
            GROUP BY pp.Pay_Sheet_Id,
                     tps.Check_Number),
             Pay_sheet_check_amount_eft_amount (pay_sheet_id, checknumber, payment_type, checkamount, eftamount,
                                                ps_amount
                                               )
        AS (SELECT pp.Pay_Sheet_Id,
                   pp.Check_Number AS checkNumber,
                   pp.Payment_Type,
                   SUM(IIF(pp.Payment_Type = 'C', pp.Amount, 0)) AS checkAmount,
                   SUM(IIF(pp.Payment_Type = 'D', pp.Amount, 0)) AS eftAmount,
                   SUM(pp.Amount) AS ps_Amount
            FROM CapsPay.Ps_Pay_Sheet ps
                INNER JOIN #tmp_pay_sheets2 zz
                    ON ps.Pay_Sheet_Id = zz.Pay_Sheet_Id
                INNER JOIN CapsPay.Ps_Payment pp
                    ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND pp.Is_Deleted = 0
                       AND pp.Check_Number = zz.Check_Number
            GROUP BY pp.Pay_Sheet_Id,
                     pp.Payment_Type,
                     pp.Check_Number),
             Pay_sheet_void_check_amount (pay_sheet_id, checknumber, voidamount, voiddate)
        AS (SELECT pp.Pay_Sheet_Id,
                   ppv.check_number,
                   SUM(IIF(ppv.payment_status = 'V', pp.Amount, NULL)) AS voided,
                   IIF(ppv.payment_status = 'V', ppv.pay_date, NULL) AS voidDate
            FROM Pay_sheet_pay_status ppv
                INNER JOIN CapsPay.Ps_Payment pp
                    ON ppv.pay_sheet_id = pp.Pay_Sheet_Id
                       AND ppv.check_number = pp.Check_Number
            GROUP BY pp.Pay_Sheet_Id,
                     ppv.check_number,
                     IIF(ppv.payment_status = 'V', ppv.pay_date, NULL)),
             Stop_Payment
        AS (SELECT psa.Check_Number,
                   psa.Request_Date AS stop_Date
            FROM CapsPay.Ps_Stop_Payment_Detail psa
            WHERE psa.Stop_Payment_Action_Type = 'A')
        SELECT DISTINCT --pp.ps_payment_id,
               pp.Check_Number AS checkNumber,
               bank.Bank_No AS bankNumber,
               ps.Pay_Date AS checkDate,
               pcx.startdate,
               pcx.enddate,
               ps_ca_efa.checkamount,
               ps_ca_efa.eftamount,
               IIF(ig.Is_Checks_Printed = 1, ISNULL(ps_ca_efa.ps_amount, 0) + ISNULL(pd.pd_amount, 0), 0) AS paid,
               IIF(ig.Is_Checks_Printed = 1, ig.Pay_Date, NULL) AS paidDate,
               ps_void.voidamount AS voided,
               ps_void.voiddate AS voidDate,
               sp.stop_Date AS stopDate,
               '' AS taxState,
               IIF(zz.Batch_type != 'Reissue-Checks',
                   ISNULL(pcx.taxamount, 0) + ISNULL(pc_expense.expense_taxamount, 0)
                   + ISNULL(pc_other_pay.other_pay_taxable_amount, 0),
                   0) AS taxAmount,
               IIF(zz.Batch_type != 'Reissue-Checks',
                ISNULL(pcx.nontaxamount, 0) + ISNULL(pc_expense.expense_nontaxamount, 0),
                0) AS nontaxAmount,
               IIF(
                   pp.Payment_Type = 'C'
                   AND zz.Batch_type = 'Reissue-Checks',
                   'Reissue',
                   IIF(ps_mpt.max_payment_type != ps_mpt.min_payment_type,
                       'Check/DD',
                       IIF(pp.Payment_Type = 'D', 'Deposit', IIF(pp.Payment_Type != 'D', 'Check', '')))) AS checkType,
               pp.Payment_Type AS paymentType,
               FORMAT(
                         ISNULL(pp.Cleared_Datetime, IIF(pp.Payment_Type = 'D', ps.Pay_Date, pp.Cleared_Datetime)),
                         'yyyy-MM-dd'
                     ) AS postDate,
               zz.Batch_id AS batchId,
               ig.Project_Id AS projectId,
               ig.Client_Id AS clientId,
               cl.Client_Name AS clientName,
               cl.Am_Customer_Num AS amCustomerNum,
               zz.Invoice_id AS invoiceNumber,
               COALESCE(ps.Ssn, '') AS payeeSSN,
               COALESCE(ps.Last_Name, '') + ', ' + COALESCE(ps.First_Name, '') AS payeeName,
               IIF(COALESCE(ps.Eor_Loan_Out_Corp_Id, 0) > 0, ps.Payee, NULL) AS payeeCorp,
               ps.Eor_Employee_Id AS eorEmployeeId,
               NULL AS offsetRecordsCount,
               '01-details' AS detail_type,
               psps.Short_Description AS stopPaymentStatus,
               pps.Short_Description AS checkStatus,
               ps.File_Reference_Id AS fileRefId
        INTO #tmp_pre_result
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN #tmp_pay_sheets2 zz
                ON ps.Pay_Sheet_Id = zz.Pay_Sheet_Id
            INNER JOIN CapsPay.Ps_Payment pp
                ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND pp.Is_Deleted = 0
                   AND pp.Check_Number = zz.Check_Number
            INNER JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
                   AND ig.Is_Checks_Printed = 1
            INNER JOIN CapsPay.Aa_Bank bank
                ON bank.Bank_Id = COALESCE(ig.Bank_Id, pp.Bank_Id)
            -- AND bank.is_deleted = 0
            INNER JOIN Pay_sheet_min_max_payment_type ps_mpt
                ON ps_mpt.pay_sheet_id = pp.Pay_Sheet_Id
            LEFT OUTER JOIN CapsPay.Ps_Payment ppr
                ON pp.Ps_Payment_Reissue_From_Id = ppr.Ps_Payment_Id
                   AND ppr.Is_Deleted = 0
            LEFT OUTER JOIN Pay_sheet_gross_tax_non_tax pcx
                ON pcx.pay_sheet_id = COALESCE(ppr.Pay_Sheet_Id, ps.Pay_Sheet_Id)
                   AND pcx.check_number = pp.Check_Number
            LEFT OUTER JOIN Pay_sheet_expense_tax_non_tax pc_expense
                ON pc_expense.pay_sheet_id = COALESCE(ppr.Pay_Sheet_Id, ps.Pay_Sheet_Id)
                   AND pc_expense.check_number = pp.Check_Number
            LEFT OUTER JOIN Pay_sheet_other_pay_tax_non_tax pc_other_pay
                ON pc_other_pay.pay_sheet_id = COALESCE(ppr.Pay_Sheet_Id, ps.Pay_Sheet_Id)
                   AND pc_other_pay.check_number = pp.Check_Number
            LEFT OUTER JOIN Pay_sheet_pay_status ppv
                ON ppv.pay_sheet_id = ps.Pay_Sheet_Id
                   AND ppv.check_number = pp.Check_Number
            LEFT OUTER JOIN Pay_sheet_deductions pd
                ON pd.pay_sheet_id = ps.Pay_Sheet_Id
                   AND pd.check_number = pp.Check_Number
            LEFT OUTER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = ig.Client_Id
            LEFT OUTER JOIN Pay_sheet_check_amount_eft_amount ps_ca_efa
                ON ps_ca_efa.pay_sheet_id = ps.Pay_Sheet_Id
                   AND ps_ca_efa.checknumber = zz.Check_Number
                   AND ISNULL(ps_ca_efa.payment_type, '') = ISNULL(pp.Payment_Type, '')
            LEFT OUTER JOIN Pay_sheet_void_check_amount ps_void
                ON ps_void.pay_sheet_id = ps.Pay_Sheet_Id
                   AND ps_void.checknumber = zz.Check_Number
            LEFT OUTER JOIN Stop_Payment sp
                ON sp.Check_Number = pp.Check_Number
                   AND pp.Payment_Type = 'C'
            LEFT OUTER JOIN CapsPay.Ps_Stop_Payment_Status psps
                ON psps.Stop_Payment_Status_Id = pp.Stop_Payment_Status_Id
            LEFT OUTER JOIN CapsPay.Ps_Payment_Status pps
                ON pps.Payment_Status_Id = pp.Payment_Status_Id
                   AND pps.Is_Deleted = 0
        WHERE pp.Is_Deleted = 0
        ORDER BY pp.Check_Number,
                 ps.Pay_Date;

        SELECT TOP 0
               *
        INTO #tmp_results
        FROM #tmp_pre_result;

        ALTER TABLE #tmp_results ADD id INT IDENTITY;

        SET @P_Order_By = ISNULL(@P_Order_By, 'checkDate');
        SET @Sql
            = N'Insert Into #tmp_results Select * From #tmp_pre_result ORDER BY ' + @P_Order_By + N' OFFSET '
              + CONVERT(VARCHAR, @P_Pageoffset) + N' ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Pagelimit) + N' ROWS ONLY';

        EXEC sp_executesql @Sql;

        INSERT INTO #tmp_results
        SELECT --0 AS Ps_Payment_Id,
            0 AS checkNumber,
            '' AS bankNumber,
            GETDATE() AS checkDate,
            NULL AS startdate,
            NULL AS enddate,
            NULL AS checkAmount,
            NULL AS eftAmount,
            SUM(paid) AS paid,
            NULL AS paidDate,
            NULL AS voided,
            NULL AS voidDate,
            NULL AS stopDate,
            '' AS taxState,
            NULL AS taxAmount,
            NULL AS nontaxAmount,
            '' AS checkType,
            ' ' AS paymentType,
            NULL AS postDate,
            '' AS batchId,
            0 AS projectId,
            0 AS clientId,
            '' AS clientName,
            '' AS amCustomerNum,
            0 AS invoiceNumber,
            NULL AS payeeSSN,
            NULL AS payeeName,
            NULL AS payeeCorp,
            0 AS eorEmployeeId,
            COUNT(*) AS offsetRecordsCount,
            '02-Totals' AS detail_type,
            '' AS Stop_Status,
            '' AS checkStatus,
            '' AS fileRefId
        FROM #tmp_pre_result;

        SELECT *
        FROM #tmp_results
        ORDER BY id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;

    IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets;

    IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;
    DROP TABLE IF EXISTS #FilteredPaySheets;
    DROP TABLE IF EXISTS #tmp_pay_sheets;

END;

GO
