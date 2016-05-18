DROP PROCEDURE [CapsPay].[rp_invoice_details]

Go

CREATE PROCEDURE CapsPay.[rp_invoice_details] @P_idInvoice    BIGINT,
                                             @P_Is_feeDetail SMALLINT,
                                             @P_is_BMP       SMALLINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF Object_id('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx;

      IF Object_id('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmpPenGross;

      IF Object_id('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_State_effective;

      IF Object_id('tempdb..#sub1') IS NOT NULL
        DROP TABLE #sub1;

      CREATE TABLE #tmpTx
        (
           idInvoice          BIGINT,
           category_name      VARCHAR(60),
           category           SMALLINT,
           category_order     SMALLINT,
           fee_type           VARCHAR(10),
           item_description   VARCHAR(100),
           state              VARCHAR(20),
           union_id           VARCHAR(20),
           union_name         VARCHAR(50),
           contract_type      VARCHAR(50),
           contract_name      VARCHAR(50),
           sort_order         BIGINT,
           pen_gross          DECIMAL(18, 2),
           billed_on          DECIMAL(18, 2),
           actual_rate        DECIMAL(18, 4),
           rate_type          VARCHAR(50),
           is_single_pct_rate SMALLINT,
           amount             DECIMAL(18, 2),
           effective_rate     DECIMAL(18, 4)
        );

      CREATE INDEX ix_tmpTx_idInvoice
        ON #tmpTx( idInvoice );

      --
      -- Salary Advance
      --
      INSERT INTO #tmpTx
      SELECT batch.Invoice_Id,
             'Miscellaneous & Advances'          AS category_name,
             1                                   AS category,
             1                                   AS category_order,
             NULL                                AS fee_type,
             Isnull(( dedType.description ), '') AS item_description,
             NULL                                AS state,
             NULL                                AS union_id,
             NULL                                AS union_name,
             NULL                                AS contract_type,
             NULL                                AS contract_name,
             deduct.Deduction_Type_Id            AS sort_order,
             NULL                                AS pen_gross,
             NULL                                AS billed_on,
             NULL                                AS actual_rate,
             NULL                                AS rate_type,
             0                                   AS is_single_pct_rate,
             Sum(Isnull(deduct.amount, 0))       AS amount,
             NULL                                AS effective_rate
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_Id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                     ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                        AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction deduct
                     ON tcHed.Timecard_Header_Id = deduct.Timecard_Header_Id
                        AND deduct.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dedType
                     ON deduct.Deduction_Type_Id = dedType.Deduction_Type_Id
                        AND dedType.Is_Deleted = 0
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND deduct.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                Isnull(( dedType.description ), ''),
                deduct.Deduction_Type_Id

      --
      -- 	Gross Non-Taxable
      --
      INSERT INTO #tmpTx
                  (idinvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount)
      SELECT batch.Invoice_Id,
             'Miscellaneous & Advances'      AS category_name,
             1                               AS category,
             2                               AS category_order,
             payType.Description             AS item_description,
             NULL                            AS state,
             payType.Sort_Order              AS sort_order,
             Sum(Isnull(tcGross.G_Gross, 0)) AS amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Gross tcGross
                     ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
                        AND tcGross.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Pay_Type payType
                     ON tcGross.Pay_Type_Id = payType.Pay_Type_Id
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND payType.Is_Misc = 1
             AND payType.Is_Taxable = 0
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                payType.Description,
                payType.Sort_Order

      --
      -- 	Expense Non-Taxable
      --
      INSERT INTO #tmpTx
                  (idinvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount)
      SELECT batch.Invoice_Id,
             'Miscellaneous & Advances'               AS category_name,
             1                                        AS category,
             2                                        AS category_order,
             expense.Expense_Description              AS item_description,
             NULL                                     AS state,
             tcExpense.Sort_Order                     AS sort_order,
             Sum(Isnull(tcExpense.Expense_Amount, 0)) AS amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Expense tcExpense
                     ON tcHed.Timecard_Header_Id = tcExpense.Timecard_Header_Id
                        AND tcExpense.Is_Deleted = 0
             INNER JOIN CapsPay.As_Expense_Definition expense
                     ON tcExpense.Expense_Definition_Id = expense.Expense_Definition_Id
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND (tcExpense.is_misc = 1
             or tcExpense.is_taxable = 0)
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                expense.Expense_Description,
                tcExpense.Sort_Order

      --
      -- 	Other Pay Non-Taxable
      --
      INSERT INTO #tmpTx
                  (idinvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount)
      SELECT batch.Invoice_Id,
             'Miscellaneous & Advances'                  AS category_name,
             1                                           AS category,
             2                                           AS category_order,
             other_pay.Description                       AS item_description,
             NULL                                        AS state,
             other.Sort_Order                            AS sort_order,
             Sum(Isnull(other.Other_Pay_Total_Gross, 0)) AS amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Other_Pay other
                     ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
                        AND other.Is_Deleted = 0
             INNER JOIN CapsPay.As_Other_Pay_Definition other_pay
                     ON other.Other_Pay_Definition_Id = other_pay.Other_Pay_Definition_Id
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND (other.is_misc = 1
             or other.is_taxable = 0)
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                other_pay.Description,
                other.Sort_Order

      -- 
      --  Union Fringes
      -- 
      INSERT INTO #tmpTx
                  (idinvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   union_id,
                   union_name,
                   contract_type,
                   contract_name,
                   sort_order,
                   pen_gross,
                   billed_on,
                   actual_rate,
                   rate_type,
                   amount)
      SELECT batch.Invoice_Id,
             'Union Fringes'                                                                                          AS category_name,
             2                                                                                                        AS category,
             1                                                                                                        AS category_order,
             Concat(Isnull(CONVERT(VARCHAR, unLocal.Description), ''), ' - ', Isnull(( frType.Fringe_Sub_Type ), '')) AS item_description,
             unLocal.Union_Id                                                                                         AS union_id,
             unLocal.Description                                                                                      AS union_name,
             contType.Contract_Type,
             cont.Contract_Name,
             '0'                                                                                                      AS sort_order,
             --    frType.print_order AS sort_order,
             --    MAX(IF(IFNULL(lu.description,'') = '--',IFNULL(billing.fringe_quantity,0),0)) AS billed_on,
             (SELECT Sum(pay_amount)
              FROM   (SELECT Sum(tcG.G_Gross) AS pay_amount
                      FROM   CapsPay.Tc_Timecard_Gross tcG
                             INNER JOIN CapsPay.Pr_Pay_Type payType
                                     ON tcG.Pay_Type_Id = payType.Pay_type_Id
                      WHERE  tcG.Timecard_Header_Id = Max(tcHed.Timecard_Header_Id)
                             AND PayType.Is_Fringeable = 1
                             AND tcG.Is_Deleted = 0
                      UNION ALL
                      SELECT Sum(expense_Amount) AS pay_amount
                      FROM   CapsPay.Tc_Expense
                      WHERE  Timecard_Header_Id = Max(tcHed.Timecard_Header_Id)
                             AND is_fringeable = 1
                             AND Is_Deleted = 0
                      UNION ALL
                      SELECT Sum(Other_Pay_Total_Gross) AS pay_amount
                      FROM   CapsPay.Tc_Other_Pay
                      WHERE  Timecard_Header_Id = Max(tcHed.Timecard_Header_Id)
                             AND is_fringeable = 1)zz)                                                                AS pen_gross,
             Sum(Isnull(fringe.Fringe_Quantity, 0))                                                                   AS billed_on,
             ( fringe.Fringe_Rate * 100 )                                                                             AS actual_rate,
             fringe.calc_by                                                                                           AS rate_type,
             Sum(Isnull(fringe.Fringe_Amount, 0))                                                                     AS bill_amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                     ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                        AND sheet.is_Deleted = 0
             INNER JOIN CapsPay.Tc_Fringe fringe
                     ON tcHed.Timecard_Header_Id = fringe.Timecard_Header_Id
                        AND fringe.Is_Deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Line frLine
                     ON fringe.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
             INNER JOIN CapsPay.Fr_Fringe_Type frType
                     ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
             INNER JOIN CapsPay.Tc_Timecard_Day tcDay
                     ON fringe.Timecard_Day_Id = tcDay.Timecard_Day_Id
                        AND tcDay.Is_Deleted = 0
             INNER JOIN CapsPay.Hg_Schedule_Occupation hso
                     ON COALESCE(fringe.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hso.Schedule_Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule hg
                     ON hso.Schedule_Id = hg.Schedule_Id
             INNER JOIN CapsPay.Hg_Union_Contract unCont
                     ON hg.Union_Contract_Id = unCont.Union_Contract_Id
             INNER JOIN CapsPay.Hg_Contract cont
                     ON unCont.Contract_Id = cont.Contract_Id
             INNER JOIN CapsPay.Hg_Contract_Type contType
                     ON cont.Contract_Type_Id = contType.Contract_Type_Id
             INNER JOIN CapsPay.Ax_Union_Local unLocal
                     ON unCont.Union_Local_Id = unLocal.Union_Local_Id
             LEFT JOIN CapsPay.Su_Lookup lu
                    ON lu.lookup_name = 'RATE_TYPE'
                       AND lu.value = fringe.calc_by
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND frType.Is_Holiday = 0
             AND frType.Is_Vacation = 0
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                unLocal.Union_Id,
                unLocal.Description,
                contType.Contract_Type,
                cont.Contract_Name,
                fringe.calc_by,
                Concat(Isnull(CONVERT(VARCHAR, unLocal.Description), ''), ' - ', Isnull(( frType.Fringe_Sub_Type ), '')),
                ( fringe.Fringe_Rate * 100 )

      --
      -- Union Pensionable Gross
      --
      SELECT Invoice_Id,
             Max(Union_id)    AS union_id,
             Max(Description) AS union_name,
             Sum(pay_amount)  AS pen_gross
      INTO   #tmpPenGross
      FROM   (SELECT batch.Invoice_Id,
                     unLocal.Union_Id,
                     unLocal.Description,
                     Sum(Isnull(tcGross.G_Gross, 0)) AS pay_amount
              FROM   CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Gross tcGross
                             ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
                                AND tcGross.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Day tcDay
                             ON tcGross.Timecard_Day_Id = tcDay.Timecard_Day_Id
                                AND tcDay.Is_Deleted = 0
                     INNER JOIN CapsPay.Pr_Pay_type payType
                             ON tcGross.Pay_Type_Id = payType.Pay_Type_Id
                     INNER JOIN CapsPay.Hg_Schedule_Occupation hso
                             ON COALESCE(tcGross.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hso.Schedule_Occupation_Id
                     INNER JOIN CapsPay.Hg_Schedule hg
                             ON hso.Schedule_Id = hg.Schedule_Id
                     INNER JOIN CapsPay.Hg_Union_Contract unCont
                             ON hg.Union_Contract_Id = unCont.Union_Contract_Id
                     INNER JOIN CapsPay.Ax_Union_Local unLocal
                             ON unCont.Union_Local_Id = unLocal.Union_Local_Id
              WHERE  batch.Invoice_Id = @P_idInvoice
                     AND batch.Is_Deleted = 0
                     AND payType.Is_Fringeable = 1
              GROUP  BY batch.Invoice_Id,
                        unLocal.Union_Id,
                        unLocal.Description
              UNION ALL
              SELECT batch.Invoice_Id,
                     ''                                     AS Union_Id,
                     ''                                     AS Description,
                     Sum(Isnull(expense.Expense_Amount, 0)) AS pay_amount
              FROM   CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Expense expense
                             ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
                                AND expense.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
              WHERE  batch.Invoice_Id = @P_idInvoice
                     AND batch.Is_Deleted = 0
                     AND expense.Is_Fringeable = 1
              GROUP  BY batch.Invoice_Id
              UNION ALL
              SELECT batch.Invoice_Id,
                     ''                                          AS Union_Id,
                     ''                                          AS Description,
                     Sum(Isnull(other.Other_Pay_Total_Gross, 0)) AS pay_amount
              FROM   CapsPay.Pa_Batch batch
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Other_Pay other
                             ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
                                AND other.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
              WHERE  batch.Invoice_Id = @P_idInvoice
                     AND batch.Is_Deleted = 0
                     AND other.Is_Fringeable = 1
              GROUP  BY batch.Invoice_Id)zz
      GROUP  BY Invoice_Id

      --
      -- Taxes
      --
      INSERT INTO #tmpTx
                  (idInvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   billed_on,
                   actual_rate,
                   rate_type,
                   amount)
      SELECT batch.Invoice_Id,
             'Employer Taxes'                       AS category_name,
             3                                      AS category,
             1                                      AS category_order,
             taxType.Description                    AS item_description,
             taxes.Work_State,
             taxType.Sort_Order                     AS sort_order,
             Sum(Isnull(taxes.Amount_Billed_On, 0)) AS billed_on,
             Sum(Isnull(taxes.Tax_Rate, 0.0000))    AS actual_rate,
             COALESCE(taxes.Calc_By, '%')           AS rate_type,
             Sum(Isnull(taxes.Amount, 0))           AS amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_Id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Tax taxes
                     ON tcHed.Timecard_Header_Id = taxes.Timecard_Header_Id
                        AND taxes.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                     ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                        AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType
                     ON taxes.Tax_Type_Id = taxType.Tax_Type_Id
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND batch.is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                taxType.Description,
                taxes.Work_State,
                taxType.Sort_Order,
                COALESCE(taxes.Calc_By, '%')

      --
      -- FEES
      --
      INSERT INTO #tmpTx
                  (idInvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   billed_on,
                   actual_rate,
                   rate_type,
                   amount)
      SELECT batch.Invoice_Id,
             'Handling Fees'                       AS category_name,
             5                                     AS category,
             3                                     AS category_order,
             feeType.Description                   AS item_description,
             fees.Work_State,
             0                                     AS sort_order,
             Sum(Isnull(fees.Amount_Billed_On, 0)) AS billed_on,
             Sum(Isnull(feeType.Rate, 0.0000))     AS actual_rate,
             feeType.Rate_Type                     AS rate_type,
             Sum(Isnull(fees.Amount, 0))           AS amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_Id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fees
                     ON tcHed.Timecard_Header_Id = fees.Timecard_Header_Id
                        AND fees.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                     ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                        AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Cf_Fee_Type feeType
                     ON fees.Fee_Type_Id = feeType.Fee_Type_Id
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND batch.is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                feeType.Description,
                fees.Work_State,
                feeType.Rate_Type

      --
      -- W/C
      --
      -- Effective Dated WC Rates
      -- select * from capspay.cf_wc_state
      SELECT ws.Wc_Group_Id,
             ws.Wc_Code_Id,
             ws.State,
             Max(ws.Effective_Date) AS effective_date
      INTO   #wc_State_effective
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Cl_Client clc
                     ON inv_grp.Client_Id = clc.Client_Id
             INNER JOIN CapsPay.Cl_Project proj
                     ON inv_grp.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Cf_Wc_State ws
                     ON COALESCE(inv_grp.Wc_Group_Id, proj.Wc_Group_Id, clc.Wc_Group_Id) = ws.Wc_Group_Id
                        AND ISNULL(ws.Is_Employee_Workers_Comp,0) = 0
      WHERE  inv.Invoice_Id = @P_idInvoice
             AND inv_grp.Is_Deleted = 0
             AND CONVERT(DATE, ws.Effective_date) <= inv_grp.Pay_Date
      GROUP  BY ws.Wc_Group_Id,
                ws.Wc_Code_Id,
                ws.State;

      INSERT INTO #tmpTx
                  (idInvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   billed_on,
                   actual_rate,
                   rate_type,
                   amount)
      SELECT batch.Invoice_Id,
             'Workers Compensation'                                                                           AS category_name,
             4                                                                                                AS category,
             2                                                                                                AS category_order,
             Iif(comp.work_state = 'WA', 'Washington Industrial Insurance- Employer', 'Workers Compensation') AS item_description,
             comp.work_state,
             1                                                                                                AS sort_order,
             Sum(Isnull(comp.Amount_Billed_On, 0))                                                            AS billed_on,
             Max(wcState.rate)                                                                                AS actual_rate,
             comp.calc_by                                                                                     AS rate_type,
             Sum(Isnull(comp.amount, 0))                                                                      AS amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON batch.Invoice_Id = inv.Invoice_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_id = tcHed.Batch_id
                        AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client clc
                     ON inv_grp.Client_id = clc.Client_Id
             INNER JOIN CapsPay.Cl_Project proj
                     ON inv_grp.Project_id = proj.Project_Id
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                     ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                        AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp comp
                     ON tcHed.Timecard_Header_Id = comp.Timecard_Header_Id
                        AND comp.Is_Deleted = 0
             INNER JOIN CapsPay.Cf_Wc_Code wcType
                     ON comp.Wc_Code_Id = wcType.Wc_Code_Id
                        AND wcType.Is_Deleted = 0
             LEFT JOIN #wc_State_effective
                    ON COALESCE(inv_grp.Wc_Group_Id, clc.Wc_Group_Id) = #wc_State_effective.Wc_Group_Id
                       AND comp.Wc_Code_Id = #wc_State_effective.Wc_Code_Id
                       AND comp.Work_State = #wc_State_effective.State
             LEFT JOIN CapsPay.Cf_Wc_State wcState
                    ON #wc_State_effective.Wc_Group_Id = wcState.Wc_Group_Id
                       AND #wc_State_effective.State = wcState.State
                       AND #wc_State_effective.Wc_Code_Id = wcState.Wc_Code_Id
                       AND #wc_State_effective.effective_date = wcState.Effective_Date
                       AND wcState.Is_Deleted = 0
                       AND ISNULL(wcState.Is_Employee_Workers_Comp,0) = 0
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                Iif(comp.work_state = 'WA', 'Washington Industrial Insurance- Employer', 'Workers Compensation'),
                comp.work_state,
                comp.calc_by

      --
      -- Batch Fees
      --
      INSERT INTO #tmpTx
                  (idInvoice,
                   category_name,
                   category,
                   category_order,
                   fee_type,
                   item_description,
                   sort_order,
                   actual_rate,
                   rate_type,
                   amount)
      SELECT batch.Invoice_Id,
             CASE
               WHEN ohType.overhead_type IN ( 'PEN', 'PW' ) THEN 'Union Fringes'
               ELSE 'Handling Fees'
             END                                                                AS category_name,
             CASE
               WHEN ohType.overhead_type IN ( 'PEN', 'PW' ) THEN 2
               ELSE 5
             END                                                                AS category,
             CASE
               WHEN ohType.overhead_type IN ( 'PEN', 'PW' ) THEN 1
               ELSE 4
             END                                                                AS category_order,
             feeType.fee_type                                                   AS fee_type,
             COALESCE(billing.description, Isnull(( feeType.description ), '')) AS item_description,
             2                                                                  AS sort_order,
             COALESCE(clientfee.rate, feeType.rate)                             AS actual_rate,
             COALESCE(feeType.Rate_Type, billing.calc_by)                       AS rate_type,
             Sum(Isnull(billing.amount, 0))                                     AS amount
      FROM   CapsPay.Pa_Batch batch
             INNER JOIN CapsPay.Pa_Batch_Billing billing
                     ON batch.Batch_Id = billing.Batch_Id
                        AND billing.Is_Deleted = 0
             LEFT JOIN CapsPay.Cf_Fee_type feeType
                    ON billing.Fee_Type_Id = feeType.fee_type_id
             LEFT JOIN CapsPay.Cc_Overhead_Type ohType
                    ON feeType.Overhead_Type_Id = ohType.Overhead_Type_Id
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
                        AND proj.is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client_Fee clientFee
                    ON billing.Fee_type_Id = clientFee.Fee_Type_Id
                       AND clientFee.Is_Deleted = 0
      WHERE  batch.Invoice_Id = @P_idInvoice
             AND batch.Is_Deleted = 0
      GROUP  BY batch.Invoice_Id,
                CASE
                  WHEN ohType.overhead_type IN ( 'PEN', 'PW' ) THEN 'Union Fringes'
                  ELSE 'Handling Fees'
                END,
                CASE
                  WHEN ohType.overhead_type IN ( 'PEN', 'PW' ) THEN 2
                  ELSE 5
                END,
                CASE
                  WHEN ohType.overhead_type IN ( 'PEN', 'PW' ) THEN 1
                  ELSE 4
                END,
                feeType.fee_type,
                COALESCE(billing.description, Isnull(( feeType.description ), '')),
                COALESCE(clientfee.rate, feeType.rate),
                COALESCE(feeType.Rate_Type, billing.calc_by);

      -- Count of rate types (Used to determine if actual/effective rates should show)
      UPDATE #tmpTx
      SET    IS_SINGLE_PCT_RATE = RC.RATE_COUNT
      FROM   #tmpTx
             INNER JOIN(SELECT Category,
                               Item_Description,
                               Count(DISTINCT Isnull(sul.Description, '')) AS Rate_Count
                        FROM   #tmpTx
                               LEFT JOIN CapsPay.Su_Lookup sul
                                      ON sul.Lookup_Name = 'RATE_TYPE'
                                         AND sul.Value = #tmptx.Rate_Type
                        WHERE  Category != 2
                        GROUP  BY Category,
                                  Item_Description) RC
                     ON #tmpTx.Category = RC.Category
                        AND #tmpTx.item_description = rc.item_description;

      --  and special case for Union fringes
      UPDATE #tmpTx
      SET    IS_SINGLE_PCT_RATE = RC.RATE_COUNT
      FROM   #tmpTx
             INNER JOIN(SELECT CATEGORY,
                               UNION_ID,
                               Count(DISTINCT Isnull(LU.DESCRIPTION, ''))                                AS RATE_COUNT,
                               Stuff((SELECT DISTINCT Concat(',', sul.DESCRIPTION)
                                      FROM   CapsPay.Su_Lookup sul
                                      WHERE  sul.LOOKUP_NAME = 'RATE_TYPE'
                                             AND sul.VALUE = Max(#tmpTx.RATE_TYPE)
                                      FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '') AS RATE_TYPES
                        FROM   #tmpTx
                               LEFT JOIN CapsPay.Su_Lookup LU
                                      ON LU.LOOKUP_NAME = 'RATE_TYPE'
                                         AND LU.VALUE = #tmpTx.RATE_TYPE
                        WHERE  CATEGORY = 2
                        GROUP  BY CATEGORY,
                                  UNION_ID) RC
                     ON #tmpTx.CATEGORY = RC.CATEGORY
                        AND #tmpTx.UNION_ID = RC.UNION_ID
                        AND RATE_TYPES = '%';

      --
      --	casting commission gets it's own category for the Invoice
      --
      IF @P_Is_FeeDetail = 0 -- Invoice level
        UPDATE #tmpTx
        SET    category_name = 'Casting Commission',
               category = 6
        WHERE  Upper(fee_type) = 'CST'
                OR Upper(Rtrim(Ltrim(item_description))) = 'CASTING COMMISSION';

      -- Invoice level
      -- Invoice Fee Summary aggregated at the Union level
      -- Invoice Fee Summary aggregated at the Union fringe level with actual rates
      IF @P_Is_feeDetail = 0
        SELECT #tmpTx.idInvoice,
               #tmpTx.category_name,
               Max(category)   AS category,
               category_order,
               CASE
                 WHEN Max(category) = 2 THEN
                   CASE
                     WHEN Max(union_name) IS NULL THEN Max(item_description)
                     ELSE Max(union_name)
                   END
                 ELSE
                   CASE
                     WHEN Isnull(( Max(state) ), '') = '' THEN Max(item_description)
                     ELSE Concat(Max(item_description), ' - ', Isnull(( Max(state) ), ''))
                   END
               END             AS item_description,
               Max(sort_order) AS sort_order,
               Sum(amount)     AS amount
        FROM   #tmpTx
               INNER JOIN(SELECT DISTINCT Invoice_Id,
                                          Batch_Type
                          FROM   CapsPay.Pa_Batch
                          WHERE  Is_Deleted = 0) pb
                       ON pb.Invoice_Id = #tmpTx.idInvoice
        --  AND pb.Deleted = 0
        WHERE  1 = CASE
                     WHEN @P_Is_BMP = 0 THEN
                       CASE
                         WHEN amount != 0 THEN 1
                         ELSE 0
                       END
                     ELSE
                       CASE
                         WHEN( category != 1
                               AND amount != 0 )
                              OR ( pb.Invoice_Id IN ( 177644, 189436 )
                                   AND amount != 0 )
                              OR amount < 0
                              OR ( amount > 0
                                   AND pb.Batch_Type = 'Adjustment' ) THEN 1
                         ELSE 0
                       END
                   END
        GROUP  BY #tmpTx.category_name,
                  category_order,
                  CASE
                    WHEN category = 2 THEN
                      CASE
                        WHEN union_name IS NULL THEN item_description
                        ELSE union_name
                      END
                    ELSE
                      CASE
                        WHEN Isnull(( state ), '') = '' THEN item_description
                        ELSE Concat(item_description, ' - ', Isnull(( state ), ''))
                      END
                  END,
                  CASE
                    WHEN category = 1
                         AND category_order = 1 THEN sort_order
                    ELSE 0
                  END,
                  #tmpTx.idInvoice
        ORDER  BY idInvoice,
                  Max(category),
                  category_order,
                  CASE
                    WHEN Max(category) = 1
                         AND category_order = 1 THEN 0
                    ELSE Max(sort_order)
                  END,
                  CASE
                    WHEN Max(category) = 2 THEN
                      CASE
                        WHEN Max(union_name) IS NULL THEN Max(item_description)
                        ELSE Max(union_name)
                      END
                    ELSE
                      CASE
                        WHEN Isnull(( Max(state) ), '') = '' THEN Max(item_description)
                        ELSE Concat(Max(item_description), ' - ', Isnull(( Max(state) ), ''))
                      END
                  END,
                  CASE
                    WHEN Max(category) = 1
                         AND category_order = 1 THEN Max(sort_order)
                    ELSE 0
                  END;
      ELSE IF @P_Is_feeDetail = 1
        BEGIN
            SELECT *
            INTO   #sub1
            FROM   (SELECT #tmpTx.idInvoice,
                           Max(category_name)                  AS category_name,
                           category,
                           category_order,
                           item_description,
                           state,
                           union_id,
                           contract_type,
                           contract_name,
                           sort_order,
                           Sum(Isnull(billed_on, 0))           AS billed_on,
                           CASE
                             WHEN is_single_pct_rate = 1
                                  AND Max(category_name) != 'Workers Compensation' THEN
                               CASE
                                 WHEN( Sum(actual_rate) = 0 ) THEN NULL
                                 ELSE Sum(actual_rate)
                               END
                             ELSE
                               CASE
                                 WHEN Sum(actual_rate) = 0 THEN NULL
                                 ELSE Sum(actual_rate)
                               END
                           END                                 AS actual_rate,
                           is_single_pct_rate,
                           Isnull(( Max(lu.description) ), '') AS rate_type,
                           Count(DISTINCT( actual_rate ))      AS rate_count,
                           Sum(Isnull(amount, 0))              AS amount
                    FROM   #tmpTx
                           INNER JOIN(SELECT DISTINCT Invoice_Id,
                                                      Batch_Type
                                      FROM   CapsPay.Pa_Batch
                                      WHERE  Is_Deleted = 0) pb
                                   ON pb.Invoice_Id = #tmpTx.idInvoice --   AND pb.Deleted = 0
                           LEFT JOIN CapsPay.Su_Lookup lu
                                  ON lu.lookup_name = 'RATE_TYPE'
                                     AND lu.value = #tmpTx.rate_type
                    WHERE  1 = CASE
                                 WHEN @P_Is_BMP = 0 THEN
                                   CASE
                                     WHEN amount != 0 THEN 1
                                     ELSE 0
                                   END
                                 ELSE
                                   CASE
                                     WHEN( category != 1
                                           AND amount != 0 )
                                          OR ( pb.Invoice_Id IN ( 177644, 189436 )
                                               AND amount != 0 )
                                          OR amount < 0
                                          OR ( amount > 0
                                               AND pb.Batch_Type = 'Adjustment' ) THEN 1
                                     ELSE 0
                                   END
                               END
                           AND category != 2
                    GROUP  BY category,
                              category_order,
                              sort_order,
                              item_description,
                              state,
                              CASE
                                WHEN #tmpTx.category_name = 'Workers Compensation' THEN actual_rate
                                ELSE 0
                              END,
                              #tmpTx.idInvoice,
                              union_id,
                              contract_type,
                              contract_name,
                              is_single_pct_rate
                    --  can't SUM(billed_on) for Union Fringes
                    UNION
                    SELECT idInvoice,
                           Max(category_name)                  AS category_name,
                           category,
                           category_order,
                           CASE
                             WHEN #tmpTx.union_name IS NULL THEN #tmpTx.item_description
                             ELSE #tmpTx.union_name
                           END                                 AS new_item_description,
                           state,
                           Max(#tmpTx.union_id)                AS union_id,
                           Max(contract_type)                  AS contract_type,
                           Max(contract_name)                  AS contract_name,
                           sort_order,
                           Isnull(Max(pen_gross.pen_gross), 0) AS billed_on,
                           CASE
                             WHEN Max(is_single_pct_rate) = 1 THEN Sum(actual_rate)
                             ELSE Sum(actual_rate)
                           END                                 AS actual_rate,
                           Max(is_single_pct_rate)             AS is_single_pct_rate,
                           Isnull(( Max(lu.description) ), '') AS rate_type,
                           Count(DISTINCT( actual_rate ))      AS rate_count,
                           Sum(Isnull(amount, 0))              AS amount
                    FROM   #tmpTx
                           LEFT JOIN CapsPay.Su_Lookup lu
                                  ON lu.lookup_name = 'RATE_TYPE'
                                     AND lu.value = #tmpTx.rate_type
                           LEFT JOIN(SELECT union_id,
                                            union_name,
                                            Max(pen_gross) AS pen_gross
                                     FROM   #tmpPenGross
                                     GROUP  BY union_id,
                                               union_name) pen_gross
                                  ON #tmpTx.union_id = pen_gross.union_id
                                     AND #tmpTx.union_name = pen_gross.union_name
                    WHERE  amount != 0
                           AND category = 2
                    GROUP  BY idInvoice,
                              category,
                              category_order,
                              sort_order,
                              CASE
                                WHEN #tmpTx.union_name IS NULL THEN #tmpTx.item_description
                                ELSE #tmpTx.union_name
                              END,
                              state
                   --category_name,
                   --#tmpTx3.union_id,
                   --contract_type,
                   --contract_name,
                   --is_single_pct_rate
                   ) sub1;

            -- else
            SELECT idInvoice,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   union_id,
                   contract_type,
                   contract_name,
                   sort_order,
                   billed_on,
                   actual_rate,
                   is_single_pct_rate,
                   rate_type,
                   rate_count,
                   amount,
                   CASE
                     WHEN billed_on = 0 THEN NULL
                     ELSE
                       CASE
                         WHEN rate_type = '%' THEN Round(( amount / billed_on * 100 ), 2)
                         ELSE( amount / billed_on )
                       END
                   END AS effective_rate
            FROM   #sub1
            ORDER  BY idInvoice,
                      category,
                      category_order,
                      CASE
                        WHEN category = 1
                             AND category_order = 1 THEN 0
                        ELSE sort_order
                      END,
                      item_description,
                      state,
                      CASE
                        WHEN category = 1
                             AND category_order = 1 THEN sort_order
                        ELSE 0
                      END;
        END;
      ELSE IF @P_Is_feeDetail = 2
        SELECT idInvoice,
               category_name,
               category,
               category_order,
               item_description,
               state,
               union_id,
               contract_type,
               contract_name,
               sort_order,
               Sum(billed_on)                      AS billed_on,
               actual_rate,
               is_single_pct_rate,
               CASE
                 WHEN Sum(billed_on) = 0 THEN NULL
                 ELSE
                   CASE
                     WHEN Isnull(( Max(lu.description) ), '') = '%' THEN Round(( Sum(amount) / Sum(billed_on) * 100 ), 2)
                     ELSE( Sum(amount) / Sum(billed_on) )
                   END
               END                                 AS effective_rate,
               Isnull(( Max(lu.description) ), '') AS rate_type,
               Sum(amount)                         AS amount
        FROM   #tmpTx
               LEFT JOIN CapsPay.Su_Lookup lu
                      ON lu.lookup_name = 'RATE_TYPE'
                         AND lu.value = #tmpTx.rate_type
        WHERE  amount != 0
        GROUP  BY idInvoice,
                  category_name,
                  category,
                  category_order,
                  item_description,
                  state,
                  union_id,
                  contract_type,
                  contract_name,
                  sort_order,
                  actual_rate,
                  is_single_pct_rate
        ORDER  BY idInvoice,
                  category,
                  category_order,
                  sort_order,
                  item_description,
                  state,
                  actual_rate,
                  rate_type;

  ;
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF Object_id('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx;

      IF Object_id('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmpPenGross;

      IF Object_id('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_State_effective;

      IF Object_id('tempdb..#sub1') IS NOT NULL
        DROP TABLE #sub1;
  ----------------------------------------------------------------------------------------------------
  END; 
