SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_fee_detail] @P_Invoice_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmptx
        (
           idtable          BIGINT IDENTITY,
           idinvoice        BIGINT,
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
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id AS idInvoice,
                 'Miscellaneous & Advances' AS category,
                 1 AS category_order,
                 isnull(CONVERT(VARCHAR, dedType.description), '') AS item_description,
                 billing.work_state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 --    dedType.sort_order,
                 1 AS sort_order,
                 NULL AS billed_on,-- SUM(IFNULL(billing.billed_on,0)) AS billed_on,
                 NULL AS actual_rate,
                 0.0000 AS calc_rate,
                 NULL AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tched.timecard_header_id = billing.timecard_header_id
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
      --            AND dedType.is_employer = 1
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        isnull(CONVERT(VARCHAR, dedType.description), ''),
        billing.work_state

      --  
      --  Earnings: Gross Pay
      --	
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id AS idInvoice,
                 'Miscellaneous & Advances' AS category,
                 1 AS category_order,
                 payType.description AS item_description,
                 tcgross.work_state AS state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 --    dedType.sort_order,
                 payType.sort_order,
                 NULL AS billed_on,-- SUM(IFNULL(pcGross.pay_units,0)) AS billed_on,
                 NULL AS actual_rate,
                 0.0000 AS calc_rate,
                 NULL AS rate_type,
                 SUM(isnull(tcgross.g_gross, 0)) AS item_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                      AND tcgross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id
                                                AND payType.is_deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND payType.is_taxable = 0
                 AND payType.is_vacation = 0
                 AND payType.is_holiday = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        payType.description,
        tcgross.work_state,
        payType.sort_order

      --
      -- Earnings: Expenses
      --
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id AS idInvoice,
                 'Miscellaneous & Advances' AS category,
                 1 AS category_order,
                 expense.expense_name AS item_description,
                 loc.loc_state AS state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 --    dedType.sort_order,
                 tce.sort_order,
                 NULL AS billed_on,-- SUM(IFNULL(pcGross.pay_units,0)) AS billed_on,
                 NULL AS actual_rate,
                 0.0000 AS calc_rate,
                 NULL AS rate_type,
                 SUM(isnull(tce.expense_amount, 0)) AS item_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_expense tce ON tched.timecard_header_id = tce.timecard_header_id
                                           AND tce.is_deleted = 0
      INNER JOIN Capspay.As_Expense_Definition expense ON tce.expense_definition_id = expense.expense_definition_id
                                                          AND expense.is_deleted = 0
      INNER JOIN Capspay.Su_Location loc ON tce.location_id = loc.location_id
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND tce.is_taxable = 0
                 AND tce.is_vacation = 0
                 AND tce.is_holiday = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        expense.expense_name,
        loc.loc_state,
        tce.sort_order

      --
      -- Earnings: Other Pay
      -- 
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id AS idInvoice,
                 'Miscellaneous & Advances' AS category,
                 1 AS category_order,
                 Other.other_pay_code AS item_description,
                 loc.loc_state AS state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 --    dedType.sort_order,
                 tco.sort_order,
                 NULL AS billed_on,-- SUM(IFNULL(pcGross.pay_units,0)) AS billed_on,
                 NULL AS actual_rate,
                 0.0000 AS calc_rate,
                 NULL AS rate_type,
                 SUM(isnull(tco.other_pay_total_gross, 0)) AS item_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tched.timecard_header_id = tco.timecard_header_id
                                             AND tco.is_deleted = 0
      INNER JOIN Capspay.As_Other_Pay_Definition Other ON tco.other_pay_definition_id = Other.other_pay_definition_id
      INNER JOIN Capspay.Cl_Project_Location proj_loc ON tched.project_location_id = proj_loc.project_location_id
      INNER JOIN Capspay.Su_Location loc ON proj_loc.location_id = loc.location_id
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND tco.is_taxable = 0
                 AND tco.is_vacation = 0
                 AND tco.is_holiday = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        Other.other_pay_code,
        loc.loc_state,
        tco.sort_order

      --
      --Union Fringes
      --
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id,
                 'Employer Fringes' AS category,
                 2 AS category_order,
                 isnull(CONVERT(VARCHAR, unLocal.description), '')
                 + ' - '
                 + isnull(CONVERT(VARCHAR, frType.fringe_sub_type), '') AS item_description,
                 '' AS state,
                 unLocal.union_id AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 frType.print_order AS sort_order,
                 SUM(isnull(billing.fringe_quantity, 0)) AS billed_on,
                 billing.fringe_rate AS actual_rate,
                 0.0000 AS calc_rate,
                 billing.calc_by AS rate_type,
                 SUM(isnull(billing.fringe_amount, 0)) AS bill_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tched.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
      --AND frLine.Is_Deleted = 0
      /*removed is_deleted=0, because used fringe lines deleted */
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                  AND frType.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON billing.timecard_day_id = tcDay.timecard_day_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id) = hgScheduleOcc.schedule_occupation_id
                                                                 AND hgScheduleOcc.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
                                                   AND hgSchedule.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract cont ON hgSchedule.union_contract_id = cont.union_contract_id
                                                   AND cont.is_deleted = 0
      INNER JOIN Capspay.Ax_Union_Local unLocal ON cont.union_local_id = unLocal.union_local_id
                                                   AND unLocal.is_deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND frType.is_holiday = 0
                 AND frType.is_vacation = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        isnull(CONVERT(VARCHAR, unLocal.description), '')
        + ' - '
        + isnull(CONVERT(VARCHAR, frType.fringe_sub_type), ''),
        billing.fringe_rate,
        billing.calc_by,
        unLocal.union_id,
        frType.print_order,
        billing.fringe_rate,
        billing.calc_by

      -- 
      --  Taxes
      -- select top 100 * from capspay.tc_timecard_billing_Tax
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id AS idInvoice,
                 CAST('Employer Taxes' AS CHAR(50)) AS category,
                 3 AS category_order,
                 isnull(CONVERT(VARCHAR, taxType.description), '') AS item_description,
                 billing.work_state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 taxType.sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 0.0000 AS actual_rate,
                 0.0000 AS calc_rate,
                 '%' AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON tched.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        taxType.sort_order,
        isnull(CONVERT(VARCHAR, taxType.description), ''),
        billing.work_state

      -- -------------------------------------
      --  W/C
      -- -------------------------------------
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id AS idInvoice,
                 CAST('Workers Comp' AS CHAR(50)) AS category,
                 4 AS category_order,
                 isnull(CONVERT(VARCHAR, wcType.description), '') AS item_description,
                 billing.work_state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 1 AS sort_order,
                 --    wcType.sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 wcState.rate AS actual_rate,
                 --    0.0000 AS actual_rate,
                 0.0000 AS calc_rate,
                 billing.calc_by AS rate_type,
                 --    CASE WHEN wcState.is_based_on_hours = 1 THEN 'hours' ELSE NULL END AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON tched.timecard_header_id = billing.timecard_header_id
                                                                     AND billing.is_deleted = 0
      INNER JOIN Capspay.Cf_Wc_Code wcType ON billing.wc_code_id = wcType.wc_code_id
                                              AND wcType.is_deleted = 0
      INNER JOIN Capspay.Cf_Wc_State wcState ON cli.wc_group_id = wcState.wc_group_id
                                                AND wcState.is_employee_workers_comp = 0
                                                AND billing.wc_code_id = wcState.wc_code_id
                                                AND billing.work_state = wcState.state
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        isnull(CONVERT(VARCHAR, wcType.description), ''),
        billing.work_state,
        wcState.rate,
        billing.calc_by

      -- -------------------------------------
      --  Handling Fees
      -- -------------------------------------
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id AS idInvoice,
                 CAST('Fees' AS CHAR(50)) AS category,
                 5 AS category_order,
                 COALESCE(MAX(billing.description), MAX(feeType.description)) AS item_description,
                 billing.work_state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 --    feeType.sort_order,
                 1 AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 COALESCE(clientfee.rate, feeType.rate) AS actual_rate,
                 --    0.0000 AS actual_rate,
                 0.0000 AS calc_rate,
                 COALESCE(feeType.rate_type, billing.calc_by) AS rate_type,
                 --    feeType.Rate_Type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee billing ON tched.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON inv_grp.client_id = clientfee.client_id
                                                    AND billing.fee_type_id = clientfee.fee_type_id
                                                    AND clientfee.is_deleted = 0
												 	AND clientfee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=clientfee.Client_Fee_Id
																				AND fee.Effective_Date<=inv_grp.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 DATEADD(DAY,1,fee.Expiry_Date)
																				 ELSE
																				 inv_grp.Pay_Date
																				 END )>inv_grp.Pay_Date
																				AND fee.Is_Deleted=0)
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND billing.line_type IN('F', 'R')
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        -- feeType.sort_order,
        isnull(CONVERT(VARCHAR, feeType.description), ''),
        billing.work_state,
        COALESCE(clientfee.rate, feeType.rate),
        COALESCE(feeType.rate_type, billing.calc_by)

      -- -------------------------------------
      --  Batch Fees
      -- -------------------------------------
      INSERT #tmptx
             (idinvoice,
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
      SELECT     batch.invoice_id,
                 CAST('Fees' AS CHAR(50)) AS category,
                 5 AS category_order,
                 COALESCE(billing.description, isnull(CONVERT(VARCHAR, feeType.description), '')) AS item_description,
                 NULL AS state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 --    feeType.sort_order,
                 2 AS sort_order,
                 0 AS billed_on,
                 COALESCE(clientfee.rate, feeType.rate) AS actual_rate,
                 --    0.0000 AS actual_rate,
                 0.0000 AS calc_rate,
                 COALESCE(feeType.rate_type, billing.calc_by) AS rate_type,
                 --    feeType.Rate_Type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Pa_Batch_Billing billing ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
     JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = batch.Invoice_Id
	 AND inv.Is_Deleted=0
	 JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
	 AND inv_grp.Is_Deleted=0
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON proj.client_id = clientfee.client_id
                                                    AND billing.fee_type_id = clientfee.fee_type_id
                                                    AND clientfee.is_deleted = 0
												    AND clientfee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=clientfee.Client_Fee_Id
																				AND fee.Effective_Date<=inv_grp.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 DATEADD(DAY,1,fee.Expiry_Date)
																				 ELSE
																				 inv_grp.Pay_Date
																				 END )>inv_grp.Pay_Date
																				AND fee.Is_Deleted=0)
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        COALESCE(billing.description, isnull(CONVERT(VARCHAR, feeType.description), '')),
        COALESCE(clientfee.rate, feeType.rate),
        COALESCE(feeType.rate_type, billing.calc_by)

      --
      --  final resultset
      --
      SELECT    idtable,
                idinvoice,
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
                isnull(CONVERT(VARCHAR, lu.description), '') AS rate_type,
                amount
      FROM      #tmptx
      LEFT JOIN Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                AND lu.value = #tmptx.rate_type
      WHERE     amount != 0
      ORDER     BY
        category_order,
        sort_order,
        item_description,
        state,
        actual_rate,
        rate_type

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;
  ----------------------------------------------------------------------------------------------------
  END

GO
