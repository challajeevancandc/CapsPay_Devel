SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_details]@P_Invoice_Id   BIGINT,
                                                @P_Is_Feedetail SMALLINT,
                                                @P_Is_Bmp       SMALLINT,
												@P_Is_Gtn       BIT,
												@P_ReportId		INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmppengross;

      IF OBJECT_ID('tempdb..#sub1') IS NOT NULL
        DROP TABLE #sub1;

		IF @P_ReportId IS NULL
        SET @P_ReportId = '0'

      CREATE TABLE #tmptx
        (
           idinvoice          BIGINT,
		   idinvoicegroup	  BIGINT,
           category_name      VARCHAR(60),
           category           SMALLINT,
           category_order     SMALLINT,
           fee_type           VARCHAR(20),
           item_description   VARCHAR(100),
           state              VARCHAR(20),
           union_id           VARCHAR(20),
           union_name         VARCHAR(50),
           contract_type      VARCHAR(50),
           contract_name      VARCHAR(128),
           sort_order         BIGINT,
           pen_gross          DECIMAL(18, 2),
           billed_on          DECIMAL(18, 2),
           actual_rate        DECIMAL(18, 4),
           rate_type          VARCHAR(50),
           is_single_pct_rate SMALLINT,
           amount             DECIMAL(18, 2),
           effective_rate     DECIMAL(18, 4),
		   wcBased_On_Hours   bit
        );

      CREATE INDEX Ix_tmptx_idinvoice
        ON #tmptx( idinvoice );

      --
      -- Salary Advance
      --
      INSERT INTO #tmptx
	  ( idinvoice			  ,--BIGINT,
		   idinvoicegroup	  ,--BIGINT,
           category_name      ,--VARCHAR(60),
           category           ,--SMALLINT,
           category_order     ,--SMALLINT,
           fee_type           ,--VARCHAR(20),
           item_description   ,--VARCHAR(100),
           state              ,--VARCHAR(20),
           union_id           ,--VARCHAR(20),
           union_name         ,--VARCHAR(50),
           contract_type      ,--VARCHAR(50),
           contract_name      ,--VARCHAR(128),
           sort_order         ,--BIGINT,
           pen_gross          ,--DECIMAL(18, 2),
           billed_on          ,--DECIMAL(18, 2),
           actual_rate        ,--DECIMAL(18, 4),
           rate_type          ,--VARCHAR(50),
           is_single_pct_rate ,--SMALLINT,
           amount             ,--DECIMAL(18, 2),
           effective_rate    --DECIMAL(18, 4),
	  )
      SELECT     batch.invoice_id,
				 sheet.Invoice_Group_Id,
                 'Miscellaneous & Advances' AS category_name,
                 1 AS category,
                 1 AS category_order,
                 NULL AS fee_type,
                 isnull((dedType.description), '') AS item_description,
                 NULL AS state,
                 NULL AS union_id,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 deduct.deduction_type_id AS sort_order,
                 NULL AS pen_gross,
                 NULL AS billed_on,
                 NULL AS actual_rate,
                 NULL AS rate_type,
                 0 AS is_single_pct_rate,
                 SUM(isnull(deduct.amount, 0)) AS amount,
                 NULL AS effective_rate
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction deduct ON tcHed.timecard_header_id = deduct.timecard_header_id
                                                                 AND deduct.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON deduct.deduction_type_id = dedType.deduction_type_id
                                                      AND dedType.is_deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND deduct.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		sheet.Invoice_Group_Id,
        isnull((dedType.description), ''),
        deduct.deduction_type_id

      --
      -- 	Gross Non-Taxable
      --
      INSERT INTO #tmptx
                  (idinvoice,
				   idinvoicegroup,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount)
      SELECT     batch.invoice_id,
				 inv.Invoice_Group_Id AS idinvoicegroup,
                 'Miscellaneous & Advances' AS category_name,
                 1 AS category,
                 2 AS category_order,
                 payType.description AS item_description,
                 NULL AS state,
                 payType.sort_order AS sort_order,
                 SUM(isnull(tcGross.g_gross, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
	  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = batch.Invoice_Id	
											AND inv.Is_Deleted=0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                      AND tcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON tcGross.pay_type_id = payType.pay_type_id AND payType.Is_Deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND (payType.is_misc = 1
                       OR payType.is_taxable = 0)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		inv.Invoice_Group_Id,
        payType.description,
        payType.sort_order

      --
      -- 	Expense Non-Taxable
      --
      INSERT INTO #tmptx
                  (idinvoice,
				  idinvoicegroup,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount)
      SELECT     batch.invoice_id,
				inv.Invoice_Group_Id AS idinvoicegroup,
                 'Miscellaneous & Advances' AS category_name,
                 1 AS category,
                 2 AS category_order,
                 expense.expense_description AS item_description,
                 NULL AS state,
                 tcExpense.sort_order AS sort_order,
                 SUM(isnull(tcExpense.expense_amount, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
	  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = batch.Invoice_Id
											AND inv.Is_Deleted=0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_expense tcExpense ON tcHed.timecard_header_id = tcExpense.timecard_header_id
                                                 AND tcExpense.is_deleted = 0
      INNER JOIN Capspay.As_Expense_Definition expense ON tcExpense.expense_definition_id = expense.expense_definition_id AND expense.Is_Deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND (tcExpense.is_misc = 1
                       OR tcExpense.is_taxable = 0)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		inv.Invoice_Group_Id,
        expense.expense_description,
        tcExpense.sort_order

      --
      -- 	Other Pay Non-Taxable
      --
      INSERT INTO #tmptx
                  (idinvoice,
				   idinvoicegroup,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount)
      SELECT     batch.invoice_id,
				 inv.Invoice_Group_Id AS idinvoicegroup,
                 'Miscellaneous & Advances' AS category_name,
                 1 AS category,
                 2 AS category_order,
                 other_pay.description AS item_description,
                 NULL AS state,
                 other.sort_order AS sort_order,
                 SUM(isnull(other.other_pay_total_gross, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
	  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = batch.Invoice_Id
											AND inv.Is_Deleted=0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.As_Other_Pay_Definition other_pay ON other.other_pay_definition_id = other_pay.other_pay_definition_id AND other_pay.Is_Deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND (other.is_misc = 1
                       OR other.is_taxable = 0)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		inv.Invoice_Group_Id,
        other_pay.description,
        other.sort_order

	   PRINT ''
      -- 
      --  Union Fringes
      -- 
      INSERT INTO #tmptx
                  (idinvoice,
				  idinvoicegroup,                   category_name,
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
      SELECT     batch.invoice_id,
				 sheet.Invoice_Group_Id AS idinvoicegroup,
                 'Union Fringes' AS category_name,
                 2 AS category,
                 1 AS category_order,
                 concat(isnull(CONVERT(VARCHAR, unLocal.description), ''), ' - ', isnull((frType.fringe_sub_type), '')) AS item_description,
                 unLocal.union_id AS union_id,
                 unLocal.description AS union_name,
                 contType.contract_type,
                 cont.contract_name,
                 '0' AS sort_order,
                 --    frType.print_order AS sort_order,
                 --    MAX(IF(IFNULL(lu.description,'') = '--',IFNULL(billing.fringe_quantity,0),0)) AS billed_on,
                 (SELECT SUM(pay_amount)
                  FROM   (SELECT     SUM(tcG.g_gross) AS pay_amount
                          FROM       CapsPay.vw_tc_timecard_gross tcG
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tcG.pay_type_id = payType.pay_type_id
                          WHERE      tcG.timecard_header_id = MAX(tcHed.timecard_header_id)
                                     AND PayType.is_fringeable = 1
                                     AND tcG.is_deleted = 0
                          UNION ALL
                          SELECT SUM(expense_amount) AS pay_amount
                          FROM   CapsPay.vw_tc_expense
                          WHERE  timecard_header_id = MAX(tcHed.timecard_header_id)
                                 AND is_fringeable = 1
                                 AND is_deleted = 0
                          UNION ALL
                          SELECT SUM(other_pay_total_gross) AS pay_amount
                          FROM   CapsPay.vw_Tc_Other_Pay
                          WHERE  timecard_header_id = MAX(tcHed.timecard_header_id)
                                 AND is_fringeable = 1)zz) AS pen_gross,
                 SUM(isnull(fringe.fringe_quantity, 0)) AS billed_on,
                 (fringe.fringe_rate * 100) AS actual_rate,
                 fringe.calc_by AS rate_type,
                 SUM(isnull(fringe.fringe_amount, 0)) AS bill_amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe fringe ON tcHed.timecard_header_id = fringe.timecard_header_id
                                             AND fringe.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON fringe.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1 AND frLine.Is_Deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id AND frType.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON fringe.timecard_day_id = tcDay.timecard_day_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hso ON COALESCE(fringe.schedule_occupation_id, tcDay.schedule_occupation_id) = hso.schedule_occupation_id AND hso.Is_Deleted = 0
      INNER JOIN Capspay.Hg_Schedule hg ON hso.schedule_id = hg.schedule_id AND hg.Is_Deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hg.union_contract_id = unCont.union_contract_id AND unCont.Is_Deleted = 0
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id AND cont.Is_Deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id AND contType.Is_Deleted = 0
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id AND unLocal.Is_Deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = fringe.calc_by AND lu.Is_Deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND frType.is_holiday = 0
                 AND frType.is_vacation = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		sheet.Invoice_Group_Id,
        unLocal.union_id,
        unLocal.description,
        contType.contract_type,
        cont.contract_name,
        fringe.calc_by,
        concat(isnull(CONVERT(VARCHAR, unLocal.description), ''), ' - ', isnull((frType.fringe_sub_type), '')),
        (fringe.fringe_rate * 100)

      --
      -- Union Pensionable Gross
      --
      SELECT invoice_id,
             union_id AS union_id,
             description AS union_name,
             SUM(pay_amount) AS pen_gross
      INTO   #tmppengross
      FROM   (SELECT     batch.invoice_id,
                         unLocal.union_id,
                         unLocal.description,
                         SUM(isnull(tcGross.g_gross, 0)) AS pay_amount
              FROM       Capspay.Pa_Batch batch
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Day tcDay ON tcGross.timecard_day_id = tcDay.timecard_day_id
                                                          AND tcDay.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type payType ON tcGross.pay_type_id = payType.pay_type_id AND payType.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation hso ON COALESCE(tcGross.schedule_occupation_id, tcDay.schedule_occupation_id) = hso.schedule_occupation_id AND hso.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule hg ON hso.schedule_id = hg.schedule_id AND hg.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Union_Contract unCont ON hg.union_contract_id = unCont.union_contract_id AND unCont.Is_Deleted = 0
              INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id AND unLocal.Is_Deleted = 0
              WHERE      batch.invoice_id = @P_Invoice_Id
                         AND batch.is_deleted = 0
                         AND payType.is_fringeable = 1
              GROUP      BY
                batch.invoice_id,
                unLocal.union_id,
                unLocal.description
              UNION ALL
              SELECT     batch.invoice_id,
                         '' AS Union_Id,
                         '' AS Description,
                         SUM(isnull(expense.expense_amount, 0)) AS pay_amount
              FROM       Capspay.Pa_Batch batch
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              WHERE      batch.invoice_id = @P_Invoice_Id
                         AND batch.is_deleted = 0
                         AND expense.is_fringeable = 1
              GROUP      BY
                batch.invoice_id
              UNION ALL
              SELECT     batch.invoice_id,
                         '' AS Union_Id,
                         '' AS Description,
                         SUM(isnull(other.other_pay_total_gross, 0)) AS pay_amount
              FROM       Capspay.Pa_Batch batch
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              WHERE      batch.invoice_id = @P_Invoice_Id
                         AND batch.is_deleted = 0
                         AND other.is_fringeable = 1
              GROUP      BY
                batch.invoice_id)zz
      GROUP  BY
        invoice_id,
        union_id,
        description

      --
      -- Taxes
      --
      INSERT INTO #tmptx
                  (idinvoice,
				   idinvoicegroup,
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
      SELECT     batch.invoice_id,
				 sheet.Invoice_Group_Id AS idinvoicegroup,
                 'Employer Taxes' AS category_name,
                 3 AS category,
                 1 AS category_order,
                 taxType.description AS item_description,
                 isnull(taxes.work_state, ''),
                 taxType.sort_order AS sort_order,
                 SUM(isnull(taxes.amount_billed_on, 0)) AS billed_on,
                 isnull(taxes.tax_rate, 0.0000) AS actual_rate,
                 COALESCE(taxes.calc_by, '%') AS rate_type,
                 SUM(isnull(taxes.amount, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax taxes ON tcHed.timecard_header_id = taxes.timecard_header_id
                                                          AND taxes.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON taxes.tax_type_id = taxType.tax_type_id AND taxType.Is_Deleted = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		sheet.Invoice_Group_Id,
        taxType.description,
        isnull(taxes.work_state, ''),
        taxType.sort_order,
        COALESCE(taxes.calc_by, '%'),
        isnull(taxes.tax_rate, 0.0000)

      --
      -- FEES
      --
      INSERT INTO #tmptx
                  (idinvoice,
				   idinvoicegroup,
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
      SELECT     batch.invoice_id,
				 sheet.Invoice_Group_Id AS idinvoicegroup,
                 'Handling Fees' AS category_name,
                 5 AS category,
                 3 AS category_order,
                 feeType.description AS item_description,
                 isnull(fees.work_state, ''),
                 0 AS sort_order,
                 SUM(isnull(fees.amount_billed_on, 0)) AS billed_on,
                 iif(clientfee.rate != 0, isnull(clientfee.rate, feeType.rate), feeType.rate) AS actual_rate,
                 feeType.rate_type AS rate_type,
                 SUM(isnull(fees.amount, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee fees ON tcHed.timecard_header_id = fees.timecard_header_id
                                                         AND fees.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON fees.fee_type_id = feeType.fee_type_id
                                                AND feeType.status = 'A'
      INNER JOIN Capspay.Cl_Project clp ON batch.project_id = clp.project_id
                                           AND clp.is_deleted = 0
      INNER JOIN Capspay.Cl_Client clc ON clp.client_id = clc.client_id
                                          AND clc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
	  AND ig.Is_Deleted=0
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON fees.fee_type_id = clientfee.fee_type_id
                                                    AND clc.client_id = clientfee.client_id
                                                    AND clientfee.is_deleted = 0
														AND clientfee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=clientfee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		sheet.Invoice_Group_Id,
        feeType.description,
        isnull(fees.work_state, ''),
        feeType.rate_type,
        iif(clientfee.rate != 0, isnull(clientfee.rate, feeType.rate), feeType.rate)

      INSERT INTO #tmptx
                  (idinvoice,
				  idinvoicegroup,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   billed_on,
                   actual_rate,
                   rate_type,
                   amount,
				   wcBased_On_Hours)
      SELECT     batch.invoice_id,
				 sheet.Invoice_Group_Id,
                 'Workers Compensation' AS category_name,
                 4 AS category,
                 2 AS category_order,
                 concat(iif(comp.work_state = 'WA', 'Washington Industrial Insurance- Employer', 'Workers Compensation'), ' ', CONCAT(ISNULL(wcState.sub_wc_code,''),'-',ISNULL(wctype.description, ''))) AS item_description,
                 isnull(comp.work_state, ''),
                 1 AS sort_order,
                 SUM(isnull(comp.amount_billed_on, 0)) AS billed_on,
                 MAX(wcState.rate) AS actual_rate,
                 comp.calc_by AS rate_type,
                 SUM(isnull(comp.amount, 0)) AS amount,
				 wcState.Is_Based_On_Hours
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Cl_Client clc ON inv_grp.client_id = clc.client_id AND clc.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id AND proj.Is_Deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp comp ON tcHed.timecard_header_id = comp.timecard_header_id
                                                                  AND comp.is_deleted = 0
      INNER JOIN Capspay.Cf_Wc_Code wcType ON comp.wc_code_id = wcType.wc_code_id
                                              AND wcType.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Wc_State wcState ON wcstate.wc_state_id = comp.wc_state_id
                                                AND wcState.is_deleted = 0
                                                AND isnull(wcState.is_employee_workers_comp, 0) = 0
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		sheet.Invoice_Group_Id,
        concat(iif(comp.work_state = 'WA', 'Washington Industrial Insurance- Employer', 'Workers Compensation'), ' ', CONCAT(ISNULL(wcState.sub_wc_code,''),'-',ISNULL(wctype.description, ''))),
        isnull(comp.work_state, ''),
        comp.calc_by,
		wcState.Is_Based_On_Hours;

			UPDATE #tmptx
		SET #tmptx.amount=ZZ.pay_amount*actual_rate
	 FROM #tmptx
		 JOIN 
		(SELECT SUM(pay_amount) AS pay_amount, a.Invoice_Id
                  FROM   (
				  SELECT     SUM(tcG.G_Hours) AS pay_amount,
				  batch.Invoice_Id
                          FROM      CapsPay.Pa_Batch batch
						  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = batch.Batch_Id
																AND TCH.Is_Deleted=0
						  INNER JOIN CapsPay.vw_tc_timecard_gross tcG ON tcG.Timecard_Header_Id = tch.Timecard_Header_Id
																		AND tcg.Is_Deleted=0
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tcG.pay_type_id = payType.pay_type_id
																AND payType.Is_Deleted=0
                          WHERE     batch.Invoice_Id=@P_Invoice_Id
                                     AND tcG.is_deleted = 0
									 AND payType.is_worked_hours=1 AND tcG.Work_State='WA'
									 GROUP BY batch.Invoice_Id
                          UNION ALL
                          SELECT SUM(tce.Expense_Quantity) AS pay_amount,
						  batch.Invoice_Id
                          FROM   CapsPay.Pa_Batch batch
						  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = batch.Batch_Id
																AND TCH.Is_Deleted=0
						  INNER JOIN CapsPay.vw_tc_expense tce ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
															AND tce.Is_Deleted=0
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tce.pay_type_id = payType.pay_type_id
																AND payType.Is_Deleted=0
                          WHERE  batch.Invoice_Id=@P_Invoice_Id
								 AND batch.is_deleted = 0
								 AND payType.is_worked_hours=1 AND tce.Work_State='WA'
								 GROUP BY batch.Invoice_Id
                          UNION ALL
                          SELECT SUM(Other_Pay_Quantity) AS pay_amount,
						  batch.Invoice_Id
                          FROM   CapsPay.Pa_Batch batch
						  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = batch.Batch_Id
																AND TCH.Is_Deleted=0
						  INNER JOIN  CapsPay.vw_Tc_Other_Pay tco ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
																AND tco.Is_Deleted=0
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tco.pay_type_id = payType.pay_type_id
																AND payType.Is_Deleted=0
                          WHERE  batch.Invoice_Id=@P_Invoice_Id
								AND batch.Is_Deleted=0
								AND payType.is_worked_hours=1 AND tco.Work_State='WA'
								GROUP BY batch.Invoice_Id)AS a
								GROUP BY a.Invoice_Id) AS ZZ
								ON idinvoice=zz.Invoice_Id
								WHERE state='WA' AND category_name='Workers Compensation' AND wcBased_On_Hours=1
		
      -- Batch Fees
      --
      INSERT INTO #tmptx
                  (idinvoice,
				   idinvoicegroup,
                   category_name,
                   category,
                   category_order,
                   fee_type,
                   item_description,
                   sort_order,
                   actual_rate,
                   rate_type,
                   amount)
      SELECT     batch.invoice_id,
				 inv.Invoice_Group_Id AS idinvoicegroup,
                 CASE
                   WHEN ohType.overhead_type IN ('PEN', 'PW') THEN
                     'Union Fringes'
                   ELSE
                     'Handling Fees'
                 END AS category_name,
                 CASE
                   WHEN ohType.overhead_type IN ('PEN', 'PW') THEN
                     2
                   ELSE
                     5
                 END AS category,
                 CASE
                   WHEN ohType.overhead_type IN ('PEN', 'PW') THEN
                     1
                   ELSE
                     4
                 END AS category_order,
                 feeType.fee_type AS fee_type,
                 COALESCE(billing.description, isnull((feeType.description), '')) AS item_description,
                 2 AS sort_order,
                 COALESCE(clientfee.rate, feeType.rate) AS actual_rate,
                 COALESCE(feeType.rate_type, billing.calc_by) AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
	  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = batch.Invoice_Id 
											AND inv.Is_Deleted=0
      INNER JOIN Capspay.Pa_Batch_Billing billing ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id AND feeType.Is_Deleted = 0
      LEFT JOIN  Capspay.Cc_Overhead_Type ohType ON feeType.overhead_type_id = ohType.overhead_type_id AND ohType.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
	                                        AND ig.Is_Deleted=0
      LEFT JOIN  Capspay.Cl_Client_Fee clientFee ON billing.fee_type_id = clientFee.fee_type_id
													AND proj.client_id = clientfee.client_id
                                                    AND clientFee.is_deleted = 0
													AND clientfee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=clientfee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		inv.Invoice_Group_Id,
        CASE
          WHEN ohType.overhead_type IN ('PEN', 'PW') THEN
            'Union Fringes'
          ELSE
            'Handling Fees'
        END,
        CASE
          WHEN ohType.overhead_type IN ('PEN', 'PW') THEN
            2
          ELSE
            5
        END,
        CASE
          WHEN ohType.overhead_type IN ('PEN', 'PW') THEN
            1
          ELSE
            4
        END,
        feeType.fee_type,
        COALESCE(billing.description, isnull((feeType.description), '')),
        COALESCE(clientfee.rate, feeType.rate),
        COALESCE(feeType.rate_type, billing.calc_by);

      -- Count of rate types (Used to determine if actual/effective rates should show)
      UPDATE #tmptx
      SET    is_single_pct_rate = RC.rate_count
      FROM   #tmptx
             INNER JOIN(SELECT    category,
                                  item_description,
                                  COUNT(DISTINCT isnull(sul.description, '')) AS Rate_Count
                        FROM      #tmptx
                        LEFT JOIN Capspay.Su_Lookup sul ON sul.lookup_name = 'RATE_TYPE'
                                                           AND sul.value = #tmptx.rate_type AND sul.Is_Deleted = 0
                        WHERE     category != 2
                        GROUP     BY
                         category,
                         item_description) RC ON #tmptx.category = RC.category
                                                 AND #tmptx.item_description = rc.item_description;

      --  and special case for Union fringes
      UPDATE #tmptx
      SET    is_single_pct_rate = RC.rate_count
      FROM   #tmptx
             INNER JOIN(SELECT    category,
                                  union_id,
                                  COUNT(DISTINCT isnull(LU.description, '')) AS RATE_COUNT,
                                  STUFF((SELECT DISTINCT
                                                concat(',', sul.description)
                                         FROM   Capspay.Su_Lookup sul
                                         WHERE sul.Is_Deleted = 0 AND  sul.lookup_name = 'RATE_TYPE'
                                                AND sul.value = MAX(#tmptx.rate_type)
                                         FOR Xml Path( '' ), Type).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '') AS RATE_TYPES
                        FROM      #tmptx
                        LEFT JOIN Capspay.Su_Lookup LU ON LU.lookup_name = 'RATE_TYPE'
                                                          AND LU.value = #tmptx.rate_type AND LU.Is_Deleted =0
                        WHERE     category = 2
                        GROUP     BY
                         category,
                         union_id) RC ON #tmptx.category = RC.category
                                         AND #tmptx.union_id = RC.union_id
                                         AND rate_types = '%';
		 DECLARE @V_Is_Finalize BIT=0;
		 SELECT
				@V_Is_Finalize=ISNULL(ig.Is_Finalized,0) 
		 FROM CapsPay.Pr_Invoice_Group ig
		 JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
		 WHERE inv.Invoice_Id=@P_Invoice_Id
		 AND @P_Is_Gtn=1
		 AND ig.Is_Deleted=0

      --
      --	casting commission gets it's own category for the Invoice
      --
      IF @P_Is_Feedetail = 0 -- Invoice level
        UPDATE #tmptx
        SET    category_name = 'Casting Commission',
               category = 6
        WHERE  UPPER(fee_type) = 'CST'
                OR UPPER(RTRIM(LTRIM(item_description))) = 'CASTING COMMISSION';

		DECLARE @ig_totals_sp_call BIT=0;
	   IF OBJECT_ID('tempdb..#getInvoiceGroupTotalsByReport') IS NOT NULL
	  BEGIN

	  SELECT @ig_totals_sp_call=1
	  WHERE EXISTS(SELECT 1 FROM #getInvoiceGroupTotalsByReport WHERE gatherTotals=1);

	  END;
	

      -- Invoice level
      -- Invoice Fee Summary aggregated at the Union level
      -- Invoice Fee Summary aggregated at the Union fringe level with actual rates
      IF @P_Is_Feedetail = 0
	  BEGIN
	  DROP TABLE IF EXISTS #tmpresults
        SELECT     *
		INTO #tmpresults
        FROM       (SELECT #tmptx.idinvoice,idinvoicegroup,
                           #tmptx.category_name,
                           MAX(category) AS category,
                           category_order,
                           CASE
                             WHEN MAX(category) = 2 THEN
                               CASE
                                 WHEN MAX(union_name) IS NULL THEN
                                   MAX(item_description)
                                 ELSE
                                   MAX(union_name)
                               END
                             ELSE
                               CASE
                                 WHEN isnull((MAX(state)), '') = '' THEN
                                   MAX(item_description)
                                 ELSE
                                   concat(MAX(item_description), ' - ', isnull((MAX(state)), ''))
                               END
                           END AS item_description,
                           MAX(sort_order) AS sort_order,
                           SUM(amount) AS amount
                    FROM   #tmptx
                    GROUP  BY
                     #tmptx.idinvoice,#tmptx.idinvoicegroup,
                     #tmptx.category_name,
                     category_order,
                     CASE
                       WHEN category = 2 THEN
                         CASE
                           WHEN union_name IS NULL THEN
                             item_description
                           ELSE
                             union_name
                         END
                       ELSE
                         CASE
                           WHEN isnull((state), '') = '' THEN
                             item_description
                           ELSE
                             concat(item_description, ' - ', isnull((state), ''))
                         END
                     END,
                     CASE
                       WHEN category = 1
                            AND category_order = 1 THEN
                         sort_order
                       ELSE
                         0
                     END,
                     #tmptx.idinvoice) AS a
        INNER JOIN(SELECT DISTINCT
                          invoice_id,
                          batch_type
                   FROM   Capspay.Pa_Batch
                   WHERE  is_deleted = 0) pb ON pb.invoice_id = a.idinvoice
        WHERE      1 = CASE
                         WHEN @P_Is_Bmp = 0 THEN
                           CASE
                             WHEN amount != 0 THEN
                               1
                             ELSE
                               0
                           END
                         ELSE
                           CASE
                             WHEN(category != 1
                                  AND amount != 0)
                                  OR (pb.invoice_id IN (177644, 189436)
                                      AND amount != 0)
                                  OR amount < 0
                                  OR (amount > 0
                                      AND pb.batch_type = 'Adjustment') THEN
                               1
                             ELSE
                               0
                           END
                       END
        ORDER      BY
          idinvoice,
          category,
          category_order,
          CASE
            WHEN category = 1
                 AND category_order = 1 THEN
              0
            ELSE
              sort_order
          END,
          item_description,
          CASE
            WHEN category = 1
                 AND category_order = 1 THEN
              sort_order
            ELSE
              0
          END;

		IF(@ig_totals_sp_call=1 AND @P_Is_Gtn = 1 AND  @P_ReportId > 1)
		Begin
		SELECT 
		idinvoicegroup AS Invoice_Group_Id,
		@P_ReportId AS Report_Id,
		'CapsPay.rp_invoice_details' AS SP_Name,
		SUM(ISNULL(tr.amount,0)) AS Invoice_Total,
		2 AS Sub_Report_Id
		 FROM #tmpresults tr
		 GROUP BY idinvoicegroup
	END;
	ELSE
    Begin
	SELECT Invoice_Id,
          idinvoice,
          Batch_Type,
          category_name,
          category,
          category_order,
          item_description,
          sort_order,
          amount
	FROM #tmpresults
	ORDER BY idinvoice,
	category,
	category_order,
	category_name;
	END;
   END;
      ELSE IF @P_Is_Feedetail = 1
        BEGIN
            SELECT *
            INTO   #sub1
            FROM   (SELECT     a.*
                    FROM       (SELECT    #tmptx.idinvoice,
                                          MAX(category_name) AS category_name,
										  #tmptx.idinvoicegroup,
                                          category,
                                          category_order,
                                          item_description,
                                          state,
                                          union_id,
                                          contract_type,
                                          contract_name,
                                          sort_order,
                                          SUM(isnull(billed_on, 0)) AS billed_on,
                                          CASE
                                            WHEN is_single_pct_rate = 1
                                                 AND MAX(category_name) != 'Workers Compensation' THEN
                                              CASE
                                                WHEN(SUM(actual_rate) = 0) THEN
                                                  NULL
                                                ELSE
                                                  SUM(actual_rate)
                                              END
                                            ELSE
                                              CASE
                                                WHEN SUM(actual_rate) = 0 THEN
                                                  NULL
                                                ELSE
                                                  SUM(actual_rate)
                                              END
                                          END AS actual_rate,
                                          is_single_pct_rate,
                                          isnull((MAX(lu.description)), '') AS rate_type,
                                          COUNT(DISTINCT(actual_rate)) AS rate_count,
                                          SUM(isnull(amount, 0)) AS amount
                                FROM      #tmptx
                                LEFT JOIN Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                                                  AND lu.value = #tmptx.rate_type AND lu.Is_Deleted =0
                                GROUP     BY
                                 category,idinvoicegroup,
                                 category_order,
                                 sort_order,
                                 item_description,
                                 state,
                                 CASE
                                   WHEN #tmptx.category_name = 'Workers Compensation' THEN
                                     actual_rate
                                   ELSE
                                     0
                                 END,
                                 #tmptx.idinvoice,
                                 union_id,
                                 contract_type,
                                 contract_name,
                                 is_single_pct_rate) AS a
                    INNER JOIN(SELECT DISTINCT
                                      invoice_id,
                                      batch_type
                               FROM   Capspay.Pa_Batch
                               WHERE  is_deleted = 0) pb ON pb.invoice_id = a.idinvoice --   AND pb.Deleted = 0
                    WHERE      1 = CASE
                                     WHEN @P_Is_Bmp = 0 THEN
                                       CASE
                                         WHEN amount != 0 THEN
                                           1
                                         ELSE
                                           0
                                       END
                                     ELSE
                                       CASE
                                         WHEN(category != 1
                                              AND amount != 0)
                                              OR (pb.invoice_id IN (177644, 189436)
                                                  AND amount != 0)
                                              OR amount < 0
                                              OR (amount > 0
                                                  AND pb.batch_type = 'Adjustment') THEN
                                           1
                                         ELSE
                                           0
                                       END
                                   END
                               AND category != 2
                    --  can't SUM(billed_on) for Union Fringes
                    UNION
                    SELECT    idinvoice,
                              MAX(category_name) AS category_name,
							  #tmptx.idinvoicegroup,
                              category,
                              category_order,
                              CASE
                                WHEN #tmptx.union_name IS NULL THEN
                                  #tmptx.item_description
                                ELSE
                                  #tmptx.union_name
                              END AS new_item_description,
                              state,
                              MAX(#tmptx.union_id) AS union_id,
                              MAX(contract_type) AS contract_type,
                              MAX(contract_name) AS contract_name,
                              sort_order,
                              isnull(MAX(pen_gross.pen_gross), 0) AS billed_on,
                              CASE
                                WHEN MAX(is_single_pct_rate) = 1 THEN
                                  SUM(actual_rate)
                                ELSE
                                  SUM(actual_rate)
                              END AS actual_rate,
                              MAX(is_single_pct_rate) AS is_single_pct_rate,
                              isnull((MAX(lu.description)), '') AS rate_type,
                              COUNT(DISTINCT(actual_rate)) AS rate_count,
                              SUM(isnull(amount, 0)) AS amount
                    FROM      #tmptx
                    LEFT JOIN Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                                      AND lu.value = #tmptx.rate_type AND lu.Is_Deleted =0
                    LEFT JOIN(SELECT union_id,
                                     union_name,
                                     MAX(pen_gross) AS pen_gross
                              FROM   #tmppengross
                              GROUP  BY
                               union_id,
                               union_name) pen_gross ON #tmptx.union_id = pen_gross.union_id
                                                        AND #tmptx.union_name = pen_gross.union_name
                    WHERE     category = 2
                    GROUP     BY
                      idinvoice,idinvoicegroup,
                      category,
                      category_order,
                      sort_order,
                      CASE
                        WHEN #tmptx.union_name IS NULL THEN
                          #tmptx.item_description
                        ELSE
                          #tmptx.union_name
                      END,
                      state
                    HAVING
                      SUM(isnull(amount, 0)) != 0) sub1;

		IF(@ig_totals_sp_call=1 AND @P_Is_Gtn = 1 AND  @P_ReportId > 1)
		Begin
		SELECT 
		idinvoicegroup AS Invoice_Group_Id,
		@P_ReportId AS Report_Id,
		'CapsPay.rp_invoice_details' AS SP_Name,
		SUM(ISNULL(#sub1.amount,0)) AS Invoice_Total,
		2 AS Sub_Report_Id
		 FROM #sub1
		 GROUP BY idinvoicegroup
	END;
             ELSE
             BEGIN
             
            SELECT idinvoice,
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
                     WHEN billed_on = 0 THEN
                       NULL
                     ELSE
                       CASE
                         WHEN rate_type = '%' THEN
                           ROUND((amount / billed_on * 100), 2)
                         ELSE
                           (amount / billed_on)
                       END
                   END AS effective_rate
            FROM   #sub1
            ORDER  BY
              idinvoice,
              category,
              category_order,
              CASE
                WHEN category = 1
                     AND category_order = 1 THEN
                  0
                ELSE
                  sort_order
              END,
              item_description,
              state,
              CASE
                WHEN category = 1
                     AND category_order = 1 THEN
                  sort_order
                ELSE
                  0
              END;
        END;
		END;
      ELSE IF @P_Is_Feedetail = 2
	  BEGIN
      
	  DROP TABLE IF EXISTS #tmpfeddt
        SELECT    idinvoice,
                  category_name,
                  category,
                  category_order,
                  item_description,
                  state,
                  union_id,
                  contract_type,
                  contract_name,
                  sort_order,
                  SUM(billed_on) AS billed_on,
                  actual_rate,
                  is_single_pct_rate,
                  CASE
                    WHEN SUM(billed_on) = 0 THEN
                      NULL
                    ELSE
                      CASE
                        WHEN ISNULL((MAX(lu.description)), '') = '%' THEN
                          ROUND((SUM(amount) / SUM(billed_on) * 100), 2)
                        ELSE
                          (SUM(amount) / SUM(billed_on))
                      END
                  END AS effective_rate,
                  ISNULL((MAX(lu.description)), '') AS rate_type,
                  SUM(amount) AS amount,idinvoicegroup
				  INTO #tmpfeddt
        FROM      #tmptx
        LEFT JOIN Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                          AND lu.value = #tmptx.rate_type AND lu.Is_Deleted =0
        GROUP     BY
          idinvoice,idinvoicegroup,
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
        HAVING
          SUM(amount) != 0
        ORDER     BY
          idinvoice,
          category,
          category_order,
          sort_order,
          item_description,
          state,
          actual_rate,
          rate_type;

		IF(@ig_totals_sp_call=1 AND @P_Is_Gtn = 1 AND  @P_ReportId > 1)
		Begin
		SELECT 
		 idinvoicegroup AS Invoice_Group_Id,
		@P_ReportId AS Report_Id,
		'CapsPay.rp_invoice_details' AS SP_Name,
		SUM(ISNULL(#tmpfeddt.amount,0)) AS Invoice_Total,
		2 AS Sub_Report_Id
		 FROM #tmpfeddt
		 GROUP BY idinvoicegroup
	END;
	ELSE
    BEGIN
	SELECT idinvoice,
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
           effective_rate,
           rate_type,
           amount
	 FROM #tmpfeddt
	 END;
	 END;

  ;
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmppengross;

      IF OBJECT_ID('tempdb..#sub1') IS NOT NULL
        DROP TABLE #sub1;
  ----------------------------------------------------------------------------------------------------
  END;


GO