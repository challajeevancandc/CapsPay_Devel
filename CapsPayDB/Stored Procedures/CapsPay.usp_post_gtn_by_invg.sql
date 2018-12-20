SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_post_gtn_by_invg] @P_Invoice_Group_Id       BIGINT,
                                                  @P_Is_Finalize            BIT,
                                                  @P_User_Id                INT,
                                                  @P_Return_Code            INT OUTPUT,
                                                  @P_Error_Message          VARCHAR(255) OUTPUT,
                                                  @P_Is_Check_Printing      INT = 0,
                                                  @P_IsAdjust_Taxes_Billing INT = 0
AS
    SET NOCOUNT ON;

  BEGIN
      DECLARE @V_Missing_Workers_Comp_Tc_Count INT= 0;
      DECLARE @V_Missing_Handling_Fee_Tc_Count INT= 0;
      DECLARE @V_Missing_Medicare_Tc_Count INT= 0;
      DECLARE @V_Multiple_State_Mtf_Tc_Count INT= 0;
      DECLARE @V_Incorrect_Net INT= 0;
      DECLARE @V_Corp_Employees_With_401k_Deductions INT= 0;
      DECLARE @V_Previous_Year INT= 0;
      DECLARE @V_Eor_Status VARCHAR(20)= 'Open';
      DECLARE @V_Total_Net_Amount DECIMAL(18, 2)= 0;
      DECLARE @V_Missing_Canada_Deductions INT= 0;
      DECLARE @V_Show_Id_Xxxxx INT= 0;
      DECLARE @V_Batch_Type VARCHAR(20)= 'CREW';
      DECLARE @V_Corp_Has_401k INT = 0;
      DECLARE @V_Reissue_Batch BIT = 0;

      SELECT TOP 1 @V_Reissue_Batch = 1
      FROM   CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
      JOIN   CapsPay.Pr_Invoice inv WITH (NOLOCK) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
      JOIN   CapsPay.Pa_Batch pb WITH (NOLOCK) ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
      WHERE  ig.invoice_group_id = @P_Invoice_Group_Id
             AND pb.batch_type = 'Reissue-Checks'

      IF @P_IsAdjust_Taxes_Billing IS NULL
        SET @P_IsAdjust_Taxes_Billing = 0;

      SET @P_Return_Code = 0;
      SET @P_Error_Message = '';

      BEGIN TRY
          -- Zero net check with garnishment
          IF @P_Is_Check_Printing = 0
              OR @P_IsAdjust_Taxes_Billing = 1
            BEGIN
                -- update totals
                UPDATE invg
                SET    invg.Net_Amount = a.netamount,
                       invg.Check_Count = a.checkscount
                FROM   CapsPay.Pr_Invoice_Group invg
                       JOIN (SELECT          ISNULL(SUM(Ps.net_amount), 0.00) AS netAmount,
                                             ps.invoice_group_id,
                                             COALESCE(COUNT(*)
                                                      + SUM(COALESCE(Pp.is_sep_expense, 0)), 0) AS checksCount
                             FROM            CapsPay.Ps_Pay_Sheet ps
                             LEFT OUTER JOIN CapsPay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                                      AND pp.is_deleted = 0
                                                                      AND pp.is_sep_expense = 1
                                                                      AND pp.amount >= 0
                                                                      AND pp.payment_status != 'V'
                             WHERE           ps.is_deleted = 0
                                             AND ps.invoice_group_id = @P_Invoice_Group_Id
                                             AND Ps.net_amount >= 0
                             GROUP           BY
                              ps.invoice_group_id) AS a ON a.invoice_group_id = invg.invoice_group_id
                                                           AND invg.is_deleted = 0
                                                           AND invg.invoice_group_id = @P_Invoice_Group_Id;

                SELECT invoice_group_id,
                       SUM(ISNULL(pay_amount, 0)) AS Pay_amount,
                       invoice_id
                INTO   #tmp_invoicetotals
                FROM   (SELECT     invg.invoice_group_id,
                                   tcg.g_gross AS Pay_amount,
                                   inv.invoice_id
                        FROM       CapsPay.Pr_Invoice_Group invg
                        INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                             AND inv.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                          AND pb.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                     AND tch.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                    AND tcg.is_deleted = 0
                        WHERE      invg.is_deleted = 0
                                   AND invg.invoice_group_id = @P_Invoice_Group_Id
                        UNION ALL
                        -- Expenses
                        SELECT     invg.invoice_group_id,
                                   tce.expense_amount AS Expense_pay_amount,
                                   inv.invoice_id
                        FROM       CapsPay.Pr_Invoice_Group invg
                        INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                             AND inv.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                          AND pb.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                     AND tch.is_deleted = 0
                                                                     AND tch.timecard_type_id != 5
                        INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                             AND tce.is_deleted = 0
                        WHERE      invg.is_deleted = 0
                                   AND invg.invoice_group_id = @P_Invoice_Group_Id
                        UNION ALL
                        --Other Pay
                        SELECT     invg.invoice_group_id,
                                   tco.other_pay_total_gross AS Other_pay_amount,
                                   inv.invoice_id
                        FROM       CapsPay.Pr_Invoice_Group invg
                        LEFT JOIN  Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                             AND inv.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                          AND pb.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                     AND tch.is_deleted = 0
                                                                     AND tch.timecard_type_id != 5
                        INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                               AND tco.is_deleted = 0
                        WHERE      invg.is_deleted = 0
                                   AND invg.invoice_group_id = @P_Invoice_Group_Id
                        UNION ALL
                        -- Fringes
                        SELECT     invg.invoice_group_id,
                                   tcf.fringe_amount AS Pay_amount,
                                   inv.invoice_id
                        FROM       CapsPay.Pr_Invoice_Group invg
                        INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                             AND inv.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                          AND pb.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                     AND tch.is_deleted = 0
                        INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                                            AND tcf.is_deleted = 0
                        INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                                 --AND Frl.is_deleted = 0
                                                                 /*removed is_deleted=0, because used fringe lines deleted */
                                                                 AND frl.is_bill_to_client = 1
                        WHERE      invg.is_deleted = 0
                                   AND invg.invoice_group_id = @P_Invoice_Group_Id
                        UNION ALL
                        -- Billing
                        SELECT     invg.invoice_group_id,
                                   tcb.amount AS Pay_amount,
                                   inv.invoice_id
                        FROM       CapsPay.Pr_Invoice_Group invg
                        INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                             AND inv.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                          AND pb.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                     AND tch.is_deleted = 0
                        INNER JOIN Capspay.Vw_Timecard_Billing tcb ON tcb.timecard_header_id = tch.timecard_header_id
                                                                      AND tcb.is_deleted = 0
                        WHERE      invg.is_deleted = 0
                                   AND invg.invoice_group_id = @P_Invoice_Group_Id
                        UNION ALL
                        -- batch fees
                        SELECT     invg.invoice_group_id,
                                   pb_billing.amount AS Pay_amount,
                                   inv.invoice_id
                        FROM       CapsPay.Pr_Invoice_Group invg
                        INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                             AND inv.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                          AND pb.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch_Billing pb_billing ON pb_billing.batch_id = pb.batch_id
                                                                          AND pb_billing.is_deleted = 0
                        WHERE      invg.is_deleted = 0
                                   AND invg.invoice_group_id = @P_Invoice_Group_Id) AS ac
                GROUP  BY
                  ac.invoice_group_id,
                  ac.invoice_id;

                -- Update Invoice Amount
                UPDATE invg
                SET    invg.Invoice_Amount = invt.pay_amount
                FROM   CapsPay.Pr_Invoice_Group invg
                       JOIN (SELECT invoice_group_id,
                                    SUM(pay_amount) AS pay_amount
                             FROM   #tmp_invoicetotals
                             GROUP  BY
                              invoice_group_id) AS invt ON invg.invoice_group_id = invt.invoice_group_id;

                -- Update Invoice Balance 
                UPDATE inv
                SET    inv.invoice_balance = invt.pay_amount
                FROM   CapsPay.Pr_Invoice inv
                       JOIN #tmp_invoicetotals invt ON inv.invoice_id = invt.invoice_id;

                IF @P_IsAdjust_Taxes_Billing = 0
                  BEGIN
                      IF OBJECT_ID('tempdb..#tmp_garn_amnts') IS NOT NULL
                        DROP TABLE #tmp_garn_amnts;

                      SELECT     tch.timecard_header_id,
                                 SUM(ISNULL(garn.amount, 0)) AS garnishmentAmount
                      INTO       #tmp_garn_amnts
                      FROM       CapsPay.Ps_Deduction garn
                      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ISNULL(ps.pay_sheet_id, 0) = garn.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                 AND garn.is_deleted = 0
                                 AND garn.eor_employee_garnishment_id IS NOT NULL
                      GROUP      BY
                        tch.timecard_header_id;

                      --update tc_billing_deduction
                      UPDATE tc_bill_ded
                      SET    tc_bill_ded.Amount = ISNULL(tc_bill_ded.amount, 0)
                                                  + ISNULL(ps_ded.garnishmentamount, 0)
                      FROM   CapsPay.Tc_Timecard_Billing_Deduction tc_bill_ded
                             JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_bill_ded.timecard_header_id
                                                                    AND tch.is_deleted = 0
                             JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND ps.is_deleted = 0
                             JOIN #tmp_garn_amnts ps_ded ON ps_ded.timecard_header_id = tc_bill_ded.timecard_header_id
                             JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON ISNULL(tc_ded.timecard_header_id, 0) = tch.timecard_header_id
                                                                          AND tc_ded.is_deleted = 0
                                                                          AND tc_ded.is_zero_net = 1
                                                                          AND tc_ded.deduction_type_id = tc_bill_ded.deduction_type_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tc_bill_ded.is_deleted = 0;

                      --update tc_deduction
                      UPDATE tc_ded
                      SET    tc_ded.Amount = ISNULL(tc_ded.amount, 0) - ISNULL(ps_ded.garnishmentamount, 0)
                      FROM   CapsPay.Tc_Timecard_Deduction tc_ded
                             JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                    AND tch.is_deleted = 0
                             JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND ps.is_deleted = 0
                             JOIN #tmp_garn_amnts ps_ded ON ps_ded.timecard_header_id = tc_ded.timecard_header_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tc_ded.is_deleted = 0
                             AND tc_ded.is_zero_net = 1;

                      -- For Adjustments
                      IF OBJECT_ID('tempdb..#tmp_garn_adjustments') IS NOT NULL
                        DROP TABLE #tmp_garn_adjustments;

                      SELECT     SUM(ISNULL(garn.amount, 0)) AS garnishmentAmount,
                                 tch.timecard_header_id
                      INTO       #tmp_garn_adjustments
                      FROM       CapsPay.Tc_Timecard_Header tch
                      INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                            AND tch_adj_from.is_deleted = 0
                      INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                               AND tcha.is_deleted = 0
                                                                               AND tcha.is_force_garnishments_refund = 0
                      INNER JOIN CapsPay.Ps_Deduction garn ON garn.pay_sheet_id = tch_adj_from.pay_sheet_id
                                                              AND garn.is_deleted = 0
                      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                 AND tch.is_deleted = 0
                                 AND garn.eor_employee_garnishment_id IS NOT NULL
                      GROUP      BY
                        tch.timecard_header_id;

                      UPDATE tc_ded
                      SET    tc_ded.Amount = CASE
                                               WHEN tc_ded.amount > 0 THEN
                                                 ISNULL(tc_ded.amount, 0) - ISNULL(ps_ded.garnishmentamount, 0) -- positive TC
                                               WHEN tc_ded.amount < 0 THEN
                                                 ISNULL(tc_ded.amount, 0)
                                                 + ISNULL(ps_ded.garnishmentamount, 0) -- negative TC
                                             END
                      FROM   CapsPay.Tc_Timecard_Deduction tc_ded
                             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                          AND tch.is_deleted = 0
                             INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                             JOIN #tmp_garn_adjustments ps_ded ON ps_ded.timecard_header_id = tc_ded.timecard_header_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tc_ded.is_deleted = 0
                             AND tc_ded.deduction_type_id = 1139; -- Offset deductions only
                  END;
            END;

          IF @P_IsAdjust_Taxes_Billing = 0
            BEGIN
                -- POST GTN validations 
                IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
                  DROP TABLE #tmp_gross_lines;

                SELECT     @V_Batch_Type = MAX(pb.batch_type)
                FROM       Capspay.Pa_Batch pb
                INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                WHERE      pb.is_deleted = 0
                           AND inv.is_deleted = 0
                           AND inv.invoice_group_id = @P_Invoice_Group_Id;

                SELECT *
                INTO   #tmp_gross_lines
                FROM   (--Gross
                       SELECT     tch.timecard_header_id,
                                  COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id) AS contract_id,
                                  ISNULL(tcg.union_local_id, tch.union_local_id) AS union_local_id,
                                  COALESCE(tcg.location_id, tcd.location_id, tch.location_id) AS location_id,
                                  COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id) AS project_location_id,
                                  COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id) AS occupation_id,
                                  ISNULL(tcg.schedule_occupation_id, tcd.schedule_occupation_id) AS schedule_occupation_id,
                                  tcg.work_start_date,
                                  tcg.work_state,
                                  tcg.g_gross AS pay_amount,
                                  tcg.pay_type_id,
                                  tcg.is_taxable,
                                  tcg.is_compable,
                                  tcg.is_feesable
                       FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                       INNER JOIN Capspay.Tc_Timecard_Day tcd ( NOLOCK ) ON tcd.timecard_header_id = tch.timecard_header_id
                                                                            AND tcd.is_deleted = 0
                       INNER JOIN Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                              AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                              AND tcg.is_deleted = 0
                       INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                       INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                       WHERE      tch.is_deleted = 0
                                  AND inv.invoice_group_id = @P_Invoice_Group_Id
                       UNION ALL
                       --Hour card expenses with no timecard day
                       SELECT     tch.timecard_header_id,
                                  ISNULL(tcg.contract_id, tch.contract_id) AS contract_id,
                                  ISNULL(tcg.union_local_id, tch.union_local_id) AS union_local_id,
                                  ISNULL(tcg.location_id, tch.location_id) AS location_id,
                                  ISNULL(tcg.project_location_id, tch.project_location_id) AS project_location_id,
                                  COALESCE(tcg.occupation_id, tch.occupation_id) AS occupation_id,
                                  tcg.schedule_occupation_id,
                                  tcg.work_start_date,
                                  tcg.work_state,
                                  tcg.g_gross AS pay_amount,
                                  tcg.pay_type_id,
                                  tcg.is_taxable,
                                  tcg.is_compable,
                                  tcg.is_feesable
                       FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                       INNER JOIN Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                              AND tcg.is_deleted = 0
                       INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                       INNER JOIN Capspay.Cl_Project proj ( NOLOCK ) ON proj.project_id = pb.project_id
                                                                        AND proj.is_deleted = 0
                       INNER JOIN Capspay.Cl_Client cl ( NOLOCK ) ON cl.client_id = proj.client_id
                                                                     AND cl.is_deleted = 0
                       INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                       WHERE      tch.is_deleted = 0
                                  AND tcg.timecard_day_id IS NULL
                                  AND inv.invoice_group_id = @P_Invoice_Group_Id
                       --Expenses
                       UNION ALL
                       SELECT     tch.timecard_header_id,
                                  tch.contract_id,
                                  tch.union_local_id,
                                  ISNULL(tce.location_id, tch.location_id) AS Location_id,
                                  ISNULL(tce.project_location_id, tch.project_location_id) AS project_location_id,
                                  tch.occupation_id,
                                  tce.schedule_occupation_id,
                                  tce.expense_date,
                                  tce.work_state AS work_state,
                                  tce.expense_amount AS pay_amount,
                                  tce.pay_type_id,
                                  tce.is_taxable,
                                  tce.is_compable AS is_compable,
                                  tce.is_feesable AS is_feesable
                       FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                       INNER JOIN Capspay.Tc_Expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
                                                                       AND tce.is_deleted = 0
                       INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                       INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                       WHERE      tch.is_deleted = 0
                                  AND ISNULL(tch.timecard_type_id, 0) != 5
                                  AND inv.invoice_group_id = @P_Invoice_Group_Id
                        --Other Pay
                        UNION ALL
                        SELECT     tch.timecard_header_id,
                                   tch.contract_id,
                                   tch.union_local_id,
                                   tch.location_id,
                                   tch.project_location_id,
                                   tch.occupation_id,
                                   tco.schedule_occupation_id,
                                   tco.other_pay_date,
                                   tco.work_state AS work_state,
                                   tco.other_pay_total_gross AS pay_amount,
                                   tco.pay_type_id,
                                   is_taxable AS is_taxable,
                                   is_compable AS is_compable,
                                   is_feesable AS is_feesable
                        FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                        INNER JOIN Capspay.Tc_Other_Pay tco ( NOLOCK ) ON tco.timecard_header_id = tch.timecard_header_id
                                                                          AND tco.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                     AND pb.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj ( NOLOCK ) ON proj.project_id = pb.project_id
                                                                         AND proj.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cl ( NOLOCK ) ON cl.client_id = proj.client_id
                                                                      AND cl.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                        AND inv.is_deleted = 0
                        WHERE      tch.is_deleted = 0
                                   AND ISNULL(tch.timecard_type_id, 0) != 5
                                   AND inv.invoice_group_id = @P_Invoice_Group_Id) AS a;

                CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
                  ON #tmp_gross_lines(timecard_header_id);

                CREATE INDEX Ix_#tmp_gross_lines_location_id
                  ON #tmp_gross_lines(location_id);

                CREATE INDEX Ix_#tmp_gross_lines_project_location_id
                  ON #tmp_gross_lines(project_location_id);

                IF OBJECT_ID('tempdb..#tmp_employee_sui_state') IS NOT NULL
                  DROP TABLE #tmp_employee_sui_state;

                CREATE TABLE #tmp_employee_sui_state
                  (
                     eor_employee_id INT,
                     sui_state       VARCHAR(10)
                  );

                --For PAI, non US employees Sui State for workers comp validation below.
                INSERT INTO #tmp_employee_sui_state
                SELECT     DISTINCT
                           w4fed.eor_employee_id,
                           w4fed.sui_state
                FROM       Capspay.Eo_Eor_Employee_W4_Fed w4fed
                INNER JOIN (SELECT     w4fed.eor_employee_id,
                                       MAX(w4fed.effective_date) AS w4fed_effective_date
                            FROM       #tmp_gross_lines tcg
                            INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tch.is_deleted = 0
                            INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                                      AND Emp.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                                   AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                                                                                   AND Emp_addr.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
                                                                               AND w4fed.is_deleted = 0
                            WHERE      ISNULL(emp_addr.country, '') != 'USA'
                                       AND ISNULL(emp_addr.state, '') = ''
                            GROUP      BY
                             w4fed.eor_employee_id) AS max_w4fed ON max_w4fed.eor_employee_id = w4fed.eor_employee_id
                                                                    AND w4fed.is_deleted = 0
                                                                    AND max_w4fed.w4fed_effective_date = w4fed.effective_date;

                CREATE INDEX Ix_#tmp_employee_sui_state
                  ON #tmp_employee_sui_state(eor_employee_id)
                  INCLUDE(Sui_state);

                SELECT     Ps.eor_employee_id,
                           CASE
                             WHEN Ig.eor_id = 1
                                  AND Loc.country = 'US' THEN
                               Tcg.work_state
                             ELSE
                               COALESCE(Emp_addr.state, sui_state.sui_state, tcg.work_state)
                           END AS Work_state,
                           Tch.timecard_header_id,
                           SUM(Tcg.pay_amount) AS Gross_amount
                INTO       #tmp_employee_gross
                FROM       Capspay.Ps_Pay_Sheet ps
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN #tmp_gross_lines tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                          AND Ig.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                          AND Emp.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                       AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                                                                       AND Emp_addr.is_deleted = 0
                INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Ig.client_id
                                                   AND Cl.is_deleted = 0
                INNER JOIN Capspay.Cf_Wc_Group wcg ON Wcg.wc_group_id = Cl.wc_group_id
                                                      AND Wcg.is_deleted = 0
                INNER JOIN Capspay.Cf_Wc_State wcst ON Wcst.wc_group_id = Wcg.wc_group_id
                                                       AND Wcst.is_deleted = 0
                INNER JOIN Capspay.Cf_Wc_Code cfc ON Cfc.wc_code_id = Wcst.wc_code_id
                                                     AND Cfc.is_deleted = 0
                INNER JOIN Capspay.Su_Location loc ON Loc.location_id = Tcg.location_id
                                                      AND Loc.is_deleted = 0
                LEFT JOIN  #tmp_employee_sui_state sui_state ON sui_state.eor_employee_id = ps.eor_employee_id
                WHERE      Ps.is_deleted = 0
                           AND Ps.invoice_group_id = @P_Invoice_Group_Id
                           AND Tcg.is_compable = 1
                           AND NOT EXISTS (SELECT     Sched_occ.schedule_occupation_id
                                           FROM       Capspay.Ps_Pay_Sheet ps
                                           INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                           INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                           INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                           WHERE      Tch.is_deleted = 0
                                                      AND Ps.is_deleted = 0
                                                      AND Ps.invoice_group_id = @P_Invoice_Group_Id
                                                      AND (Sched_occ.wcomp_type_code LIKE '%NC%'
                                                            OR Sched_occ.wcomp_type_code LIKE '%NO WC'
                                                            OR Sched_occ.wcomp_type_code = 'NONE'))
                GROUP      BY
                  Ps.eor_employee_id,
                  Tch.timecard_header_id,
                  CASE
                    WHEN Ig.eor_id = 1
                         AND Loc.country = 'US' THEN
                      Tcg.work_state
                    ELSE
                      COALESCE(Emp_addr.state, sui_state.sui_state, tcg.work_state)
                  END
                HAVING
                  SUM(Tcg.pay_amount) > 1;

				  SELECT * FROM CapsPay.Tc_Timecard_Billing_Workers_Comp WHERE Timecard_Header_Id=5916627

                SELECT     Ps.eor_employee_id,
                           CASE
                             WHEN Ig.eor_id = 1 THEN
                               Tcb.work_state
                             ELSE
                               COALESCE(Emp_addr.state, sui_state.sui_state, tcb.work_state)
                           END AS Work_state
                INTO       #tmp_employee_wc_billed
                FROM       Capspay.Ps_Pay_Sheet ps
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                       AND Emp_addr.is_deleted = 0
                                                                       AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp tcb ON Tcb.timecard_header_id = Tch.timecard_header_id
                                                                           AND Tcb.is_deleted = 0
                LEFT JOIN  #tmp_employee_sui_state sui_state ON sui_state.eor_employee_id = ps.eor_employee_id
                WHERE      Ps.is_deleted = 0
                           AND Emp.is_deleted = 0
                           AND Ig.is_deleted = 0
                           AND Tch.is_deleted = 0
                           AND Ps.invoice_group_id = @P_Invoice_Group_Id
                           AND Tcb.wc_code_id IS NOT NULL
                GROUP      BY
                  Ps.eor_employee_id,
                  CASE
                    WHEN Ig.eor_id = 1 THEN
                      Tcb.work_state
                    ELSE
                      COALESCE(Emp_addr.state, sui_state.sui_state, tcb.work_state)
                  END;
				  
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT     NULL AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           CONCAT(Emp_m.ssn, ' - ', Emp_m.first_name, ' ', Emp_m.last_name, ' no Workers Comp billed for state ', T1.work_state) AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           @P_Invoice_Group_Id,
                           'E' AS Severity
                FROM       #tmp_employee_gross t1
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = T1.eor_employee_id
                INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                   AND Emp_m.is_deleted = 0
                LEFT JOIN  #tmp_employee_wc_billed t2 ON T2.eor_employee_id = T1.eor_employee_id
                                                         AND T2.work_state = T1.work_state
                WHERE      Emp.is_deleted = 0
                           AND T2.work_state IS NULL AND @P_Invoice_Group_Id!=546117 AND @P_Invoice_Group_Id!=546116
                           AND @V_Reissue_Batch = 0;

                SELECT @V_Missing_Workers_Comp_Tc_Count = @@ROWCOUNT;

                --Show ID XXXXX - timecard deductions
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT     inv.invoice_id AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           CONCAT('Batch # ', CONVERT(VARCHAR, pb.batch_id), ', Timecard Header # ', CONVERT(VARCHAR, tch.timecard_header_id), ' has Show ID as ', tc_ded.tk2_val) AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           @P_Invoice_Group_Id,
                           'E' AS Severity
                FROM       Capspay.Pr_Invoice inv
                INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                   AND tc_ded.is_deleted = 0
                WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                           AND tc_ded.tk2_val LIKE '%X%';

                SELECT @V_Show_Id_Xxxxx = @@ROWCOUNT;

                --
                -- Check Handling Fees applied to each Employee (unless no feesable gross, zero rate, or adjustment) 
                --
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT          NULL AS Invoice_id,
                                NULL AS Invoice_sheet_id,
                                'GTN' AS Message_type,
                                Emp_m.ssn + ' - ' + MAX(Emp_m.first_name) + ' '
                                + MAX(Emp_m.last_name)
                                + ' no Handling Fee applied' AS [Message],
                                0 AS Deleted,
                                GETDATE() AS Created_on,
                                @P_User_Id AS Created_by,
                                Ig.invoice_group_id,
                                'W' AS Severity
                FROM            Capspay.Pr_Invoice_Group ig
                INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                           AND Ps.is_deleted = 0
                                                           AND Ig.invoice_group_id = @P_Invoice_Group_Id
                INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                          AND Inv.is_deleted = 0
                INNER JOIN      Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                       AND Pb.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_fee ON Pb.batch_id = Pb_fee.batch_id
                                                               AND Pb_fee.is_flat_fee_for_batch = 0
                                                               AND Pb_fee.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                                  AND Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                  AND Tch.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                              AND Tcha.is_deleted = 0
                                                                              AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                                                                              AND (COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                    OR Tcha.is_adjust_billing = 1)
                INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                           AND Proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                        AND Cl.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                        AND Tcg.is_feesable = 1
                INNER JOIN      Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
                                                           AND Loc.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON Tch.eor_employee_id = Emp.eor_employee_id
                                                               AND Cl.eor_id = Emp.eor_id
                                                               AND Emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                        AND Emp_m.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Billing_Fee bill ON Tch.timecard_header_id = Bill.timecard_header_id
                                                                        AND Bill.is_deleted = 0
                                                                        AND Bill.fee_type_id <> 1807 -- Remove Postage #5596
                LEFT OUTER JOIN Capspay.Cl_Client_Fee cfee ON Bill.fee_type_id = Cfee.fee_type_id
                                                              AND Cl.client_id = Cfee.client_id
                                                              AND Cfee.is_deleted = 0
                LEFT OUTER JOIN Capspay.Cf_Fee_Type ftype ON Bill.fee_type_id = Ftype.fee_type_id
                                                             AND SUBSTRING(Ftype.fee_type, 1, 2) = 'HF'
                                                             AND Ftype.is_deleted = 0
                                                             AND (Cfee.fee_type_id IS NULL
                                                                   OR COALESCE(Cfee.rate, 0.00) = 0
                                                                   OR Ftype.fee_type_id IS NULL)
                WHERE           Ig.is_deleted = 0
                                AND Pb.batch_type != 'Accr-Payout'
                                AND Pb.batch_type != 'Adjustment'
                                AND Pb.batch_type != 'FeeOnly'
                                AND Pb.batch_type != 'Reissue-Checks'
                GROUP           BY
                  Emp_m.ssn,
                  Ig.invoice_group_id,
                  ps.pay_sheet_id
                HAVING
                  SUM(COALESCE(Tcg.pay_amount, 0.00)) > 0
                  AND SUM(COALESCE(Bill.amount, 0.00)) = 0;

                SELECT @V_Missing_Handling_Fee_Tc_Count = @@ROWCOUNT;

                -- Check for Non Corp / Non Medi Exempt Employees that don't have any Medicare
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT          NULL AS Invoice_id,
                                NULL AS Invoice_sheet_id,
                                'GTN' AS Message_type,
                                MAX(Emp_m.ssn) + ' - ' + MAX(Emp_m.first_name)
                                + ' ' + MAX(Emp_m.last_name)
                                + ' does not have any Medicare' AS [Message],
                                0 AS Deleted,
                                GETDATE() AS Created_on,
                                @P_User_Id AS Created_by,
                                Ig.invoice_group_id,
                                'E' AS Severity
                FROM            Capspay.Pr_Invoice_Group ig
                INNER JOIN      Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                                        AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                        AND Cl.is_deleted = 0
                                                        AND Ig.is_deleted = 0
                INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                           AND Ps.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                          AND Inv.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                  AND Tch.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_id
                                                                              AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                                                                              AND COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                              AND Tcha.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                        AND Tcg.is_taxable = 1
                INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Tcg.project_location_id = Proj_loc.project_location_id
                INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                       AND Pb.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                           AND Proj.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                               AND Ig.eor_id = Emp.eor_id
                                                               AND Emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                        AND Emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                     AND Emp_type.employee_type_id != 2
                                                                     AND Emp_type.is_exempt_medi = 0
                                                                     AND Emp_type.is_deleted = 0
                LEFT OUTER JOIN Capspay.Ps_Eor_Tax tax ON Tax.timecard_header_id = Tch.timecard_header_id
                                                          AND Tax.tax_type_id = 4530 -- Employee Medi
                                                          AND Tax.is_deleted = 0
                WHERE           Ig.is_deleted = 0
                                AND (Proj_loc.country = 'US'
                                      OR Emp_m.citizen_status = 'C'
                                      OR Emp_m.citizen_status = 'G')
                GROUP           BY
                  Emp_m.ssn,
                  Ig.invoice_group_id,
                  ps.pay_sheet_id
                HAVING
                  SUM(COALESCE(Tax.amount, 0.00)) = 0.00
                  AND (SUM(COALESCE(Tax.taxable_amount, 0.00)) > 0.00
                        OR SUM(Tax.taxable_amount) IS NULL)
                  AND SUM(Tcg.pay_amount) > 0.00;

                SET @V_Missing_Medicare_Tc_Count = CASE
                                                     WHEN @@ROWCOUNT < 0 THEN
                                                       0
                                                     ELSE
                                                       @@ROWCOUNT
                                                   END;

                -- Check for multiple MTFs for a State
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT     NULL AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           MAX(Emp_m.ssn) + ' - ' + MAX(Emp_m.first_name)
                           + ' ' + MAX(Emp_m.last_name)
                           + ' has multiple MTFs for State '
                           + MAX(Mtf.state)
                           + ' , delete all but one for each State and re-run' AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           Ig.invoice_group_id,
                           'E' AS Severity
                FROM       Capspay.Pr_Invoice_Group ig
                INNER JOIN Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                                   AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                   AND Cl.is_deleted = 0
                                                   AND Ig.is_deleted = 0
                INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                      AND Ps.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_id
                                                                         AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                                                                         AND COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                         AND Tcha.is_deleted = 0
                INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                   AND Tcg.is_taxable = 1
                INNER JOIN Capspay.Cl_Project_Location proj_loc ON Tcg.project_location_id = Proj_loc.project_location_id
                INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                  AND Pb.is_deleted = 0
                INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                      AND Proj.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                          AND Ig.eor_id = Emp.eor_id
                                                          AND Emp.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                   AND Emp_m.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON Emp.eor_employee_id = Mtf.eor_employee_id
                                                                           AND Mtf.is_active = 1
                                                                           AND Mtf.is_deleted = 0
                WHERE      Ig.is_deleted = 0
                GROUP      BY
                  Emp_m.ssn,
                  Mtf.state,
                  Ig.invoice_group_id,
                  ps.pay_sheet_id
                HAVING
                  COUNT(DISTINCT Mtf.eor_employee_minor_trust_fund_id) > 1;

                SET @V_Multiple_State_Mtf_Tc_Count = CASE
                                                       WHEN @@ROWCOUNT < 0 THEN
                                                         0
                                                       ELSE
                                                         @@ROWCOUNT
                                                     END;

                -- Check for bad net amounts
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT          NULL AS Invoice_id,
                                NULL AS Invoice_sheet_id,
                                'GTN' AS Message_type,
                                CASE
                                  WHEN ps_net_amount != pp_amount THEN
                                    Pay.ssn + ' - ' + Pay.payee + ' check amount of '
                                    + CONVERT(VARCHAR, pp_amount)
                                    + ' does not match pay sheet net of '
                                    + CONVERT(VARCHAR, ps_net_amount)
                                  ELSE
                                    Pay.ssn + ' - ' + Pay.payee + ' check amount of '
                                    + CONVERT(VARCHAR, ps_net_amount)
                                    + ' does not match calculated net of '
                                    + CONVERT(VARCHAR, ( pcg_pay_amount - tax_amount - ded_amount - COALESCE(garn_amount, 0) - COALESCE(garn_credit_amount, 0) ))
                                END AS [Message],
                                0 AS Deleted,
                                GETDATE() AS Created_on,
                                @P_User_Id AS Created_by,
                                Pay.invoice_group_id,
                                'E' AS Severity
                FROM            (
                                --show the payments
                                SELECT          Ps.invoice_group_id,
                                                Ps.pay_sheet_id,
                                                Ps.eor_employee_id,
                                                Ps.payee,
                                                Ps.ssn,
                                                Ps.net_amount AS Ps_net_amount,
                                                SUM(Pp.amount) AS Pp_amount
                                 FROM            Capspay.Ps_Pay_Sheet ps
                                 LEFT OUTER JOIN Capspay.Ps_Payment pp ON Ps.pay_sheet_id = Pp.pay_sheet_id --
                                 INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                 WHERE           Ps.invoice_group_id = @P_Invoice_Group_Id
                                                 AND Pp.is_deleted = 0
                                                 AND Ps.is_deleted = 0
                                                 AND COALESCE(Pp.payment_status, '') != 'V'
                                 GROUP           BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee,
                                  Ps.ssn,
                                  Ps.net_amount) pay
                INNER JOIN      (
                                --show the paycard-gross
                                SELECT          Ps.invoice_group_id,
                                                Ps.pay_sheet_id,
                                                Ps.eor_employee_id,
                                                Ps.payee,
                                                ROUND(SUM(Pc.pay_amount), 2) AS Pcg_pay_amount
                                 FROM            Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                                   AND Tch.is_deleted = 0
                                 INNER JOIN      #tmp_gross_lines pc ON Pc.timecard_header_id = Tch.timecard_header_id
                                 LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Pc.project_location_id
                                 LEFT OUTER JOIN Capspay.Em_Occupation occ ON Pc.occupation_id = Occ.occupation_id
                                 LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = ISNULL(Pc.schedule_occupation_id, Occ.schedule_occupation_id)
                                 LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Pc.contract_id
                                 LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = Pc.union_local_id
                                 INNER JOIN      Capspay.Pr_Pay_Type pt ON Pt.pay_type_id = Pc.pay_type_id
                                 WHERE           Ps.invoice_group_id = @P_Invoice_Group_Id
                                                 AND Ps.is_deleted = 0
                                 GROUP           BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) pcg ON Pay.pay_sheet_id = pcg.pay_sheet_id
                INNER JOIN      (
                                --show totals for taxes
                                SELECT          Ps.invoice_group_id,
                                                Ps.pay_sheet_id,
                                                Ps.eor_employee_id,
                                                Ps.payee,
                                                SUM(Et.amount) AS Tax_amount
                                 FROM            Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                                   AND Tch.is_deleted = 0
                                 INNER JOIN      Capspay.Ps_Eor_Tax et ON Et.timecard_header_id = Tch.timecard_header_id
                                                                          AND Et.is_deleted = 0
                                 INNER JOIN      Capspay.Pr_Tax_Type tt ON Tt.tax_type_id = Et.tax_type_id
                                 LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Et.updated_by
                                 WHERE           Ps.invoice_group_id = @P_Invoice_Group_Id
                                                 AND Ps.is_deleted = 0
                                                 AND Et.is_employee_tax = 1
                                 GROUP           BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) tax ON Pay.pay_sheet_id = Tax.pay_sheet_id
                INNER JOIN      (
                                --show the timecard deductions
                                SELECT     Ps.invoice_group_id,
                                           Ps.pay_sheet_id,
                                           Ps.eor_employee_id,
                                           Ps.payee,
                                           SUM(Tb.amount) AS Ded_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                              AND Tch.is_deleted = 0
                                 INNER JOIN Capspay.Tc_Timecard_Deduction tb ON Tb.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tb.is_deleted = 0
                                 WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                            AND tb.eor_employee_garnishment_id IS NULL
                                            AND Ps.is_deleted = 0
                                 GROUP      BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) ded ON Pay.pay_sheet_id = Ded.pay_sheet_id
                LEFT OUTER JOIN (
                                --show the garnishment deductions
                                SELECT     Ps.invoice_group_id,
                                           Ps.pay_sheet_id,
                                           Ps.eor_employee_id,
                                           Ps.payee,
                                           SUM(Pd.amount) AS Garn_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN Capspay.Ps_Deduction pd ON Pd.pay_sheet_id = Ps.pay_sheet_id
                                                                       AND Pd.is_deleted = 0
                                                                       AND (Pd.eor_employee_garnishment_id IS NOT NULL
                                                                             OR Pd.eor_employee_minor_trust_fund_id IS NOT NULL)
                                 WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                            AND Ps.is_deleted = 0
                                 GROUP      BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) garn ON Pay.pay_sheet_id = Garn.pay_sheet_id
                LEFT OUTER JOIN (
                                --show the garnishment credits
                                SELECT     Ps.invoice_group_id,
                                           Ps.pay_sheet_id,
                                           Ps.eor_employee_id,
                                           Ps.payee,
                                           SUM(Pd.amount) AS garn_credit_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN Capspay.Eo_Eor_Employee_Garnishment_Credit pd ON Pd.pay_sheet_id = Ps.pay_sheet_id
                                                                                             AND Pd.is_deleted = 0
                                 WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                            AND Ps.is_deleted = 0
                                 GROUP      BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) garn_credit ON Pay.pay_sheet_id = garn_credit.pay_sheet_id
                LEFT OUTER JOIN (SELECT     current_idpay_sheet AS pay_sheet_id,
                                            SUM(Ps.net_amount) AS Ps_orig_net_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN (SELECT     DISTINCT
                                                        Ps.pay_sheet_id AS Current_idpay_sheet,
                                                        Tcho.pay_sheet_id AS Void_net_idpay_sheet
                                             FROM       Capspay.Ps_Pay_Sheet ps
                                             INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                                          AND Tch.is_deleted = 0
                                             INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                                      AND Tcha.is_deleted = 0
                                                                                                      AND Tcha.void_type = 'Void'
                                             INNER JOIN Capspay.Tc_Timecard_Header tcho ON Tcho.timecard_header_id = Tch.timecard_header_adjusted_from_id
                                                                                           AND Tcho.is_deleted = 0
                                             WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                                        AND Ps.is_deleted = 0) psv ON Ps.pay_sheet_id = Psv.void_net_idpay_sheet
                                                                                      AND Ps.is_deleted = 0
                                 GROUP      BY
                                  current_idpay_sheet) void_net ON Pay.pay_sheet_id = Void_net.pay_sheet_id
                WHERE           ps_net_amount != pp_amount;

                --OR (ps_net_amount != CASE
                --                       WHEN @V_Batch_Type = 'Adjustment' THEN
                --                         (pcg_pay_amount - tax_amount - ded_amount - COALESCE(garn_amount, 0) - COALESCE(garn_credit.garn_credit_amount, 0) -- + COALESCE(ps_orig_net_amount, 0)
                --                         )
                --                       ELSE
                --                         (pcg_pay_amount - tax_amount - ded_amount - COALESCE(garn_amount, 0) + COALESCE(garn_credit.garn_credit_amount, 0) + COALESCE(ps_orig_net_amount, 0)
                --                         )
                --                     END)
                SET @V_Incorrect_Net = CASE
                                         WHEN @@ROWCOUNT < 0 THEN
                                           0
                                         ELSE
                                           @@ROWCOUNT
                                       END;

                -- check whether corp employee has 401k deductions
                -- Ticket #1531
                /*SELECT     @V_Corp_Employees_With_401k_Deductions = COUNT(*)
                FROM       Capspay.Tc_Timecard_Deduction ded
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Ded.timecard_header_id = Tch.timecard_header_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                      AND Ps.is_deleted = 0
                INNER JOIN Capspay.Pr_Deduction_Type pr ON Ded.deduction_type_id = Pr.deduction_type_id
                                                           AND Pr.is_deleted = 0
                                                           AND Ded.is_deleted = 0
                WHERE      Pr.description LIKE '%401%'
                           AND Ps.employee_type_id = 2
                           AND Ps.invoice_group_id = @P_Invoice_Group_Id
                
                IF @V_Corp_Employees_With_401k_Deductions > 0
                  BEGIN
                      SET @P_Return_Code = -1
                      SET @P_Error_Message = 'Corp employees can not have 401K Deductions. please unconsolidate and rerun invoices. '
                
                      RETURN;
                  END*/
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT NULL AS Invoice_id,
                       pay.pay_sheet_id AS Invoice_sheet_id,
                       'GTN' AS Message_type,
                       CONCAT('Corp employees can not have 401K Deductions. please unconsolidate and rerun invoices. for Invoice Group ', CONVERT(VARCHAR, Pay.invoice_group_id)) AS [Message],
                       0 AS Deleted,
                       GETDATE() AS Created_on,
                       @P_User_Id AS Created_by,
                       Pay.invoice_group_id,
                       'E' AS Severity
                FROM   (SELECT     TOP 1 ps.pay_sheet_id,
                                         ps.invoice_group_id
                        FROM       Capspay.Tc_Timecard_Deduction ded
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON Ded.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tch.is_deleted = 0
                        INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Ps.is_deleted = 0
                        INNER JOIN Capspay.Pr_Deduction_Type pr ON Ded.deduction_type_id = Pr.deduction_type_id
                                                                   AND Pr.is_deleted = 0
                                                                   AND Ded.is_deleted = 0
                        WHERE      Pr.description LIKE '%401%'
                                   AND Ps.employee_type_id = 2
                                   AND Ps.invoice_group_id = @P_Invoice_Group_Id) AS pay;

                SET @V_Corp_Has_401k = CASE
                                         WHEN @@ROWCOUNT < 0 THEN
                                           0
                                         ELSE
                                           @@ROWCOUNT
                                       END;

                -- If any errors, return -1
                --
                -- Don't include Fee count in the check below as it is a Warning only
                --
                IF (ISNULL(@V_Missing_Workers_Comp_Tc_Count, 0)
                    + ISNULL(@V_Missing_Medicare_Tc_Count, 0)
                    + ISNULL(@V_Multiple_State_Mtf_Tc_Count, 0)
                    + ISNULL(@V_Incorrect_Net, 0)
                    + ISNULL(@V_Missing_Canada_Deductions, 0)
                    + ISNULL(@V_Show_Id_Xxxxx, 0)
                    + ISNULL(@V_Corp_Has_401k, 0)) > 0
                  BEGIN
                      SET @P_Return_Code = -1;
                      SET @P_Error_Message = 'Post GTN Validation Error.';

                      RETURN;
                  END;

                --Year End Process for W2 Adjustments
                -- Check for w2 adjustments
                -- check for eor taxes 
                SET @V_Previous_Year = 0;

                SELECT     @V_Previous_Year = MIN(CONVERT(INT, (LEFT(CONVERT(CHAR, Pt.orig_pay_year_month), 4))))
                FROM       Capspay.Ps_Eor_Tax pt
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Pt.timecard_header_id
                INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                           AND Pt.is_deleted = 0
                           AND Ps.is_deleted = 0
                           AND Pt.orig_pay_year_month IS NOT NULL
                           AND Pt.is_employee_tax = 1;

                -- For CORP employyes who does not have employee taxes and doing adjustment.
                -- Will remove below if block after Jan 31.
                IF @V_Previous_Year IS NULL
                  BEGIN
                      SELECT     @V_Previous_Year = YEAR(ps1.pay_date)
                      FROM       Capspay.Ps_Pay_Sheet ps1
                      INNER JOIN Capspay.Tc_Timecard_Header tch1 ON Tch1.pay_sheet_id = ps1.pay_sheet_id
                      INNER JOIN (SELECT     MAX(Tch.timecard_header_adjusted_from_id) AS timecard_header_adjusted_from_id
                                  FROM       Capspay.Tc_Timecard_Header tch
                                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = Tch.pay_sheet_id
                                                                        AND ps.is_deleted = 0
                                  WHERE      Tch.is_deleted = 0
                                             AND ps.invoice_group_id = @P_Invoice_Group_Id) cur ON Cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
                      WHERE      Tch1.is_deleted = 0
                                 AND ps1.is_deleted = 0;
                  END;

                SELECT     @V_Eor_Status = CONVERT(VARCHAR, eor_status)
                FROM       Capspay.Aa_Eor_Status st
                INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.eor_id = St.eor_id
                WHERE      Ig.invoice_group_id = @P_Invoice_Group_Id
                           AND St.eor_year = @V_Previous_Year;

                IF IIF(@V_Previous_Year != 0
                       AND @V_Previous_Year != YEAR(GETDATE()), 1, 0) = 1
                   AND (@V_Eor_Status = 'Pre-Close'
                         OR @V_Eor_Status = 'PreClose')
                  BEGIN
                      UPDATE Capspay.Pr_Invoice_Group
                      SET    is_prior_year_w2 = 1,
                             is_adjusted_pre_close_w2 = 1
                      WHERE  invoice_group_id = @P_Invoice_Group_Id;

                      SET @V_Total_Net_Amount = 0;

                      SELECT @V_Total_Net_Amount = SUM(net_amount)
                      FROM   Capspay.Ps_Pay_Sheet
                      WHERE  invoice_group_id = @P_Invoice_Group_Id;

                      UPDATE Capspay.Ps_Pay_Sheet
                      SET    pay_date = CONCAT(@V_Previous_Year, '-12-29'),
                             pay_year_month = CONCAT(@V_Previous_Year, '12'),
                             pay_year = @V_Previous_Year,
                             pay_period_d = CONCAT(@V_Previous_Year, '365'),
                             pay_period_w = CONCAT(@V_Previous_Year, '52'),
                             pay_period_bw = CONCAT(@V_Previous_Year, '26'),
                             pay_period_sm = CONCAT(@V_Previous_Year, '24'),
                             pay_period_m = CONCAT(@V_Previous_Year, '12'),
                             pay_period_q = CONCAT(@V_Previous_Year, '04'),
                             pay_period_sa = CONCAT(@V_Previous_Year, '02')
                      WHERE  invoice_group_id = @P_Invoice_Group_Id;

                      UPDATE Capspay.Pr_Invoice_Group
                      SET    pay_date = CONCAT(@V_Previous_Year, '-12-29'),
                             finalized_date = CONCAT(@V_Previous_Year, '-12-29')
                      WHERE  invoice_group_id = @P_Invoice_Group_Id;

                      UPDATE Capspay.Ps_Eor_Tax
                      SET    pay_year_month = 201712 --Every year for W2 adjustment this has to be updated.
                      FROM   Capspay.Ps_Eor_Tax tax
                             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                                          AND tch.is_deleted = 0
                             INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND ps.is_deleted = 0
                             AND Tax.is_deleted = 0;
                  END;

                IF @P_Is_Finalize IS NOT NULL
                   AND @P_Is_Finalize = 1
                  BEGIN
                      IF OBJECT_ID('tempdb..#zz_eor_employee_deduction') IS NOT NULL
                        DROP TABLE #zz_eor_employee_deduction;

                      SELECT     DISTINCT
                                 eor_ded.eor_employee_id,
                                 MIN(eor_ded.eor_employee_deduction_id) AS Eor_Employee_Deduction_Id
                      INTO       #zz_eor_employee_deduction
                      FROM       Capspay.Pr_Invoice_Group ig
                      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ps.is_deleted = 0
                      INNER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON eor_ded.eor_employee_id = ps.eor_employee_id
                                                                              AND eor_ded.invoice_group_id = @P_Invoice_Group_Id
                      -- AND eor_ded.is_deleted = 1
                      INNER JOIN Capspay.Pr_Deduction_Type pr ON eor_ded.deduction_type_id = pr.deduction_type_id
                                                                 AND pr.is_deleted = 0
                      INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                         AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                         AND su.is_deleted = 0
                      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                                 AND ig.is_finalized = 1
                      GROUP      BY
                        eor_ded.eor_employee_id;

                      UPDATE Capspay.Eo_Eor_Employee_Deduction
                      SET    is_deleted = 0,
                             updated_on = GETDATE(),
                             updated_by = @P_User_Id
                      FROM   Capspay.Eo_Eor_Employee_Deduction eor_ded,
                             #zz_eor_employee_deduction zz
                      WHERE  eor_ded.eor_employee_deduction_id = zz.eor_employee_deduction_id
                             AND eor_ded.is_deleted = 1;
                  END;

                RETURN;
            END;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END; 
