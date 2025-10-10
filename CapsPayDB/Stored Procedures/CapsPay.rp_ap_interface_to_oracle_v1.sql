SET QUOTED_IDENTIFIER ON;
Go

SET Ansi_nulls ON
Go

CREATE PROCEDURE [CapsPay].[rp_ap_interface_to_oracle_v1] (
														@P_Office_Id_From        INT,
                                                       @P_Client_Name_From      VARCHAR(100),
                                                       @P_Client_Name_To        VARCHAR(100),
                                                       @P_Proj_Name_From        VARCHAR(100),
                                                       @P_Proj_Name_To          VARCHAR(100),
                                                       @P_Invoice_Group_Id_From INT,
                                                       @P_Invoice_Group_Id_To   INT,
                                                       @P_Invoice_Number_From   BIGINT=1000980724,
                                                       @P_Invoice_Number_To     BIGINT=1000980724,
                                                       @P_Batch_Id_From         INT,
                                                       @P_Batch_Id_To           INT,
                                                       @P_Invoice_Date_From     DATE,
                                                       @P_Invoice_Date_To       DATE,
                                                       @P_Check_Date_From       DATE,
                                                       @P_Check_Date_To         DATE,
                                                       @P_Invoice_State         SMALLINT,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
                                                       @P_Order_By              VARCHAR(100),
                                                       @P_Eor_Id                TINYINT,
                                                       @P_User_Id               INT
													   )
AS
   BEGIN
      DECLARE
        @P_Work_Start_Date_From DATE,
        @P_Work_Start_Date_To   DATE;
      DECLARE @Debug INT = 1;
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	  /*

	  1001158497, 
	  select ps.pay_date, ps.pay_sheet_id, ded.ps_deduction_id
	  from 
	  capspay.ps_pay_sheet ps 
	  join 	  capspay.ps_deduction ded
	  on ps.pay_sheet_id = ded.pay_sheet_id
	  and ps.is_deleted = 0
	  and ded.is_deleted = 0
	  join capspay.eo_eor_employee_minor_trust_fund mtd
	  on ded.eor_employee_minor_trust_fund_id = mtd.eor_employee_minor_trust_fund_id
select * from capspay.aa_eor
update capspay.aa_eor set addr_line_2 = '' where eor_id=2

select * from capspay.pr_invoice where invoice_num = 1500129225
select * from capspay.pr_invoice_group where invoice_group_id = 1076762
select * from capspay.pa_batch where invoice_id = 1075486

DECLARE @RC int
DECLARE @P_Office_Id_From int
DECLARE @P_Client_Name_From varchar(100)
DECLARE @P_Client_Name_To varchar(100)
DECLARE @P_Proj_Name_From varchar(100)
DECLARE @P_Proj_Name_To varchar(100)
DECLARE @P_Invoice_Group_Id_From int
DECLARE @P_Invoice_Group_Id_To int
DECLARE @P_Invoice_Number_From bigint = 1500129225
DECLARE @P_Invoice_Number_To bigint = 1500129225
DECLARE @P_Batch_Id_From int
DECLARE @P_Batch_Id_To int
DECLARE @P_Invoice_Date_From date='2023-06-28'
DECLARE @P_Invoice_Date_To date='2023-06-28'
DECLARE @P_Check_Date_From date
DECLARE @P_Check_Date_To date
DECLARE @P_Invoice_State smallint
DECLARE @P_Order_By varchar(100)
DECLARE @P_Eor_Id tinyint
DECLARE @P_User_Id int=707

EXECUTE @RC = [CapsPay].[rp_ap_interface_to_oracle] 
   @P_Office_Id_From
  ,@P_Client_Name_From
  ,@P_Client_Name_To
  ,@P_Proj_Name_From
  ,@P_Proj_Name_To
  ,@P_Invoice_Group_Id_From
  ,@P_Invoice_Group_Id_To
  ,@P_Invoice_Number_From
  ,@P_Invoice_Number_To
  ,@P_Batch_Id_From
  ,@P_Batch_Id_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Check_Date_From
  ,@P_Check_Date_To
  ,@P_Invoice_State
  ,@P_Order_By
  ,@P_Eor_Id
  ,@P_User_Id





	  */



      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
        DROP TABLE #tmpbatch_types

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..tmpKeys3') IS NOT NULL
        DROP TABLE Tmpkeys3

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals

      IF OBJECT_ID('tempdb..#invoice_list_id') IS NOT NULL
        DROP TABLE #invoice_list_id

      IF OBJECT_ID('tempdb..#client_proj_list') IS NOT NULL
        DROP TABLE #client_proj_list

      IF OBJECT_ID('tempdb..#rp_invoice') IS NOT NULL
        DROP TABLE #rp_invoice

      IF OBJECT_ID('tempdb..#tmp_detail_mtf') IS NOT NULL
        DROP TABLE #tmp_detail_mtf

      IF OBJECT_ID('tempdb..#tmp_detail_garn') IS NOT NULL
        DROP TABLE #tmp_detail_garn

      IF OBJECT_ID('tempdb..#tmp_detail_fringes') IS NOT NULL
        DROP TABLE #tmp_detail_fringes

      IF OBJECT_ID('tempdb..#tmp_detail_ded') IS NOT NULL
        DROP TABLE #tmp_detail_ded

      IF OBJECT_ID('tempdb..#tmp_detail_tax') IS NOT NULL
        DROP TABLE #tmp_detail_tax

      IF OBJECT_ID('tempdb..#tmp_detail_casting_com') IS NOT NULL
        DROP TABLE #tmp_detail_casting_com

      CREATE TABLE #rp_invoice
        (
           [accountmate_db]                   [VARCHAR](45) NULL,
           [invoice_num]                      [CHAR](10) NULL,
           [ar_date]                          [DATETIME] NULL,
           [min_work_date]                    [DATETIME] NULL,
           [max_work_date]                    [DATETIME] NULL,
           [cc_prodco]                        [INT] NULL,
           [cc_project]                       [INT] NULL,
           [am_customer_num]                  [CHAR](15) NULL,
           [invoice_group]                    [INT] NULL,
           [batch]                            [BIGINT] NULL,
           [proj_name]                        [VARCHAR](45) NULL,
           [client_name]                      [VARCHAR](100) NULL,
           [remit_process_center_name]        [CHAR](45) NULL,
           [client_type]                      [CHAR](20) NULL,
           [type]                             [CHAR](20) NULL,
           [employee_name]                    [VARCHAR](100) NULL,
           [ssn]                              [VARCHAR](11) NULL,
           [amount]                           [DECIMAL](18, 2) NULL,
           [vendor_no]                        [VARCHAR] (15) NULL,
           [vendor_name]                      [VARCHAR] (50) NULL,
           [vendor_no2]                       [VARCHAR] (15) NULL,
           [vendor_name2]                     [VARCHAR] (50) NULL,
           [additional_info]                  [CHAR](50) NULL,
           [state]                            [CHAR](15) NULL,
           [lia_gl_acct]                      [CHAR](30) NULL,
           [exp_gl_acct]                      [CHAR](30) NULL,
           [eor_id]                           INT NULL,
           [invoice_group_id]                 BIGINT NULL,
           [pay_sheet_id]                     BIGINT NULL,
           [eor_employee_id]                  BIGINT NULL,
           [check_number]                     BIGINT NULL,
           [timecard_header_id]               BIGINT NULL,
           [timecard_deduction_id]            BIGINT NULL,
           [ps_deduction_id]                  BIGINT NULL,
           [ps_eor_tax_id]                    BIGINT NULL,
           [timecard_billing_tax_id]          BIGINT NULL,
           [timecard_billing_deduction_id]    BIGINT NULL,
           [timecard_billing_workers_comp_id] BIGINT NULL,
           [eor_employee_minor_trust_fund_id] BIGINT NULL,
           [eor_employee_garnishment_id]      BIGINT NULL,
           [eor_employee_deduction_id]        BIGINT NULL,
           [tc_fringe_id]                     BIGINT NULL,
           [invoice_id]                       BIGINT NULL,
		   [project_id]					      BIGINT NULL,
		   [idproduct_line]					  BIGINT NULL,
		   [product_line]					  [VARCHAR] (10) NULL,
		   [acct_mask]						  [VARCHAR] (30) NULL,
           [item_type]						  [VARCHAR] (50) NULL,
		   [Pay_Code]						  [VARCHAR] (50) NULL,
		   [Rebate]                           DECIMAL (16, 2) NULL,
		   [Pay_Code_Type]                    [VARCHAR](20) NULL,
        );

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  'sent to G/L

      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

      ----------------------------------------------------------------------------------------------------
      --  --------------------------
      --  Grab the keys
      --  --------------------------
      SELECT *
      INTO   #tmpkeys
      FROM   (SELECT     inv_grp.invoice_group_id,
                         inv.invoice_id
              FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
              INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                              AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON inv.invoice_id = batch.invoice_id
                                                              AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2 (Nolock) ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                               AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2 (Nolock) ON inv2.invoice_id = batch2.invoice_id
                                                               AND batch2.is_deleted = 0
              LEFT JOIN  [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                                  AND inv_grp.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj (Nolock) ON batch.project_id = proj.project_id
                                                               AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                             AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office (Nolock) ON batch.office_id = office.office_id
                                                                AND office.is_deleted = 0
              LEFT JOIN  [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                                      AND tch.is_deleted = 0
              LEFT JOIN  [CapsPay].Tc_Timecard_Gross tcg (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                     AND tcg.is_deleted = 0
              WHERE      (@P_Eor_Id IS NULL
                           OR inv_grp.eor_id = @P_Eor_Id)
                         AND -- no EOR filtering
                         (@P_Invoice_Group_Id_From IS NULL
                           OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Number_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Number_From
                                   AND inv.invoice_num <= @P_Invoice_Number_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id_From IS NULL
                               OR (office.process_center_name = @P_Office_Id_From))
                         AND (@P_Client_Name_From IS NULL
                               OR (cli.am_customer_num >= @P_Client_Name_From
                                   AND cli.am_customer_num <= @P_Client_Name_To))
                         AND (@P_Proj_Name_From IS NULL
                               OR (proj.proj_name >= @P_Proj_Name_From
                                   AND proj.proj_name <= @P_Proj_Name_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Start_Date_From IS NULL
                               OR (tcg.work_start_date >= @P_Work_Start_Date_From
                                   AND tcg.work_start_date <= @P_Work_Start_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND inv_grp.is_finalized = 1) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
              UNION --  
              SELECT     inv_grp.invoice_group_id,
                         inv.invoice_id
              FROM       [CapsPay].Pr_Invoice_Group inv_grp
              INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON inv.invoice_id = batch.invoice_id
                                                              AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2 (Nolock) ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                               AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2 (Nolock) ON inv2.invoice_id = batch2.invoice_id
                                                               AND batch2.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj (Nolock) ON batch.project_id = proj.project_id
                                                               AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                             AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office (Nolock) ON batch.office_id = office.office_id
                                                                AND office.is_deleted = 0
              WHERE      (@P_Eor_Id IS NULL
                           OR inv_grp.eor_id = @P_Eor_Id)
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Number_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Number_From
                                   AND inv.invoice_num <= @P_Invoice_Number_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id_From IS NULL
                               OR (office.process_center_name = @P_Office_Id_From))
                         AND (@P_Client_Name_From IS NULL
                               OR (cli.am_customer_num >= @P_Client_Name_From
                                   AND cli.am_customer_num <= @P_Client_Name_To))
                         AND (@P_Proj_Name_From IS NULL
                               OR (proj.proj_name >= @P_Proj_Name_From
                                   AND proj.proj_name <= @P_Proj_Name_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND inv_grp.is_finalized = 1) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
              GROUP      BY
                inv_grp.invoice_group_id,
                inv.invoice_id) AS TabAl
			  
	  --CPAY-1340: include any missing invoices that have not been sent to Oracle since 2024, excluding 0 amount ones, only if not running for any specific batch/invoice group/invoice/etc.
	  IF (@P_Invoice_Group_Id_From is null and @P_Invoice_Group_Id_To is null and @P_Invoice_Number_From is null and @P_Invoice_Number_To is null and @P_Batch_Id_From is null and @P_Batch_Id_To is null)
	  BEGIN
		  INSERT INTO #tmpkeys (Invoice_Group_Id, Invoice_Id)
		  SELECT inv_grp.invoice_group_id,
				 inv.invoice_id
		  FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
			INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) ON inv_grp.invoice_group_id = inv.invoice_group_id
														AND inv.is_deleted = 0
			INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON inv.invoice_id = batch.invoice_id
																AND batch.is_deleted = 0
			INNER JOIN [CapsPay].Cl_Project proj (Nolock) ON batch.project_id = proj.project_id
																AND proj.is_deleted = 0
			INNER JOIN [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
																AND cli.is_deleted = 0
			INNER JOIN [CapsPay].Ax_Office office (Nolock) ON batch.office_id = office.office_id
                                                                AND office.is_deleted = 0
			LEFT JOIN #tmpkeys ON #tmpkeys.invoice_id = inv.invoice_id
		  WHERE      (@P_Eor_Id IS NULL
                           OR inv_grp.eor_id = @P_Eor_Id)
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Number_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Number_From
                                   AND inv.invoice_num <= @P_Invoice_Number_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id_From IS NULL
                               OR (office.process_center_name = @P_Office_Id_From))
                         AND (@P_Client_Name_From IS NULL
                               OR (cli.am_customer_num >= @P_Client_Name_From
                                   AND cli.am_customer_num <= @P_Client_Name_To))
                         AND (@P_Proj_Name_From IS NULL
                               OR (proj.proj_name >= @P_Proj_Name_From
                                   AND proj.proj_name <= @P_Proj_Name_To))
                         --AND (@P_Invoice_Date_From IS NULL
                         --      OR (CONVERT(DATE,inv_grp.Hold_Release_On) >= @P_Invoice_Date_From
                         --          AND CONVERT(DATE,inv_grp.Hold_Release_On) <= @P_Invoice_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND inv_grp.is_finalized = 1) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
						 AND inv_grp.Is_Sent_To_Accounting = 1
						  AND inv_grp.pay_date >= '2024-12-31'
						 AND inv_grp.pay_date < CONVERT(DATE, GETDATE())
						 --AND inv_grp.Invoice_Amount <> 0
						 AND (inv_grp.Posted_to_AR IS NULL)
						 AND #tmpkeys.invoice_id is NULL -- not already included
              GROUP      BY
                inv_grp.invoice_group_id,
                inv.invoice_id

	  END

      SELECT DISTINCT
             #tmpkeys.invoice_id,
             #tmpkeys.invoice_group_id,
             ba.batch_id,
             ba.batch_type
      INTO   #tmpbatch_types
      FROM   #tmpkeys
      JOIN   Capspay.Pa_Batch ba ON ba.invoice_id = #tmpkeys.invoice_id;

      /* begin minor trust fund */
      SELECT *
      INTO   #tmp_detail_mtf
      FROM   (SELECT DISTINCT
                     ig.eor_id,
                     ig.invoice_group_id,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     d.timecard_deduction_id,
                     -1 AS ps_deduction_id,
                     d.eor_employee_minor_trust_fund_id,
                     d.amount AS amount,
					 'TRUST' AS type,
					 'GL' as item_type,
					 COALESCE('NET PAY', dt.Deduction_Type) as pay_code,
					 'MTF' AS Pay_Code_Type
              FROM   #tmpkeys k
              JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Deduction d (Nolock) ON tch.timecard_header_id = d.timecard_header_id
                                                                 AND d.is_deleted = 0
                                                                 AND d.is_not_taken = 0
                                                                 AND d.amount != 0
              JOIN   Capspay.Pr_Deduction_Type dt (Nolock) ON d.deduction_type_id = dt.deduction_type_id
                                                              AND dt.is_deleted = 0
                                                              AND dt.is_send_to_ap = 1
              JOIN   [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf (Nolock) ON d.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
                                                                                  AND mtf.is_deleted = 0
              UNION ALL
              SELECT DISTINCT
                     ig.eor_id,
                     ig.invoice_group_id,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     -1 AS timecard_deduction_id,
                     d.ps_deduction_id,
                     d.eor_employee_minor_trust_fund_id,
                     d.amount AS amount,
					 'TRUST' as type,
					 'GL' as item_type,
					 COALESCE('NET PAY', 'MTF') as pay_code,
					 'MTF' AS Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig ON k.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Ps_Deduction d (Nolock) ON tch.pay_sheet_id = d.pay_sheet_id
                                                        AND d.is_deleted = 0
                                                        AND d.amount != 0
              JOIN   [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf (Nolock) ON d.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
                                                                                  AND mtf.is_deleted = 0
                                                                                  AND d.is_not_taken = 0) detail
      ORDER  BY
        invoice_group_id,
        check_number

      INSERT INTO #rp_invoice
                  (eor_id,
                   invoice_group_id,
                   pay_sheet_id,
                   eor_employee_id,
                   check_number,
                   timecard_deduction_id,
                   ps_deduction_id,
                   eor_employee_minor_trust_fund_id,
                   amount,
                   type,
				   item_type,
				   pay_code,
				   Pay_Code_Type
				   )
      SELECT eor_id,
             invoice_group_id,
             pay_sheet_id,
             eor_employee_id,
             check_number,
             timecard_deduction_id,
             ps_deduction_id,
             eor_employee_minor_trust_fund_id,
             amount,
			 type,
			 item_type,
			 pay_code,
			 Pay_Code_Type
      FROM   #tmp_detail_mtf (Nolock);

      UPDATE #rp_invoice
      SET    #rp_invoice.accountmate_db = eor.accountmate_db,
             #rp_invoice.invoice_num = inv.invoice_num,
             #rp_invoice.ar_date = ps.pay_date,
             #rp_invoice.cc_prodco = cli.cc_prodco,
             #rp_invoice.cc_project = proj.cc_project,
             #rp_invoice.invoice_group = ig.invoice_group_id,
             #rp_invoice.am_customer_num = cli.am_customer_num,
             #rp_invoice.batch = ba.batch_id,
             #rp_invoice.proj_name = LEFT(proj.proj_name, 45),
             #rp_invoice.client_name = LEFT(cli.client_name, 100),
             #rp_invoice.remit_process_center_name = LEFT(office.[process_center_name], 45),
             #rp_invoice.client_type = ct.client_type,
             #rp_invoice.type = CASE
                                  WHEN #rp_Invoice.tc_fringe_id IS NOT NULL THEN
                                    'PEN'
                                  WHEN #rp_Invoice.eor_employee_minor_trust_fund_id IS NOT NULL THEN
                                    'TRUST'
                                  WHEN #rp_Invoice.ps_eor_tax_id IS NOT NULL THEN
                                    'TAX'
                                  WHEN #rp_Invoice.timecard_billing_tax_id IS NOT NULL THEN
                                    'TAX'
                                  WHEN #rp_Invoice.timecard_billing_workers_comp_id IS NOT NULL THEN
                                    'WC'
                                  WHEN #rp_Invoice.eor_employee_garnishment_id IS NOT NULL THEN
                                    'GARN'
                                  WHEN #rp_Invoice.timecard_deduction_id IS NOT NULL THEN
                                    'DED'
                                  WHEN #rp_Invoice.ps_deduction_id IS NOT NULL THEN
                                    'DED'
                                  WHEN eor_employee_deduction_id IS NOT NULL THEN
                                    'DED'
                                END,
             -- #rp_invoice.employee_name = concat(eem.last_name, ' ', eem.first_name),
			 #rp_invoice.employee_name = concat(
										LTRIM(RTRIM(ISNULL(eem.first_name, ''))), 
										CASE WHEN LTRIM(RTRIM(ISNULL(eem.first_name, ''))) != '' THEN ' ' ELSE '' END, 
										LTRIM(RTRIM(ISNULL(eem.Middle_Initial, ''))), 
										CASE WHEN LTRIM(RTRIM(ISNULL(eem.Middle_Initial, ''))) != '' THEN ' ' ELSE '' END, 
										LTRIM(RTRIM(ISNULL(eem.last_name, '')))
										),
             #rp_invoice.ssn = eem.ssn,
             #rp_invoice.vendor_no = LEFT(COALESCE(vend.[am_vendor_no], ''), 15),
             #rp_invoice.vendor_name = LEFT(COALESCE(vend.[vendor_name], ''), 50),
             #rp_invoice.vendor_no2 = LEFT(COALESCE(vend2.[am_vendor_no], ''), 15),
             #rp_invoice.vendor_name2 = LEFT(COALESCE(vend2.[vendor_name], ''), 50),
             #rp_invoice.additional_info = LEFT(COALESCE(mtf.[account_number], ''), 50),
             #rp_invoice.state = COALESCE(mtf.[state], ''),
             #rp_invoice.lia_gl_acct = COALESCE(gl.[gl_acct], ''),
             #rp_invoice.exp_gl_acct = COALESCE(gl.[gl_acct], ''),
			 #rp_invoice.project_id = proj.project_id
      FROM   #rp_invoice (Nolock)
             JOIN Capspay.Pr_Invoice_Group ig (Nolock) ON #rp_Invoice.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
             JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
             JOIN Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
             JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.invoice_group_id = ig.invoice_group_id
                                                      AND ps.is_deleted = 0
             JOIN Capspay.Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND tch.is_deleted = 0
             JOIN Capspay.Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
                                                      AND proj.is_deleted = 0
             JOIN Capspay.Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
             JOIN Capspay.Cl_Client_Type ct (Nolock) ON cli.client_type_id = ct.client_type_id
                                                        AND ct.is_deleted = 0
             JOIN Capspay.Hg_Contract_Type con (Nolock) ON proj.contract_type_id = con.contract_type_id
                                                           AND con.is_deleted = 0
             JOIN [CapsPay].Ax_Office office (Nolock) ON ba.office_id = office.office_id
                                                         AND office.is_deleted = 0
             JOIN Capspay.Aa_Eor eor (Nolock) ON eor.eor_id = ig.eor_id
                                                 AND eor.is_deleted = 0
             JOIN Capspay.Eo_Eor_Employee ee (Nolock) ON ee.eor_employee_id = #rp_Invoice.eor_employee_id
                                                         AND ee.is_deleted = 0
             JOIN Capspay.Eo_Eor_Employee_Master eem (Nolock) ON ee.eor_employee_master_id = eem.eor_employee_master_id
                                                                 AND eem.is_deleted = 0
             LEFT JOIN [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf (Nolock) ON #rp_Invoice.[eor_employee_minor_trust_fund_id] = mtf.[eor_employee_minor_trust_fund_id]
                                                                                    AND mtf.is_deleted = 0
             LEFT JOIN [CapsPay].[Pr_Vendor] vend (Nolock) ON vend.[pr_vendor_id] = mtf.[pr_vendor_id]
                                                              AND vend.is_deleted = 0
             LEFT JOIN [CapsPay].[Pr_Vendor] vend2 (Nolock) ON vend2.[pr_vendor_id] = mtf.[pr_vendor2_id]
                                                               AND vend2.is_deleted = 0
             LEFT JOIN Capspay.Su_Minor_Trust gl (Nolock) ON mtf.state = gl.state
      WHERE  #rp_Invoice.type = 'TRUST';

  /* end minor trust fund */
      /* begin garnishments */
      SELECT *
      INTO   #tmp_detail_garn
      FROM   (SELECT DISTINCT
                     ig.eor_id,
                     ig.invoice_group_id,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     d.timecard_deduction_id,
                     -1 AS ps_deduction_id,
                     d.[eor_employee_garnishment_id],
                     d.amount AS amount,
					 garn.FIPS_Code,
					 'GARN' as type,
					 'GL' as item_type,
					 COALESCE('NET PAY', gt.garnishment_type, dt.Deduction_Type) as pay_code,
					 'GARN' as Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header (Nolock) tch ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Deduction d (Nolock) ON tch.timecard_header_id = d.timecard_header_id
                                                                 AND d.is_deleted = 0
                                                                 AND d.is_not_taken = 0
                                                                 AND d.amount != 0
              JOIN   Capspay.Pr_Deduction_Type dt (Nolock) ON d.deduction_type_id = dt.deduction_type_id
                                                              AND dt.is_deleted = 0
                                                              AND dt.is_send_to_ap = 1
              JOIN   [CapsPay].[Eo_Eor_Employee_Garnishment] garn (Nolock) ON d.[eor_employee_garnishment_id] = garn.[eor_employee_garnishment_id]
                                                                              AND garn.is_deleted = 0
              left JOIN   [CapsPay].[Pr_Garnishment_Type] gt (Nolock) ON gt.Garnishment_Type_Id = garn.[garnishment_type_id]
                                                                              AND garn.is_deleted = 0
              UNION ALL
              SELECT DISTINCT
                     ig.eor_id,
                     ig.invoice_group_id,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     -1 AS timecard_deduction_id,
                     d.ps_deduction_id,
                     d.[eor_employee_garnishment_id],
                     d.amount AS amount,
					 garn.FIPS_Code,
					 'GARN' as type,
					 'GL' as item_type,
					 COALESCE('NET PAY', gt.Garnishment_Type) as pay_code,
					 'GARN' as Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig ON k.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Ps_Deduction d (Nolock) ON tch.pay_sheet_id = d.pay_sheet_id
                                                        AND d.is_deleted = 0
                                                        AND d.amount != 0
              JOIN   [CapsPay].[Eo_Eor_Employee_Garnishment] garn (Nolock) ON d.[eor_employee_garnishment_id] = garn.[eor_employee_garnishment_id]
                                                                              AND garn.is_deleted = 0
                                                                              AND d.is_not_taken = 0
              left JOIN   [CapsPay].[Pr_Garnishment_Type] gt (Nolock) ON gt.Garnishment_Type_Id = garn.[garnishment_type_id]
                                                                              AND garn.is_deleted = 0
                                                                              
              UNION ALL
              SELECT DISTINCT
                     ig.eor_id,
                     ig.invoice_group_id,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     -1 AS timecard_deduction_id,
                     d.[eor_employee_garnishment_credit_id] AS ps_deduction_id,
                     d.[eor_employee_garnishment_id],
                     -d.amount AS amount,
					 garn.FIPS_Code,
					 'GARN' as type,
					 'GL' as item_type,
					 COALESCE('NET PAY', gt.Garnishment_Type) as pay_code,
					 'GARN' as Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.[Eo_Eor_Employee_Garnishment_Credit] d (Nolock) ON tch.pay_sheet_id = d.pay_sheet_id
                                                                                AND d.is_deleted = 0
                                                                                AND d.amount != 0
              JOIN   [CapsPay].[Eo_Eor_Employee_Garnishment] garn (Nolock) ON d.[eor_employee_garnishment_id] = garn.[eor_employee_garnishment_id]
                                                                              AND garn.is_deleted = 0
              left JOIN   [CapsPay].[Pr_Garnishment_Type] gt (Nolock) ON gt.Garnishment_Type_Id = garn.[garnishment_type_id]
                                                                              AND garn.is_deleted = 0
																			  
			   ) detail
      ORDER  BY
        invoice_group_id,
        check_number

      INSERT INTO #rp_invoice
                  (eor_id,
                   invoice_group_id,
                   pay_sheet_id,
                   eor_employee_id,
                   check_number,
                   timecard_deduction_id,
                   ps_deduction_id,
                   [eor_employee_garnishment_id],
                   amount,
                   type,
				   vendor_name2,
				   item_type,
				   pay_code,
				   Pay_Code_Type)
      SELECT eor_id,
             invoice_group_id,
             pay_sheet_id,
             eor_employee_id,
             check_number,
             timecard_deduction_id,
             ps_deduction_id,
             [eor_employee_garnishment_id],
             amount,
             type,
			 FIPS_Code,
			 item_type,
			 pay_code,
			 Pay_Code_Type
      FROM   #tmp_detail_garn (Nolock);

      UPDATE #rp_invoice
      SET    #rp_invoice.accountmate_db = eor.accountmate_db,
             #rp_invoice.invoice_num = inv.invoice_num,
             #rp_invoice.ar_date = ps.pay_date,
             #rp_invoice.cc_prodco = cli.cc_prodco,
             #rp_invoice.cc_project = proj.cc_project,
             #rp_invoice.invoice_group = ig.invoice_group_id,
             #rp_invoice.am_customer_num = cli.am_customer_num,
             #rp_invoice.batch = ba.batch_id,
             #rp_invoice.proj_name = LEFT(proj.proj_name, 45),
             #rp_invoice.client_name = LEFT(cli.client_name, 100),
             #rp_invoice.remit_process_center_name = LEFT(office.[process_center_name], 45),
             #rp_invoice.client_type = ct.client_type,
             #rp_invoice.type = CASE
                                  WHEN #rp_Invoice.tc_fringe_id IS NOT NULL THEN
                                    'PEN'
                                  WHEN #rp_Invoice.eor_employee_minor_trust_fund_id IS NOT NULL THEN
                                    'TRUST'
                                  WHEN #rp_Invoice.ps_eor_tax_id IS NOT NULL THEN
                                    'TAX'
                                  WHEN #rp_Invoice.timecard_billing_tax_id IS NOT NULL THEN
                                    'TAX'
                                  WHEN #rp_Invoice.timecard_billing_workers_comp_id IS NOT NULL THEN
                                    'WC'
                                  WHEN #rp_Invoice.eor_employee_garnishment_id IS NOT NULL THEN
                                    'GARN'
                                  WHEN #rp_Invoice.timecard_deduction_id IS NOT NULL THEN
                                    'DED'
                                  WHEN #rp_Invoice.ps_deduction_id IS NOT NULL THEN
                                    'DED'
                                  WHEN eor_employee_deduction_id IS NOT NULL THEN
                                    'DED'
                                END,
             #rp_invoice.employee_name = concat(eem.last_name, ' ', eem.first_name),
             #rp_invoice.ssn = eem.ssn,
             #rp_invoice.vendor_no = LEFT(COALESCE(vend.[am_vendor_no], ''), 15),
             #rp_invoice.vendor_name = LEFT(COALESCE(vend.[vendor_name], ''), 50),
             #rp_invoice.vendor_no2 = LEFT(COALESCE(gt.garnishment_type, ''), 15),
             #rp_invoice.vendor_name2 = LEFT(COALESCE(ISNULL(#rp_invoice.vendor_name2, ''), ''), 50),
             #rp_invoice.additional_info = LEFT(COALESCE(garn.[case_identifier], garn.[identifier], garn.[account_number], garn.[employee_ganishment_description], garn.[doc_id],
                                                garn.[order_identifier],
                                                '')
                                           , 50),
             #rp_invoice.state = COALESCE(garn.[state], ''),
             #rp_invoice.lia_gl_acct = COALESCE(gt.[gl_acct], ''),
             #rp_invoice.exp_gl_acct = COALESCE('', ''),
			 #rp_invoice.project_id = proj.project_id
      FROM   #rp_invoice (Nolock)
             JOIN Capspay.Pr_Invoice_Group ig (Nolock) ON #rp_Invoice.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
             JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
             JOIN Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
             JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.invoice_group_id = ig.invoice_group_id
                                                      AND ps.is_deleted = 0
             JOIN Capspay.Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND tch.is_deleted = 0
             JOIN Capspay.Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
                                                      AND proj.is_deleted = 0
             JOIN Capspay.Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
             JOIN Capspay.Cl_Client_Type ct (Nolock) ON cli.client_type_id = ct.client_type_id
                                                        AND ct.is_deleted = 0
             JOIN Capspay.Hg_Contract_Type con (Nolock) ON proj.contract_type_id = con.contract_type_id
                                                           AND con.is_deleted = 0
             JOIN [CapsPay].Ax_Office office (Nolock) ON ba.office_id = office.office_id
                                                         AND office.is_deleted = 0
             JOIN Capspay.Aa_Eor eor (Nolock) ON eor.eor_id = ig.eor_id
                                                 AND eor.is_deleted = 0
             JOIN Capspay.Eo_Eor_Employee ee (Nolock) ON ee.eor_employee_id = #rp_Invoice.eor_employee_id
                                                         AND ee.is_deleted = 0
             JOIN Capspay.Eo_Eor_Employee_Master eem (Nolock) ON ee.eor_employee_master_id = eem.eor_employee_master_id
                                                                 AND eem.is_deleted = 0
             JOIN [CapsPay].[Eo_Eor_Employee_Garnishment] garn (Nolock) ON #rp_Invoice.[eor_employee_garnishment_id] = garn.[eor_employee_garnishment_id]
                                                                           AND garn.is_deleted = 0
             JOIN [CapsPay].[Pr_Garnishment_Type] gt (Nolock) ON garn.garnishment_type_id = gt.garnishment_type_id
                                                                 AND gt.is_deleted = 0
             LEFT JOIN [CapsPay].[Pr_Vendor] vend (Nolock) ON vend.[pr_vendor_id] = garn.[pr_vendor_id]
                                                              AND vend.is_deleted = 0
      WHERE  #rp_Invoice.type = 'GARN';

  /* end garnishments */





      /* begin taxes */
      SELECT *
      INTO   #tmp_detail_tax
      FROM   (SELECT DISTINCT
                     ig.eor_id,
                     ps.pay_date,
                     ig.invoice_group_id,
                     inv.invoice_num,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     t.timecard_header_id,
                     t.[ps_eor_tax_id],
                     t.amount AS amount,
                     tt.lia_gl_acct,
                     tt.exp_gl_acct,
                     tt.mastertax_code,
                     tt.description,
                     tt.tax_type,
                     tt.state,
					 case when tt.is_employer = 1 THEN 'ER' ELSE 'EE' END AS vendor_no2,
					 tt.Tax_Type as vendor_name2,
					 'TAX' as type,
					 'GL' as item_type,
					 CONCAT('', COALESCE(tt.Mastertax_Code, tt.tax_type, '')) AS pay_code,
					 'TAX' AS Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Ps_Eor_Tax t (Nolock) ON tch.timecard_header_id = t.timecard_header_id
                                                      AND t.is_deleted = 0
                                                      AND t.amount != 0
              JOIN   Capspay.Pr_Tax_Type tt (Nolock) ON t.tax_type_id = tt.tax_type_id
                                                        AND tt.is_deleted = 0
                                                        AND tt.Is_Employer = 0
             UNION ALL
             SELECT DISTINCT
                     ig.eor_id,
                     ps.pay_date,
                     ig.invoice_group_id,
                     inv.invoice_num,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     t.timecard_header_id,
                     t.Timecard_Billing_Tax_Id AS [ps_eor_tax_id],
                     t.amount AS amount,
                     tt.lia_gl_acct,
                     tt.exp_gl_acct,
                     tt.mastertax_code,
                     tt.description,
                     tt.tax_type,
                     tt.state,
					 case when tt.is_employer = 1 THEN 'ER' ELSE 'EE' END AS vendor_no2,
					 tt.Tax_Type as vendor_name2,
					 'TAX' as type,
					 'GL' as item_type,
					 CONCAT('', COALESCE(tt.Mastertax_Code, tt.tax_type, '')) AS pay_code,
					 'TAX' AS Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Billing_Tax t (Nolock) ON tch.timecard_header_id = t.timecard_header_id
                                                      AND t.is_deleted = 0
                                                      AND t.amount != 0
              JOIN   Capspay.Pr_Tax_Type tt (Nolock) ON t.tax_type_id = tt.tax_type_id
                                                        AND tt.is_deleted = 0
                                                        --AND tt.is_employer = 1
														) detail

      INSERT INTO #rp_invoice
                  (eor_id,
                   ar_date,
                   invoice_group,
                   invoice_group_id,
                   invoice_num,
                   pay_sheet_id,
                   eor_employee_id,
                   check_number,
                   timecard_header_id,
                   ps_eor_tax_id,
                   amount,
                   type,
                   vendor_name,
                   additional_info,
                   state,
                   lia_gl_acct,
                   exp_gl_acct,
				   vendor_no2,
				   vendor_name2,
				   item_type,
				   Pay_Code,
				   Pay_Code_Type)
      SELECT eor_id,
             MIN(pay_date),
             invoice_group_id,
             invoice_group_id,
             invoice_num,
             MIN(pay_sheet_id),
             MIN(eor_employee_id),
             MIN(check_number),
             MIN(timecard_header_id),
             MIN(ps_eor_tax_id),
             (SUM(amount)),
             'TAX',
             LEFT(isnull(description, SPACE(50)), 50),
             LEFT(isnull(mastertax_code, SPACE(45)), 45),
             state,
             isnull(lia_gl_acct, SPACE(20)),
             isnull(exp_gl_acct, SPACE(20)),
			 vendor_no2,
			 vendor_name2,
			 item_type,
			 pay_code,
			 Pay_Code_Type
      FROM   #tmp_detail_tax (Nolock)
      GROUP  BY
        #tmp_Detail_Tax.eor_id,
        #tmp_Detail_Tax.invoice_group_id,
        #tmp_Detail_Tax.invoice_num,
        #tmp_Detail_Tax.description,
        #tmp_Detail_Tax.mastertax_code,
        #tmp_Detail_Tax.state,
        #tmp_Detail_Tax.lia_gl_acct,
        #tmp_Detail_Tax.exp_gl_acct,
		#tmp_Detail_Tax.vendor_no2,
		#tmp_Detail_Tax.vendor_name2,
		#tmp_Detail_Tax.item_type,
		#tmp_Detail_Tax.pay_code,
		#tmp_Detail_Tax.Pay_Code_Type
      HAVING
        SUM(#tmp_Detail_Tax.amount) != 0;

  /* begin canadian taxes */
					  SELECT DISTINCT
                             ig.eor_id,
                             ig.invoice_group_id,
                             inv.invoice_num,
							 ps.pay_date,
                             ps.pay_sheet_id,
							 tch.Timecard_Header_Id,
                             ps.eor_employee_id,
                             ps.check_number,
                             d.timecard_deduction_id,
                             -1 AS ps_deduction_id,
                             d.[eor_employee_deduction_id],
                             d.amount AS amount,
                             dt.deduction_type AS deduction_type,
                             dt.short_description AS deduction_type_short_description,
                             dt.description AS deduction_type_description,
                             dt.gl_acct,
                             dt.gl_acct_debit as exp_gl_acct,
                             dt.gl_acct_credit as lia_gl_acct,
							 dt.deduction_type as mastertax_code,
                             ISNULL(ul.union_id, SPACE(20)) AS union_id,
                             ISNULL(ul.description, SPACE(255)) AS union_description,
                             SPACE(128) AS Contract_Name,
                             d.union_contract_deduction_id,
                             d.eor_employee_garnishment_id,
                             d.eor_employee_minor_trust_fund_id,
							 dt.Is_Agent_Fee,
							 eed.Pr_Vendor_Id,
							 dt.deduction_type AS [state],
							 CASE WHEN ISNULL(Is_Agent_Fee, 0) = 1 THEN ps.Payee ELSE null END AS employee_name,
							 'EE' AS vendor_no2,
								CASE 
								WHEN dt.deduction_type = 'CANADA' THEN '80-000-0000-FIT-000'
								WHEN dt.deduction_type = 'CAN-AB' THEN '81-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-BC' THEN '82-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-MB' THEN '83-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NB' THEN '84-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NL' THEN '85-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NS' THEN '87-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NT' THEN '86-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NU' THEN '88-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-ON' THEN '89-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-PE' THEN '90-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-QC' THEN '91-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-SK' THEN '92-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-YT' THEN '93-000-0000-PIT-000'
								ELSE NULL
								END AS vendor_name2,
							 'TAX' as [type],
								CASE 
								WHEN dt.deduction_type = 'CANADA' THEN '80-000-0000-FIT-000'
								WHEN dt.deduction_type = 'CAN-AB' THEN '81-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-BC' THEN '82-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-MB' THEN '83-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NB' THEN '84-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NL' THEN '85-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NS' THEN '87-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NT' THEN '86-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-NU' THEN '88-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-ON' THEN '89-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-PE' THEN '90-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-QC' THEN '91-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-SK' THEN '92-000-0000-PIT-000'
								WHEN dt.deduction_type = 'CAN-YT' THEN '93-000-0000-PIT-000'
								ELSE NULL
								END AS tax_type,
							 CASE WHEN dt.Description like '%canada%' THEN 'GL' ELSE 'GL' END as item_type,
							 dt.deduction_type as pay_code,
							 CASE WHEN (dt.Description like '%canada%' OR dt.Deduction_Type LIKE '%CAN-%') THEN 'TAX' ELSE 'TAX' END AS Pay_Code_Type
					  INTO #tmp_canadian_tax
                      FROM   #tmpkeys k (Nolock)
                      JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                                     AND ig.is_deleted = 0
                      JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                                                                AND inv.is_deleted = 0
                      JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                             AND ba.is_deleted = 0
                      JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                        AND tch.is_deleted = 0
					  JOIN [Capspay].[ax_union_local] ul on tch.union_local_id = ul.union_local_id
						and ul.is_deleted = 0
                      JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                      JOIN   Capspay.Tc_Timecard_Deduction d (Nolock) ON tch.timecard_header_id = d.timecard_header_id
                                                                         AND d.is_deleted = 0
                                                                         AND d.is_not_taken = 0
                                                                         AND d.amount != 0
                      JOIN   Capspay.Pr_Deduction_Type dt (Nolock) ON d.deduction_type_id = dt.deduction_type_id
                                                                      AND dt.is_deleted = 0
                                                                      AND dt.is_send_to_ap = 1
																	  AND (
																		(dt.deduction_type = 'CANADA' OR dt.deduction_type LIKE 'CAN-%' OR dt.Description like '%CANADA%')
																		AND dt.description like '%TAX%'
																	  )
                      LEFT JOIN   [CapsPay].[Eo_Eor_Employee_Deduction] eed ON eed.[eor_employee_deduction_id] = d.[eor_employee_deduction_id]
                                                                          AND eed.is_deleted = 0

  /* end canadian taxes */



      INSERT INTO #rp_invoice
                  (eor_id,
                   ar_date,
                   invoice_group,
                   invoice_group_id,
                   invoice_num,
                   pay_sheet_id,
                   eor_employee_id,
                   check_number,
                   timecard_header_id,
                   ps_eor_tax_id,
                   amount,
                   type,
                   vendor_name,
                   additional_info,
                   state,
                   lia_gl_acct,
                   exp_gl_acct,
				   vendor_no2,
				   vendor_name2,
				   item_type,
				   Pay_Code,
				   Pay_Code_Type)
      SELECT eor_id,
             MIN(pay_date),
             invoice_group_id,
             invoice_group_id,
             invoice_num,
             MIN(pay_sheet_id),
             MIN(eor_employee_id),
             MIN(check_number),
             MIN(timecard_header_id),
             MIN(Timecard_Deduction_Id),
             (SUM(amount)),
             'TAX',
             LEFT(isnull(deduction_type_description, SPACE(50)), 50),
             LEFT(isnull(mastertax_code, SPACE(45)), 45),
             state,
             isnull(lia_gl_acct, SPACE(20)),
             isnull(exp_gl_acct, SPACE(20)),
			 vendor_no2,
			 vendor_name2,
			 item_type,
			 pay_code,
			 Pay_Code_Type
      FROM   #tmp_canadian_tax tax (Nolock)
      GROUP  BY
        tax.eor_id,
        tax.invoice_group_id,
        tax.invoice_num,
        tax.deduction_type_description,
        tax.mastertax_code,
        tax.state,
        tax.lia_gl_acct,
        tax.exp_gl_acct,
		tax.vendor_no2,
		tax.vendor_name2,
		tax.item_type,
		tax.pay_code,
		tax.Pay_Code_Type
      HAVING
        SUM(tax.amount) != 0;








      UPDATE #rp_invoice
      SET    #rp_invoice.accountmate_db = eor.accountmate_db,
             #rp_invoice.cc_prodco = cli.cc_prodco,
             #rp_invoice.cc_project = proj.cc_project,
             #rp_invoice.am_customer_num = cli.am_customer_num,
             #rp_invoice.batch = ba.batch_id,
             #rp_invoice.proj_name = LEFT(proj.proj_name, 45),
             #rp_invoice.client_name = LEFT(cli.client_name, 100),
             #rp_invoice.remit_process_center_name = LEFT(office.[process_center_name], 45),
             #rp_invoice.client_type = ct.client_type,
             #rp_invoice.employee_name = '',
             #rp_invoice.ssn = '',
             #rp_invoice.vendor_no = LEFT(COALESCE('', ''), 15),
             #rp_invoice.vendor_no2 = LEFT(COALESCE(vendor_no2, ''), 15),
             #rp_invoice.vendor_name2 = LEFT(COALESCE(vendor_name2, ''), 50),
			 #rp_invoice.project_id = proj.project_id
      FROM   #rp_invoice (Nolock)
             JOIN Capspay.Pr_Invoice_Group ig (Nolock) ON #rp_Invoice.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
             JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
													 AND #rp_invoice.invoice_num = inv.Invoice_num
             JOIN Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
             JOIN Capspay.Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
                                                      AND proj.is_deleted = 0
             JOIN Capspay.Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
             JOIN Capspay.Cl_Client_Type ct (Nolock) ON cli.client_type_id = ct.client_type_id
                                                        AND ct.is_deleted = 0
             JOIN Capspay.Hg_Contract_Type con (Nolock) ON proj.contract_type_id = con.contract_type_id
                                                           AND con.is_deleted = 0
             JOIN [CapsPay].Ax_Office office (Nolock) ON ba.office_id = office.office_id
                                                         AND office.is_deleted = 0
             JOIN Capspay.Aa_Eor eor (Nolock) ON eor.eor_id = ig.eor_id
                                                 AND eor.is_deleted = 0
      WHERE  #rp_Invoice.type = 'TAX';

  /* end taxes */
      /* begin deductions, except for canadian taxes */
      SELECT *
      INTO   #tmp_detail_ded
      FROM   (SELECT DISTINCT
                     *
              FROM   (SELECT DISTINCT
                             ig.eor_id,
                             ig.invoice_group_id,
                             inv.invoice_num,
                             ps.pay_sheet_id,
                             ps.eor_employee_id,
                             ps.check_number,
                             d.timecard_deduction_id,
                             -1 AS ps_deduction_id,
                             d.[eor_employee_deduction_id],
                             d.amount AS amount,
                             dt.deduction_type AS deduction_type,
                             dt.short_description AS deduction_type_short_description,
                             dt.description AS deduction_type_description,
                             dt.gl_acct,
                             dt.gl_acct_debit,
                             dt.gl_acct_credit,
                             ISNULL(ul.union_id, SPACE(20)) AS union_id,
                             ISNULL(ul.description, SPACE(255)) AS union_description,
                             SPACE(128) AS Contract_Name,
                             d.union_contract_deduction_id,
                             d.eor_employee_garnishment_id,
                             d.eor_employee_minor_trust_fund_id,
							 dt.Is_Agent_Fee,
							 eed.Pr_Vendor_Id,
							 CASE WHEN ISNULL(Is_Agent_Fee, 0) = 1 THEN ps.Payee ELSE null END AS employee_name,
							 CASE WHEN dt.Description like '%DUES%' THEN 'GL' ELSE 'GL' END as item_type,
							 dt.deduction_type as pay_code,
							 CASE WHEN (dt.Description like '%DUES%' OR dt.Deduction_Type LIKE '%DUES%') THEN 'DED' ELSE 'DED' END AS Pay_Code_Type
                      FROM   #tmpkeys k (Nolock)
                      JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                                     AND ig.is_deleted = 0
                      JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                                                                AND inv.is_deleted = 0
                      JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                             AND ba.is_deleted = 0
                      JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                        AND tch.is_deleted = 0
                      JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                      JOIN   Capspay.Tc_Timecard_Deduction d (Nolock) ON tch.timecard_header_id = d.timecard_header_id
                                                                         AND d.is_deleted = 0
                                                                         AND d.is_not_taken = 0
                                                                         AND d.amount != 0
                      JOIN   Capspay.Pr_Deduction_Type dt (Nolock) ON d.deduction_type_id = dt.deduction_type_id
                                                                      AND dt.is_deleted = 0
                                                                      AND dt.is_send_to_ap = 1
																	  AND not (
																		(dt.deduction_type = 'CANADA' OR dt.deduction_type LIKE 'CAN-%' OR dt.Description like '%CANADA%')
																		AND dt.description like '%TAX%'
																	  )
                      JOIN   [CapsPay].[Eo_Eor_Employee_Deduction] eed ON eed.[eor_employee_deduction_id] = d.[eor_employee_deduction_id]
                                                                          AND eed.is_deleted = 0
					  JOIN [Capspay].[ax_union_local] ul on tch.union_local_id = ul.union_local_id
						and ul.is_deleted = 0
                      UNION ALL
                      SELECT DISTINCT
                             ig.eor_id,
                             ig.invoice_group_id,
                             inv.invoice_num,
                             ps.pay_sheet_id,
                             ps.eor_employee_id,
                             ps.check_number,
                             d.timecard_deduction_id,
                             -1 AS ps_deduction_id,
                             d.[eor_employee_deduction_id],
                             d.amount AS amount,
                             dt.deduction_type AS deduction_type,
                             dt.short_description AS deduction_type_short_description,
                             dt.description AS deduction_type_description,
                             dt.gl_acct,
                             dt.gl_acct_debit,
                             dt.gl_acct_credit,
                             ISNULL(ul.union_id, SPACE(20)) AS union_id,
                             ISNULL(ul.description, SPACE(255)) AS union_description,
                             SPACE(128) AS Contract_Name,
                             d.union_contract_deduction_id,
                             d.eor_employee_garnishment_id,
                             d.eor_employee_minor_trust_fund_id,
							 dt.Is_Agent_Fee,
							 eed.Pr_Vendor_Id,
							 CASE WHEN ISNULL(Is_Agent_Fee, 0) = 1 THEN ps.Payee ELSE null END AS employee_name,
							 CASE WHEN dt.Description like '%DUES%' THEN 'GL' ELSE 'GL' END as item_type,
							 dt.deduction_type as pay_code,
							 CASE WHEN (dt.Description like '%DUES%' OR dt.Deduction_Type LIKE '%DUES%') THEN 'DED' ELSE 'DED' END AS Pay_Code_Type
                      FROM   #tmpkeys k (Nolock)
                      JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                                     AND ig.is_deleted = 0
                      JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                                                                AND inv.is_deleted = 0
                      JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                             AND ba.is_deleted = 0
                      JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                        AND tch.is_deleted = 0
					  JOIN [Capspay].[ax_union_local] ul on tch.union_local_id = ul.union_local_id
						and ul.is_deleted = 0
                      JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                      JOIN   Capspay.Tc_Timecard_Deduction d (Nolock) ON tch.timecard_header_id = d.timecard_header_id
                                                                         AND d.is_deleted = 0
                                                                         AND d.is_not_taken = 0
                                                                         AND d.amount != 0
                      JOIN   Capspay.Pr_Deduction_Type dt (Nolock) ON d.deduction_type_id = dt.deduction_type_id
                                                                      AND dt.is_deleted = 0
                                                                      AND dt.is_send_to_ap = 1
																	  AND not (
																		(dt.deduction_type = 'CANADA' OR dt.deduction_type LIKE 'CAN-%' OR dt.Description like '%CANADA%')
																		AND dt.description like '%TAX%'
																	  )
                      LEFT JOIN   [CapsPay].[Eo_Eor_Employee_Deduction] eed ON eed.[eor_employee_deduction_id] = d.[eor_employee_deduction_id]
                                                                          AND eed.is_deleted = 0
					) detail
					) distinct_detail
      ORDER  BY
        invoice_group_id,
        check_number


      UPDATE D
      SET    D.union_id = isnull(ul.union_id, SPACE(20)),
             D.union_description = isnull(ul.[description], SPACE(255))
      FROM   #tmp_detail_ded d
	         JOIN [CapsPay].[Eo_Eor_Employee_Deduction] ed on d.eor_employee_deduction_id = ed.eor_employee_deduction_id
				AND ed.is_deleted = 0
             JOIN [CapsPay].[Ax_Union_Local] ul (Nolock) ON ul.union_local_id = ed.union_local_id
                                                            AND ul.is_deleted = 0
	-- WHERE RTRIM(LTRIM(ISNULL(d.union_id, ''))) = ''



      UPDATE D
      SET    D.union_id = isnull(ul.union_id, SPACE(20)),
             D.union_description = isnull(ul.[description], SPACE(255)),
             D.contract_name = isnull(hc.contract_name, SPACE(128))
      FROM   #tmp_detail_ded d
             JOIN [CapsPay].[Hg_Union_Contract_Deduction] hud (Nolock) ON d.[union_contract_deduction_id] = hud.[union_contract_deduction_id]
                                                                          AND hud.is_deleted = 0
             JOIN [CapsPay].[Hg_Union_Contract] uc (Nolock) ON hud.union_contract_id = uc.union_contract_id
                                                               AND uc.is_deleted = 0
             JOIN [CapsPay].[Hg_Contract] hc (Nolock) ON hc.contract_id = uc.contract_id
                                                         AND hc.is_deleted = 0
             JOIN [CapsPay].[Ax_Union_Local] ul (Nolock) ON uc.union_local_id = ul.union_local_id
                                                            AND ul.is_deleted = 0
	-- WHERE RTRIM(LTRIM(ISNULL(d.union_id, ''))) = ''

      UPDATE D
      SET    D.union_id = isnull(vend.am_vendor_no, SPACE(20)),
             D.union_description = isnull(vend.vendor_name, SPACE(255))
             -- D.contract_name = isnull(hc.contract_name, SPACE(128))
      FROM   #tmp_detail_ded d
             LEFT JOIN [CapsPay].[pr_vendor] vend (Nolock) ON d.[pr_vendor_id] = vend.[pr_vendor_id]
                                                                          AND vend.is_deleted = 0
	  WHERE Is_Agent_Fee = 1;


      INSERT INTO #rp_invoice
                  (eor_id,
                   invoice_group_id,
                   invoice_group,
                   invoice_num,
                   pay_sheet_id,
                   eor_employee_id,
                   check_number,
                   timecard_deduction_id,
                   ps_deduction_id,
                   [eor_employee_deduction_id],
                   amount,
                   type,
                   vendor_no,
                   vendor_name,
                   vendor_no2,
                   vendor_name2,
                   lia_gl_acct,
                   exp_gl_acct,
                   employee_name,
                   ssn,
                   additional_info,
                   state,
				   item_type,
				   pay_code,
				   Pay_Code_Type)
      SELECT eor_id,
             invoice_group_id,
             invoice_group_id,
             invoice_num,
             MIN(pay_sheet_id),
             MIN(eor_employee_id),
             MIN(check_number),
             MIN(timecard_deduction_id),
             MIN(ps_deduction_id),
             MIN([eor_employee_deduction_id]),
             SUM(amount),
             CASE WHEN Is_Agent_Fee = 1 THEN 'AGENT' ELSE 'DED' END,
             CASE WHEN Is_Agent_Fee = 1 THEN union_id ELSE LEFT(deduction_type, 15) END,
             CASE WHEN Is_Agent_Fee = 1 THEN union_description ELSE LEFT(deduction_type_description, 50) END,
             CASE WHEN Is_Agent_Fee = 1 THEN LEFT(deduction_type, 15) ELSE LEFT(union_id, 15) END,
             CASE WHEN Is_Agent_Fee = 1 THEN  LEFT(deduction_type_description, 50) ELSE LEFT(union_description, 50) END,
             gl_acct_debit,
             '',
             employee_name,
             '',
             LEFT(contract_name, 50),
             '',
			 item_type,
			 pay_code,
			 Pay_Code_Type
      FROM   #tmp_detail_ded (Nolock)
      GROUP  BY
        eor_id,
        invoice_group_id,
        invoice_num,
        deduction_type,
        deduction_type_description,
        union_id,
        union_description,
        gl_acct_debit,
        contract_name,
		employee_name,
		is_agent_fee,
		item_type,
		pay_code,
		Pay_Code_Type;

      UPDATE #rp_invoice
      SET    #rp_invoice.accountmate_db = eor.accountmate_db,
             #rp_invoice.invoice_num = inv.invoice_num,
             #rp_invoice.ar_date = ps.pay_date,
             #rp_invoice.cc_prodco = cli.cc_prodco,
             #rp_invoice.cc_project = proj.cc_project,
             #rp_invoice.am_customer_num = cli.am_customer_num,
             #rp_invoice.batch = ba.batch_id,
             #rp_invoice.proj_name = LEFT(proj.proj_name, 45),
             #rp_invoice.client_name = LEFT(cli.client_name, 100),
             #rp_invoice.remit_process_center_name = LEFT(office.[process_center_name], 45),
             #rp_invoice.client_type = ct.client_type,
             #rp_invoice.employee_name = CASE WHEN #rp_invoice.type = 'AGENT' then employee_name ELSE '' END,
             #rp_invoice.ssn = '',
			 #rp_invoice.project_id = proj.project_id
      FROM   #rp_invoice (Nolock)
             JOIN Capspay.Pr_Invoice_Group ig ON #rp_Invoice.invoice_group_id = ig.invoice_group_id
                                                 AND ig.is_deleted = 0
             JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
													 AND #rp_invoice.invoice_num = inv.Invoice_num
             JOIN Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
             JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.invoice_group_id = ig.invoice_group_id
                                                      AND ps.is_deleted = 0
             JOIN Capspay.Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND tch.is_deleted = 0
             JOIN Capspay.Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
                                                      AND proj.is_deleted = 0
             JOIN Capspay.Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
             JOIN Capspay.Cl_Client_Type ct (Nolock) ON cli.client_type_id = ct.client_type_id
                                                        AND ct.is_deleted = 0
             JOIN Capspay.Hg_Contract_Type con (Nolock) ON proj.contract_type_id = con.contract_type_id
                                                           AND con.is_deleted = 0
             JOIN [CapsPay].Ax_Office office (Nolock) ON ba.office_id = office.office_id
                                                         AND office.is_deleted = 0
             JOIN Capspay.Aa_Eor eor (Nolock) ON eor.eor_id = ig.eor_id
                                                 AND eor.is_deleted = 0
      WHERE  #rp_Invoice.type IN ('DED', 'AGENT');

  /* end deductions */

      /* begin pensions */
      SELECT *
      INTO   #tmp_detail_fringes
      FROM   (SELECT DISTINCT
                     ig.eor_id,
                     ig.invoice_group_id,
                     inv.invoice_num,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     ul.union_id,
                     ul.description AS union_description,
                     con.[contract_name],
                     f.fringe_amount,
                     f.tc_fringe_id,
                     ft.fringe_type,
                     ft.fringe_sub_type,
                     ft.description AS fringe_description,
                     CASE
                       WHEN LEN(RTRIM(isnull(ft.lia_gl_acct, ''))) = 0 THEN
                         '2640-00-00'
                       ELSE
                         ft.lia_gl_acct
                     END AS lia_gl_acct,
                     ct.contract_type,
                     CONVERT(SMALLINT, 0) AS remap_gl_acct,
					 'PEN' as type,
					 'Union Fringes' as item_type,
					 COALESCE('PH&W', ft.Fringe_Type) as pay_code,
					 'PAY' AS Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Tc_Fringe f (Nolock) ON tch.timecard_header_id = f.timecard_header_id
                                                     AND f.is_deleted = 0
              JOIN   Capspay.Fr_Fringe_Line fl (Nolock) ON f.fr_fringe_line_id = fl.fr_fringe_line_id
                                                           /*AND fl.is_deleted = 0 -- removed as part of #6829*/
                                                           AND fl.is_bill_to_client = 1 AND fl.Is_Info_Only=0
              JOIN   [CapsPay].[Fr_Fringe_Type] ft (Nolock) ON fl.fr_fringe_type_id = ft.fr_fringe_type_id
                                                               AND ft.is_deleted = 0
															   AND ft.Is_Send_To_AP = 1
              JOIN   [CapsPay].[Hg_Schedule_Occupation] hsco (Nolock) ON hsco.schedule_occupation_id = f.schedule_occupation_id
                                                                         AND hsco.is_deleted = 0
              JOIN   [CapsPay].[Hg_Schedule] sch (Nolock) ON hsco.schedule_id = sch.schedule_id
                                                             AND sch.is_deleted = 0
              JOIN   [CapsPay].[Hg_Union_Contract] huc (Nolock) ON sch.[union_contract_id] = huc.[union_contract_id]
                                                                   AND huc.is_deleted = 0
              JOIN   [CapsPay].[Hg_Contract] con (Nolock) ON con.[contract_id] = huc.[contract_id]
                                                             AND huc.is_deleted = 0
              JOIN   [CapsPay].[Hg_Contract_Type] ct (Nolock) ON con.contract_type_id = ct.contract_type_id
                                                                 AND ct.is_deleted = 0
              JOIN   [CapsPay].[Ax_Union_Local] ul (Nolock) ON huc.union_local_id = ul.union_local_id
                                                               AND ul.is_deleted = 0) detail

      UPDATE #tmp_detail_fringes
      SET    remap_gl_acct = 1
      FROM   #tmp_detail_fringes (Nolock)
             JOIN #tmpbatch_types (Nolock) ON #tmp_Detail_Fringes.invoice_group_id = #tmpbatch_Types.invoice_group_id
      WHERE  lia_gl_acct = '2640-00-00'
             AND #tmpbatch_Types.batch_type NOT IN ('Adjustment', 'FeeOnly', 'Reissue-Checks');

      UPDATE #tmp_detail_fringes
      SET    lia_gl_acct = '5850-00-00'
      WHERE  remap_gl_acct = 1;

      INSERT INTO #rp_invoice
                  (eor_id,
                   invoice_group_id,
                   invoice_group,
                   invoice_num,
                   pay_sheet_id,
                   eor_employee_id,
                   check_number,
                   amount,
                   type,
                   vendor_no,
                   vendor_name,
                   vendor_no2,
                   vendor_name2,
                   lia_gl_acct,
                   exp_gl_acct,
                   employee_name,
                   ssn,
                   additional_info,
                   state,
				   item_type,
				   pay_code,
				   Pay_Code_Type)
      SELECT eor_id,
             invoice_group_id,
             invoice_group_id,
             invoice_num,
             MIN(pay_sheet_id),
             MIN(eor_employee_id),
             MIN(check_number),
             SUM(fringe_amount),
             type,
             LEFT(fringe_sub_type, 15),
             LEFT(fringe_description, 50),
             LEFT(union_id, 15),
             LEFT(union_description, 50),
             lia_gl_acct,
             '',
             contract_type,
             '',
             LEFT(contract_name, 50),
             '',
			 item_type,
			 pay_code,
		     Pay_Code_Type
      FROM   #tmp_detail_fringes (Nolock)
      GROUP  BY
        eor_id,
        invoice_group_id,
        invoice_num,
        fringe_sub_type,
        fringe_description,
        union_id,
        union_description,
        contract_name,
        lia_gl_acct,
        contract_type,
		type,
		item_type,
		pay_code,
	    Pay_Code_Type;

      UPDATE #rp_invoice
      SET    #rp_invoice.accountmate_db = eor.accountmate_db,
             #rp_invoice.invoice_num = inv.invoice_num,
             #rp_invoice.ar_date = ps.pay_date,
             #rp_invoice.cc_prodco = cli.cc_prodco,
             #rp_invoice.cc_project = proj.cc_project,
             #rp_invoice.am_customer_num = cli.am_customer_num,
             #rp_invoice.batch = ba.batch_id,
             #rp_invoice.proj_name = LEFT(proj.proj_name, 45),
             #rp_invoice.client_name = LEFT(cli.client_name, 100),
             #rp_invoice.remit_process_center_name = LEFT(office.[process_center_name], 45),
             #rp_invoice.client_type = ct.client_type,
             #rp_invoice.ssn = '',
			 #rp_invoice.project_id = proj.project_id
      FROM   #rp_invoice (Nolock)
             JOIN Capspay.Pr_Invoice_Group ig (Nolock) ON #rp_Invoice.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
             JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
													 AND #rp_invoice.invoice_num = inv.Invoice_num
             JOIN Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
             JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.invoice_group_id = ig.invoice_group_id
                                                      AND ps.is_deleted = 0
             JOIN Capspay.Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND tch.is_deleted = 0
             JOIN Capspay.Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
                                                      AND proj.is_deleted = 0
             JOIN Capspay.Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
             JOIN Capspay.Cl_Client_Type ct (Nolock) ON cli.client_type_id = ct.client_type_id
                                                        AND ct.is_deleted = 0
             JOIN Capspay.Hg_Contract_Type con (Nolock) ON proj.contract_type_id = con.contract_type_id
                                                           AND con.is_deleted = 0
             JOIN [CapsPay].Ax_Office office (Nolock) ON ba.office_id = office.office_id
                                                         AND office.is_deleted = 0
             JOIN Capspay.Aa_Eor eor (Nolock) ON eor.eor_id = ig.eor_id
                                                 AND eor.is_deleted = 0
      WHERE  #rp_Invoice.type = 'PEN';

      /* end pensions */

	  /* 2017-08-31 begin casting commissions */
      SELECT *
      INTO   #tmp_detail_casting_com
      FROM   (SELECT DISTINCT
                     ig.eor_id,
                     ps.pay_date,
                     ig.invoice_group_id,
                     inv.invoice_num,
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.check_number,
                     tch.timecard_header_id,
                     f.[Timecard_Billing_Fee_id],
                     f.amount AS amount,
                     gl.gl_acct,
                     ft.Fee_Type,
                     ft.description,
                     ot.overhead_type,
                     CASE WHEN LEN(RTRIM(LTRIM(ISNULL(f.work_state, '')))) = 0 THEN ISNULL(f.state, SPACE(2)) ELSE ISNULL(f.work_state, SPACE(2)) END AS state,
					 LEFT(CONCAT(LTRIM(RTRIM(ISNULL(ps.Last_Name, ''))), ' ', LTRIM(RTRIM(ISNULL(ps.First_Name, ''))), SPACE(100)), 100) AS Employee_Name,
                     ul.union_id AS vendor_no2,
                     ul.description AS vendor_name2,
                     con.[contract_name],
					 clt.client_type,
					 ofc.process_center_name as remit_process_center_name,
					 eor.accountmate_db,
					 ba.batch_id,
					 'PEN' as type,
					 'Handling Fees' as item_type,
					 ft.Fee_Type as pay_code,
					 'FEE' AS Pay_Code_Type
              FROM   #tmpkeys k (Nolock)
              JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON k.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
              JOIN   Capspay.Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND inv.is_deleted = 0
              JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                     AND ba.is_deleted = 0
             JOIN Capspay.Cl_Client cli (Nolock) ON ig.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
             LEFT JOIN Capspay.ax_office ofc (Nolock) ON ig.office_id = ofc.office_id
                                                    AND ofc.is_deleted = 0
             JOIN Capspay.Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                        AND clt.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                                AND tch.is_deleted = 0
              JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND ps.is_deleted = 0
              JOIN   Capspay.Tc_Timecard_Billing_Fee f (Nolock) ON tch.timecard_header_id = f.timecard_header_id
                                                      AND f.is_deleted = 0
                                                      AND f.amount != 0
              JOIN   Capspay.Cf_Fee_Type ft (Nolock) ON f.fee_type_id = ft.fee_type_id
                                                        AND ft.is_deleted = 0
                           	                            AND ft.is_send_to_AP = 1	--CPAY-544
              JOIN   [CapsPay].[Hg_Schedule_Occupation] hsco (Nolock) ON hsco.schedule_occupation_id = f.schedule_occupation_id
                                                                         AND hsco.is_deleted = 0
              JOIN   [CapsPay].[Hg_Schedule] sch (Nolock) ON hsco.schedule_id = sch.schedule_id
                                                             AND sch.is_deleted = 0
              JOIN   [CapsPay].[Hg_Union_Contract] huc (Nolock) ON sch.[union_contract_id] = huc.[union_contract_id]
                                                                   AND huc.is_deleted = 0
              JOIN   [CapsPay].[Hg_Contract] con (Nolock) ON con.[contract_id] = huc.[contract_id]
                                                             AND huc.is_deleted = 0
              JOIN   [CapsPay].[Hg_Contract_Type] ct (Nolock) ON con.contract_type_id = ct.contract_type_id
                                                                 AND ct.is_deleted = 0
              JOIN   [CapsPay].[Ax_Union_Local] ul (Nolock) ON huc.union_local_id = ul.union_local_id
                                                               AND ul.is_deleted = 0
			  LEFT JOIN Capspay.aa_eor eor (Nolock) ON ig.eor_id = eor.eor_id
							AND eor.is_deleted = 0
			  LEFT JOIN Capspay.Cc_Overhead_Type ot (Nolock) ON ft.overhead_type_id = ot.overhead_type_id
											            AND ot.is_deleted = 0
			  LEFT JOIN CapsPay.Pr_Gl_Acct gl (Nolock) on ft.glacct_id = gl.glacct_id
													    AND gl.is_deleted = 0
				) detail

      INSERT INTO #rp_invoice
                  (eor_id,
                   ar_date,
                   invoice_group,
                   invoice_group_id,
                   invoice_num,
                   pay_sheet_id,
                   eor_employee_id,
                   check_number,
                   timecard_header_id,
                   ps_eor_tax_id,
                   amount,
                   type,
                   vendor_name,
                   additional_info,
				   vendor_no,
                   state,
                   lia_gl_acct,
                   exp_gl_acct,
				   employee_name,
				   vendor_no2,
				   vendor_name2,
				   accountmate_db,
				   batch,
				   remit_process_center_name,
				   client_type,
				   ssn,
				   item_type,
				   pay_code,
				   Pay_Code_Type)
      SELECT eor_id,
             MIN(pay_date),
             invoice_group_id,
             invoice_group_id,
             invoice_num,
             MIN(pay_sheet_id),
             MIN(eor_employee_id),
             MIN(check_number),
             MIN(timecard_header_id),
             MIN(timecard_billing_fee_id),
             (SUM(amount)),
             type,
             LEFT(isnull(description, SPACE(50)), 50),
			       LEFT(isnull(contract_name, SPACE(45)), 45),
             LEFT(isnull(fee_type, SPACE(15)), 15), --CPAY-2179: fix string truncation error for vendor_no
             state,
             isnull(gl_acct, SPACE(20)) as lia_gl_acct,
             space(1) as exp_gl_acct,
			 #tmp_detail_casting_com.Employee_Name,
			 #tmp_detail_casting_com.vendor_no2,
			 #tmp_detail_casting_com.vendor_name2,
			MAX(accountmate_db),
			MAX(batch_id),
			MAX(remit_process_center_name),
			MAX(client_type),
			SPACE(1) AS ssn,
			item_type,
			pay_code,
		    Pay_Code_Type
      FROM   #tmp_detail_casting_com (Nolock)
      GROUP  BY
        #tmp_detail_casting_com.eor_id,
        #tmp_detail_casting_com.invoice_group_id,
        #tmp_detail_casting_com.invoice_num,
        #tmp_detail_casting_com.description,
        #tmp_detail_casting_com.Fee_Type,
        #tmp_detail_casting_com.state,
        #tmp_detail_casting_com.gl_acct,
		#tmp_detail_casting_com.Employee_Name,
		#tmp_detail_casting_com.vendor_no2,
		#tmp_detail_casting_com.vendor_name2,
		#tmp_detail_casting_com.contract_name,
		#tmp_detail_casting_com.type,
		#tmp_detail_casting_com.item_type,
		#tmp_detail_casting_com.pay_code,
		#tmp_detail_casting_com.Pay_Code_Type
      HAVING
        SUM(#tmp_detail_casting_com.amount) != 0
	  /* end casting commissions */

      UPDATE #rp_invoice
      SET    #rp_invoice.min_work_date = min_work_start_date,
             #rp_invoice.max_work_date = max_work_start_date
      FROM   #rp_invoice
             JOIN (SELECT ps.pay_sheet_id,
                          MIN(tcg.work_start_date) AS min_work_start_date,
                          MAX(tcg.work_start_date) AS max_work_start_date
                   FROM   #rp_invoice (Nolock)
                   JOIN   Capspay.Pr_Invoice_Group ig (Nolock) ON #rp_Invoice.invoice_group_id = ig.invoice_group_id
                                                                  AND ig.is_deleted = 0
                   JOIN   Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND inv.is_deleted = 0
															 AND #rp_invoice.invoice_num = inv.Invoice_Num
                   JOIN   Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                          AND ba.is_deleted = 0
                   JOIN   Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.invoice_group_id = ig.invoice_group_id
                                                              AND ps.is_deleted = 0
                   JOIN   Capspay.Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                     AND tch.is_deleted = 0
                   JOIN   CapsPay.tc_timecard_gross tcg (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                    AND tcg.is_deleted = 0
                   GROUP  BY
                    ps.pay_sheet_id) agg ON agg.pay_sheet_id = #rp_Invoice.pay_sheet_id;

      UPDATE #rp_invoice
      SET    proj_name = REPLACE(REPLACE(proj_name, '''', ''), '"', ''),
             client_name = REPLACE(REPLACE(client_name, '''', ''), '"', ''),
             remit_process_center_name = REPLACE(REPLACE(remit_process_center_name, '''', ''), '"', ''),
             employee_name = REPLACE(REPLACE(employee_name, '''', ''), '"', ''),
             vendor_no = REPLACE(REPLACE(vendor_no, '''', ''), '"', ''),
             vendor_no2 = REPLACE(REPLACE(vendor_no2, '''', ''), '"', ''),
             vendor_name = REPLACE(REPLACE(vendor_name, '''', ''), '"', ''),
             vendor_name2 = REPLACE(REPLACE(vendor_name2, '''', ''), '"', ''),
             additional_info = REPLACE(REPLACE(additional_info, '''', ''), '"', '');

      SELECT invoice_group_id,
             invoice_num
      INTO   #invoice_list_id
      FROM   #rp_invoice
      GROUP  BY
        invoice_group_id,
        invoice_num;

      SELECT inv.invoice_group_id,
             inv.invoice_num,
             MAX(proj.project_id) AS project_id,
             MAX(cli.client_id) AS client_id
      INTO   #client_proj_list
      FROM   #invoice_list_id inv
      JOIN   Capspay.Pr_Invoice i ON inv.invoice_num = i.invoice_num
                                     AND i.is_deleted = 0
                                     AND inv.invoice_group_id = i.invoice_group_id
      JOIN   Capspay.Pa_Batch ba ON i.invoice_id = ba.invoice_id
                                    AND ba.is_deleted = 0
      JOIN   Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
      JOIN   Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                      AND cli.is_deleted = 0
      GROUP  BY
        inv.invoice_group_id,
        i.invoice_id,
        inv.invoice_num;

      UPDATE I
      SET    I.client_name = c.client_name,
             I.cc_prodco = c.cc_prodco,
             I.am_customer_num = c.am_customer_num
      FROM   #rp_invoice i
             JOIN #client_proj_list l ON i.invoice_group_id = l.invoice_group_id
                                         AND i.invoice_num = l.invoice_num
             JOIN Capspay.Cl_Client c ON l.client_id = c.client_id
                                         AND c.is_deleted = 0


      UPDATE I
      SET    I.proj_name = p.proj_name,
             I.cc_project = p.cc_project,
			 I.project_id = p.project_id
      FROM   #rp_invoice i
             JOIN #client_proj_list l ON i.invoice_group_id = l.invoice_group_id
                                         AND i.invoice_num = l.invoice_num
             JOIN Capspay.Cl_Project p ON l.project_id = p.project_id
                                          AND p.is_deleted = 0

      UPDATE I
      SET   i.product_line = pl.Product_Line,
			i.acct_mask = pl.Acct_Mask,
			i.idproduct_line = pl.Product_Line_Id
      FROM   #rp_invoice i
             JOIN Capspay.Cl_Project p ON i.project_id = p.project_id
                                          AND p.is_deleted = 0
             JOIN Capspay.Cl_Client c ON p.client_id = c.client_id
                                         AND c.is_deleted = 0
			 JOIN Capspay.Ax_Product_Line pl ON COALESCE(p.product_line_id, c.product_line_id) = pl.product_line_id

	  UPDATE CapsPay.Pr_Invoice_Group
	  SET posted_to_AP = GETDATE()
	  FROM CapsPay.Pr_Invoice_Group
	  JOIN #rp_invoice
	  ON Pr_Invoice_Group.invoice_group_id = #rp_invoice.invoice_group_id;

	  --#17972: delete the extra unneeded garnishment deduction record from AP for adjustment
	  DELETE A 
	  FROM #rp_invoice A
	  inner join CapsPay.Pa_Batch B on B.Batch_Id = A.batch
	  WHERE B.Batch_Type = 'Adjustment' and A.Pay_Code_Type = 'DED' and A.Pay_Code = 'OSETGARN2' and A.vendor_no = 'OSETGARN2'

      SELECT accountmate_db,
             invoice_num AS [INVOICE#],
             ar_date,
             min_work_date,
             max_work_date,
             cc_prodco AS ProdCo,
             cc_project AS Project,
             am_customer_num,
             invoice_group,
             batch,
             proj_name,
             client_name,
             remit_process_center_name,
             client_type,
             type,
             employee_name,
             ssn,
             amount,
             vendor_no,
             vendor_name,
             vendor_no2,
             vendor_name2,
             additional_info,
             state,
             lia_gl_acct,
             exp_gl_acct,
			 project_id,
			 idproduct_line,
			 acct_mask,
			 Pay_Code,
			 item_type,
			 '' as Rebate,
			 Pay_Code_Type
      FROM   #rp_invoice (Nolock)
      WHERE  isnull(amount, 0) != 0
      ORDER  BY
        invoice_num,
        vendor_no2,
        vendor_no,
        vendor_name,
		item_type,
		pay_code;

      IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
        DROP TABLE #tmpbatch_types

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..tmpKeys3') IS NOT NULL
        DROP TABLE Tmpkeys3

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals

      IF OBJECT_ID('tempdb..#invoice_list_id') IS NOT NULL
        DROP TABLE #invoice_list_id

      IF OBJECT_ID('tempdb..#client_proj_list') IS NOT NULL
        DROP TABLE #client_proj_list

      IF OBJECT_ID('tempdb..#rp_invoice') IS NOT NULL
        DROP TABLE #rp_invoice

      IF OBJECT_ID('tempdb..#tmp_detail_mtf') IS NOT NULL
        DROP TABLE #tmp_detail_mtf

      IF OBJECT_ID('tempdb..#tmp_detail_garn') IS NOT NULL
        DROP TABLE #tmp_detail_garn

      IF OBJECT_ID('tempdb..#tmp_detail_fringes') IS NOT NULL
        DROP TABLE #tmp_detail_fringes

      IF OBJECT_ID('tempdb..#tmp_detail_ded') IS NOT NULL
        DROP TABLE #tmp_detail_ded

      IF OBJECT_ID('tempdb..#tmp_canadian_taxes') IS NOT NULL
        DROP TABLE #tmp_canadian_taxes

      IF OBJECT_ID('tempdb..#tmp_detail_tax') IS NOT NULL
        DROP TABLE #tmp_detail_tax

      IF OBJECT_ID('tempdb..#tmp_detail_casting_com') IS NOT NULL
        DROP TABLE #tmp_detail_casting_com

      IF OBJECT_ID('tempdb..#invoice_list_id') IS NOT NULL
        DROP TABLE #invoice_list_id

      IF OBJECT_ID('tempdb..#rp_invoice') IS NOT NULL
        DROP TABLE #rp_invoice
  END;
GO

