SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
    DROP TABLE #tmp;

CREATE TABLE #tmp
    (
        category VARCHAR(100) ,
        invoice_id BIGINT ,
        amount DECIMAL(18, 2)
    );

--
-- Salary Advance
--
INSERT INTO #tmp
            SELECT   'salary_advance' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(deduct.Amount, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction deduct ON tcHed.Timecard_Header_Id = deduct.Timecard_Header_Id
                                                                                AND deduct.Is_Deleted = 0
                                                                                --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                                AND deduct.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            UNION ALL
            --
            -- 	Gross Non-Taxable
            --
            SELECT   'gross' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(tcGross.G_Gross, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Gross tcGross ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
                                                                     AND tcGross.Is_Deleted = 0
                     INNER JOIN CapsPay.Pr_Pay_Type payType ON tcGross.Pay_Type_Id = payType.Pay_Type_Id
                                                               --WHERE      batch.invoice_id = @P_Invoice_Id
                                                               AND (   (   payType.Is_Misc = 1
                                                                           OR payType.Is_Taxable = 0
                                                                       )
                                                                       OR (   tcGross.Is_Taxable = 1
                                                                              AND tcGross.Is_Misc = 0
                                                                          )
                                                                   )
                                                               AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            UNION ALL
            --
            -- 	Expense Non-Taxable
            --
            SELECT   'expense' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(tcExpense.Expense_Amount, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Expense tcExpense ON tcHed.Timecard_Header_Id = tcExpense.Timecard_Header_Id
                                                                AND tcExpense.Is_Deleted = 0
                     INNER JOIN CapsPay.As_Expense_Definition expense ON tcExpense.Expense_Definition_Id = expense.Expense_Definition_Id
                                                                         --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                         AND (   (   tcExpense.Is_Misc = 1
                                                                                     OR tcExpense.Is_Taxable = 0
                                                                                 )
                                                                                 OR (   tcExpense.Is_Taxable = 1
                                                                                        AND tcExpense.Is_Misc = 0
                                                                                    )
                                                                             )
                                                                         AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            UNION ALL
            --
            -- 	Other Pay Non-Taxable
            --
            SELECT   'other_pay' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(other.Other_Pay_Total_Gross, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Other_Pay other ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
                                                              AND other.Is_Deleted = 0
                     INNER JOIN CapsPay.As_Other_Pay_Definition other_pay ON other.Other_Pay_Definition_Id = other_pay.Other_Pay_Definition_Id
                                                                             --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                             AND (   (   other.Is_Misc = 1
                                                                                         OR other.Is_Taxable = 0
                                                                                     )
                                                                                     OR (   other.Is_Misc = 0
                                                                                            AND other.Is_Taxable = 1
                                                                                        )
                                                                                 )
                                                                             AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            UNION ALL
            -- 
            --  Union Fringes
            -- 
            SELECT   'fringes' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(fringe.Fringe_Amount, 0)) AS bill_amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Fringe fringe ON tcHed.Timecard_Header_Id = fringe.Timecard_Header_Id
                                                            AND fringe.Is_Deleted = 0
                     INNER JOIN CapsPay.Fr_Fringe_Line frLine ON fringe.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                                                                 AND frLine.Is_Bill_To_Client = 1
                     INNER JOIN CapsPay.Fr_Fringe_Type frType ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
                                                                 --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                 AND frType.Is_Holiday = 0
                                                                 AND frType.Is_Vacation = 0
                                                                 AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            UNION ALL
            --
            -- Taxes
            --
            SELECT   'taxes' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(taxes.Amount, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Billing_Tax taxes ON tcHed.Timecard_Header_Id = taxes.Timecard_Header_Id
                                                                         AND taxes.Is_Deleted = 0
                                                                         --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                         AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            --
            -- FEES
            --
            UNION ALL
            SELECT   'fee' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(fees.Amount, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fees ON tcHed.Timecard_Header_Id = fees.Timecard_Header_Id
                                                                        AND fees.Is_Deleted = 0
                                                                        --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                        AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            UNION ALL
            SELECT   'workers_comp' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(comp.Amount, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON batch.Batch_Id = tcHed.Batch_Id
                                                                    AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp comp ON tcHed.Timecard_Header_Id = comp.Timecard_Header_Id
                                                                                 AND comp.Is_Deleted = 0
                                                                                 --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                                 AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                                                           AND ps.Is_Deleted = 0
            GROUP BY batch.Invoice_Id
            UNION ALL
            --
            -- Batch Fees
            --
            SELECT   'batch_fees' ,
                     batch.Invoice_Id ,
                     SUM(ISNULL(billing.Amount, 0)) AS amount
            FROM     CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Pa_Batch_Billing billing ON batch.Batch_Id = billing.Batch_Id
                                                                    AND billing.Is_Deleted = 0
                                                                    --WHERE      batch.invoice_id = @P_Invoice_Id
                                                                    AND batch.Is_Deleted = 0
            GROUP BY batch.Invoice_Id;
/*
SELECT a.Invoice_Group_Id ,
       a.amount ,
       ig.Invoice_Amount ,
       Eor_Id
FROM   (   SELECT   inv.Invoice_Group_Id ,
                    SUM(amount) AS amount
           FROM     #tmp t
                    JOIN CapsPay.Pr_Invoice inv ON t.invoice_id = inv.Invoice_Id
           GROUP BY inv.Invoice_Group_Id
       ) AS a
       JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = a.Invoice_Group_Id
WHERE  ISNULL(ig.Invoice_Amount, 0) != ISNULL(a.amount, 0);*/



UPDATE ig
SET    ig.Invoice_Amount = ISNULL(a.amount, 0)
FROM   (   SELECT   inv.Invoice_Group_Id ,
                    SUM(amount) AS amount
           FROM     #tmp t
                    JOIN CapsPay.Pr_Invoice inv ON t.invoice_id = inv.Invoice_Id
           GROUP BY inv.Invoice_Group_Id
       ) AS a
       JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = a.Invoice_Group_Id
WHERE  ISNULL(ig.Invoice_Amount, 0) != ISNULL(a.amount, 0);

UPDATE CapsPay.Pr_Invoice_Group SET Invoice_Amount=10705.65 WHERE Invoice_Group_Id=360174