SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_invoice_fee_detail] @pidInvoice BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF Object_id('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx;

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpTx
        (
           idtable          BIGINT IDENTITY,
           idInvoice        BIGINT,
           category         VARCHAR(50),
           category_order   INT,
           item_description VARCHAR(100),
           state            VARCHAR(50),
           union_id         VARCHAR(50),
           schedule_code    VARCHAR(50),
           contract_type    VARCHAR(50),
           contract_name    VARCHAR(50),
           wcomp_type_code  VARCHAR(50),
           sort_order       INT,
           billed_on        DECIMAL(20, 4),
           actual_rate      DECIMAL(20, 6),
           calc_rate        DECIMAL(20, 6),
           rate_type        VARCHAR(50),
           amount           DECIMAL(20, 4),
           PRIMARY KEY(idtable)
        )

      --  
      --  Earnings: Salary Advance
      --	
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_Id as idInvoice,
             'Miscellaneous & Advances'                        AS category,
             1                                                 AS category_order,
             Isnull(CONVERT(VARCHAR, dedType.description), '') AS item_description,
             billing.work_state,
             NULL                                              AS union_id,
             NULL                                              AS schedule_code,
             NULL                                              AS contract_type,
             NULL                                              AS contract_name,
             NULL                                              AS wcomp_type_code,
             --    dedType.sort_order,
             1                                                 AS sort_order,
             NULL                                              AS billed_on,-- SUM(IFNULL(billing.billed_on,0)) AS billed_on,
             NULL                                              AS actual_rate,
             0.0000                                            AS calc_rate,
             NULL                                              AS rate_type,
             Sum(Isnull(billing.amount, 0))                    AS bill_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction billing
                     ON tched.Timecard_Header_Id = billing.Timecard_Header_Id
                        AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dedType
                     ON billing.Deduction_Type_Id = dedType.Deduction_Type_Id
      --            AND dedType.is_employer = 1
      WHERE  batch.Invoice_Id = @pidInvoice
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                Isnull(CONVERT(VARCHAR, dedType.description), ''),
                billing.work_state

      --  
      --  Earnings: Gross Pay
      --	
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_id                AS idInvoice,
             'Miscellaneous & Advances'      AS category,
             1                               AS category_order,
             payType.description             AS item_description,
             tcgross.work_state              AS state,
             NULL                            AS union_id,
             NULL                            AS schedule_code,
             NULL                            AS contract_type,
             NULL                            AS contract_name,
             NULL                            AS wcomp_type_code,
             --    dedType.sort_order,
             payType.sort_order,
             NULL                            AS billed_on,-- SUM(IFNULL(pcGross.pay_units,0)) AS billed_on,
             NULL                            AS actual_rate,
             0.0000                          AS calc_rate,
             NULL                            AS rate_type,
             Sum(Isnull(tcgross.G_Gross, 0)) AS item_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_Id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Gross tcgross
                     ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
                        AND tcgross.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Pay_Type payType
                     ON tcgross.Pay_Type_Id = payType.Pay_Type_Id
                        AND payType.Is_Deleted = 0
      WHERE  batch.Invoice_Id = @pidInvoice
             AND payType.is_taxable = 0
             AND payType.is_vacation = 0
             AND payType.is_holiday = 0
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                payType.description,
                tcgross.work_state,
                payType.sort_order

      --
      -- Earnings: Expenses
      --
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_id                   AS idInvoice,
             'Miscellaneous & Advances'         AS category,
             1                                  AS category_order,
             expense.Expense_Name               AS item_description,
             loc.Loc_State                      AS state,
             NULL                               AS union_id,
             NULL                               AS schedule_code,
             NULL                               AS contract_type,
             NULL                               AS contract_name,
             NULL                               AS wcomp_type_code,
             --    dedType.sort_order,
             tce.sort_order,
             NULL                               AS billed_on,-- SUM(IFNULL(pcGross.pay_units,0)) AS billed_on,
             NULL                               AS actual_rate,
             0.0000                             AS calc_rate,
             NULL                               AS rate_type,
             Sum(Isnull(tce.Expense_Amount, 0)) AS item_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_Id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Expense tce
                     ON tched.Timecard_Header_Id = tce.Timecard_Header_Id
                        AND tce.Is_Deleted = 0
             INNER JOIN CapsPay.As_Expense_Definition expense
                     ON tce.Expense_Definition_Id = expense.Expense_Definition_Id
                        AND expense.Is_Deleted = 0
             INNER JOIN CapsPay.Su_Location loc
                     ON tce.Location_Id = loc.Location_Id
      WHERE  batch.Invoice_Id = @pidInvoice
             AND tce.is_taxable = 0
             AND tce.is_vacation = 0
             AND tce.is_holiday = 0
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                expense.Expense_Name,
                loc.Loc_State,
                tce.sort_order

      --
      -- Earnings: Other Pay
      -- 
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_id                          AS idInvoice,
             'Miscellaneous & Advances'                AS category,
             1                                         AS category_order,
             Other.Other_Pay_Code                      AS item_description,
             loc.Loc_State                             AS state,
             NULL                                      AS union_id,
             NULL                                      AS schedule_code,
             NULL                                      AS contract_type,
             NULL                                      AS contract_name,
             NULL                                      AS wcomp_type_code,
             --    dedType.sort_order,
             tco.sort_order,
             NULL                                      AS billed_on,-- SUM(IFNULL(pcGross.pay_units,0)) AS billed_on,
             NULL                                      AS actual_rate,
             0.0000                                    AS calc_rate,
             NULL                                      AS rate_type,
             Sum(Isnull(tco.Other_Pay_Total_Gross, 0)) AS item_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_Id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Other_Pay tco
                     ON tched.Timecard_Header_Id = tco.Timecard_Header_Id
                        AND tco.Is_Deleted = 0
             INNER JOIN CapsPay.As_Other_Pay_Definition Other
                     ON tco.Other_Pay_Definition_Id = Other.Other_Pay_Definition_Id
             INNER JOIN CapsPay.Cl_Project_Location proj_loc
                     ON tched.Project_Location_Id = proj_loc.Project_Location_Id
             INNER JOIN CapsPay.Su_Location loc
                     ON proj_loc.Location_Id = loc.Location_Id
      WHERE  batch.Invoice_Id = @pidInvoice
             AND tco.is_taxable = 0
             AND tco.is_vacation = 0
             AND tco.is_holiday = 0
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                Other.Other_Pay_Code,
                loc.Loc_State,
                tco.sort_order

      --
      --Union Fringes
      --
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_Id,
             'Employer Fringes'                                     AS category,
             2                                                      AS category_order,
             Isnull(CONVERT(VARCHAR, unLocal.description), '')
             + ' - '
             + Isnull(CONVERT(VARCHAR, frType.fringe_sub_type), '') AS item_description,
             ''                                                     AS state,
             unLocal.union_id                                       AS union_id,
             NULL                                                   AS schedule_code,
             NULL                                                   AS contract_type,
             NULL                                                   AS contract_name,
             NULL                                                   AS wcomp_type_code,
             frType.print_order                                     AS sort_order,
             Sum(Isnull(billing.fringe_quantity, 0))                AS billed_on,
             billing.fringe_rate                                    AS actual_rate,
             0.0000                                                 AS calc_rate,
             billing.calc_by                                        AS rate_type,
             Sum(Isnull(billing.fringe_amount, 0))                  AS bill_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_Id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Fringe billing
                     ON tched.Timecard_Header_Id = billing.Timecard_Header_Id
                        AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Line frLine
                     ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                        AND frLine.Is_Deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Type frType
                     ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
                        AND frType.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Day tcDay
                     ON billing.Timecard_Day_Id = tcDay.Timecard_Day_Id
                        AND tcDay.Is_Deleted = 0
             INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc
                     ON COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
                        AND hgScheduleOcc.Is_Deleted = 0
             INNER JOIN CapsPay.Hg_Schedule hgSchedule
                     ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
                        AND hgSchedule.Is_Deleted = 0
             INNER JOIN CapsPay.Hg_Union_Contract cont
                     ON hgSchedule.Union_Contract_Id = cont.Union_Contract_Id
                        AND cont.Is_Deleted = 0
             INNER JOIN CapsPay.Ax_Union_Local unLocal
                     ON cont.Union_Local_Id = unLocal.Union_Local_Id
                        AND unLocal.Is_Deleted = 0
      WHERE  batch.Invoice_Id = @pidInvoice
             AND frType.is_holiday = 0
             AND frType.is_vacation = 0
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                Isnull(CONVERT(VARCHAR, unLocal.description), '')
                + ' - '
                + Isnull(CONVERT(VARCHAR, frType.fringe_sub_type), ''),
                billing.fringe_rate,
                billing.calc_by,
                unLocal.union_id,
                frType.print_order,
                billing.fringe_rate,
                billing.calc_by

      -- 
      --  Taxes
      -- select top 100 * from capspay.tc_timecard_billing_Tax
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_Id                                  AS idInvoice,
             Cast('Employer Taxes' AS CHAR(50))                AS category,
             3                                                 AS category_order,
             Isnull(CONVERT(VARCHAR, taxType.description), '') AS item_description,
             billing.work_state,
             NULL                                              AS union_id,
             NULL                                              AS schedule_code,
             NULL                                              AS contract_type,
             NULL                                              AS contract_name,
             NULL                                              AS wcomp_type_code,
             taxType.sort_order,
             Sum(Isnull(billing.Amount_Billed_On, 0))          AS billed_on,
             0.0000                                            AS actual_rate,
             0.0000                                            AS calc_rate,
             '%'                                               AS rate_type,
             Sum(Isnull(billing.Amount, 0))                    AS bill_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_Id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Tax billing
                     ON tched.Timecard_Header_Id = billing.Timecard_Header_Id
                        AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType
                     ON billing.Tax_Type_Id = taxType.Tax_Type_Id
                        AND taxType.is_employer = 1
      WHERE  batch.Invoice_Id = @pidInvoice
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                taxType.sort_order,
                Isnull(CONVERT(VARCHAR, taxType.description), ''),
                billing.work_state

      -- -------------------------------------
      --  W/C
      -- -------------------------------------

      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_Id                                 AS idInvoice,
             Cast('Workers Comp' AS CHAR(50))                 AS category,
             4                                                AS category_order,
             Isnull(CONVERT(VARCHAR, wcType.description), '') AS item_description,
             billing.work_state,
             NULL                                             AS union_id,
             NULL                                             AS schedule_code,
             NULL                                             AS contract_type,
             NULL                                             AS contract_name,
             NULL                                             AS wcomp_type_code,
             1                                                AS sort_order,
             --    wcType.sort_order,
             Sum(Isnull(billing.Amount_Billed_On, 0))         AS billed_on,
             wcState.Rate                                     AS actual_rate,
             --    0.0000 AS actual_rate,
             0.0000                                           AS calc_rate,
             billing.calc_by                                  AS rate_type,
             --    CASE WHEN wcState.is_based_on_hours = 1 THEN 'hours' ELSE NULL END AS rate_type,
             Sum(Isnull(billing.amount, 0))                   AS bill_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_Id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
                        AND proj.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client cli
                     ON proj.Client_Id = cli.Client_Id
                        AND cli.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp billing
                     ON tched.Timecard_Header_Id = billing.Timecard_Header_Id
                        AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Cf_Wc_Code wcType
                     ON billing.Wc_Code_Id = wcType.Wc_Code_Id
                        AND wcType.Is_Deleted = 0
             INNER JOIN CapsPay.Cf_Wc_State wcState
                     ON cli.Wc_Group_Id = wcState.Wc_Group_Id
                        AND wcState.Is_Employee_Workers_Comp = 0
                        AND billing.Wc_Code_Id = wcState.Wc_Code_Id
                        AND billing.Work_State = wcState.State
      WHERE  batch.Invoice_Id = @pidInvoice
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                Isnull(CONVERT(VARCHAR, wcType.description), ''),
                billing.work_state,
                wcState.Rate,
                billing.calc_by

      -- -------------------------------------
      --  Handling Fees
      -- -------------------------------------
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_Id                                             AS idInvoice,
             Cast('Fees' AS CHAR(50))                                     AS category,
             5                                                            AS category_order,
             COALESCE(Max(billing.description), Max(feeType.description)) AS item_description,
             billing.work_state,
             NULL                                                         AS union_id,
             NULL                                                         AS schedule_code,
             NULL                                                         AS contract_type,
             NULL                                                         AS contract_name,
             NULL                                                         AS wcomp_type_code,
             --    feeType.sort_order,
             1                                                            AS sort_order,
             Sum(Isnull(billing.Amount_Billed_On, 0))                     AS billed_on,
             COALESCE(clientfee.rate, feeType.rate)                       AS actual_rate,
             --    0.0000 AS actual_rate,
             0.0000                                                       AS calc_rate,
             COALESCE(feeType.Rate_Type, billing.calc_by)                 AS rate_type,
             --    feeType.Rate_Type,
             Sum(Isnull(billing.amount, 0))                               AS bill_amount
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch
                     ON inv.Invoice_Id = batch.Invoice_Id
                        AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tched
                     ON batch.Batch_Id = tched.Batch_Id
                        AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Fee billing
                     ON tched.Timecard_Header_Id = billing.Timecard_Header_Id
                        AND billing.Is_Deleted = 0
             LEFT JOIN CapsPay.Cf_Fee_Type feeType
                    ON billing.Fee_Type_Id = feeType.Fee_Type_Id
                       AND feeType.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client_Fee clientfee
                    ON inv_grp.Client_Id = clientfee.Client_Id
                       AND billing.Fee_Type_Id = clientfee.Fee_Type_Id
                       AND clientfee.Is_Deleted = 0
      WHERE  batch.Invoice_Id = @pidInvoice
             AND billing.line_type IN( 'F', 'R' )
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                -- feeType.sort_order,
                Isnull(CONVERT(VARCHAR, feeType.description), ''),
                billing.work_state,
                COALESCE(clientfee.Rate, feeType.rate),
                COALESCE(feeType.Rate_Type, billing.calc_by)

      -- -------------------------------------
      --  Batch Fees
      -- -------------------------------------
      INSERT #tmpTx
             (idInvoice,
              category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              actual_rate,
              calc_rate,
              rate_type,
              amount)
      SELECT batch.Invoice_Id,
             Cast('Fees' AS CHAR(50))                                                         AS category,
             5                                                                                AS category_order,
             COALESCE(billing.description, Isnull(CONVERT(VARCHAR, feeType.description), '')) AS item_description,
             NULL                                                                             AS state,
             NULL                                                                             AS union_id,
             NULL                                                                             AS schedule_code,
             NULL                                                                             AS contract_type,
             NULL                                                                             AS contract_name,
             NULL                                                                             AS wcomp_type_code,
             --    feeType.sort_order,
             2                                                                                AS sort_order,
             0                                                                                AS billed_on,
             COALESCE(clientfee.rate, feeType.rate)                                           AS actual_rate,
             --    0.0000 AS actual_rate,
             0.0000                                                                           AS calc_rate,
             COALESCE(feeType.Rate_Type, billing.Calc_By)                                     AS rate_type,
             --    feeType.Rate_Type,
             Sum(Isnull(billing.Amount, 0))                                                   AS bill_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Pa_Batch_Billing billing
                     ON batch.Batch_Id = billing.Batch_Id
                        AND billing.Is_Deleted = 0
             LEFT JOIN CapsPay.Cf_Fee_Type feeType
                    ON billing.Fee_Type_Id = feeType.Fee_Type_Id
                       AND feeType.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
                        AND proj.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client_Fee clientfee
                    ON proj.Client_Id = clientfee.Client_Id
                       AND billing.Fee_Type_Id = clientfee.Fee_Type_Id
                       AND clientfee.Is_Deleted = 0
      WHERE  batch.Invoice_Id = @pidInvoice
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                COALESCE(billing.description, Isnull(CONVERT(VARCHAR, feeType.description), '')),
                COALESCE(clientfee.rate, feeType.rate),
                COALESCE(feeType.Rate_Type, billing.calc_by)

      --
      --  final resultset
      --
      SELECT idtable,
             idInvoice,
             category,
             category_order,
             item_description,
             state,
             union_id,
             schedule_code,
             contract_type,
             contract_name,
             wcomp_type_code,
             sort_order,
             billed_on,
             actual_rate,
             calc_rate,
             Isnull(CONVERT(VARCHAR, lu.description), '') AS rate_type,
             amount
      FROM   #tmpTx
             LEFT JOIN su_lookup lu
                    ON lu.lookup_name = 'RATE_TYPE'
                       AND lu.value = #tmpTx.rate_type
      WHERE  amount != 0
      ORDER  BY category_order,
                sort_order,
                item_description,
                state,
                actual_rate,
                rate_type

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF Object_id('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx;
  ----------------------------------------------------------------------------------------------------
  END 

GO
