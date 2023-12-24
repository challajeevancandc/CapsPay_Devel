SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_detail_to_am] (@P_Invoice_Id BIGINT)
AS
  BEGIN
  /*
  select * from capspay.pr_invoice where invoice_group_id in (286950);
	exec capspay.rp_invoice_to_am2 286950
	exec capspay.rp_invoice_detail_to_am 288259


  */
        --  ------------------------------
      --  temp tables and variables
      --  ------------------------------
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpTxOut') IS NOT NULL
        DROP TABLE #tmptxout;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmppengross;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2;

      IF OBJECT_ID('tempdb..#tmpTx3') IS NOT NULL
        DROP TABLE #tmptx3;

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective;

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmptx
        (
           [invoice_id]         [INT] NULL,
           [batch_id]           [INT] NULL,
           [pay_card_id]        [INT] NULL,
           [timecard_header_id] [INT] NULL,
           [category]           [CHAR](50) NULL,
           [category_order]     [INT] NULL,
           [item_type]          [CHAR](50) NULL,
           [item_code]          [CHAR](50) NULL,
           [item_description]   [VARCHAR](Max) NULL,
           [union_name]         [CHAR](255) NULL,
           [contract_type]      [CHAR](20) NULL,
           [contract_name]      [CHAR](128) NULL,
           [schedule_code]      [CHAR](20) NULL,
           [state]              [CHAR](3) NULL,
           [billed_on]          [NUMERIC](16, 4) NULL,
           [calc_rate]          [NUMERIC](16, 4) NULL,
           [rate_type]          CHAR(10) NULL,
           [sort_order]         [CHAR](10) NULL,
           [item_amount]        [MONEY] NULL,
           [pay_type_id]        [INT] NULL,
           [deduction_type_id]  [INT] NULL,
           [fringe_type_id]     [INT] NULL,
           [fr_fringe_line_id]  [INT] NULL,
           [fee_type_id]        [INT] NULL,
           [wc_code_id]         [INT] NULL,
           [tax_type_id]        [INT] NULL,
           [tax_state]          [CHAR](2) NULL,
           [rev_mask]           [CHAR](50) NULL,
           [exp_mask]           [CHAR](50) NULL,
           [rev_mask_corp]      [CHAR](50) NULL,
           [exp_mask_corp]      [CHAR](50) NULL,
           [gl_acct_deduction]  [CHAR](50) NULL,
           [lia_gl_acct]        [CHAR](50) NULL,
           [rev_gl_acct]        [CHAR](50) NULL,
           [exp_gl_acct]        [CHAR](50) NULL,
           [invoice_group_id]   [INT] NULL,
           [acct_id]            [CHAR](30) NULL,
           [distribution]       [DECIMAL](18, 6) NULL
        );

      -- PRINT 'CREATE TABLE #tmpTx';
      INSERT INTO  #tmpTx (
          Invoice_Id,
          Batch_Id,
          category,
          category_order,
          Pay_Card_Id ,
          Timecard_Header_Id ,
          item_type ,
          item_code ,
          item_description ,
          union_name ,
          contract_type ,
          contract_name ,
          schedule_code ,
          state ,
          sort_order ,
          billed_on ,
          calc_rate ,
          rate_type ,
          item_amount,
      	acct_id,
          Pay_Type_Id,
          Deduction_Type_Id,
          Fringe_Type_Id,
          Fr_Fringe_Line_Id,
          Fee_Type_Id,
          WC_Code_Id,
          Tax_Type_Id,
          tax_state,
          rev_mask,
          exp_mask,
          rev_mask_corp,
          exp_mask_corp,
          gl_acct_deduction,
          lia_gl_acct,
          rev_gl_acct,
          exp_gl_acct)
      SELECT -- 0 AS idTable,
          batch.Invoice_Id,
          batch.Batch_Id,
          '1' AS category,
          1 AS category_order,
      --	payCard.Pay_Card_Id ,
      	tch.Timecard_Header_Id AS Pay_Card_Id, 
          tch.Timecard_Header_Id, 
          'Miscellaneous & Advances' AS item_type,
          LEFT(MAX(dedType.deduction_type), 50) AS item_code,
          LEFT(MAX(dedType.description), 50) AS item_description,
          NULL AS union_name,
          NULL AS contract_type ,
          NULL AS contract_name ,
          NULL AS schedule_code ,
          LEFT(billing.work_state, 2) AS state,
          -- dedType.sort_order,
          
          '01' AS sort_order,
          SUM(ISNULL(billing.Amount_billed_on,0)) AS billed_on,
         -- NULL AS calc_rate,
      	NULL AS calc_rate,
          NULL AS rate_type,
          ROUND(SUM(ISNULL(billing.amount,0)), 2) AS item_amount,
          SPACE(30) AS acct_id,
          999999999 AS Pay_Type_Id,
          billing.Deduction_Type_Id AS Deduction_Type_Id,
          999999999 AS Fringe_Type_Id,
          999999999 AS Fr_Fringe_Line_Id,
          999999999 AS Fee_Type_Id,
          999999999 AS WC_Code_Id,
          999999999 AS Tax_Type_Id,
          SPACE(2) AS tax_state,
      	  '0000-00-00' AS rev_mask,
      	  '0000-00-00' AS exp_mask,
      	  '0000-00-00' AS rev_mask_corp,
      	  '0000-00-00' AS exp_mask_corp,
          LEFT(dedType.gl_acct, 20) AS gl_acct_deduction,
          '0000-00-00' AS lia_gl_acct,
          '0000-00-00' AS rev_gl_acct,
          '0000-00-00' AS exp_gl_acct
      FROM [CapsPay].pa_batch batch
      	JOIN [CapsPay].pr_invoice on batch.Invoice_id = pr_invoice.Invoice_Id
      		and pr_invoice.is_deleted = 0
      		and batch.is_deleted = 0
          --INNER JOIN pc_pay_card payCard
          --    ON batch.Batch_Id = payCard.Batch_Id
          --        AND payCard.Is_Deleted = 0
          INNER JOIN [CapsPay].Tc_Timecard_Header TCH ON tch.batch_id = Batch.batch_id
                                          AND tch.is_deleted = 0
                                          AND Batch.is_deleted = 0
          INNER JOIN [CapsPay].tc_timecard_billing_Deduction billing
              ON tch.Timecard_Header_Id = billing.Timecard_Header_Id
                  AND billing.Is_Deleted = 0
          INNER JOIN [CapsPay].pr_deduction_type dedType
              ON billing.Deduction_Type_Id = dedType.Deduction_Type_Id
      WHERE batch.Invoice_Id = @P_Invoice_Id
      --    AND billing.line_type = 'D' 
          AND batch.Is_Deleted = 0
      GROUP BY tch.Timecard_Header_Id,
          dedType.description,
          billing.Deduction_Type_Id,
          dedType.gl_acct,
      	batch.Invoice_Id,
      	batch.Batch_Id,
      --	payCard.Pay_Card_Id,
      	billing.work_state
      
      ;

      INSERT #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              -- Pay_Card_Id ,
              -- Timecard_Header_Id ,
              item_type,
              item_code,
              item_description,
              -- union_name ,
              -- contract_type ,
              -- contract_name ,
              -- schedule_code ,
              state,
              sort_order,
              billed_on,
              -- calc_rate ,
              -- rate_type ,
              item_amount,
              -- Pay_Type_Id,
              -- Deduction_Type_Id,
              --Fringe_Type_Id,
              --Fr_Fringe_Line_Id,
              --Fee_Type_Id,
              --WC_Code_Id,
              --Tax_Type_Id,
              --tax_state,
              --rev_mask,
              --exp_mask,
              --rev_mask_corp,
              --exp_mask_corp,
              pay_type_id,
              deduction_type_id,
              fringe_type_id,
              fr_fringe_line_id,
              fee_type_id,
              wc_code_id,
              tax_type_id,
              tax_state,
              rev_gl_acct,
              exp_gl_acct,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              invoice_group_id,
              acct_id,
              distribution)
      SELECT    -- 0 AS idTable,
      ba.invoice_id,
      ba.batch_id,
      '1' AS category,
      1 AS category_order,
      'Miscellaneous & Advances' AS item_type,
      et.expense_code AS item_code,
      et.expense_description AS item_description,
      SPACE(2) AS state,
      '01' AS sort_order,
      SUM(isnull(tcb.expense_quantity, 0)) AS billed_on,
      ROUND(SUM(isnull(tcb.expense_amount, 0)), 2) AS item_amount,
      --    SPACE(30) AS acct_id,
      999999999 AS Pay_Type_Id,
      et.expense_definition_id AS Deduction_Type_Id,
      999999999 AS Fringe_Type_Id,
      999999999 AS Fr_Fringe_Line_Id,
      999999999 AS Fee_Type_Id,
      999999999 AS WC_Code_Id,
      999999999 AS Tax_Type_Id,
      SPACE(2) AS tax_state,
      COALESCE(tcb.rev_mask, tcb.rev_mask_corp, '4750-00-00') AS rev_mask,
      COALESCE(tcb.exp_mask, tcb.exp_mask_corp, '6850-00-00') AS exp_mask,
      COALESCE(tcb.rev_mask_corp, tcb.rev_mask) AS rev_mask_corp,
      COALESCE(tcb.exp_mask_corp, tcb.exp_mask) AS exp_mask_corp,
      '0000-00-00' AS gl_acct_deduction,
      '0000-00-00' AS lia_gl_acct,
      --    '0000-00-00' AS rev_gl_acct,
      --    '0000-00-00' AS exp_gl_acct,
      ig.invoice_group_id,
      NULL AS acct_id,
      NULL AS distribution
      FROM      [CapsPay].Pr_Invoice_Group ig (Nolock)
      JOIN      [CapsPay].Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
                                                     AND inv.is_deleted = 0
      JOIN      [CapsPay].Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
      JOIN      [CapsPay].Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
                                                      AND proj.is_deleted = 0
      JOIN      [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
      JOIN      [CapsPay].Ps_Pay_Sheet ps (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                      AND ps.is_deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Header tch (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND tch.is_deleted = 0
															 AND ba.batch_id = tch.batch_id
      JOIN      [CapsPay].Tc_Expense tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                     AND tcb.is_deleted = 0
      LEFT JOIN [CapsPay].As_Expense_Definition et (Nolock) ON tcb.expense_definition_id = et.expense_definition_id
                                                               AND et.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON ps.eor_employee_id = ee.eor_employee_id
                                                         AND ee.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee_Master emast (Nolock) ON ee.eor_employee_master_id = emast.eor_employee_master_id
                                                                   AND emast.is_deleted = 0
      --left JOIN [CapsPay].hg_schedule_occupation hgSchOcc (NOLOCK) ON tcb.Schedule_Occupation_Id = hgSchOcc.Schedule_Occupation_Id
      --left JOIN [CapsPay].hg_schedule hgSch (NOLOCK) ON hgSchOcc.Schedule_Id = hgSch.Schedule_Id
      --            AND hgSch.Is_Deleted = 0
      --left JOIN [CapsPay].hg_union_contract hgUnCon (NOLOCK) ON hgSch.Union_Contract_Id = hgUnCon.Union_Contract_Id
      --            AND hgUnCon.Is_Deleted = 0
      --left JOIN [CapsPay].ax_union_local uloc (NOLOCK) ON hgUnCon.Union_Local_Id = uloc.Union_Local_Id
      --           AND uloc.Is_Deleted = 0
      LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                         AND clt.is_deleted = 0
      LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
                                                           AND emt.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
                                                                AND corp.is_deleted = 0
      WHERE     inv.invoice_id = @P_Invoice_Id
      -- ig.is_sent_to_accounting = 1 AND ig.invoice_group_id = 217864 -- 204470
      GROUP     BY
        ba.invoice_id,
        ba.batch_id,
        ig.invoice_group_id,
        et.expense_code,
        et.expense_description,
        et.expense_definition_id,
        tcb.rev_mask,
        tcb.exp_mask,
        tcb.rev_mask_corp,
        tcb.exp_mask_corp

      --PRINT 'INSERT INTO  #tmpTx (Miscellaneous & Advances - Earnings MISC)';
      --  
      --  Earnings: Misc
      --
      INSERT #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              pay_card_id,
              timecard_header_id,
              item_type,
              item_code,
              item_description,
              union_name,
              contract_type,
              contract_name,
              schedule_code,
              state,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              pay_type_id,
              deduction_type_id,
              fringe_type_id,
              fr_fringe_line_id,
              fee_type_id,
              wc_code_id,
              tax_type_id,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 2 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'Miscellaneous & Advances' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 MAX(payType.description) AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 tcg.work_state AS state,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 payType.pay_type_id,
                 999999999 AS Deduction_Type_Id,
                 999999999 AS Fringe_Type_Id,
                 999999999 AS Fr_Fringe_Line_Id,
                 999999999 AS Fee_Type_Id,
                 999999999 AS WC_Code_Id,
                 999999999 AS Tax_Type_Id,
                 tcg.work_state AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct
      FROM       Pa_Batch batch
      --INNER JOIN pc_pay_card payCard
      --    ON batch.Batch_Id = payCard.Batch_Id
      --        AND payCard.Is_Deleted = 0
      --INNER JOIN pc_pay_card_gross pcGross
      --    ON payCard.Pay_Card_Id = pcGross.Pay_Card_Id
      --        AND pcGross.Is_Deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      --INNER JOIN [Capspay].Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
      --                                            AND tcd.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                    --                                                AND tcg.timecard_day_id = tcd.timecard_day_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal ON tcg.union_local_id = unLocal.union_local_id
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND payType.is_taxable = 0
                 AND payType.is_vacation = 0
                 AND payType.is_holiday = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        unLocal.description,
        payType.description,
        tcg.work_state,
        payType.pay_type_id,
        batch.invoice_id,
        batch.batch_id
      --	, payCard.Pay_Card_Id 
      ;


      --
      -- 	Other Pay Non-Taxable
      --

      INSERT INTO #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              pay_card_id,
              timecard_header_id,
              item_type,
              item_code,
              item_description,
              union_name,
              contract_type,
              contract_name,
              schedule_code,
              state,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              pay_type_id,
              deduction_type_id,
              fringe_type_id,
              fr_fringe_line_id,
              fee_type_id,
              wc_code_id,
              tax_type_id,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct)
      SELECT          batch.invoice_id,
                 batch.batch_id AS batch_id,
                 1 AS category,
                 2 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id) AS timecard_header_id,
                 'Miscellaneous & Advances' AS item_type,
                 MAX(other_pay.other_pay_code) AS item_code,
                 other_pay.description AS item_description,
                 MAX(uLoc.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(other.work_state) AS state,
                 other.sort_order AS sort_order,
                 SUM(isnull(other.other_pay_total_gross, 0)) AS billed_on,
                 CONVERT(DECIMAL(18, 4), 0.00) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(other.other_pay_total_gross, 0)), 2) AS amount,
                 other_pay.[Other_Pay_Definition_Id] as pay_type_id,
                 999999999 AS Deduction_Type_Id,
                 999999999 AS Fringe_Type_Id,
                 999999999 AS Fr_Fringe_Line_Id,
                 999999999 AS Fee_Type_Id,
                 999999999 AS WC_Code_Id,
                 999999999 AS Tax_Type_Id,
                 MAX(other.work_state) AS tax_state,
                 isnull(MAX(other.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(other.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(other.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(other.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tch ON batch.batch_id = tch.batch_id
                                                     AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tcH.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.As_Other_Pay_Definition other_pay ON other.other_pay_definition_id = other_pay.other_pay_definition_id
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON other.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                        AND hgSch.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                AND hgUnCon.is_deleted = 0
      LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
                                                          AND uloc.is_deleted = 0


      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND (other.is_misc = 1
                       OR other.is_taxable = 1)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		batch.batch_id,
		other_pay.[Other_Pay_Definition_Id],
        other_pay.description,
        other.sort_order




      --PRINT 'INSERT INTO  #tmpTx (Miscellaneous & Advances Fringes PH&W)';
      --  
      --  Fringes: PH&W
      --
      /*
      
      INSERT #tmpTx (
          Invoice_Id,
          Batch_Id,
          category,
          category_order,
          Pay_Card_Id ,
          Timecard_Header_Id ,
          item_type ,
          item_code ,
          item_description ,
          union_name ,
          contract_type ,
          contract_name ,
          schedule_code ,
          state ,
          sort_order ,
          billed_on ,
          calc_rate ,
          rate_type ,
          item_amount,
          Pay_Type_Id,
          Deduction_Type_Id,
          Fringe_Type_Id,
          Fr_Fringe_Line_Id,
          Fee_Type_Id,
          WC_Code_Id,
          Tax_Type_Id,
          tax_state,
          rev_mask,
          exp_mask,
          rev_mask_corp,
          exp_mask_corp,
          gl_acct_deduction,
          lia_gl_acct,
          rev_gl_acct,
          exp_gl_acct)
      SELECT batch.Invoice_Id,
          batch.Batch_Id,
          2 AS category,
          1 AS category_order,
          max(tch.Timecard_Header_Id) as Pay_Card_Id ,
         MAX(tch.Timecard_Header_Id) Timecard_Header_Id, 
          'Union Fringes' AS item_type,
          MAX(frType.fringe_sub_type) AS item_code,
          -- frType.description AS item_description,
          CONCAT(ISNULL(MAX(unLocal.description),''), ' - ', ISNULL(MAX(frType.fringe_sub_type),'')) AS item_description,    
          unLocal.description AS union_name,
          MAX(Hg_Contract_Type.contract_type) as contract_type,
          MAX(cont.contract_name) as contract_name,
          NULL AS schedule_code ,
          NULL AS state,
          MAX(frType.print_order) AS sort_order,
      --    SUM(ISNULL(billing.fringe_quantity,0)) AS billed_on,
          SUM(ISNULL(billing.Amount_Billed_On,0)) AS billed_on,
          MAX(billing.tax_rate) AS calc_rate,
          -- MAX(billing.multiplier_code) AS rate_type,
      	MAX(billing.Calc_By) AS rate_type,
      -- SUM(ISNULL(billing.fringe_amount,0)) AS item_amount,
          SUM(ISNULL(billing.taxable_amount,0)) AS item_amount,
          999999999 AS Pay_Type_Id,
          999999999 AS Deduction_Type_Id,
          MAX(frType.Fr_Fringe_type_id) AS Fringe_Type_Id,
          999999999 AS Fr_Fringe_Line_Id,
          999999999 AS Fee_Type_Id,
          999999999 AS WC_Code_Id,
          999999999 AS Tax_Type_Id,
          SPACE(2) AS tax_state,
      	  '0000-00-00' AS rev_mask,
      	  '0000-00-00' AS exp_mask,
      	  '0000-00-00' AS rev_mask_corp,
      	  '0000-00-00' AS exp_mask_corp,
          '0000-00-00' AS gl_acct_deduction,
          frType.lia_gl_acct AS lia_gl_acct,
          'NO_COLUMN' AS rev_gl_acct,
          '0000-00-00' AS exp_gl_acct
      FROM Capspay.pa_batch batch
          --INNER JOIN pc_pay_card payCard
          --    ON batch.Batch_Id = payCard.Batch_Id
          --        AND payCard.Is_Deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
                                                     AND tch.is_deleted = 0
            --INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
            --                                   AND ps.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Billing_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                            AND billing.is_deleted = 0
          --INNER JOIN Capspay.tc_timecard_day tcDay
          --   ON billing.Timecard_Day_Id = tcDay.Timecard_day_Id
          --        AND tcDay.Is_Deleted = 0
          --INNER JOIN tc_fringe billing
          --    ON payCard.Timecard_Header_Id = billing.Timecard_Header_Id
          --        AND billing.Is_Deleted = 0
          left JOIN Capspay.fr_fringe_line frLine
              ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
              AND frLine.Is_bill_to_client = 1
              AND billing.Is_Deleted = 0
          left JOIN Capspay.fr_fringe_type frType
              ON frLine.Fr_Fringe_type_Id = frType.Fr_Fringe_type_Id
          left JOIN Capspay.hg_schedule_occupation hgScheduleOcc
      		ON hgScheduleOcc.Schedule_Occupation_Id = billing.Schedule_Occupation_Id
              -- ON COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
      --             AND hgScheduleOcc.Is_Deleted = 0 
      
          left JOIN Capspay.hg_schedule hgSchedule
              ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
      --             AND hgSchedule.Is_Deleted = 0 
      
          left JOIN Capspay.hg_union_contract unCont
             ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
      --             AND unCont.Is_Deleted = 0 
      
          left JOIN Capspay.ax_union_local unLocal
              ON unCont.Union_Local_Id = unLocal.Union_Local_Id
      --             AND unLocal.Is_Deleted = 0
      
          left JOIN Capspay.hg_contract cont
             ON unCont.Contract_Id = cont.Contract_Id
         LEFT JOIN  Capspay.Hg_Contract_Type ON Hg_Contract_Type.contract_type_id = Cont.contract_type_id
      --            AND cont.Is_Deleted = 0 
      WHERE batch.Invoice_Id = @P_Invoice_Id
          AND frType.is_holiday = 0 
          AND frType.is_vacation = 0
          AND batch.Is_Deleted = 0
      
      GROUP BY 
      -- payCard.Timecard_Header_Id,
          unLocal.description,
      --    cont.contract_type ,
      --    cont.contract_name ,
         
          
           CONCAT(ISNULL(unLocal.description,''), ' - ', ISNULL(frType.fringe_sub_type,'')),
      --     frType.Fr_Fringe_Type_Id,
          
          frType.lia_gl_acct,
      --    'NO_COLUMN' AS rev_gl_acct,
      	batch.Invoice_Id,
      	batch.Batch_Id
      --	, payCard.Pay_Card_Id 
      -- ORDER BY NULL;
      */
      INSERT #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              --    Pay_Card_Id ,
              --    Timecard_Header_Id ,
              item_type,
              item_code,
              item_description,
              union_name,
              --    contract_type ,
              --    contract_name ,
              --schedule_code ,
              --    state ,
              sort_order,
              billed_on,
              --    calc_rate ,
              --    rate_type ,
              item_amount,
              pay_type_id,
              deduction_type_id,
              fringe_type_id,
              fr_fringe_line_id,
              fee_type_id,
              wc_code_id,
              tax_type_id,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
              invoice_group_id,
              acct_id,
              distribution)
      SELECT    inv.invoice_id,
                0 as batch_id,
                2 AS category,
                1 AS category_order,
                'Union Fringes' AS item_type,
                MAX(frType.fringe_sub_type) AS item_code,
                -- CONCAT(ISNULL(MAX(uloc.description),''), ' - ', ISNULL(MAX(frType.fringe_sub_type),'')) AS item_description,    
                uloc.description AS item_description,
                uloc.description AS union_name,
                MAX(frType.print_order) AS sort_order,
                SUM(isnull(tcb.fringe_quantity, 0)) AS billed_on,
                ROUND(SUM(isnull(tcb.fringe_amount, 0)), 2) AS item_amount,
                999999999 AS Pay_Type_Id,
                999999999 AS Deduction_Type_Id,
                MAX(frType.fr_fringe_type_id) AS Fringe_Type_Id,
                999999999 AS Fr_Fringe_Line_Id,
                999999999 AS Fee_Type_Id,
                999999999 AS WC_Code_Id,
                999999999 AS Tax_Type_Id,
                SPACE(2) AS tax_state,
                '0000-00-00' AS rev_mask,
                '0000-00-00' AS exp_mask,
                '0000-00-00' AS rev_mask_corp,
                '0000-00-00' AS exp_mask_corp,
                '0000-00-00' AS gl_acct_deduction,
                frType.lia_gl_acct AS lia_gl_acct,
                '0000-00-00' AS rev_gl_acct,
                '0000-00-00' AS exp_gl_acct,
                inv.invoice_group_id,
                NULL AS acct_id,
                NULL AS distribution
      FROM      -- [CapsPay].Pr_Invoice_Group ig (Nolock)  JOIN      
	  [CapsPay].Pr_Invoice inv (Nolock) -- ON ig.invoice_group_id = inv.invoice_group_id                                                      AND ig.is_deleted = 0                                                      AND inv.is_deleted = 0
	  JOIN      [CapsPay].pa_batch ba (NOLOCK) on inv.invoice_id = ba.invoice_id
						AND ba.is_deleted = 0
	  JOIN      [CapsPay].cl_project proj (NOLOCK) on ba.project_id = proj.project_id
						AND proj.is_deleted = 0
      JOIN      [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
   --   JOIN      [CapsPay].Ps_Pay_Sheet ps (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
   --                                                   AND ps.is_deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                             AND tch.is_deleted = 0
      JOIN      [CapsPay].Tc_Fringe tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                    AND tcb.is_deleted = 0
      JOIN      [Capspay].Fr_Fringe_Line frLine (Nolock) ON tcb.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                            AND frLine.is_bill_to_client = 1
                                                            AND tcb.is_deleted = 0
      JOIN      [Capspay].Fr_Fringe_Type frType (Nolock) ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                            AND frType.is_deleted = 0
      --JOIN      [CapsPay].Eo_Eor_Employee ee (Nolock) ON ps.eor_employee_id = ee.eor_employee_id
      --                                                   AND ee.is_deleted = 0
      --JOIN      [CapsPay].Eo_Eor_Employee_Master emast (Nolock) ON ee.eor_employee_master_id = emast.eor_employee_master_id
      --                                                             AND emast.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON tcb.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                        AND hgSch.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                AND hgUnCon.is_deleted = 0
      LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
      --                                                    AND uloc.is_deleted = 0
      --LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
      --                                                   AND clt.is_deleted = 0
      --LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
      --                                                     AND emt.is_deleted = 0
      --LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      --                                                          AND corp.is_deleted = 0

      WHERE     inv.invoice_id = @P_Invoice_Id
      -- ig.is_sent_to_accounting = 1 AND ig.invoice_group_id = 217864 -- 204470
      GROUP     BY
        inv.invoice_id,
--        ba.batch_id,
        inv.invoice_group_id,
        --	frType.fringe_sub_type,
        --	frType.Fr_Fringe_type_id,
        uloc.description,
        frType.lia_gl_acct
      ORDER     BY
        uloc.description

      --PRINT 'INSERT INTO  #tmpTx (Fringes Payroll Taxes)';
      --
      --  Fringes: Payroll Taxes
      -- 
      INSERT INTO #tmptx
                  (invoice_id,
                   batch_id,
                   category,
                   category_order,
                   pay_card_id,
                   timecard_header_id,
                   item_type,
                   item_code,
                   item_description,
                   union_name,
                   contract_type,
                   contract_name,
                   schedule_code,
                   state,
                   sort_order,
                   billed_on,
                   calc_rate,
                   rate_type,
                   item_amount,
                   pay_type_id,
                   deduction_type_id,
                   fringe_type_id,
                   fr_fringe_line_id,
                   fee_type_id,
                   wc_code_id,
                   tax_type_id,
                   tax_state,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 4 AS category,
                 0 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 -- CASE WHEN (ISNULL(feeType.fee_type,'')) = '' THEN 'Employer Fringes' ELSE 'Handling Fees' END AS item_type,
                 'Handling Fees' AS item_type,
                 -- LEFT(COALESCE(feeType.fee_type,taxType.tax_type), 50) AS item_code,
                 LEFT(taxType.tax_type, 50) AS item_code,
                 -- LEFT(COALESCE(feeType.description,taxType.description), 50) AS item_description,
                 LEFT(taxType.description, 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 billing.work_state AS state,
                 '01' AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 -- ((ISNULL(billing.amount,0)/ISNULL(billing.billed_on,0))*100) 
                 NULL AS calc_rate,
                 '' AS rate_type,
                 ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 999999999 Pay_Type_Id,
                 999999999 AS Deduction_Type_Id,
                 999999999 AS Fringe_Type_Id,
                 999999999 AS Fr_Fringe_Line_Id,
                 0 AS Fee_Type_Id,
                 999999999 AS WC_Code_Id,
                 taxType.tax_type_id AS Tax_Type_Id,
                 billing.work_state AS tax_state,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 taxType.lia_gl_acct AS lia_gl_acct,
                 taxType.rev_gl_acct AS rev_gl_acct,
                 taxType.exp_gl_acct AS exp_gl_acct
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      --LEFT JOIN Capspay.cf_fee_type feeType
      --    ON billing.Fee_Type_Id = feeType.Fee_Type_Id
      --LEFT JOIN Capspay.su_lookup lu
      --    ON lu.lookup_name = 'RATE_TYPE'
      --        AND lu.value = feeType.ratetype 
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        --     COALESCE(feeType.description,taxType.description),
        taxType.description,
        billing.work_state,
        --    billing.Fee_Type_Id,
        taxType.tax_type_id,
        batch.invoice_id,
        batch.batch_id,
        -- payCard.Pay_Card_Id,
        -- feeType.fee_type,
        taxType.tax_type,
        --	lu.description,
        --	feeType.ratetype,
        taxType.lia_gl_acct,
        taxType.rev_gl_acct,
        taxType.exp_gl_acct
      -- ORDER BY NULL
      ;

      --PRINT 'INSERT INTO  #tmpTx (Fringes W/C)';
      --
      --  Fringes: W/C
      --
      /* old code: do not use
      SELECT COALESCE(cl.WC_Group_Id, inv_grp.WC_Group_Id) AS WC_Group_Id,
          ws.WC_Code_Id,
          ws.state,
          MAX(ws.effective_date) AS effective_date
      INTO #wc_State_effective    
      FROM pr_invoice_group inv_grp
          INNER JOIN cl_client cl
              ON inv_grp.Client_Id = cl.Client_Id
                  AND cl.Is_Deleted = 0
          INNER JOIN pr_invoice inv
              ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                  AND inv.Is_Deleted = 0
          INNER JOIN cf_wc_state ws
              ON COALESCE(cl.WC_Group_Id, inv_grp.WC_Group_Id) = ws.WC_Group_Id
              AND ws.Is_Employee_Workers_Comp = 0
      WHERE inv.Invoice_Id = @P_Invoice_Id
          AND inv_grp.Is_Deleted = 0
          AND ws.effective_date <= inv_grp.pay_date
          AND ws.Is_Deleted = 0
          
      GROUP BY COALESCE(cl.WC_Group_Id, inv_grp.WC_Group_Id),
          ws.WC_Code_Id,
          ws.state;
      --PRINT 'INSERT INTO  #wc_State_effective';
      -- SELECT * FROM #wc_State_effective ORDER BY state, WC_Code_Id;
      
      INSERT #tmpTx (
          Invoice_Id,
          Batch_Id,
          category,
          category_order,
          Pay_Card_Id ,
          Timecard_Header_Id ,
          item_type ,
          item_code ,
          item_description ,
          union_name ,
          contract_type ,
          contract_name ,
          schedule_code ,
          state ,
          sort_order ,
          billed_on ,
          calc_rate ,
          rate_type ,
          item_amount,
          Pay_Type_Id,
          Deduction_Type_Id,
          Fringe_Type_Id,
          Fr_Fringe_Line_Id,
          Fee_Type_Id,
          WC_Code_Id,
          Tax_Type_Id,
          tax_state,
          rev_mask,
          exp_mask,
          rev_mask_corp,
          exp_mask_corp,
          gl_acct_deduction,
          lia_gl_acct,
          rev_gl_acct,
          exp_gl_acct)
      SELECT batch.Invoice_Id,
          batch.Batch_Id,
          -- CASE WHEN (ISNULL(feeType.fee_type,'') = '') THEN '3' ELSE '4' END AS category,
      	'3' as category,
          -- CASE WHEN (ISNULL(feeType.fee_type,'') = '') THEN 2 ELSE 0 END AS category_order,
      	2  AS category_order,
          MAX(tch.Timecard_Header_Id) as Pay_Card_Id, 
          MAX(tch.Timecard_Header_Id) AS Timecard_Header_id, 
          --CASE WHEN (ISNULL(feeType.fee_type,'') = '') THEN 'Employer Fringes' ELSE 'Handling Fees' END AS item_type,
      	'Employer Fringes' AS item_type,
          -- LEFT(COALESCE(feeType.fee_type,wcType.wc_code, billing.description), 50) AS item_code,
      	LEFT(wcType.wc_code, 50) AS item_code,
          -- LEFT(COALESCE('Workers Compensation', feeType.description,wcType.description, billing.description), 50) AS item_description,
      	LEFT('Workers Compensation', 50) AS item_description,
          NULL AS union_name,
          NULL AS contract_type ,
          NULL AS contract_name ,
          NULL AS schedule_code ,
          LEFT(billing.work_state, 3) AS state,
          -- CASE WHEN (ISNULL(feeType.fee_type,'') = '') THEN billing.work_state ELSE '01' END AS sort_order,
      	billing.work_state AS sort_order,
          SUM(ISNULL(billing.Amount_billed_on,0)) AS billed_on,
      -- ((ISNULL(billing.amount,0)/ISNULL(billing.billed_on,0)) *100) 
          
          -- CASE WHEN (ISNULL(feeType.fee_type,'') = '') THEN  NULL ELSE MAX(feeType.rate) END AS calc_rate,
      	NULL AS calc_rate,
          -- ISNULL(lu.description,feeType.ratetype) AS rate_type,
          
          -- ISNULL(feeType.ratetype, SPACE(10)) AS rate_type,
      	SPACE(10) AS rate_type,
          SUM(ISNULL(billing.amount,0)) AS item_amount,
          999999999 AS Pay_Type_Id,
          999999999 AS Deduction_Type_Id,
          999999999 AS Fringe_Type_Id,
          999999999 AS Fr_Fringe_Line_Id,
          999999999 AS Fee_Type_Id,
          billing.WC_Code_Id,
          999999999 AS Tax_Type_Id,
          LEFT(billing.work_state, 2) AS tax_state,
      	  '0000-00-00' AS rev_mask,
      	  '0000-00-00' AS exp_mask,
      	  '0000-00-00' AS rev_mask_corp,
      	  '0000-00-00' AS exp_mask_corp,
          '0000-00-00' AS gl_acct_deduction,
          cf_wc_group.lia_gl_acct AS lia_gl_acct,
          cf_wc_group.rev_gl_acct AS rev_gl_acct,
          cf_wc_group.exp_gl_acct AS exp_gl_acct
      FROM capspay.pa_batch batch
          --INNER JOIN pc_pay_card payCard
          --    ON batch.Batch_Id = payCard.Batch_Id
          --        AND payCard.Is_Deleted = 0
          INNER JOIN capspay.cl_project proj
              ON batch.Project_Id = proj.Project_Id
                  AND proj.Is_Deleted = 0
          INNER JOIN capspay.cl_client cli
              ON proj.Client_Id = cli.Client_Id
                  AND cli.Is_Deleted = 0
          --INNER JOIN tc_timecard_billing billing
          --    ON payCard.Timecard_Header_Id = billing.Timecard_Header_Id
          --        AND billing.Is_Deleted = 0
          --        AND billing.line_type != 'R'
          --INNER JOIN cf_wc_code wcType
          --    ON billing.WC_Code_Id = wcType.WC_Code_Id
          --        AND wcType.Is_Deleted = 0
          --INNER JOIN tc_timecard_header ON tc_timecard_header.Timecard_Header_Id = payCard.Timecard_Header_Id
          --INNER JOIN ps_pay_sheet ON tc_timecard_header.idPay_sheet = ps_pay_sheet.idPay_sheet
          --INNER JOIN pr_invoice_group ON ps_pay_sheet.Invoice_group_Id = pr_invoice_group.Invoice_group_Id
            INNER JOIN capspay.Pr_Invoice ON Batch.invoice_id = Pr_Invoice.invoice_id
                                     AND Pr_Invoice.is_deleted = 0
            INNER JOIN capspay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                           AND Pr_Invoice_Group.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
                                             AND tch.is_deleted = 0
            INNER JOIN capspay.Ps_Pay_Sheet ON tch.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                       AND Ps_Pay_Sheet.is_deleted = 0
            INNER JOIN capspay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
            INNER JOIN  capspay.TC_Timecard_Billing_Workers_Comp billing ON tch.timecard_header_id = billing.timecard_header_id
                                                               AND billing.is_deleted = 0
          INNER JOIN capspay.cf_wc_code wcType
              ON billing.WC_Code_Id = wcType.WC_Code_Id
                  AND wcType.Is_Deleted = 0
          LEFT JOIN #wc_State_effective 
              ON COALESCE(cli.WC_Group_Id, pr_invoice_group.WC_Group_Id) = #wc_State_effective.WC_Group_Id
                  AND billing.WC_Code_Id = #wc_State_effective.WC_Code_Id
                  AND billing.work_state = #wc_State_effective.state
          LEFT JOIN capspay.cf_wc_state wcState
              ON #wc_State_effective.WC_Group_Id = wcState.WC_Group_Id
                  AND #wc_State_effective.WC_Code_Id = wcState.WC_Code_Id
                  AND #wc_State_effective.state = wcState.state
                  AND #wc_State_effective.effective_date = wcState.effective_date
                  AND wcState.Is_Deleted = 0
                  AND wcState.Is_Employee_Workers_Comp = 0
         -- LEFT JOIN capspay.cf_fee_type feeType
         --     ON billing.Fee_Type_Id = feeType.Fee_Type_Id
      			--AND feeType.Is_Deleted = 0
          LEFT JOIN capspay.cf_wc_group ON cf_wc_group.WC_Group_Id = COALESCE(pr_invoice_group.WC_Group_Id, cli.WC_Group_Id)
      WHERE batch.Invoice_Id = @P_Invoice_Id
          AND batch.Is_Deleted = 0
          AND billing.Is_Deleted = 0
          AND cf_wc_group.Is_Deleted = 0
      GROUP BY batch.Invoice_Id,
          billing.work_state,
          wcType.description,
          billing.work_state,
          -- actual_rate,
          -- feeType.ratetype,
      	batch.Batch_Id,
      --	feeType.fee_type,
      --	feeType.fee_type,
      	wcType.wc_code, billing.description,
      --	 feeType.description,
      	 wcType.description,
      	  billing.WC_Code_Id,
      	      cf_wc_group.lia_gl_acct,
          cf_wc_group.rev_gl_acct,
          cf_wc_group.exp_gl_acct
      -- ORDER BY NULL
      ;
      */
      INSERT INTO #tmptx
                  ([invoice_id],-- [int] NULL,
                   [batch_id],
                   [category],-- [char](50) NULL,
                   [category_order],-- [int] NULL,
                   [item_type],-- [char](50) NULL,
                   [item_description],-- [varchar](max) NULL,
                   [sort_order],-- [char](10) NULL,
                   [item_amount],-- [money] NULL,
                   [pay_type_id],-- [int] NULL,
                   [deduction_type_id],-- [int] NULL,
                   [fringe_type_id],-- [int] NULL,
                   [fr_fringe_line_id],-- [int] NULL,
                   [fee_type_id],-- [int] NULL,
                   [wc_code_id],-- [int] NULL,
                   [tax_type_id],-- [int] NULL,
                   [state],-- [char](2) NULL,
                   [rev_mask],-- [char](50) NULL,
                   [exp_mask],-- [char](50) NULL,
                   [rev_mask_corp],-- [char](50) NULL,
                   [exp_mask_corp],-- [char](50) NULL,
                   [gl_acct_deduction],-- [char](50) NULL,
                   [lia_gl_acct],-- [char](50) NULL,
                   [rev_gl_acct],-- [char](50) NULL,
                   [exp_gl_acct],-- [char](50) NULL,
                   [invoice_group_id],-- [int] NULL,
                   [acct_id],-- [char](30) NULL,
                   [distribution] -- [decimal](18, 6) NULL
      )
      SELECT    inv.invoice_id,
                0 as batch_id,
                '5' AS category,
                2 AS category_order,
                'Employer Fringes' AS item_type,
                LEFT(concat('Workers Compensation - ', LEFT(isnull(tcb.work_state, ''), 3)), 50) AS item_description,
                tcb.work_state AS sort_order,
                ROUND(SUM(isnull(tcb.amount, 0)), 2) AS item_amount,
                999999999 AS Pay_Type_Id,
                999999999 AS Deduction_Type_Id,
                999999999 AS Fringe_Type_Id,
                999999999 AS Fr_Fringe_Line_Id,
                999999999 AS Fee_Type_Id,
                tcb.wc_code_id,
                999999999 AS Tax_Type_Id,
                LEFT(tcb.work_state, 3) AS state,
                '0000-00-00' AS rev_mask,
                '0000-00-00' AS exp_mask,
                '0000-00-00' AS rev_mask_corp,
                '0000-00-00' AS exp_mask_corp,
                '0000-00-00' AS gl_acct_deduction,
                '4310-00-00' AS lia_gl_acct,
                '4310-00-00' AS rev_gl_acct,
                '4310-00-00' AS exp_gl_acct,
                ig.invoice_group_id,
                NULL AS acct_id,
                NULL AS distribution
      FROM      [CapsPay].Pr_Invoice_Group ig (Nolock)
      JOIN      [CapsPay].Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
                                                     AND inv.is_deleted = 0
      JOIN      [CapsPay].Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
      --JOIN      [CapsPay].Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
      --                                                AND proj.is_deleted = 0
      -- JOIN      [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
      --                                              AND cli.is_deleted = 0
      JOIN      [CapsPay].Ps_Pay_Sheet ps (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                      AND ps.is_deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Header tch (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND tch.is_deleted = 0
															AND ba.batch_id = tch.batch_id 
															AND ba.Is_Deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Billing_Workers_Comp tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                                           AND tcb.is_deleted = 0
-- select * from [CapsPay].Cf_Wc_Group
--      LEFT JOIN [CapsPay].Cf_Wc_State (Nolock) ON Cf_Wc_State.wc_state_id = tcb.wc_state_id
--                                                  AND Cf_Wc_State.wc_code_id = tcb.wc_code_id
--                                                  AND Cf_Wc_State.is_deleted = 0
--      LEFT JOIN [CapsPay].Cf_Wc_Group (Nolock) ON Cf_Wc_Group.wc_group_id = COALESCE(proj.wc_group_id, cli.wc_group_id, ig.wc_group_id, Cf_Wc_State.wc_group_id)
--      LEFT JOIN [CapsPay].Cf_Wc_Group (Nolock) ON Cf_Wc_Group.wc_group_id = cli.wc_group_id
--                                                  AND Cf_Wc_Group.is_deleted = 0
      --JOIN      [CapsPay].Eo_Eor_Employee ee (Nolock) ON ps.eor_employee_id = ee.eor_employee_id
      --                                                   AND ee.is_deleted = 0
      --JOIN      [CapsPay].Eo_Eor_Employee_Master emast (Nolock) ON ee.eor_employee_master_id = emast.eor_employee_master_id
      --                                                             AND emast.is_deleted = 0
      --LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON tcb.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      --LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
      --                                                  AND hgSch.is_deleted = 0
      --LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
      --                                                          AND hgUnCon.is_deleted = 0
      --LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
      --                                                    AND uloc.is_deleted = 0
      --LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
      --                                                   AND clt.is_deleted = 0
      --LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
      --                                                     AND emt.is_deleted = 0
      --LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      --                                                          AND corp.is_deleted = 0
      WHERE     inv.invoice_id = @P_Invoice_Id
      -- ig.is_sent_to_accounting = 1 AND ig.invoice_group_id = 217864  -- 204470
      GROUP     BY
        ig.invoice_group_id,
--        ba.batch_id,
        inv.invoice_id,
        tcb.work_state,
        tcb.wc_code_id
--        Cf_Wc_Group.lia_gl_acct,
--        Cf_Wc_Group.rev_gl_acct,
--        Cf_Wc_Group.exp_gl_acct,
--        COALESCE(proj.wc_group_id, cli.wc_group_id, ig.wc_group_id, Cf_Wc_State.wc_group_id)

      --PRINT 'INSERT INTO  #tmpTx (handling fees)';
      --  Fees: Handling
      --
      INSERT INTO  #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              pay_card_id,
              timecard_header_id,
              item_type,
              item_code,
              item_description,
              union_name,
              contract_type,
              contract_name,
              schedule_code,
              state,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              pay_type_id,
              deduction_type_id,
              fringe_type_id,
              fr_fringe_line_id,
              fee_type_id,
              wc_code_id,
              tax_type_id,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '6' AS category,
                 1 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'Handling Fees' AS item_type,
                 LEFT(MAX(feeType.fee_type), 50) AS item_code,
                 LEFT(COALESCE(billing.description, feeType.description), 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 LEFT(billing.work_state, 2) AS state,
                 LEFT(MAX(feeType.fee_type), 10) AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 MAX(feeType.rate) AS calc_rate,
                 LEFT(COALESCE(lu.description, feeType.rate_type), 10) AS rate_type,
                 ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 999999999 AS Pay_Type_Id,
                 999999999 AS Deduction_Type_Id,
                 999999999 AS Fringe_Type_Id,
                 999999999 AS Fr_Fringe_Line_Id,
                 billing.fee_type_id AS Fee_Type_Id,
                 999999999 AS WC_Code_Id,
                 999999999 AS Tax_Type_Id,
                 LEFT(billing.work_state, 2) AS tax_state,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 gl.gl_acct AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct
      FROM       Capspay.Pa_Batch batch
      --INNER JOIN pc_pay_card payCard
      --    ON batch.Batch_Id = payCard.Batch_Id
      --        AND payCard.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee billing ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Gl_Acct gl ON feeType.glacct_id = gl.glacct_id
                                          AND gl.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = COALESCE(feeType.rate_type, billing.calc_by)
      WHERE      batch.invoice_id = @P_Invoice_Id
                 AND billing.line_type IN ('F', 'R')
                 AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        COALESCE(billing.description, feeType.description),
        billing.work_state,
        billing.fee_type_id,
        gl.gl_acct,
        billing.fr_fringe_line_id,
        batch.invoice_id,
        batch.batch_id,
        --	payCard.Pay_Card_Id,
        lu.description,
        feeType.rate_type
      -- ORDER BY NULL
      ;

      --PRINT 'INSERT INTO  #tmpTx (batch fees)';
      --
      --  Fees: Batch
      --
      /*
      2015-06-03 reenable later
      */
      INSERT #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              pay_card_id,
              timecard_header_id,
              item_type,
              item_code,
              item_description,
              union_name,
              contract_type,
              contract_name,
              schedule_code,
              state,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              pay_type_id,
              deduction_type_id,
              fringe_type_id,
              fr_fringe_line_id,
              fee_type_id,
              wc_code_id,
              tax_type_id,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '7' AS category,
                 2 AS category_order,
                 0 AS Pay_Card_Id,
                 0 AS Timecard_Header_Id,
                 'Handling Fees' AS item_type,
                 LEFT(feeType.fee_type, 50) AS item_code,
                 LEFT(COALESCE(billing.description, feeType.description), 50) AS item_description,
                 SPACE(20) AS union_name,
                 SPACE(20) AS contract_type,
                 SPACE(20) AS contract_name,
                 SPACE(20) AS schedule_code,
                 SPACE(1) AS state,
                 LEFT(feeType.fee_type, 10) AS sort_order,
                 0 AS billed_on,
                 -- feeType.rate AS calc_rate,
                 COALESCE(CASE
                            WHEN (clientfee.rate != 0) THEN
                              clientfee.rate
                            ELSE
                              NULL
                          END, feeType.rate) AS actual_rate,
                 LEFT(COALESCE(feeType.rate_type, billing.calc_by), 10) AS rate_type,
                 ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 999999999 AS Pay_Type_Id,
                 999999999 AS Deduction_Type_Id,
                 999999999 AS Fringe_Type_Id,
                 999999999 AS Fr_Fringe_Line_Id,
                 MAX(billing.fee_type_id) AS Fee_Type_Id,
                 999999999 AS WC_Code_Id,
                 999999999 AS Tax_Type_Id,
                 SPACE(2) AS tax_state,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 LEFT(gl.Gl_Acct, 20) AS lia_gl_acct,
                 LEFT(gl.Gl_Acct, 20) AS rev_gl_acct,
                 LEFT(gl.Gl_Acct, 20) AS exp_gl_acct
      FROM       Capspay.Pa_Batch batch
      INNER JOIN Capspay.Pa_Batch_Billing billing ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
 	  INNER JOIN [CapsPay].[Pr_Gl_Acct] gl on feetype.Glacct_Id = gl.Glacct_Id
				and gl.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = batch.Invoice_Id
	  AND inv.Is_Deleted=0
	  INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
	  AND ig.Is_Deleted=0
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON proj.client_id = clientfee.client_id
                                                    AND billing.fee_type_id = clientfee.fee_type_id
                                                    AND clientfee.is_deleted = 0
												 	AND clientfee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=clientfee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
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
        COALESCE(billing.description, feeType.description),
        COALESCE(CASE
                   WHEN (clientfee.rate != 0) THEN
                     clientfee.rate
                   ELSE
                     NULL
                 END, feeType.rate),
        COALESCE(feeType.rate_type, billing.calc_by),
        batch.batch_id,
        feeType.fee_type,
        gl.Gl_Acct
      -- ORDER BY NULL
      ;

      --PRINT 'INSERT INTO  #tmpTx (batch handling fees)';
  /*
  */
  /*
  if exists(select * from information_schema.tables where table_name = 'zzz_tmp_batch_fees' AND table_schema='dbo' AND table_type = 'BASE TABLE')
  	DROP TABLE zzz_tmp_batch_fees;
  
  SELECT batch.Invoice_Id,
      batch.Batch_Id,
     '4' AS category,
      2 AS category_order,
      0 AS Pay_Card_Id, 
      0 AS Timecard_Header_Id, 
      'Handling Fees' AS item_type,
      LEFT(feeType.fee_type, 50) AS item_code,
      LEFT(COALESCE(billing.description, feeType.description), 50) AS item_description,
      space(20) AS union_name,
      space(20) AS contract_type ,
      space(20) AS contract_name ,
      space(20) AS schedule_code ,
      SPACE(1) AS state,
      left(feeType.fee_type, 10) AS sort_order,
      0 AS billed_on,
  -- feeType.rate AS calc_rate,
      COALESCE(CASE WHEN (clientfee.rate != 0) THEN clientfee.rate ELSE NULL END,feeType.rate) AS actual_rate,
      COALESCE(feeType.ratetype, billing.calc_by) AS rate_type,
      SUM(ISNULL(billing.amount,0)) AS item_amount,
      999999999 AS Pay_Type_Id,
      999999999 AS Deduction_Type_Id,
      999999999 AS Fringe_Type_Id,
      999999999 AS Fr_Fringe_Line_Id,
      MAX(billing.Fee_Type_Id) AS Fee_Type_Id,
      999999999 AS WC_Code_Id,
      999999999 AS Tax_Type_Id,
      SPACE(2) AS tax_state,
  	  '0000-00-00' AS rev_mask,
  	  '0000-00-00' AS exp_mask,
  	  '0000-00-00' AS rev_mask_corp,
  	  '0000-00-00' AS exp_mask_corp,
      '0000-00-00' AS gl_acct_deduction,
      '0000-00-00' AS lia_gl_acct,
      left(feeType.acct_id, 20) AS rev_gl_acct,
      '0000-00-00' AS exp_gl_acct
  INTO zzz_tmp_batch_fees
  FROM pa_batch batch
      INNER JOIN pa_batch_billing billing
          ON batch.Batch_Id = billing.Batch_Id
              AND billing.Is_Deleted = 0
      LEFT JOIN cf_fee_type feeType
          ON billing.Fee_Type_Id = feeType.Fee_Type_Id
              AND feeType.Is_Deleted = 0
      INNER JOIN cl_project proj
          ON batch.idProject = proj.idProject
              AND proj.Is_Deleted = 0
      LEFT JOIN cl_client_fee clientfee
          ON proj.Client_Id = clientfee.Client_Id
              AND billing.Fee_Type_Id = clientfee.Fee_Type_Id
              AND clientfee.Is_Deleted = 0
  WHERE batch.Invoice_Id = @P_Invoice_Id
      AND batch.Is_Deleted = 0
  GROUP BY batch.Invoice_Id,
      COALESCE(billing.description, feeType.description),
      COALESCE(CASE WHEN (clientfee.rate != 0) THEN clientfee.rate ELSE NULL END,feeType.rate),
     COALESCE(feeType.ratetype, billing.calc_by),
  	batch.Batch_Id,
  	feeType.fee_type,
  	feeType.acct_id
  
  PRINT 'INSERT INTO  #tmpTx (batch handling fees)';
  */
      -- 2013-04-23 original removed and replace
      -- FROM pa_batch batch
      --     INNER JOIN pc_pay_card payCard
      --         ON batch.Batch_Id = payCard.Batch_Id
      --             AND payCard.Is_Deleted = 0
      --     INNER JOIN pa_batch_billing billing
      --         ON payCard.Batch_Id = billing.Batch_Id
      --             AND billing.Is_Deleted = 0
      --     LEFT JOIN cf_fee_type feeType
      --         ON billing.Fee_Type_Id = feeType.Fee_Type_Id
      --             AND feeType.Is_Deleted = 0
      --     LEFT JOIN su_lookup lu
      --         ON lu.lookup_name = 'RATE_TYPE'
      --             AND lu.value = COALESCE(feeType.ratetype, billing.calc_by) 
      -- WHERE batch.Invoice_Id = @P_Invoice_Id
      --     AND batch.Is_Deleted = 0
      -- GROUP BY payCard.Timecard_Header_Id,
      --     item_description,
      --     feeType.acct_id
      -- ORDER BY NULL;
      --  for handling fees with a rate, set the description
      -- 2013-04-22
      -- UPDATE tmpTx
      -- SET item_description = CONCAT(item_description, ' @ ', CAST(CONVERT(calc_rate, decimal(10,4)) AS char), ' ', IF(rate_type = 'Percent','%',rate_type))
      -- WHERE item_type = 'Handling Fees'
      -- AND NOT(calc_rate IS NULL);
      UPDATE #tmptx
      SET    fr_fringe_line_id = 999999999
      WHERE  fr_fringe_line_id IS NULL;

      --PRINT 'UPDATE #tmpTx (Fr_Fringe_Line_Id)';
      -- SELECT * FROM tmpTx ORDER BY Fr_Fringe_Line_Id, item_description;
      UPDATE #tmptx
      SET    #tmptx.rev_gl_acct = 'NO COLUMN',
             #tmptx.lia_gl_acct = Fr_Fringe_Type.lia_gl_acct,
             #tmptx.fringe_type_id = Fr_Fringe_Type.fr_fringe_type_id
      FROM   #tmptx
             JOIN Fr_Fringe_Line ON #tmptx.fr_fringe_line_id = Fr_Fringe_Line.fr_fringe_line_id
             JOIN Fr_Fringe_Type ON Fr_Fringe_Line.fr_fringe_type_id = Fr_Fringe_Type.fr_fringe_type_id
      WHERE  #tmptx.fr_fringe_line_id NOT IN (0, 999999999);

      UPDATE #tmptx
      SET    #tmptx.invoice_group_id = Pr_Invoice.invoice_group_id
      FROM   #tmptx
             JOIN Pr_Invoice ON #tmptx.invoice_id = Pr_Invoice.invoice_id

      -- PRINT 'UPDATE #tmpTx (Invoice_group_Id)';
      --  ------------------------------
      --  final resulset	
      --  ------------------------------
      SELECT invoice_id,
             category,
             category_order,
             item_type,
             CASE
               WHEN category = 2 THEN
                 item_description
               ELSE
                 CASE
                   WHEN isnull(state, '') = '' THEN
                     item_description
                   ELSE
                     concat(item_description, ' - ', isnull(state, ''))
                 END
             END AS item_description,
             sort_order,
             ROUND(SUM(item_amount), 2) AS item_amount,
             #tmptx.pay_type_id,
             #tmptx.deduction_type_id,
             #tmptx.fringe_type_id,
             #tmptx.fr_fringe_line_id,
             #tmptx.fee_type_id,
             #tmptx.wc_code_id,
             tax_type_id,
             tax_state,
             rev_mask,
             exp_mask,
             rev_mask_corp,
             exp_mask_corp,
             gl_acct_deduction,
             lia_gl_acct,
             rev_gl_acct,
             exp_gl_acct,
             invoice_group_id
      INTO   #tmptxout
      FROM   #tmptx
      WHERE  item_amount != 0
      GROUP  BY
        invoice_id,
        category,
        category_order,
        CASE
          WHEN category = 2 THEN
            item_description
          ELSE
            CASE
              WHEN isnull(state, '') = '' THEN
                item_description
              ELSE
                concat(item_description, ' - ', isnull(state, ''))
            END
        END,
        pay_type_id,
        deduction_type_id,
        #tmptx.fringe_type_id,
        #tmptx.fr_fringe_line_id,
        #tmptx.fee_type_id,
        #tmptx.wc_code_id,
        tax_type_id,
        tax_state,
        rev_mask,
        exp_mask,
        rev_mask_corp,
        exp_mask_corp,
        gl_acct_deduction,
        lia_gl_acct,
        rev_gl_acct,
        exp_gl_acct,
        invoice_group_id,
        category,
        category_order,
        item_type,
        sort_order,
        union_name,
        state,
        item_description
      ORDER  BY
        invoice_id,
        category,
        category_order,
        sort_order,
        CASE
          WHEN category = 2 THEN
            union_name
          ELSE
            CASE
              WHEN isnull(state, '') = '' THEN
                item_description
              ELSE
                concat(item_description, ' - ', isnull(state, ''))
            END
        END;

      --PRINT 'generate semi-final results';
      -- SELECT * FROM #tmpTx;
      SELECT          #tmptxout.*,
                      Cf_Fee_Gl.glacct_id,
                      Cf_Fee_Gl.distribution
      FROM            #tmptxout
      LEFT OUTER JOIN Cf_Fee_Gl ON #tmptxout.fee_type_id = Cf_Fee_Gl.fee_type_id
                                   AND Cf_Fee_Gl.is_deleted = 0
      WHERE           item_amount != 0
      ORDER           BY
        category,
        category_order,
        item_type,
        item_description,
        sort_order;

      --PRINT 'final results';
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpTxOut') IS NOT NULL
        DROP TABLE #tmptxout;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmppengross;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2;

      IF OBJECT_ID('tempdb..#tmpTx3') IS NOT NULL
        DROP TABLE #tmptx3;

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective;
  ----------------------------------------------------------------------------------------------------
  END



