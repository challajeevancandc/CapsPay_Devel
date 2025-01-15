SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_to_oracle]
(
  												   @P_Office_Id_From        INT,
                                                   @P_Client_Name_From      VARCHAR(100),
                                                   @P_Client_Name_To        VARCHAR(100),
                                                   @P_Proj_Name_From        VARCHAR(100),
                                                   @P_Proj_Name_To          VARCHAR(100),
                                                   @P_Invoice_Group_Id_From INT,
                                                   @P_Invoice_Group_Id_To   INT,
                                                   @P_Invoice_Number_From   BIGINT, 
                                                   @P_Invoice_Number_To     BIGINT, 
                                                   @P_Batch_Id_From         INT,
                                                   @P_Batch_Id_To           INT,
                                                   @P_Invoice_Date_From     DATE,
                                                   @P_Invoice_Date_To       DATE,
												   @P_Check_Date_From DATE ,
												   @P_Check_Date_To DATE ,
                                                   @P_Invoice_State         SMALLINT,    
                                                   @P_Order_By              VARCHAR(100),
                                                   @P_Eor_Id                TINYINT,
                                                   @P_User_Id               INT=38491
) 
AS
BEGIN
       DECLARE @P_Work_Start_Date_From  DATE,  
		@P_Work_Start_Date_To    DATE;

      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  DECLARE @RC int
      -- Temp tables
      IF OBJECT_ID('tempdb..#rp_invoice_to_am') IS NOT NULL
        DROP TABLE #rp_invoice_to_am

      IF OBJECT_ID('tempdb..#tmp_invoice_count') IS NOT NULL
        DROP TABLE #tmp_invoice_count

      IF OBJECT_ID('tempdb..#tmptx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmptxout') IS NOT NULL
        DROP TABLE #tmptxout

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #Tmpkeys3

      IF OBJECT_ID('tempdb..#tmpKeysIG') IS NOT NULL
        DROP TABLE #tmpkeysIG

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals

      IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
        DROP TABLE #tmpbatch_types

      IF OBJECT_ID('tempdb..#tmp_bank_detail') IS NOT NULL
        DROP TABLE #tmp_bank_detail

      IF OBJECT_ID('tempdb..#tmp_net_pay') IS NOT NULL
        DROP TABLE #tmp_net_pay

	  IF OBJECT_ID('tempdb..#t_swrh') IS NOT NULL
        DROP TABLE #t_swrh

	  IF OBJECT_ID('tempdb..#t_swrr') IS NOT NULL
        DROP TABLE #t_swrr

	  IF OBJECT_ID('tempdb..#t_swrg') IS NOT NULL
        DROP TABLE #t_swrg

	  IF OBJECT_ID('tempdb..#t_swr') IS NOT NULL
        DROP TABLE #t_swr

	  IF OBJECT_ID('tempdb..#t_hf_rebate') IS NOT NULL
        DROP TABLE #t_hf_rebate

	  IF OBJECT_ID('tempdb..#t_hf_rebate_gross') IS NOT NULL
        DROP TABLE #t_hf_rebate_gross

	  IF OBJECT_ID('tempdb..#t_wc_rebate') IS NOT NULL
        DROP TABLE #t_wc_rebate

	  IF OBJECT_ID('tempdb..#t_wc_rebate_gross') IS NOT NULL
        DROP TABLE #t_wc_rebate_gross

/* 

DECLARE @RC int
DECLARE @P_Office_Id_From int
DECLARE @P_Client_Name_From varchar(100)
DECLARE @P_Client_Name_To varchar(100)
DECLARE @P_Proj_Name_From varchar(100)
DECLARE @P_Proj_Name_To varchar(100)
DECLARE @P_Invoice_Group_Id_From int
DECLARE @P_Invoice_Group_Id_To int
DECLARE @P_Invoice_Number_From bigint = 1001208841 
DECLARE @P_Invoice_Number_To bigint = 1001208841 
DECLARE @P_Batch_Id_From int
DECLARE @P_Batch_Id_To int
DECLARE @P_Invoice_Date_From date--='08/25/2023'
DECLARE @P_Invoice_Date_To date--='08/25/2023'
DECLARE @P_Check_Date_From date
DECLARE @P_Check_Date_To date
DECLARE @P_Invoice_State smallint
DECLARE @P_Order_By varchar(100)
DECLARE @P_Eor_Id tinyint
DECLARE @P_User_Id int=707

-- TODO: Set parameter values here.

EXECUTE @RC = [CapsPay].[rp_invoice_to_oracle] 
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
GO

*/
      CREATE TABLE #rp_invoice_to_am
        (
           [is_virtual_office]         [INT] NULL,
           [process_center_name]       [CHAR](45) NULL,
           [addr_line_1]               [CHAR](50) NULL,
           [addr_line_2]               [CHAR](50) NULL,
           [addr_city]                 [CHAR](50) NULL,
           [addr_state]                [CHAR](15) NULL,
           [addr_zip]                  [CHAR](10) NULL,
           [addr_country]              [CHAR](25) NULL,
           [phone]                     [CHAR](20) NULL,
           [fax]                       [CHAR](20) NULL,
           [email]                     [VARCHAR](100) NULL,
           [remit_process_center_name] [CHAR](45) NULL,
           [remit_addr_line_1]         [CHAR](45) NULL,
           [remit_addr_line_2]         [CHAR](45) NULL,
           [remit_addr_city]           [CHAR](45) NULL,
           [remit_addr_state]          [CHAR](15) NULL,
           [remit_addr_zip]            [CHAR](10) NULL,
           [remit_country]             [CHAR](25) NULL,
           [remit_phone]               [CHAR](20) NULL,
           [remit_fax]                 [CHAR](20) NULL,
           [remit_email]               [CHAR](35) NULL,
           [idclient]                  [INT] NULL,
           [am_customer_num]           [CHAR](15) NULL,
           [client_name]               [VARCHAR](100) NULL,
           [ccompany2]                 [VARCHAR] (100) NULL,
           [cpcustno]                  [CHAR] (15) NULL,
           [client_parent_id]          INT NULL,
           [ccurrcode]                 [CHAR] (3) NULL,
           [client_type]               [CHAR](20) NULL,
           [billto_addr_line_1]        [CHAR](50) NULL,
           [billto_addr_line_2]        [CHAR](50) NULL,
           [billto_addr_city]          [CHAR](50) NULL,
           [billto_addr_state]         [CHAR](15) NULL,
           [billto_addr_zip]           [CHAR](10) NULL,
           [billto_addr_country]       [CHAR](25) NULL,
           [billto_contact]            [CHAR](100) NULL,
           [proj_name]                 [VARCHAR](45) NULL,
           [job_number]                [VARCHAR](45) NULL,
           [idproject]                 [INT] NULL,
           [idinvoice_group]           [INT] NULL,
           [pay_date]                  [DATETIME] NULL,
           [idinvoice]                 [INT] NULL,
           [invoice_num]               [CHAR](10) NULL,
           [invoice_title]             [CHAR](100) NULL,
           [min_work_date]             [DATETIME] NULL,
           [max_work_date]             [DATETIME] NULL,
           [taxable_gross]             [MONEY] NULL,
           [taxable_vacation]          [MONEY] NULL,
           [taxable_holiday]           [MONEY] NULL,
           [corporate_gross]           [MONEY] NULL,
           [corporate_vacation]        [MONEY] NULL,
           [corporate_holiday]         [MONEY] NULL,
           [total_gross]               [MONEY] NULL,
           [total_billed]              [MONEY] NULL,
           [vacation_paid]             [MONEY] NULL,
           [holiday_accrued]           [MONEY] NULL,
           [username]                  [CHAR](100) NULL,
           [aggregate_by]              [CHAR](100) NULL,
           [logo_path]                 [CHAR](200) NULL,
           [comment]                   [VARCHAR](Max) NULL,
           [rev_mask]                  [CHAR](30) NULL,
           [exp_mask]                  [CHAR](30) NULL,
           [rev_mask_corp]             [CHAR](30) NULL,
           [exp_mask_corp]             [CHAR](30) NULL,
           [ideor]                     [INT] NULL,
           [accountmate_db]            [VARCHAR](45) NULL,
           [idproduct_line]            [INT] NULL,
           [acct_mask]                 [CHAR](30) NULL,
           [due_date]                  [DATETIME] NULL,
           [credit_terms]              [CHAR](15) NULL,
           [credit_limit]              [DECIMAL](18, 2) NULL,
           [batches]                   [VARCHAR](Max) NULL,
           [sbatches]                  [VARCHAR](Max) NULL,
           [idoffice]                  [INT] NULL,
           [product_line]              [VARCHAR] (10) NULL,
           [cc_prodco]                 [INT] NULL,
           [cc_project]                [INT] NULL,
           [pr_num]                    [INT] NULL,
           [pr_name]                   [VARCHAR] (50) NULL,
           [mj_num]                    [INT] NULL,
           [mj_name]                   [VARCHAR] (50) NULL,
           [ms_num]                    [INT] NULL,
           [ms_name]                   [VARCHAR] (50) NULL,
		   [Pay_Code]                  [VARCHAR] (50) NULL,
		   [Type]                      [VARCHAR] (50) NULL
        );

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  'sent to G/L
      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

      ----------------------------------------------------------------------------------------------------
      ----------------------------------------------------------------------------------------------------
      --  --------------------------
      --  Grab the keys
      --  --------------------------
      SELECT *
      INTO   #tmpkeys
      FROM   (SELECT     inv_grp.eor_id,
						 inv_grp.invoice_group_id,
                         inv.invoice_id,
						 CONVERT(INT, 0) AS invoice_id_count
              FROM       [CapsPay].Pr_Invoice_Group inv_grp (NOLOCK)
              INNER JOIN [CapsPay].Pr_Invoice inv  (NOLOCK) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                     AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch  (NOLOCK) ON inv.invoice_id = batch.invoice_id
                                                     AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2  (NOLOCK) ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                      AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2  (NOLOCK) ON inv2.invoice_id = batch2.invoice_id
                                                      AND batch2.is_deleted = 0
              LEFT JOIN  [CapsPay].Ps_Pay_Sheet sheet  (NOLOCK) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                         AND inv_grp.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj  (NOLOCK) ON batch.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli  (NOLOCK) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office  (NOLOCK) ON batch.office_id = office.office_id
                                                       AND office.is_deleted = 0
              LEFT JOIN  [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                             AND tch.is_deleted = 0
              LEFT JOIN  [CapsPay].vw_Tc_Timecard_Gross tcg  (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id  --#16976: replace table with view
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
              SELECT     inv_grp.eor_id,
						 inv_grp.invoice_group_id,
                         inv.invoice_id,
						 CONVERT(INT, 0) AS invoice_id_count
              FROM       [CapsPay].Pr_Invoice_Group  (NOLOCK) inv_grp
              INNER JOIN [CapsPay].Pr_Invoice inv  (NOLOCK) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch  (NOLOCK) ON inv.invoice_id = batch.invoice_id
                                                     AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2  (NOLOCK) ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                      AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2  (NOLOCK) ON inv2.invoice_id = batch2.invoice_id
                                                      AND batch2.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj  (NOLOCK) ON batch.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli  (NOLOCK) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office  (NOLOCK) ON batch.office_id = office.office_id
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
			    inv_grp.eor_id,
                inv_grp.invoice_group_id,
                inv.invoice_id) AS TabAl

	  --CPAY-1340: include any missing invoices that have not been sent to Oracle since 2024, excluding 0 amount ones, only if not running for any specific batch/invoice group/invoice/etc.
	  IF (@P_Invoice_Group_Id_From is null and @P_Invoice_Group_Id_To is null and @P_Invoice_Number_From is null and @P_Invoice_Number_To is null and @P_Batch_Id_From is null and @P_Batch_Id_To is null)
	  BEGIN
		  INSERT INTO #tmpkeys (Eor_Id, Invoice_Group_Id, Invoice_Id, invoice_id_count)
		  SELECT inv_grp.eor_id,
				 inv_grp.invoice_group_id,
				 inv.invoice_id,
				 CONVERT(INT, 0) AS invoice_id_count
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
				inv_grp.eor_id,
                inv_grp.invoice_group_id,
                inv.invoice_id

	  END


	SELECT DISTINCT #tmpkeys.invoice_id, #tmpkeys.invoice_group_id, ba.batch_id, ba.batch_type 
	INTO #tmpbatch_types
	FROM #tmpkeys JOIN [CapsPay].pa_batch ba ON ba.invoice_id = #tmpkeys.invoice_id;

	SELECT ig.invoice_group_id, invoice_id.invoice_id_count
	INTO #tmp_invoice_count
	FROM
	(
	SELECT DISTINCT invoice_group_id
	FROM #tmpKeys
	) ig
	JOIN
	(
		SELECT invoice_group_id, COUNT(*) invoice_id_count
		FROM
			(
			SELECT DISTINCT invoice_group_id, invoice_id
			FROM
				#tmpKeys
			) invoice_list_id
		GROUP BY invoice_group_id
	) invoice_id
	ON ig.invoice_group_id = invoice_id.invoice_group_id
/* OLD CODE
	ORDER BY 2 DESC, 1
*/
	ORDER BY invoice_id.invoice_id_count DESC , ig.invoice_group_id
	


	UPDATE #tmpKeys SET #tmpKeys.Invoice_Id_Count = #tmp_invoice_count.Invoice_Id_Count FROM #tmpKeys JOIN #tmp_invoice_count on #tmpKeys.Invoice_Group_id =#tmp_invoice_count.Invoice_group_id;

      INSERT INTO #rp_invoice_to_am
                  ([idinvoice_group],
                   [idinvoice],
                   [idclient],
                   [idproject],
                   [invoice_num],
                   [idoffice],
                   [taxable_gross],
                   [taxable_vacation],
                   [taxable_holiday],
                   [corporate_gross],
                   [corporate_vacation],
                   [corporate_holiday],
                   [total_gross],
                   [exp_mask],
                   [exp_mask_corp],
                   [rev_mask],
                   [rev_mask_corp],
                   [ideor],
                   [cc_prodco],
                   [cc_project],
                   [pr_num],
                   [pr_name],
                   [mj_num],
                   [mj_name],
                   [ms_num],
                   [ms_name],
                   [ccurrcode],
                   [client_parent_id])
      SELECT invoice_group_id,
             invoice_id,
             MAX(client_id) AS client_id,
             MAX(project_id) AS project_id,
             invoice_num,
             office_id,
             SUM(taxable_gross) taxable_gross,
             SUM(taxable_vacation) taxable_vacation,
             SUM(taxable_holiday) taxable_holiday,
             SUM(corporate_gross) corporate_gross,
             SUM(corporate_vacation) corporate_vacation,
             SUM(corporate_holiday) corporate_holiday,
             SUM(total_gross) total_gross,
             MIN(exp_mask) Exp_Mask,
             MIN(exp_mask_corp) Exp_Mask_Corp,
             MIN(rev_mask) Rev_Mask,
             MIN(rev_mask_corp) Rev_Mask_Corp,
             eor_id,
             MAX(cc_prodco) AS cc_prodco,
             MAX(cc_project) AS cc_project,
             NULL AS [PR_num],
             SPACE(50) AS [PR_name],
             NULL AS [MJ_num],
             SPACE(50) AS [MJ_name],
             NULL AS [MS_num],
             SPACE(50) AS [MS_name],
             'USD',
             [client_parent_id]
      FROM   (SELECT    ig.eor_id,
                        cli.client_id as client_id,
                        proj.project_id as project_id,
                        inv.invoice_num,
                        ig.office_id,
                        ba.batch_id AS batch_id,
                        ba.invoice_id,
                        ig.invoice_group_id,
                        CASE
                          WHEN pt.is_holiday = 1
                               AND emt.employee_type = 'CORP' THEN
                            isnull(g_gross, CONVERT(MONEY, 0))
                          ELSE
                            CONVERT(MONEY, 0)
                        END AS corp_holiday,
                        CASE
                          WHEN pt.is_holiday = 1
                               AND emt.employee_type != 'CORP' THEN
                            isnull(g_gross, CONVERT(MONEY, 0))
                          ELSE
                            CONVERT(MONEY, 0)
                        END AS ee_holiday,
                        CASE
                          WHEN pt.is_vacation = 1
                               AND emt.employee_type = 'CORP' THEN
                            isnull(g_gross, CONVERT(MONEY, 0))
                          ELSE
                            CONVERT(MONEY, 0)
                        END AS corp_vacation,
                        CASE
                          WHEN pt.is_vacation = 1
                               AND emt.employee_type != 'CORP' THEN
                            isnull(g_gross, CONVERT(MONEY, 0))
                          ELSE
                            CONVERT(MONEY, 0)
                        END AS ee_vacation,
                        CASE
                          WHEN pt.is_expense = 1
                               AND emt.employee_type = 'CORP' THEN
                            isnull(g_gross, CONVERT(MONEY, 0))
                          ELSE
                            CONVERT(MONEY, 0)
                        END AS corp_expense,
                        CASE
                          WHEN pt.is_expense = 1
                               AND emt.employee_type != 'CORP' THEN
                            isnull(g_gross, CONVERT(MONEY, 0))
                          ELSE
                            CONVERT(MONEY, 0)
                        END AS ee_expense,
                        CASE
                          WHEN (pt.is_holiday = 1
                                 OR pt.is_vacation = 1
                                 OR pt.is_expense = 1
                                 OR pt.is_holiday = 1)
                               AND emt.employee_type = 'CORP' THEN
                            isnull(g_gross, CONVERT(MONEY, 0))
                          ELSE
                            0
                        END AS corp_taxable,
                        CASE
                          WHEN (pt.is_holiday = 1
                                 OR pt.is_vacation = 1
                                 OR pt.is_expense = 1
                                 OR pt.is_holiday = 1)
                               AND emt.employee_type != 'CORP' THEN
                            0
                          ELSE
                            isnull(g_gross, CONVERT(MONEY, 0))
                        END AS ee_taxable,
                        (CASE
                           WHEN pt.is_taxable = 1
                                AND isnull(ps.eor_loan_out_corp_id, 0) = 0
                                AND NOT(isnull(pt.is_holiday, 0) = 1
                                         OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END) AS taxable_gross,
                        (CASE
                           WHEN pt.is_taxable = 1
                                AND isnull(ps.eor_loan_out_corp_id, 0) = 0
                                AND isnull(pt.is_vacation, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END) AS taxable_vacation,
                        (CASE
                           WHEN pt.is_taxable = 1
                                AND isnull(ps.eor_loan_out_corp_id, 0) = 0
                                AND isnull(pt.is_holiday, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END) AS taxable_holiday,
                        (CASE
                           WHEN pt.is_taxable = 1
                                AND isnull(ps.eor_loan_out_corp_id, 0) != 0
                                AND NOT(isnull(pt.is_holiday, 0) = 1
                                         OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END) AS corporate_gross,
                        (CASE
                           WHEN pt.is_taxable = 1
                                AND isnull(ps.eor_loan_out_corp_id, 0) != 0
                                AND isnull(pt.is_vacation, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END) AS corporate_vacation,
                        (CASE
                           WHEN pt.is_taxable = 1
                                AND isnull(ps.eor_loan_out_corp_id, 0) != 0
                                AND isnull(pt.is_holiday, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END) AS corporate_holiday,
                        (CASE
                           WHEN pt.is_taxable = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END) AS total_gross,
                        (COALESCE(pt.[exp_mask], '5110-00-00')) AS exp_mask,
                        (COALESCE(pt.[exp_mask_corp], '6810-00-00')) AS exp_mask_corp,
                        (COALESCE(pt.[rev_mask], '4010-00-00')) AS rev_mask,
                        (COALESCE(pt.[rev_mask_corp], '4710-00-00')) AS rev_mask_corp,
                        cli.cc_prodco AS cc_prodco,
                        proj.cc_project AS cc_project,
                        cli.client_parent_id
              FROM      #tmpkeys k (Nolock)
              JOIN      [CapsPay].Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = k.invoice_group_id
                                                                  AND ig.is_deleted = 0
              JOIN      [CapsPay].Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                             AND ig.is_deleted = 0
                                                             AND inv.is_deleted = 0
              JOIN      [CapsPay].Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                          AND ba.is_deleted = 0
              JOIN      [CapsPay].Cl_Project proj (Nolock) ON proj.project_id = ba.project_id
                                                              AND proj.is_deleted = 0
              JOIN      [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                            AND cli.is_deleted = 0
              LEFT JOIN [CapsPay].Ps_Pay_Sheet ps (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                              AND ps.is_deleted = 0
              LEFT JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                     AND tch.is_deleted = 0
                                                                     AND ba.batch_id = tch.batch_id
                                                                     AND ba.is_deleted = 0
              LEFT JOIN [CapsPay].vw_Tc_Timecard_Gross tcg (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                    AND tcg.is_deleted = 0
              LEFT JOIN [CapsPay].Pr_Pay_Type pt (Nolock) ON tcg.pay_type_id = pt.pay_type_id
                                                             AND pt.is_deleted = 0
              LEFT JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON ps.eor_employee_id = ee.eor_employee_id
                                                                 AND ee.is_deleted = 0
              LEFT JOIN [CapsPay].Eo_Eor_Employee_Master emast (Nolock) ON ee.eor_employee_master_id = emast.eor_employee_master_id
                                                                           AND emast.is_deleted = 0
              LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON tcg.schedule_occupation_id = hgSchOcc.schedule_occupation_id
              LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                                AND hgSch.is_deleted = 0
              LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                        AND hgUnCon.is_deleted = 0
              LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
                                                                  AND uloc.is_deleted = 0
              LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                                 AND clt.is_deleted = 0
              LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
                                                                   AND emt.is_deleted = 0
              LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
                                                                        AND corp.is_deleted = 0
			  
             -- WHERE ig.is_sent_to_accounting = 1 AND ig.invoice_group_id = @P_Invoice_group_id_from 
             ) agg
      GROUP  BY
        eor_id,
        invoice_group_id,
        invoice_id,
        invoice_num,
--        client_id,
        office_id,
--        project_id,
--        cc_prodco,
--        cc_project,
        client_parent_id

	  UPDATE inv
	  SET
		inv.idClient = proj.client_id,
		inv.idProject = proj.project_id,
		inv.cc_prodco = cli.cc_prodco,
		inv.cc_project = proj.cc_project
	  FROM #rp_invoice_to_am inv
	  JOIN [CapsPay].cl_project proj
		ON inv.idProject = proj.project_id
		AND proj.is_deleted = 0
	  JOIN [CapsPay].cl_client cli
		ON proj.client_id = cli.client_id
		AND cli.is_deleted = 0



      UPDATE #rp_invoice_to_am
      SET    is_virtual_office = office_remit.[is_virtual_office],
             #rp_invoice_to_am.process_center_name = LEFT(office_remit.process_center_name, 45),
             #rp_invoice_to_am.addr_line_1 = LEFT(clAddr.[addr_line_1], 45),
             #rp_invoice_to_am.addr_line_2 = LEFT(clAddr.[addr_line_2], 45),
             #rp_invoice_to_am.addr_city = LEFT(clAddr.[city], 45),
             #rp_invoice_to_am.addr_state = LEFT(clAddr.[state], 15),
             #rp_invoice_to_am.addr_zip = LEFT(clAddr.[zip], 10),
             addr_country = LEFT(clAddr.[country], 25),
             #rp_invoice_to_am.phone = LEFT(clAddr.[phone1], 20),
             #rp_invoice_to_am.fax = LEFT(clAddr.[fax], 20),
             #rp_invoice_to_am.email = LEFT(clAddr.[email], 35),
             #rp_invoice_to_am.remit_process_center_name = LEFT(office_remit.[process_center_name], 45),
             #rp_invoice_to_am.remit_addr_line_1 = LEFT(office_remit.[addr_line_1], 45),
             #rp_invoice_to_am.remit_addr_line_2 = LEFT(office_remit.[addr_line_2], 45),
             #rp_invoice_to_am.remit_addr_city = LEFT(office_remit.[addr_city], 45),
             #rp_invoice_to_am.remit_addr_state = LEFT(office_remit.[addr_state], 15),
             #rp_invoice_to_am.remit_addr_zip = LEFT(office_remit.[addr_zip], 10),
             #rp_invoice_to_am.remit_country = LEFT(office_remit.[addr_country], 25),
             #rp_invoice_to_am.remit_phone = LEFT(office_remit.[phone], 20),
             #rp_invoice_to_am.remit_fax = LEFT(office_remit.[fax], 20),
             #rp_invoice_to_am.remit_email = ''
      FROM   #rp_invoice_to_am inv (Nolock)
             LEFT JOIN [CapsPay].Pa_Batch ba (Nolock) ON ba.invoice_id = inv.idinvoice
                                                         AND ba.is_deleted = 0
             LEFT JOIN [CapsPay].Cl_Client_Billing_Contact clAddr  (NOLOCK) ON inv.idclient = clAddr.client_id
                                                                     AND clAddr.addr_type = 'P'
                                                                     AND clAddr.is_deleted = 0
             LEFT JOIN [CapsPay].Ax_Office office_remit  (NOLOCK) ON inv.idoffice = office_remit.office_id
                                                           AND office_remit.is_deleted = 0

      UPDATE #rp_invoice_to_am
      SET    #rp_invoice_to_am.am_customer_num = cli.[am_customer_num],
             #rp_invoice_to_am.client_name = LEFT(cli.client_name, 45),
             #rp_invoice_to_am.client_type = LEFT(clt.client_type, 20),
             #rp_invoice_to_am.billto_addr_line_1 = LEFT(con.addr_line_1, 40),
             #rp_invoice_to_am.billto_addr_line_2 = LEFT(con.addr_line_2, 40),
             #rp_invoice_to_am.billto_addr_city = LEFT(con.city, 20),
             #rp_invoice_to_am.billto_addr_state = LEFT(con.state, 15),
             #rp_invoice_to_am.billto_addr_zip = LEFT(con.zip, 10),
             #rp_invoice_to_am.billto_addr_country = LEFT(con.country, 25),
             #rp_invoice_to_am.billto_contact = LEFT(concat(con.contact_first_name, SPACE(1), con.contact_last_name, ', ', con.contact_title), 60),
             #rp_invoice_to_am.proj_name = proj.proj_name,
             #rp_invoice_to_am.job_number = proj.job_number,
             #rp_invoice_to_am.credit_terms = COALESCE(CASE
                                                         WHEN LEN(RTRIM(LTRIM(proj.credit_terms))) = 0 THEN
                                                           NULL
                                                         ELSE
                                                           proj.credit_terms
                                                       END, cli.credit_terms),
             #rp_invoice_to_am.credit_limit = cli.credit_limit,
             #rp_invoice_to_am.username = LEFT(concat(isnull(Sys_Security_User.first_name, ''), ' ', isnull(Sys_Security_User.last_name, '')), 100),
             #rp_invoice_to_am.accountmate_db = Aa_Eor.accountmate_db,
             #rp_invoice_to_am.logo_path = Aa_Eor.logo_path,
             #rp_invoice_to_am.comment = '' ,
             #rp_invoice_to_am.idproduct_line = Ax_Product_Line.product_line_id,
             #rp_invoice_to_am.product_line = Ax_Product_Line.product_line,
             #rp_invoice_to_am.acct_mask = Ax_Product_Line.acct_mask
      FROM   #rp_invoice_to_am inv
             JOIN [CapsPay].Cl_Client_Billing_Contact con  (NOLOCK) ON inv.idclient = con.client_id
                                                             AND con.is_deleted = 0
             JOIN [CapsPay].Cl_Client cli  (NOLOCK) ON inv.idclient = cli.client_id
                                   AND cli.is_deleted = 0
             JOIN [CapsPay].Cl_Client_Type clt  (NOLOCK) ON cli.client_type_id = clt.client_type_id
                                        AND clt.is_deleted = 0
             JOIN [CapsPay].Cl_Project proj  (NOLOCK) ON inv.idproject = proj.project_id
                                     AND proj.is_deleted = 0
             JOIN [CapsPay].Ax_Product_Line  (NOLOCK) ON cli.product_line_id = Ax_Product_Line.product_line_id
             JOIN [CapsPay].Aa_Eor  (NOLOCK) ON inv.ideor = Aa_Eor.eor_id
                            AND Aa_Eor.is_deleted = 0
             LEFT JOIN [CapsPay].Sys_Security_User  (NOLOCK) ON security_user_id = @P_User_Id;





      UPDATE #rp_invoice_to_am
      SET    #rp_invoice_to_am.cpcustno = cli.am_customer_num
      FROM   #rp_invoice_to_am inv (NOLOCK)
             JOIN [CapsPay].Cl_Client cli  (NOLOCK) ON inv.client_parent_id = cli.client_id
      WHERE  inv.client_parent_id IS NOT NULL;

      UPDATE #rp_invoice_to_am
      SET    #rp_invoice_to_am.due_date = agg.due_date,
             #rp_invoice_to_am.pay_date = agg.pay_date,
             #rp_invoice_to_am.min_work_date = agg.min_work_date,
             #rp_invoice_to_am.max_work_date = agg.max_work_date
      FROM   #rp_invoice_to_am
             JOIN (SELECT    #rp_Invoice_To_Am.idinvoice_group,
                             MAX(ba.due_date) due_date,
                             MAX(ig.pay_date) pay_date,
                             MIN(tcd.[g_date]) min_work_date,
                             MAX(tcd.[g_date]) max_work_date
                   FROM      #rp_invoice_to_am (NOLOCK)
                   JOIN      [CapsPay].Pr_Invoice_Group ig  (NOLOCK) ON #rp_Invoice_To_Am.idinvoice_group = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
                   JOIN      [CapsPay].Pr_Invoice inv  (NOLOCK) ON #rp_Invoice_To_Am.idinvoice_group = inv.invoice_group_id
											   AND #rp_invoice_to_am.idinvoice = inv.invoice_id
                                               AND inv.is_deleted = 0
                   JOIN      [CapsPay].Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                            AND ba.is_deleted = 0
                   LEFT JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON ba.batch_id = tch.batch_id
                                                       AND tch.is_deleted = 0
                   LEFT JOIN [CapsPay].Tc_Timecard_Day tcd  (NOLOCK) ON tch.timecard_header_id = tcd.timecard_header_id
                                                    AND tch.is_deleted = 0
                   GROUP     BY
                    #rp_Invoice_To_Am.idinvoice_group) agg ON #rp_Invoice_To_Am.idinvoice_group = agg.idinvoice_group;


      /* ******************************* begin invoice detail ****************************************************** */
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
           [item_amount]        [NUMERIC] (18, 2) NULL,
           [tax_state]          [CHAR](2) NULL,
           [gl_account]         [CHAR](50) NULL,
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
           [distribution]       [DECIMAL](18, 6) NULL,
		   [Pay_Code]           [VARCHAR] (50) NULL,
		   [Type]               [VARCHAR] (50) NULL
        );
		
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
                   acct_id,
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   pay_code,
				   type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id),
                 '1' AS category,
                 1 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'Miscellaneous & Advances' AS item_type,
                 LEFT(MAX(dedType.deduction_type), 50) AS item_code,
                 LEFT(MAX(dedType.description), 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 LEFT(billing.work_state, 2) AS state,
                 '01' AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 NULL AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 SPACE(30) AS acct_id,
                 SPACE(2) AS tax_state,
                 LEFT(dedType.gl_acct_debit, 20) AS gl_acct_deduction,
				 -- LEFT(dedType.gl_acct, 20) AS gl_acct_deduction,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
				 LEFT(dedType.gl_acct_debit, 20) AS gl_acct_deduction,
                 -- LEFT(dedType.gl_acct, 20) AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 dedType.Deduction_Type,
				 'DED'
      FROM       #tmpkeys (Nolock)
      JOIN       [CapsPay].Pa_Batch batch (Nolock) ON #tmpkeys.invoice_id = batch.invoice_id
                                                      AND batch.is_deleted = 0
      JOIN       [CapsPay].Pr_Invoice (Nolock) ON batch.invoice_id = Pr_Invoice.invoice_id
                                                  AND Pr_Invoice.is_deleted = 0
                                                  AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header TCH (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Billing_Deduction billing (Nolock) ON tch.timecard_header_id = billing.timecard_header_id
                                                                             AND billing.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Deduction_Type dedType (Nolock) ON billing.deduction_type_id = dedType.deduction_type_id
      WHERE      batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        dedType.description,
		dedType.deduction_type,
        billing.deduction_type_id,
        dedType.gl_acct_debit,
        batch.invoice_id,
        -- batch.batch_id,
        billing.work_state;



      INSERT #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              item_type,
              item_code,
              item_description,
              state,
              sort_order,
              billed_on,
              item_amount,
              tax_state,
              gl_account,
              rev_gl_acct,
              exp_gl_acct,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              invoice_group_id,
              acct_id,
              distribution,
			  pay_code,
			  type)
      SELECT    inv.invoice_id,
                MAX(ba.batch_id) batch_id,
                '1' AS category,
                1 AS category_order,
                'Miscellaneous & Advances' AS item_type,
                et.expense_code AS item_code,
                et.expense_description AS item_description,
                SPACE(2) AS state,
                '01' AS sort_order,
                SUM(isnull(tcb.expense_quantity, 0)) AS billed_on,
                -ROUND(SUM(isnull(tcb.expense_amount, 0)), 2) AS item_amount,
                SPACE(2) AS tax_state,
                COALESCE(tcb.rev_mask, tcb.rev_mask_corp, '4750-00-00') AS rev_mask,
                COALESCE(tcb.rev_mask, tcb.rev_mask_corp, '4750-00-00') AS rev_mask,
                COALESCE(tcb.exp_mask, tcb.exp_mask_corp, '6850-00-00') AS exp_mask,
                COALESCE(tcb.rev_mask_corp, tcb.rev_mask) AS rev_mask_corp,
                COALESCE(tcb.exp_mask_corp, tcb.exp_mask) AS exp_mask_corp,
                '0000-00-00' AS gl_acct_deduction,
                '0000-00-00' AS lia_gl_acct,
                ig.invoice_group_id,
                NULL AS acct_id,
                NULL AS distribution,
				et.expense_code,
				'DED'
      FROM      #tmpkeys (Nolock)
      JOIN      [CapsPay].Pr_Invoice_Group ig (Nolock) ON #tmpkeys.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
      JOIN      [CapsPay].Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
													 AND #tmpkeys.Invoice_Id = inv.invoice_Id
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
															 AND tch.Timecard_Type_Id <> 5 -- #17409, exclude HRC timecard Tc_Expenses
      JOIN      [CapsPay].vw_Tc_Expense tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                     AND tcb.is_deleted = 0
      LEFT JOIN [CapsPay].As_Expense_Definition et (Nolock) ON tcb.expense_definition_id = et.expense_definition_id
                                                               AND et.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON ps.eor_employee_id = ee.eor_employee_id
                                                         AND ee.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee_Master emast (Nolock) ON ee.eor_employee_master_id = emast.eor_employee_master_id
                                                                   AND emast.is_deleted = 0
      LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                         AND clt.is_deleted = 0
      LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
                                                           AND emt.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
                                                                AND corp.is_deleted = 0
      GROUP     BY
        inv.invoice_id,
        -- ba.batch_id,
        ig.invoice_group_id,
        et.expense_code,
        et.expense_description,
        et.expense_definition_id,
        tcb.rev_mask,
        tcb.exp_mask,
        tcb.rev_mask_corp,
        tcb.exp_mask_corp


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
              tax_state,
              gl_account,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 1 AS category,
                 1 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'Taxable' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'taxable_gross' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull((COALESCE(tcg.rev_mask, tcg.rev_mask_corp, '4010-00-00')), '4010-00-00') AS rev_mask,
                 isnull((tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull((tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull((tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull((tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		payType.pay_type,
        -- batch.batch_id,
        isnull((COALESCE(tcg.rev_mask, tcg.rev_mask_corp, '4010-00-00')), '4010-00-00'),
        isnull((tcg.rev_mask), '4010-00-00'),
        isnull((tcg.exp_mask), '5110-00-00'),
        isnull((tcg.rev_mask_corp), '4750-00-00'),
        isnull((tcg.exp_mask_corp), '6850-00-00')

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 1 AS category,
                 2 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'Taxable' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'taxable_vacation' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 1
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        payType.Pay_Type,
        --tcg.work_state,
        --payType.pay_type_id,
        batch.invoice_id
		-- , batch.batch_id
		;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 1 AS category,
                 3 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'Taxable' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'taxable_holiday' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 1
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.Pay_Type,
        batch.invoice_id
		-- , batch.batch_id
		;
		-- ---------------------------------------------------------------------------------------------------------------------------------------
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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 1 AS category,
                 2 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'Corporate' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'corporate_vacation' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.pay_type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type = 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        -- payType.is_taxable = 1               AND 
        payType.is_vacation = 1
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.pay_type,
        batch.invoice_id
		-- ,  batch.batch_id;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 1 AS category,
                 1 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'Corporate' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'corporate_gross' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.pay_type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type = 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.pay_type,
        batch.invoice_id
		-- ,         batch.batch_id;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 1 AS category,
                 3 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'Corporate' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'corporate_holiday' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.pay_type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type = 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        -- payType.is_taxable = 0 AND 
        payType.is_vacation = 0
        AND payType.is_holiday = 1
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.pay_type,
        batch.invoice_id
		-- , batch.batch_id;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id),
                 1 AS category,
                 4 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'Miscellaneous & Advances' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 MAX(payType.description) AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 tcg.work_state AS state,
                 isnull(MAX(COALESCE(tcg.rev_mask, tcg.rev_mask_corp, '4010-00-00')), '4010-00-00') AS rev_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 tcg.work_state AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.pay_type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
		AND payType.is_Deleted = 0
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
		and unLocal.is_Deleted = 0
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 0
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
      GROUP      BY
        tch.timecard_header_id,
        unLocal.description,
        payType.description,
        tcg.work_state,
        -- payType.pay_type_id,
		payType.pay_type,
        batch.invoice_id
		-- , batch.batch_id
		;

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
                   gl_account,
                   sort_order,
                   billed_on,
                   calc_rate,
                   rate_type,
                   item_amount,
                   tax_state,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
			       Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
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
                 isnull(MAX(COALESCE(other.rev_mask, other.rev_mask_corp, '4010-00-00')), '4010-00-00') AS rev_mask,
                 other.sort_order AS sort_order,
                 SUM(isnull(other.other_pay_total_gross, 0)) AS billed_on,
                 CONVERT(DECIMAL(18, 4), 0.00) AS calc_rate,
                 NULL AS rate_type,
                 -ROUND(SUM(isnull(other.other_pay_total_gross, 0)), 2) AS amount,
                 MAX(other.work_state) AS tax_state,
                 isnull(MAX(other.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(other.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(other.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(other.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
 				 other_pay.other_pay_code,
  			     'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON #tmpkeys.invoice_id = batch.invoice_id
                                                    AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON batch.batch_id = tch.batch_id
                                                            AND tch.is_deleted = 0
      INNER JOIN [CapsPay].vw_Tc_Other_Pay other (Nolock) ON tcH.timecard_header_id = other.timecard_header_id
                                                        AND other.is_deleted = 0
      INNER JOIN [CapsPay].As_Other_Pay_Definition other_pay (Nolock) ON other.other_pay_definition_id = other_pay.other_pay_definition_id
			AND other_pay.is_deleted = 0
      LEFT JOIN  [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON other.schedule_occupation_id = hgSchOcc.schedule_occupation_id
			AND hgSchOcc.is_deleted = 0
      LEFT JOIN  [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                         AND hgSch.is_deleted = 0
      LEFT JOIN  [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                 AND hgUnCon.is_deleted = 0
      LEFT JOIN  [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
                                                           AND uloc.is_deleted = 0
      WHERE      (other.is_misc = 1
                   OR other.is_taxable = 1)
                 AND batch.is_deleted = 0
      GROUP      BY
		#tmpkeys.invoice_group_id,
        batch.invoice_id,
        -- batch.batch_id,
		other_pay.other_pay_code,
        other_pay.[other_pay_definition_id],
        other_pay.description,
        other.sort_order

      INSERT #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              item_type,
              item_code,
              item_description,
              union_name,
              sort_order,
              billed_on,
              item_amount,
              tax_state,
              gl_account,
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
              distribution,
			  Pay_Code,
			  Type)
      SELECT     inv.invoice_id,
                 0 AS batch_id,
                 2 AS category,
                 1 AS category_order,
                 'Union Fringes' AS item_type,
                 MAX(frType.fringe_sub_type) AS item_code,
                 uloc.description AS item_description,
                 uloc.description AS union_name,
                 MAX(frType.print_order) AS sort_order,
                 SUM(isnull(tcb.fringe_quantity, 0)) AS billed_on,
                 -ROUND(SUM(isnull(tcb.fringe_amount, 0)), 2) AS item_amount,
                 SPACE(2) AS tax_state,
                 frType.lia_gl_acct AS gl_account,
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
                 NULL AS distribution,
 				 frType.fringe_type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch ba (Nolock) ON #tmpkeys.invoice_id = ba.invoice_id
                                                 AND ba.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Invoice inv (Nolock)
      -- ON ig.invoice_group_id = inv.invoice_group_id                                                      AND ig.is_deleted = 0                                                      AND inv.is_deleted = 0
      ON ba.invoice_id = inv.invoice_id
         AND ba.is_deleted = 0
         AND inv.is_deleted = 0
      JOIN       [CapsPay].Cl_Project proj (Nolock) ON ba.project_id = proj.project_id
                                                       AND proj.is_deleted = 0
      JOIN       [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                     AND cli.is_deleted = 0
      JOIN       [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                              AND tch.is_deleted = 0
      JOIN       [CapsPay].Tc_Fringe tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                     AND tcb.is_deleted = 0
      JOIN       [Capspay].Fr_Fringe_Line frLine (Nolock) ON tcb.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                             AND frLine.is_bill_to_client = 1
                                                             AND frline.is_deleted = 0 AND frLine.Is_Info_Only=0
      JOIN       [Capspay].Fr_Fringe_Type frType (Nolock) ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                             AND frType.is_deleted = 0
      LEFT JOIN  [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON tcb.schedule_occupation_id = hgSchOcc.schedule_occupation_id
		and hgSchOcc.is_deleted = 0
      LEFT JOIN  [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                         AND hgSch.is_deleted = 0
      LEFT JOIN  [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                 AND hgUnCon.is_deleted = 0
      LEFT JOIN  [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
		and uloc.is_deleted = 0
      GROUP      BY
        inv.invoice_id,
        inv.invoice_group_id,
        uloc.description,
        frType.lia_gl_acct,
		frType.Fringe_Type
      ORDER      BY
        uloc.description

		-- select * from capspay.fr_fringe_type where is_deleted = 0

	/* 2017-04-29 */
	UPDATE #tmpTx SET #tmpTx.lia_gl_acct = '4850-00-00', #tmpTx.gl_account = '4850-00-00' FROM #tmpTx JOIN #tmpbatch_types ON #tmpTx.invoice_id = #tmpbatch_types.invoice_id WHERE #tmpTx.item_type = 'Union Fringes' AND #tmpTx.lia_gl_acct = '2640-00-00' AND #tmpbatch_types.batch_type NOT IN ('Adjustment', 'FeeOnly', 'Reissue-Checks');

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
                   gl_account,
                   sort_order,
                   billed_on,
                   calc_rate,
                   rate_type,
                   item_amount,
                   tax_state,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
			       Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) as batch_id,
                 4 AS category,
                 0 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'Employer Taxes' AS item_type,
                 LEFT(taxType.tax_type, 50) AS item_code,
                 LEFT(taxType.description, 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 billing.work_state AS state,
                 taxType.rev_gl_acct AS gl_account,
                 '01' AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 NULL AS calc_rate,
                 '' AS rate_type,
                 -ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 billing.work_state AS tax_state,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 taxType.lia_gl_acct AS lia_gl_acct,
                 taxType.rev_gl_acct AS rev_gl_acct,
                 taxType.exp_gl_acct AS exp_gl_acct,
				 taxType.Mastertax_Code,
				 'TAX'
      FROM       #tmpkeys (NOLOCK)
      INNER JOIN [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Billing_Tax billing  (NOLOCK) ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType  (NOLOCK) ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      WHERE      batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        taxType.description,
        billing.work_state,
        taxType.tax_type_id,
        batch.invoice_id,
        -- batch.batch_id,
		taxType.Mastertax_Code,
        taxType.tax_type,
        taxType.lia_gl_acct,
        taxType.rev_gl_acct,
        taxType.exp_gl_acct;

      INSERT INTO #tmptx
                  ([invoice_id],-- [int] NULL,
                   [batch_id],
                   [category],-- [char](50) NULL,
                   [category_order],-- [int] NULL,
                   [item_type],-- [char](50) NULL,
                   [item_description],-- [varchar](max) NULL,
                   [sort_order],-- [char](10) NULL,
                   [item_amount],-- [money] NULL,
                   [state],-- [char](2) NULL,
                   [gl_account],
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
                   [distribution], -- [decimal](18, 6) NULL
				   [Pay_Code],
				   [Type]
      )
      SELECT inv.invoice_id,
             0 AS batch_id,
             '5' AS category,
             2 AS category_order,
             'Employer Fringes' AS item_type,
             LEFT(concat('Workers Compensation - ', LEFT(isnull(tcb.work_state, ''), 3)), 50) AS item_description,
             tcb.work_state AS sort_order,
             -ROUND(SUM(isnull(tcb.amount, 0)), 2) AS item_amount,
             LEFT(tcb.work_state, 3) AS state,
             '4310-00-00' AS gl_account,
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
             NULL AS distribution,
			 wcode.wc_code,
			 'WORKCOMP'
      FROM   #tmpkeys
      JOIN   [CapsPay].Pr_Invoice_Group ig (Nolock) ON #tmpkeys.invoice_group_id = ig.invoice_group_id
                                                       AND ig.is_deleted = 0
      JOIN   [CapsPay].Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                  AND ig.is_deleted = 0
                                                  AND inv.is_deleted = 0
												  AND #tmpkeys.invoice_id = inv.invoice_id
      JOIN   [CapsPay].Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                               AND ba.is_deleted = 0
      JOIN   [CapsPay].Ps_Pay_Sheet ps (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                   AND ps.is_deleted = 0
      JOIN   [CapsPay].Tc_Timecard_Header tch (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                          AND tch.is_deleted = 0
                                                          AND ba.batch_id = tch.batch_id
                                                          AND ba.is_deleted = 0
      JOIN   [CapsPay].Tc_Timecard_Billing_Workers_Comp tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                                        AND tcb.is_deleted = 0
      JOIN   [CapsPay].Cf_Wc_Code wcode (Nolock) ON tcb.wc_code_id = wcode.wc_code_id
                                                                        AND wcode.is_deleted = 0
      GROUP  BY
        ig.invoice_group_id,
        inv.invoice_id,
        tcb.work_state,
        tcb.wc_code_id,
		wcode.Wc_Code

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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
				   Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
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
                 -ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 LEFT(billing.work_state, 2) AS tax_state,
                 gl.gl_acct AS gl_account,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 gl.gl_acct AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 feeType.Fee_Type,
				 'FEE'
      FROM       #tmpkeys (NOLOCK)
      JOIN       [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Billing_Fee billing  (NOLOCK) ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type feeType  (NOLOCK) ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
												--AND feeType.is_send_to_AR = 1	--CPAY-544
      LEFT JOIN  [CapsPay].Pr_Gl_Acct gl  (NOLOCK) ON feeType.glacct_id = gl.glacct_id
                                          AND gl.is_deleted = 0
      LEFT JOIN  [CapsPay].Su_Lookup lu  (NOLOCK) ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = COALESCE(feeType.rate_type, billing.calc_by)
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        billing.line_type IN ('F', 'R')
        AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        COALESCE(billing.description, feeType.description),
        billing.work_state,
        billing.fee_type_id,
        gl.gl_acct,
        billing.fr_fringe_line_id,
        batch.invoice_id,
        -- batch.batch_id,
	    feeType.Fee_Type,
        lu.description,
        feeType.rate_type;

/*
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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   pay_code,
				   type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) batch_id,
                 '6' AS category,
                 1 AS category_order,
                 0 AS Pay_Card_Id,
                 0 AS timecard_header_id,
                 'Handling Fees' AS item_type,
                 LEFT(MAX(feeType.fee_type), 50) AS item_code,
                 LEFT(CONCAT(feeType.description, SPACE(50)) , 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 SPACE(2) AS state,
                 LEFT(MAX(feeType.fee_type), 10) AS sort_order,
                 0.00 AS billed_on,
                 0.00 AS calc_rate,
                 SPACE(10) AS rate_type,
                 -ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 SPACE(2) AS tax_state,
                 gl.gl_acct AS gl_account,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 gl.gl_acct AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 feeType.Fee_Type,
				 'FEE'
      FROM       #tmpkeys (NOLOCK)
      JOIN       [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch_Fee billing  (NOLOCK) ON batch.batch_id = billing.batch_id
                                                            AND billing.is_deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type feeType  (NOLOCK) ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
												--AND feeType.is_send_to_AR = 1	--CPAY-544
      LEFT JOIN  [CapsPay].Pr_Gl_Acct gl  (NOLOCK) ON feeType.glacct_id = gl.glacct_id
                                          AND gl.is_deleted = 0
      LEFT JOIN  [CapsPay].Su_Lookup lu  (NOLOCK) ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = feeType.rate_type
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
		 batch.is_deleted = 0
      GROUP      BY
	    feeType.Fee_Type,
        feeType.description,
        billing.fee_type_id,
        gl.gl_acct,
        batch.invoice_id,
        -- batch.batch_id,
        lu.description,
        feeType.rate_type;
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
              tax_state,
              gl_account,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) batch_id,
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
                 COALESCE(CASE
                            WHEN (clientfee.rate != 0) THEN
                              clientfee.rate
                            ELSE
                              NULL
                          END, feeType.rate) AS actual_rate,
                 LEFT(COALESCE(feeType.rate_type, billing.calc_by), 10) AS rate_type,
                 -ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 SPACE(2) AS tax_state,
                 LEFT(gl.gl_acct, 20) AS gl_account,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 LEFT(gl.gl_acct, 20) AS lia_gl_acct,
                 LEFT(gl.gl_acct, 20) AS rev_gl_acct,
                 LEFT(gl.gl_acct, 20) AS exp_gl_acct,
				 feeType.Fee_Type,
				 'FEE'
      FROM       #tmpkeys (NOLOCK)
      INNER JOIN [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch_Billing billing  (NOLOCK) ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type feeType  (NOLOCK) ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
												--AND feeType.is_send_to_AR = 1	--CPAY-544
      INNER JOIN [CapsPay].Cl_Project proj  (NOLOCK) ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Gl_Acct] gl  (NOLOCK) ON feetype.glacct_id = gl.glacct_id
                                              AND gl.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = #tmpkeys.Invoice_Group_Id
	  AND ig.Is_Deleted=0
      LEFT JOIN  [CapsPay].Cl_Client_Fee clientfee  (NOLOCK) ON proj.client_id = clientfee.client_id
                                                    AND billing.fee_type_id = clientfee.fee_type_id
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
      --WHERE      batch.invoice_id = @P_Invoice_Id
      --           AND batch.is_deleted = 0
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
        -- batch.batch_id,
        feeType.fee_type,
        gl.gl_acct;


	  /* TICKET #6077 begin */
	  /* taxable gross */
      SELECT #tmpkeys.eor_id, 
				#tmpkeys.invoice_id, 
				MAX(batch.batch_id) AS batch_id,
				SUM(tcg.g_gross) g_gross,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id) AS timecard_header_id,
                 MAX(payType.pay_type) AS item_code,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 MAX(isnull((COALESCE(tcg.rev_mask, tcg.rev_mask_corp, '4010-00-00')), '4010-00-00')) AS gl_account,
                 MAX(isnull((tcg.rev_mask), '4010-00-00')) AS rev_mask,
                 MAX(isnull((tcg.exp_mask), '5110-00-00')) AS exp_mask,
                 MAX(isnull((tcg.rev_mask_corp), '4750-00-00')) AS rev_mask_corp,
                 MAX(isnull((tcg.exp_mask_corp), '6850-00-00')) AS exp_mask_corp
	  INTO #t_swrg
      FROM       #tmpkeys (Nolock)
      INNER JOIN [capspay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [Capspay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id =COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY #tmpkeys.eor_id, #tmpkeys.invoice_id;


      SELECT #tmpkeys.eor_id, #tmpkeys.invoice_id, MAX(ISNULL(ft.caps_sw_rate, 0)) as caps_sw_rate, MAX(ISNULL(ft.pai_sw_rate, 0)) as pai_sw_rate,
	  gldb.Gl_Acct as debit_gl_acct, glcr.Gl_Acct as credit_gl_acct, MAX(ft.fee_type) AS fee_type
	  INTO #t_swrr
      FROM       #tmpkeys (Nolock)
      INNER JOIN [capspay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [Capspay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
	  INNER JOIN [CapsPay].Tc_Timecard_Billing_Fee f (NOLOCK) ON f.Timecard_Header_Id = tcg.Timecard_Header_Id
									AND f.is_deleted = 0
									AND tcg.is_deleted = 0
	  INNER JOIN [CapsPay].Cf_Fee_Type ft (NOLOCK) on f.fee_type_id = ft.fee_type_id
								    AND ft.is_deleted = 0
									--AND ft.is_send_to_AR = 1	--CPAY-544
									AND (ISNULL(ft.caps_sw_rate, 0) != 0 OR ISNULL(ft.pai_sw_rate, 0) != 0)
      INNER JOIN [CapsPay].[Pr_Gl_Acct] gldb  (NOLOCK) ON ft.[Debit_Glacct_Id] = gldb.glacct_id
                                              AND gldb.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Gl_Acct] glcr  (NOLOCK) ON ft.[Credit_Glacct_Id] = glcr.glacct_id
                                              AND glcr.is_deleted = 0
      WHERE      
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY #tmpkeys.eor_id, #tmpkeys.invoice_id, gldb.Gl_Acct, glcr.Gl_Acct; -- ISNULL(ft.caps_sw_rate, 0), ISNULL(ft.pai_sw_rate, 0)

	  
      SELECT inv.invoice_num, #t_swrg.invoice_id, #t_swrg.batch_id, #t_swrg.g_gross, ROUND(CASE WHEN #t_swrg.eor_id = 3 THEN pai_sw_rate ELSE caps_sw_rate END * #t_swrg.g_gross / 100.0, 2) AS sw_rev, 
	  CASE WHEN #t_swrg.Eor_Id = 3 THEN pai_sw_rate ELSE caps_sw_rate END as calc_rate,
	  'Revenue Recognition' AS item_description,
	  #t_swrr.debit_gl_acct, #t_swrr.credit_gl_acct, #t_swrr.fee_type,
      Pay_Card_Id,
      timecard_header_id,
      item_code,
      union_name,
      contract_type,
      contract_name,
      schedule_code,
	  state as work_state,
      state,
      sort_order,
      billed_on,
      calc_rate as pay_rate,
      gl_account,
      rev_mask,
      exp_mask,
      rev_mask_corp,
      exp_mask_corp
	  INTO #t_swr
	  FROM       #t_swrg (Nolock)
	  INNER JOIN #t_swrr (NOLOCK) ON  #t_swrg.Invoice_Id = #t_swrr.Invoice_Id
	  INNER JOIN [CapsPay].Pr_Invoice inv (NOLOCK)
	  ON #t_swrg.Invoice_Id = inv.Invoice_Id
	  AND inv.is_deleted = 0
	  
	  /* debit */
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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
				   Type)
      SELECT     #t_swr.invoice_id,
                 #t_swr.batch_id AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 #t_swr.Pay_Card_Id AS Pay_Card_Id,
                 #t_swr.timecard_header_id as timecard_header_id,
                 'Handling Fees' AS item_type,
                 LEFT((#t_swr.fee_type), 50) AS item_code,
                 LEFT(COALESCE('Revenue Recognition', #t_swr.item_description), 50) AS item_description,
                 #t_swr.union_name AS union_name,
                 #t_swr.contract_type AS contract_type,
                 #t_swr.contract_name AS contract_name,
                 NULL AS schedule_code,
                 LEFT(#t_swr.state, 2) AS state,
                 LEFT((#t_swr.fee_type), 10) AS sort_order,
                 (isnull(#t_swr.g_gross, 0)) AS billed_on,
                 #t_swr.calc_rate AS calc_rate,
                 LEFT(COALESCE('P', 'P'), 10) AS rate_type,
                 #t_swr.sw_rev AS item_amount,
                 LEFT(#t_swr.work_state, 2) AS tax_state,
                 #t_swr.debit_gl_acct AS gl_account,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 #t_swr.debit_gl_acct AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 'REV RECOG',
				 'REV RECOG'
      FROM       #t_swr (NOLOCK);



	  /* credit */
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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
			       Pay_Code,
			       Type)
      SELECT     #t_swr.invoice_id,
                 #t_swr.batch_id AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 #t_swr.Pay_Card_Id AS Pay_Card_Id,
                 #t_swr.timecard_header_id,
                 'Handling Fees' AS item_type,
                 #t_swr.fee_type AS item_code,
                 LEFT(COALESCE('Revenue Recognition', #t_swr.item_description), 50) AS item_description,
                 #t_swr.union_name AS union_name,
                 #t_swr.contract_type AS contract_type,
                 #t_swr.contract_name AS contract_name,
                 NULL AS schedule_code,
                 LEFT(#t_swr.state, 2) AS state,
                 LEFT((#t_swr.fee_type), 10) AS sort_order,
                 (isnull(#t_swr.g_gross, 0)) AS billed_on,
                 #t_swr.calc_rate AS calc_rate,
                 LEFT(COALESCE('P', 'P'), 10) AS rate_type,
                 -(#t_swr.sw_rev) AS item_amount,
                 LEFT(#t_swr.work_state, 2) AS tax_state,
                 #t_swr.credit_gl_acct AS gl_account,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 #t_swr.credit_gl_acct AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 'REV RECOG',
				 'REV RECOG'
      FROM       #t_swr (NOLOCK);
	  /* TICKET #6077 end */

	  /* ticket hf handling fee #rebate begin */
	  -- BMP HF:  AND ft.fee_type IN ('HFGCBMP','HFGCF')
	  -- everyone AND  ft.fee_type IN ('HFDP','HFG','HFGC','HFT','HFTG','HFS','HFGCBMP','HFGCF')
	  -- corp  ft.fee_type IN ('HFCP', 'HFGC', 'HFT', 'HFTG')
	  /*
      SELECT #tmpkeys.eor_id, 
				#tmpkeys.invoice_id, 
				MAX(batch.batch_id) AS batch_id,
				SUM(tcg.g_gross) g_gross,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id) AS timecard_header_id,
                 MAX(payType.pay_type) AS item_code,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_gross, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 MAX(isnull((COALESCE(tcg.rev_mask, tcg.rev_mask_corp, '4010-00-00')), '4010-00-00')) AS gl_account,
                 MAX(isnull((tcg.rev_mask), '4010-00-00')) AS rev_mask,
                 MAX(isnull((tcg.exp_mask), '5110-00-00')) AS exp_mask,
                 MAX(isnull((tcg.rev_mask_corp), '4750-00-00')) AS rev_mask_corp,
                 MAX(isnull((tcg.exp_mask_corp), '6850-00-00')) AS exp_mask_corp,
				 CONVERT(DECIMAL(18, 2), 0) AS corp_hf,
				 CONVERT(INT, 0) AS corp_count
	  INTO #t_hf_rebate_gross
      FROM       #tmpkeys (Nolock)
      INNER JOIN [capspay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [Capspay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id =COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY #tmpkeys.eor_id, #tmpkeys.invoice_id;
	  */


	  /*
      SELECT     #tmpkeys.invoice_id,
                 batch.batch_id AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 NULL AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'Handling Fees' AS item_type,
                 ft.fee_type AS item_code,
                 LEFT(COALESCE('Handling Fee Rebate', ft.item_description), 50) AS item_description,
                 uloc.union_name AS union_name,
                 ct.contract_type AS contract_type,
                 con.contract_name AS contract_name,
                 sch.Schedule_Code AS schedule_code,
                 LEFT(billing.state, 2) AS state,
                 LEFT((ft.fee_type), 10) AS sort_order,
                 (isnull(billing.Amount_Billed_On, 0)) AS billed_on,
                 CONVERT(DECIMAL(16, 6), 1.00) AS calc_rate,
                 LEFT(COALESCE('P', 'P'), 10) AS rate_type,
                 (billing.Amount) AS item_amount,
                 LEFT(billing.Work_State, 2) AS tax_state,
                 '2255-00-00' AS gl_account,
                 '2255-00-00' AS rev_mask,
                 '4060-00-00' AS exp_mask,
                 '2255-00-00' AS rev_mask_corp,
                 '4060-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '2255-00-00' AS rev_gl_acct,
                 '4060-00-00' AS exp_gl_acct,
				 'HF Rebate' AS [Pay_Code],
				 'REBATE' AS [Type]
	  INTO #t_hf_rebate
      FROM       #tmpkeys (NOLOCK)
      JOIN       [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Billing_Fee billing  (NOLOCK) ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type ft  (NOLOCK) ON billing.fee_type_id = ft.fee_type_id
                                                AND ft.is_deleted = 0
												--AND ft.is_send_to_AR = 1	--CPAY-544
      LEFT JOIN  [CapsPay].Pr_Gl_Acct gl  (NOLOCK) ON ft.glacct_id = gl.glacct_id
                                          AND gl.is_deleted = 0
		LEFT JOIN [CapsPay].Hg_Schedule_Occupation hso (Nolock) ON billing.schedule_occupation_id = hso.schedule_occupation_id
		LEFT JOIN [CapsPay].Hg_Schedule sch (Nolock) ON hso.schedule_id = sch.schedule_id
														AND sch.is_deleted = 0
		LEFT JOIN [CapsPay].Hg_Union_Contract ucon (Nolock) ON sch.union_contract_id = ucon.union_contract_id
																AND ucon.is_deleted = 0
		LEFT JOIN [CapsPay].Hg_Contract con (Nolock) ON  ucon.contract_id = con.contract_id
																AND con.is_deleted = 0
		LEFT JOIN [CapsPay].Hg_Contract_Type ct (Nolock) ON ct.Contract_Type_id = con.contract_type_id
																AND ct.is_deleted = 0
		LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON ucon.union_local_id = uloc.union_local_id
															AND uloc.is_deleted = 0
															AND  ft.fee_type IN ('HFDP','HFG','HFGC','HFT','HFTG','HFS','HFGCBMP','HFGCF', 'HFCP')
		LEFT JOIN  CapsPay.Cc_Overhead_Type ot				ON ft.Overhead_Type_Id =  ot.Overhead_Type_Id	
											AND ot.overhead_type = 'HAND'
        */
		-- select * from #t_hf_rebate_gross
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 tch.pay_sheet_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'Handling Fees' AS item_type,
                 LEFT((feeType.fee_type), 50) AS item_code,
                 LEFT(CONCAT(COALESCE('Handling Fee Rebate ', 'Handling Fee Rebate '), format(ISNULL(cf.rebate_rate, 0), '0.######'), '%'), 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 LEFT(billing.work_state, 2) AS state,
                 LEFT(MAX(feeType.fee_type), 10) AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 case when isnull(cf.rate, 0) = 0 then isnull(feeType.rate, 0) end AS calc_rate,
                 LEFT(COALESCE(lu.description, feeType.rate_type), 10) AS rate_type,
                 ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 LEFT(billing.work_state, 2) AS tax_state,
                 '4060-00-00' AS gl_account, -- gl_rebate_credit.Gl_Acct AS gl_account,
                 '2255-00-00' AS rev_mask, -- gl_rebate_credit.Gl_Acct AS rev_mask,
                 '4060-00-00' AS exp_mask, -- gl_rebate_debit.Gl_Acct AS exp_mask,
                 '2255-00-00' AS rev_mask_corp, -- gl_rebate_credit.Gl_Acct AS rev_mask_corp,
                 '4060-00-00' AS exp_mask_corp, -- gl_rebate_debit.Gl_Acct AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '2255-00-00' AS rev_gl_acct, -- gl_rebate_credit.Gl_Acct AS rev_gl_acct,
                 '4060-00-00' AS exp_gl_acct , -- gl_rebate_debit.Gl_Acct AS exp_gl_acct,
				 'HF Rebate' AS [Pay_Code],
				 'REBATE' AS [Type],
				 et.employee_type,
				 CONVERT(INT, 0) AS corp_count,
				 CASE WHEN et.Employee_Type = 'CORP' THEN ROUND(SUM(isnull(billing.amount, 0)), 2) ELSE CONVERT(DECIMAL(18,2), 0) END AS corp_fee,
				 CONVERT(DECIMAL(18,2), 15.00) AS corp_discount,
				 ISNULL([rebate_rate], 0) AS [rebate_rate],
				 cli.Am_Customer_Num as customer_number,
				 cli.Client_Billing_Pool_Id,
				 CONVERT(DECIMAL(18,6), 0) AS rebate_amount,
				 CONVERT(BIGINT, 0) AS sequence_id
	  INTO #t_hf_rebate_gross
      FROM       #tmpkeys (NOLOCK)
      JOIN       [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      JOIN       [CapsPay].Cl_Project proj (NOLOCK) ON batch.project_id = proj.project_id
                                           AND proj.is_deleted = 0
      JOIN       [CapsPay].Cl_Client cli (NOLOCK) ON proj.client_id = cli.client_id
                                           AND cli.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee ee  (NOLOCK) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                   AND ee.is_deleted = 0
      INNER JOIN [CapsPay].aa_employee_type et  (NOLOCK) ON ee.employee_type_id = et.employee_type_id
													AND et.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Billing_Fee billing  (NOLOCK) ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = #tmpkeys.Invoice_Group_Id
	  AND ig.Is_Deleted=0
      INNER JOIN [CapsPay].cl_client_fee cf  (NOLOCK) ON billing.Fee_Type_Id = cf.Fee_Type_Id
															AND cf.client_id = proj.Client_Id
                                                            AND cf.is_deleted = 0
															AND ISNULL(cf.Rebate_Rate, 0) != 0
														   AND cf.Effective_Date=(SELECT MAX(fee.Effective_Date)
														  			                FROM CapsPay.Cl_Client_Fee fee
														  			                WHERE fee.Client_Fee_Id=cf.Client_Fee_Id
														  			                AND fee.Effective_Date<=ig.Pay_Date
														  			                AND (CASE WHEN fee.Expiry_Date IS NOT NULL
														  			                THEN
                                                                                     fee.Expiry_Date
														  			                 ELSE
														  			                 DATEADD(DAY,1,ig.Pay_Date)
														  			                 END )>ig.Pay_Date
														  			                AND fee.Is_Deleted=0)
      LEFT JOIN  [CapsPay].Cf_Fee_Type feeType  (NOLOCK) ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
												--AND feeType.is_send_to_AR = 1	--CPAY-544
      -- LEFT JOIN  [CapsPay].Pr_Gl_Acct gl  (NOLOCK) ON feeType.glacct_id = gl.glacct_id
      --                                    AND gl.is_deleted = 0
      --LEFT JOIN  [CapsPay].Pr_Gl_Acct gl_rebate_debit  (NOLOCK) ON feeType.[Rebate_Debit_Glacct_Id] = gl_rebate_debit.glacct_id
      --                                    AND gl_rebate_debit.is_deleted = 0
      --LEFT JOIN  [CapsPay].Pr_Gl_Acct gl_rebate_credit  (NOLOCK) ON feeType.[Rebate_Credit_Glacct_Id] = gl_rebate_credit.glacct_id
      --                                    AND gl_rebate_credit.is_deleted = 0
      LEFT JOIN  [CapsPay].Su_Lookup lu  (NOLOCK) ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = COALESCE(feeType.rate_type, billing.calc_by)
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        billing.line_type IN ('F', 'R')
        AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
		tch.pay_sheet_id,
        COALESCE(billing.description, feeType.description),
        billing.work_state,
        billing.fee_type_id,
--        gl.gl_acct,
        billing.fr_fringe_line_id,
        batch.invoice_id,
        -- batch.batch_id,
	    feeType.Fee_Type,
        lu.description,
		-- coalesce(cf.rate, feeType.rate),
		case when isnull(cf.rate, 0) = 0 then isnull(feeType.rate, 0) end,
        feeType.rate_type,
		cf.Rebate_Rate,
		cli.Am_Customer_Num,
		cli.Client_Billing_Pool_Id,
		et.Employee_Type
--		, gl.Gl_Acct,
--		gl_rebate_debit.Gl_Acct,
--		gl_rebate_credit.Gl_Acct
		;
		-- select * from  #t_hf_rebate_gross order by pay_card_id, sequence_id

	  UPDATE g
	  SET corp_discount = CASE WHEN billed_on < 0 THEN -1 ELSE 1 END * corp_discount
	  FROM #t_hf_rebate_gross g;

	  update #t_hf_rebate_gross
	  set #t_hf_rebate_gross.sequence_id = new_id.new_id
	  FROM
	  #t_hf_rebate_gross
	  join
	  (
		  select #t_hf_rebate_gross.[Pay_Card_Id], ROW_NUMBER() OVER (partition by [pay_card_id] order by [pay_card_id] asc) as new_id
			FROM #t_hf_rebate_gross
	  ) new_id
	  on #t_hf_rebate_gross.Pay_Card_Id = new_id.[Pay_Card_Id]



	  update keys
	  set corp_count = case when sequence_id = 1 then 1 ELSE 0 END
	  from #t_hf_rebate_gross keys
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
												   and keys.sequence_id = 1
      INNER JOIN [CapsPay].Eo_Eor_Employee ee  (NOLOCK) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                   AND ee.is_deleted = 0
      INNER JOIN [CapsPay].aa_employee_type et  (NOLOCK) ON ee.employee_type_id = et.employee_type_id
													AND et.is_deleted = 0
													AND et.Employee_Type = 'CORP'
	  update keys
	  set keys.corp_discount = ISNULL(keys.corp_discount, 0) * ISNULL(keys.corp_count, 0)
	  from #t_hf_rebate_gross keys
	  WHERE corp_count = 0 and sequence_id = 1

	  
	  /* all others */
	  UPDATE f
	  -- SET rebate_amount = CASE WHEN calc_rate = 0 THEN 0 ELSE (((( rebate_rate / calc_rate))) * item_amount) END
	  SET rebate_amount = CASE WHEN calc_rate = 0 THEN 0 ELSE ROUND((rebate_rate * billed_on / 100.0), 18, 2) END
	  from #t_hf_rebate_gross f


	  /* ANON & SERIAL */

	  UPDATE f
	  SET rebate_amount = CASE 
				WHEN calc_rate = 0 THEN 0 
				ELSE
					-- (((( rebate_rate / calc_rate))) * item_amount) 
					ROUND((rebate_rate * billed_on / 100.0), 18, 2)
				END
	  from #t_hf_rebate_gross f
	  WHERE customer_number in ('ANON01', 'SERI01','SERI03','ANON04','PROG01') AND employee_type != 'CORP'

	  UPDATE f
	  SET rebate_amount = CASE 
				WHEN calc_rate = 0 THEN 0 
				ELSE
					((f.corp_fee - (f.corp_count * f.corp_discount)))
				END
	  from #t_hf_rebate_gross f
	  WHERE customer_number in ('ANON01', 'SERI01','SERI03','ANON04','PROG01') AND employee_type = 'CORP'

	  /* BMP override */
	  UPDATE f
	  SET rebate_amount = CASE 
		WHEN calc_rate = 0 THEN 0
		ELSE ROUND((rebate_rate * billed_on / 100.0), 18, 2)
		-- ((rebate_rate / calc_rate) * item_amount)
	  END
	  from #t_hf_rebate_gross f
	  WHERE (Client_Billing_Pool_Id = 94 or customer_number in ('RUNW01','PALL01','CRAN05'))


	  -- select * from #tmptx where type like '%rebate%';
	  -- select * from #t_hf_rebate_gross f

	  /* debit */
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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
				   Type)
      SELECT     #t_hf_rebate_gross.invoice_id,
                 #t_hf_rebate_gross.batch_id AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 NULL AS Pay_Card_Id,
                 NULL as timecard_header_id,
                 -- 'Handling Fees' AS item_type,
				 'GL' AS item_type,
                 LEFT('Handling Fee Rebate', 50) AS item_code,
                 LEFT(COALESCE(item_description, ''), 50) AS item_description,
                 #t_hf_rebate_gross.union_name AS union_name,
                 MAX(#t_hf_rebate_gross.contract_type) AS contract_type,
                 MAX(#t_hf_rebate_gross.contract_name) AS contract_name,
                 NULL AS schedule_code,
                 LEFT('', 2) AS state,
                 LEFT(('HF Rebate'), 10) AS sort_order,
                 ROUND(SUM(isnull(#t_hf_rebate_gross.billed_on, 0)), 2) AS billed_on,
                 MAX(#t_hf_rebate_gross.calc_rate) AS calc_rate,
                 LEFT(COALESCE('P', 'P'), 10) AS rate_type,
                 -- -(SUM(isnull(#t_hf_rebate_gross.rebate_amount, 0))) AS item_amount,
				 ROUND(SUM((isnull(#t_hf_rebate_gross.rebate_amount, 0))), 2) AS item_amount,
                 LEFT('  ', 2) AS tax_state,
                 '4060-00-00' AS gl_account, -- exp_gl_acct AS gl_account,
                 '0000-00-00' AS rev_mask,
                 '4060-00-00' AS  exp_mask, --  exp_gl_acct AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '4060-00-00' AS exp_mask_corp, --  exp_gl_acct AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '4060-00-00' AS lia_gl_acct, --  exp_gl_acct AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '4060-00-00' AS exp_gl_acct, --  exp_gl_acct AS exp_gl_acct,
				 'HF Rebate',
				 'REBATE'
      FROM       #t_hf_rebate_gross (NOLOCK)
      GROUP  BY
        invoice_id,
		batch_id,
        category,
        category_order,
--        CASE
--          WHEN category = 2 THEN
            item_description,
--          ELSE
--            CASE
---              WHEN isnull(state, '') = '' THEN
--                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
---        END,
        --pay_type_id,
        --deduction_type_id,
        --#tmptx.fringe_type_id,
        --#tmptx.fr_fringe_line_id,
        --#tmptx.fee_type_id,
        --#tmptx.wc_code_id,
        --tax_type_id,
        tax_state,
--        gl_account,
--		exp_gl_acct,
        --rev_mask,
        --exp_mask,
        --rev_mask_corp,
        --exp_mask_corp,
        --gl_acct_deduction,
        --lia_gl_acct,
        --rev_gl_acct,
        --exp_gl_acct,
        category,
        category_order,
        item_type,
        sort_order,
        union_name,
        state,
        item_description,
		pay_code,
		type
      ORDER  BY
        invoice_id,
        category,
        category_order,
        sort_order,
--        CASE
--          WHEN category = 2 THEN
--            union_name
--          ELSE
--            CASE
--              WHEN isnull(state, '') = '' THEN
                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
--        END;

		-- select * from #tmptx where type like '%rebate%'
	  -- select invoice_id from capspay.pr_invoice where invoice_num =1000958795 
	  -- select batch_id from capspay.pa_batch where invoice_id = 755124
	  -- 1000958790, 1000958164 1000958795
	  -- select sum(rebate_amount) from #t_hf_rebate_gross where batch_id = 1132594
	  -- select * from #tmptxout where invoice_num =1000958795 and type = 'Rebate'
	  -- select * from #tmptx where batch_id = 1132594 and type = 'Rebate'

	  /* credit */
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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
				   Type)
      SELECT     #t_hf_rebate_gross.invoice_id,
                 #t_hf_rebate_gross.batch_id AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 NULL AS Pay_Card_Id,
                 NULL as timecard_header_id,
				 'GL' AS item_type,
                 LEFT('Handling Fee Rebate', 50) AS item_code,
                 LEFT(COALESCE(item_description, ''), 50) AS item_description,
                 #t_hf_rebate_gross.union_name AS union_name,
                 MAX(#t_hf_rebate_gross.contract_type) AS contract_type,
                 MAX(#t_hf_rebate_gross.contract_name) AS contract_name,
                 NULL AS schedule_code,
                 LEFT('', 2) AS state,
                 LEFT(('HF Rebate'), 10) AS sort_order,
                 -ROUND(SUM(isnull(#t_hf_rebate_gross.billed_on, 0)), 2) AS billed_on,
                 MAX(#t_hf_rebate_gross.calc_rate) AS calc_rate,
                 LEFT(COALESCE('P', 'P'), 10) AS rate_type,
                 -- (SUM(isnull(#t_hf_rebate_gross.rebate_amount, 0))) AS item_amount,
				 -ROUND(SUM(isnull(#t_hf_rebate_gross.rebate_amount, 0)), 2) AS item_amount,
                 LEFT('', 2) AS tax_state,
                 '2255-00-00' AS gl_account, -- rev_gl_acct AS gl_account,
                 '2255-00-00' AS rev_mask, -- rev_gl_acct AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '2255-00-00' AS rev_mask_corp, -- rev_gl_acct AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '2255-00-00' AS rev_gl_acct, -- rev_gl_acct AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 'HF Rebate',
				 'REBATE'
      FROM       #t_hf_rebate_gross (NOLOCK)
      GROUP  BY
        invoice_id,
		batch_id,
        category,
        category_order,
--        CASE
--          WHEN category = 2 THEN
            item_description,
--          ELSE
--            CASE
--              WHEN isnull(state, '') = '' THEN
--                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
--        END,
        --pay_type_id,
        --deduction_type_id,
        --#tmptx.fringe_type_id,
        --#tmptx.fr_fringe_line_id,
        --#tmptx.fee_type_id,
        --#tmptx.wc_code_id,
        --tax_type_id,
        tax_state,
--        gl_account,
--		rev_gl_acct,
        --rev_mask,
        --exp_mask,
        --rev_mask_corp,
        --exp_mask_corp,
        --gl_acct_deduction,
        --lia_gl_acct,
        --rev_gl_acct,
        --exp_gl_acct,
        category,
        category_order,
        item_type,
        sort_order,
        union_name,
        state,
        item_description,
		pay_code,
		type
      ORDER  BY
        invoice_id,
        category,
        category_order,
        sort_order,
--        CASE
--          WHEN category = 2 THEN
--            union_name
--          ELSE
--            CASE
--              WHEN isnull(state, '') = '' THEN
                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
--        END;

		-- select * from #t_hf_rebate_gross;
		-- select cf.client_fee_id, cf.rebate_rate from [CapsPay].cl_client_fee cf join capspay.Cf_Fee_Type ft on cf.Fee_Type_Id = ft.Fee_Type_Id and cf.is_deleted = 0 and ft.is_deleted = 0 and ft.Description like '%hand%'
		
	  /* ticket handling fee #rebate end */


/* begin wc w/c workers comp rebates */

	  /* ticket #rebate begin */
	  -- 'BISC02', 'DIV701', 'SMUG01', 'HBDR01'

-- select * from capspay.cl_client where client_name like '%dragon%'
	  -- BMP HF:  AND ft.fee_type IN ('HFGCBMP','HFGCF')
	  -- everyone AND  ft.fee_type IN ('HFDP','HFG','HFGC','HFT','HFTG','HFS','HFGCBMP','HFGCF')
	  -- corp  ft.fee_type IN ('HFCP', 'HFGC', 'HFT', 'HFTG')



      SELECT     #tmpkeys.invoice_id,
             batch.Batch_Id AS batch_id,
             '5' AS category,
             2 AS category_order,
             'GL' AS item_type,
			 LEFT(CONCAT(COALESCE('Workers Comp Rebate ', 'Workers Comp Rebate '), format(ISNULL(reb.rate, 0), '0.######'), '%'), 50) AS item_description,
             max(tcb.work_state) AS sort_order,
             -ROUND(SUM(isnull(tcb.amount, 0)), 2) AS item_amount,
             LEFT(MAX(tcb.work_state), 3) AS state,
            LEFT('WC Rebate', 50) AS item_code,
            MAX(uloc.Description) AS union_name,
            MAX(ct.contract_type) AS contract_type,
            MAX(con.contract_name) AS contract_name,
             reb.Gl_Acct_Debit AS gl_account,
             '0000-00-00' AS rev_mask,
             '0000-00-00' AS exp_mask,
             '0000-00-00' AS rev_mask_corp,
             '0000-00-00' AS exp_mask_corp,
             '0000-00-00' AS gl_acct_deduction,
             reb.Gl_Acct_Credit AS lia_gl_acct,
             reb.Gl_Acct_Credit AS rev_gl_acct,
             reb.Gl_Acct_Debit AS exp_gl_acct,
             #tmpkeys.invoice_group_id,
             NULL AS acct_id,
			 SUM(
			 ISNULL(
			 CASE
				WHEN cli.Am_Customer_Num = 'SMUG01' and ISNULL(tcb.Work_State, '') = 'CA' THEN ISNULL(tcb.Amount_Billed_On, 0)
				WHEN cli.Am_Customer_Num = 'SMUG01' AND ISNULL(TCB.Work_State, '') != 'CA' THEN 0
				WHEN cli.Am_Customer_Num = 'DIV701' and ISNULL(tcb.Work_State, '') = 'CA' THEN ISNULL(tcb.Amount_Billed_On, 0)
				WHEN cli.Am_Customer_Num = 'DIV701' and ISNULL(tcb.Work_State, '') != 'CA' THEN 0
				WHEN cli.Am_Customer_Num = 'BISC02' And proj.Proj_Name = 'IN-HOUSE' 
						AND occ.Wcomp_Type_Code LIKE '%CREW%' THEN ISNULL(tcb.Amount_Billed_On, 0)
				WHEN cli.Am_Customer_Num = 'BISC02' And proj.Proj_Name = 'IN-HOUSE' 
						AND occ.Wcomp_Type_Code NOT LIKE '%CREW%' THEN 0
				WHEN cli.Am_Customer_Num = 'BISC02' And proj.Proj_Name != 'IN-HOUSE' 
						THEN ISNULL(tcb.Amount_Billed_On, 0)
				ELSE ISNULL(tcb.Amount_Billed_On, 0)
			END, 0)
			 )
			 AS billed_on,
			 0 as calc_rate,
             NULL AS distribution,
			 space(20) as wc_code,
			 'WORKCOMP' as type,
				 reb.rate AS [rebate_rate],
				 cli.Am_Customer_Num as customer_number,
				 cli.Client_Billing_Pool_Id,
				 CONVERT(DECIMAL(18,6), 0) AS rebate_amount,
				 CONVERT(BIGINT, 0) AS corp_count,
				 CONVERT(BIGINT, 0) AS sequence_id,
				 'WC Rebate' as pay_code
	  INTO #t_wc_rebate_gross
      FROM       #tmpkeys (NOLOCK)
      INNER JOIN       [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN       [CapsPay].Cl_Project proj (NOLOCK) ON batch.project_id = proj.project_id
                                           AND proj.is_deleted = 0
      INNER JOIN       [CapsPay].Cl_Client cli (NOLOCK) ON proj.client_id = cli.client_id
                                           AND cli.is_deleted = 0
	  INNER JOIN [CapsPay].Cl_Client_Rebates reb (NOLOCK) ON reb.client_id = cli.client_id
										   AND reb.Rebate_Type = 'WComp'
                                           AND reb.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee ee  (NOLOCK) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                   AND ee.is_deleted = 0
      INNER JOIN [CapsPay].aa_employee_type et  (NOLOCK) ON ee.employee_type_id = et.employee_type_id
													AND et.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Billing_Workers_Comp tcb  (NOLOCK) ON tch.timecard_header_id = tcb.timecard_header_id
                                                            AND tcb.is_deleted = 0
      INNER JOIN   [CapsPay].Cf_Wc_Code wcode (Nolock) ON tcb.wc_code_id = wcode.wc_code_id
                                                                        AND wcode.is_deleted = 0
	  INNER JOIN [CapsPay].Hg_Schedule_Occupation occ ON tcb.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
	                                                                    AND occ.is_deleted = 0
	  INNER JOIN [CapsPay].Hg_Schedule sch ON sch.Schedule_Id = occ.Schedule_Id
	                                                                    AND sch.is_deleted = 0
	  INNER JOIN [CapsPay].Hg_Union_Contract ucon ON ucon.Union_Contract_Id = sch.Union_Contract_Id
	                                                                    AND ucon.is_deleted = 0
	  INNER JOIN [CapsPay].Hg_Contract con ON con.Contract_Id = ucon.Contract_Id
	                                                                    AND con.is_deleted = 0
	  INNER JOIN [CapsPay].Hg_Contract_Type ct ON con.Contract_Type_Id = ct.Contract_Type_Id
	                                                                    AND ct.is_deleted = 0
      INNER JOIN [capspay].Ax_Union_Local uloc ON uloc.Union_Local_Id = ucon.Union_Local_Id
																		AND uloc.is_deleted = 0
      WHERE   
--		cli.Am_Customer_Num in ('BISC02', 'DIV701', 'SMUG01', 'HBDR01') AND
        batch.is_deleted = 0
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.invoice_id,
		batch.batch_id,
        -- tcb.wc_code_id,
		reb.Gl_Acct_Credit,
		reb.Gl_Acct_Debit,
		reb.rate,
		cli.Am_Customer_Num,
		cli.Client_Billing_Pool_Id


	  update #t_wc_rebate_gross
	  set #t_wc_rebate_gross.sequence_id = new_id.new_id
	  FROM
	  #t_wc_rebate_gross
	  join
	  (
		  select #t_wc_rebate_gross.[Invoice_Id], ROW_NUMBER() OVER (partition by [Invoice_id] order by [Invoice_id] asc) as new_id
			FROM #t_wc_rebate_gross
	  ) new_id
	  on #t_wc_rebate_gross.Invoice_Id = new_id.[Invoice_Id]

	  UPDATE #t_wc_rebate_gross SET rebate_amount = ROUND(((ISNULL(billed_on, 0) * rebate_rate) / 100.0), 2)

--	  	  select * from #t_wc_rebate_gross


	  -- -ROUND(SUM(isnull(tcb.amount, 0)), 2)
	  /*
	  update keys
	  set corp_count = case when sequence_id = 1 then 1 ELSE 0 END
	  from #t_wc_rebate_gross keys
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
												   and keys.sequence_id = 1
      INNER JOIN [CapsPay].Eo_Eor_Employee ee  (NOLOCK) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                   AND ee.is_deleted = 0
      INNER JOIN [CapsPay].aa_employee_type et  (NOLOCK) ON ee.employee_type_id = et.employee_type_id
													AND et.is_deleted = 0
													AND et.Employee_Type = 'CORP'
	  update keys
	  set keys.corp_discount = ISNULL(keys.corp_discount, 0) * ISNULL(keys.corp_count, 0)
	  from #t_hf_rebate_gross keys
	  WHERE corp_count = 0 and sequence_id = 1
      */

	  -- select * from #tmptx where type like '%rebate%';
	  /* debit */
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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
				   Type)
      SELECT     #t_wc_rebate_gross.invoice_id,
                 #t_wc_rebate_gross.batch_id AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 NULL AS Pay_Card_Id,
                 NULL as timecard_header_id,
                 -- 'Handling Fees' AS item_type,
				 'GL' AS item_type,
                 LEFT('Workers Comp Rebate', 50) AS item_code,
                 LEFT(COALESCE(item_description, ''), 50) AS item_description,
                 #t_wc_rebate_gross.union_name AS union_name,
                 MAX(#t_wc_rebate_gross.contract_type) AS contract_type,
                 MAX(#t_wc_rebate_gross.contract_name) AS contract_name,
                 NULL AS schedule_code,
                 LEFT('', 2) AS state,
                 LEFT(('WC Rebate'), 10) AS sort_order,
                 ROUND(SUM(isnull(#t_wc_rebate_gross.billed_on, 0)), 2) AS billed_on,
                 MAX(#t_wc_rebate_gross.calc_rate) AS calc_rate,
                 LEFT(COALESCE('P', 'P'), 10) AS rate_type,
                 -- -(SUM(isnull(#t_hf_rebate_gross.rebate_amount, 0))) AS item_amount,
				 -ROUND(SUM((isnull(#t_wc_rebate_gross.rebate_amount, 0))), 2) AS item_amount,
                 LEFT('  ', 2) AS tax_state,
                 rev_gl_acct as gl_account, -- exp_gl_acct AS gl_account,
                 rev_mask,
                 '0000-00-00' as exp_mask, --  exp_gl_acct AS exp_mask,
                 rev_mask_corp,
                 '0000-00-00' as exp_mask_corp, --  exp_gl_acct AS exp_mask_corp,
                 gl_acct_deduction,
                 lia_gl_acct, --  exp_gl_acct AS lia_gl_acct,
                 rev_gl_acct,
                 '0000-00-00' as exp_gl_acct, --  exp_gl_acct AS exp_gl_acct,
				 'WC Rebate',
				 'REBATE'
      FROM       #t_wc_rebate_gross (NOLOCK)
      GROUP  BY
        invoice_id,
		batch_id,
        category,
        category_order,
--        CASE
--          WHEN category = 2 THEN
            item_description,
--          ELSE
--            CASE
---              WHEN isnull(state, '') = '' THEN
--                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
---        END,
        --pay_type_id,
        --deduction_type_id,
        --#tmptx.fringe_type_id,
        --#tmptx.fr_fringe_line_id,
        --#tmptx.fee_type_id,
        --#tmptx.wc_code_id,
        --tax_type_id,
        state,
        gl_account,
		exp_gl_acct,
        rev_mask,
        -- exp_mask,
        rev_mask_corp,
        -- exp_mask_corp,
        gl_acct_deduction,
        lia_gl_acct,
        rev_gl_acct,
        -- exp_gl_acct,
        category,
        category_order,
        item_type,
        sort_order,
        union_name,
--        state,
        item_description,
		pay_code,
		type
      ORDER  BY
        invoice_id,
        category,
        category_order,
        sort_order,
		pay_code,
		type,
--        CASE
--          WHEN category = 2 THEN
--            union_name
--          ELSE
--            CASE
--              WHEN isnull(state, '') = '' THEN
                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
--        END;

		-- select * from #tmptx where type like '%rebate%'
	  -- select invoice_id from capspay.pr_invoice where invoice_num =1000958795 
	  -- select batch_id from capspay.pa_batch where invoice_id = 755124
	  -- 1000958790, 1000958164 1000958795
	  -- select sum(rebate_amount) from #t_hf_rebate_gross where batch_id = 1132594
	  -- select * from #tmptxout where invoice_num =1000958795 and type = 'Rebate'
	  -- select * from #tmptx where batch_id = 1132594 and type = 'Rebate'

	  /* credit */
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
                   tax_state,
                   gl_account,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
				   Pay_Code,
				   Type)
      SELECT     #t_wc_rebate_gross.invoice_id,
                 #t_wc_rebate_gross.batch_id AS batch_id,
                 '6' AS category,
                 1 AS category_order,
                 NULL AS Pay_Card_Id,
                 NULL as timecard_header_id,
                 -- 'Handling Fees' AS item_type,
				 'GL' AS item_type,
                 LEFT('Workers Comp Rebate', 50) AS item_code,
                 LEFT(COALESCE(item_description, ''), 50) AS item_description,
                 #t_wc_rebate_gross.union_name AS union_name,
                 MAX(#t_wc_rebate_gross.contract_type) AS contract_type,
                 MAX(#t_wc_rebate_gross.contract_name) AS contract_name,
                 NULL AS schedule_code,
                 LEFT('', 2) AS state,
                 LEFT(('WC Rebate'), 10) AS sort_order,
                 ROUND(SUM(isnull(#t_wc_rebate_gross.billed_on, 0)), 2) AS billed_on,
                 MAX(#t_wc_rebate_gross.calc_rate) AS calc_rate,
                 LEFT(COALESCE('P', 'P'), 10) AS rate_type,
                 -- -(SUM(isnull(#t_hf_rebate_gross.rebate_amount, 0))) AS item_amount,
				 ROUND(SUM((isnull(#t_wc_rebate_gross.rebate_amount, 0))), 2) AS item_amount,
                 LEFT('  ', 2) AS tax_state,
                 exp_gl_acct as gl_account, -- exp_gl_acct AS gl_account,
                 '0000-00-00' as rev_mask,
                 exp_mask, --  exp_gl_acct AS exp_mask,
                 '0000-00-00' as rev_mask_corp,
                 exp_mask_corp, --  exp_gl_acct AS exp_mask_corp,
                 gl_acct_deduction,
                 lia_gl_acct, --  exp_gl_acct AS lia_gl_acct,
                 '0000-00-00' as rev_gl_acct,
                 exp_gl_acct, --  exp_gl_acct AS exp_gl_acct,
				 'WC Rebate',
				 'REBATE'
      FROM       #t_wc_rebate_gross (NOLOCK)
      GROUP  BY
        invoice_id,
		batch_id,
        category,
        category_order,
--        CASE
--          WHEN category = 2 THEN
            item_description,
--          ELSE
--            CASE
---              WHEN isnull(state, '') = '' THEN
--                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
---        END,
        --pay_type_id,
        --deduction_type_id,
        --#tmptx.fringe_type_id,
        --#tmptx.fr_fringe_line_id,
        --#tmptx.fee_type_id,
        --#tmptx.wc_code_id,
        --tax_type_id,
        state,
        gl_account,
		exp_gl_acct,
--        rev_mask,
        exp_mask,
--        rev_mask_corp,
        exp_mask_corp,
        gl_acct_deduction,
        lia_gl_acct,
--        rev_gl_acct,
        exp_gl_acct,
        category,
        category_order,
        item_type,
        sort_order,
        union_name,
  --      state,
        item_description,
		pay_code,
		type
      ORDER  BY
        invoice_id,
        category,
        category_order,
        sort_order,
--        CASE
--          WHEN category = 2 THEN
--            union_name
--          ELSE
--            CASE
--              WHEN isnull(state, '') = '' THEN
                item_description
--              ELSE
--                concat(item_description, ' - ', isnull(state, ''))
--            END
--        END;

		-- select * from #t_wc_rebate_gross;
		-- select * from #tmptx where PAY_CODE = 'wc rebate'
		-- select * from #tmptxout where PAY_CODE = 'wc rebate'
		-- select cf.client_fee_id, cf.rebate_rate from [CapsPay].cl_client_fee cf join capspay.Cf_Fee_Type ft on cf.Fee_Type_Id = ft.Fee_Type_Id and cf.is_deleted = 0 and ft.is_deleted = 0 and ft.Description like '%hand%'
		

/* end wc w/c workers comp rebates */



      /* begin invoice total */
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
              tax_state,
              gl_account,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT #tmpkeys.invoice_id,
             MAX(#tmptx.batch_id) batch_id,
             '0' AS category,
             0 AS category_order,
             0 AS Pay_Card_Id,
             0 AS Timecard_Header_Id,
             'Invoice total' AS item_type,
             LEFT('Invoice total', 50) AS item_code,
             LEFT(COALESCE('Invoice total', 'Invoice total'), 50) AS item_description,
             SPACE(20) AS union_name,
             SPACE(20) AS contract_type,
             SPACE(20) AS contract_name,
             SPACE(20) AS schedule_code,
             SPACE(1) AS state,
             LEFT('Invoice total', 10) AS sort_order,
             0 AS billed_on,
             0 AS actual_rate,
             LEFT(COALESCE('', ''), 10) AS rate_type,
             ROUND(SUM(-(isnull(item_amount, 0))), 2) AS item_amount,
             SPACE(2) AS tax_state,
             LEFT('1100-00-00', 20) AS gl_account,
             '0000-00-00' AS rev_mask,
             '0000-00-00' AS exp_mask,
             '0000-00-00' AS rev_mask_corp,
             '0000-00-00' AS exp_mask_corp,
             '0000-00-00' AS gl_acct_deduction,
             LEFT('0000-00-00', 20) AS lia_gl_acct,
             LEFT('0000-00-00', 20) AS rev_gl_acct,
             LEFT('0000-00-00', 20) AS exp_gl_acct,
			 'INV TOT',
			 'INV TOT'
      FROM   #tmpkeys
      LEFT JOIN   #tmptx ON #tmpkeys.invoice_id = #tmptx.invoice_id
      GROUP  BY
        #tmpkeys.invoice_id;




  /* end invoice total */
      /* begin payroll checks */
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
                   sort_order,
                   billed_on,
                   item_amount,
                   gl_account,
                   gl_acct_deduction,
			       Pay_Code,
			       Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) batch_id,
                 '80' AS category,
                 1 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 LEFT('GL', 50) AS item_type,
                 LEFT(MAX(dedType.deduction_type), 50) AS item_code,
                 LEFT(MAX(dedType.description), 50) AS item_description,
                 '01' AS sort_order,
                 SUM(isnull(ded.amount_calculated_on, 0)) AS billed_on,
                 -(isnull(ROUND(SUM(isnull(ded.amount, 0)), 2), 0)) AS item_amount,
                 LEFT(dedType.gl_acct_credit, 20) AS gl_acct_deduction,
                 LEFT(dedType.gl_acct_credit, 20) AS gl_acct_deduction,
				 dedType.Deduction_Type,
				 'DED'
      FROM       #tmpkeys (Nolock)
      JOIN       [CapsPay].Pa_Batch batch (Nolock) ON #tmpkeys.invoice_id = batch.invoice_id
                                                      AND batch.is_deleted = 0
      JOIN       [CapsPay].Pr_Invoice (Nolock) ON batch.invoice_id = Pr_Invoice.invoice_id
												  AND #tmpkeys.Invoice_Id = Pr_Invoice.invoice_Id
                                                  AND Pr_Invoice.is_deleted = 0
                                                  AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header TCH (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Deduction ded (Nolock) ON tch.timecard_header_id = ded.timecard_header_id
                                                                 AND ded.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Deduction_Type dedType (Nolock) ON ded.deduction_type_id = dedType.deduction_type_id
      WHERE      batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        dedType.description,
        ded.deduction_type_id,
        dedType.gl_acct_credit,
        batch.invoice_id,
		dedType.Deduction_Type
		-- , batch.batch_id
		;



      INSERT #tmptx
             (invoice_id,
              batch_id,
              category,
              category_order,
              item_type,
              item_code,
              item_description,
              state,
              sort_order,
              billed_on,
              item_amount,
              gl_account,
              invoice_group_id,
			  Pay_Code,
			  Type)
      SELECT    inv.invoice_id,
                MAX(ba.batch_id) batch_id,
                '81' AS category,
                1 AS category_order,
                'GL' AS item_type,
                et.expense_code AS item_code,
                et.expense_description AS item_description,
                SPACE(2) AS state,
                '01' AS sort_order,
                SUM(isnull(tcb.expense_quantity, 0)) AS billed_on,
                ROUND(SUM(isnull(tcb.expense_amount, 0)), 2) AS item_amount,
                COALESCE(tcb.exp_mask, tcb.exp_mask_corp, '6850-00-00') AS gl_account,
                ig.invoice_group_id,
				et.Expense_Code,
				'PAY'
      FROM      #tmpkeys (Nolock)
      JOIN      [CapsPay].Pr_Invoice_Group ig (Nolock) ON #tmpkeys.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
      JOIN      [CapsPay].Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
													 AND #tmpkeys.invoice_id = inv.invoice_id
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
															 AND tch.Timecard_Type_Id <> 5 -- #17409, exclude HRC timecard Tc_Expenses
      JOIN      [CapsPay].vw_Tc_Expense tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                     AND tcb.is_deleted = 0
      LEFT JOIN [CapsPay].As_Expense_Definition et (Nolock) ON tcb.expense_definition_id = et.expense_definition_id
                                                               AND et.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON ps.eor_employee_id = ee.eor_employee_id
                                                         AND ee.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee_Master emast (Nolock) ON ee.eor_employee_master_id = emast.eor_employee_master_id
                                                                   AND emast.is_deleted = 0
      LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                         AND clt.is_deleted = 0
      LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
                                                           AND emt.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
                                                                AND corp.is_deleted = 0
      GROUP     BY
        inv.invoice_id,
        -- ba.batch_id,
        ig.invoice_group_id,
        et.expense_code,
        et.expense_description,
        et.expense_definition_id,
        tcb.rev_mask,
        tcb.exp_mask,
        tcb.rev_mask_corp,
        tcb.exp_mask_corp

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
              tax_state,
              gl_account,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) batch_id,
                 '82' AS category,
                 1 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'GL' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'taxable_gross' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull((COALESCE(tcg.exp_mask, tcg.exp_mask_corp, '5110-00-00')), '5110-00-00') AS exp_mask,
                 isnull((tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull((tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull((tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull((tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.pay_type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
        batch.invoice_id,
		payType.pay_type,
        -- batch.batch_id,
        isnull((COALESCE(tcg.exp_mask, tcg.exp_mask_corp, '5110-00-00')), '5110-00-00'),
        isnull((tcg.rev_mask), '4010-00-00'),
        isnull((tcg.exp_mask), '5110-00-00'),
        isnull((tcg.rev_mask_corp), '4750-00-00'),
        isnull((tcg.exp_mask_corp), '6850-00-00')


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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) batch_id,
                 '83' AS category,
                 2 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'GL' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'taxable_vacation' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 1
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.Pay_Type,
        batch.invoice_id
		-- , batch.batch_id;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 '84' AS category,
                 3 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'GL' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'taxable_holiday' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type != 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 1
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.Pay_Type,
        batch.invoice_id
		-- , batch.batch_id;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 '85' AS category,
                 2 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'GL' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'corporate_vacation' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS rev_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type = 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        -- payType.is_taxable = 1               AND 
        payType.is_vacation = 1
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.Pay_Type,
        batch.invoice_id
		-- , batch.batch_id
		;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 '86' AS category,
                 1 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'GL' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'corporate_gross' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type = 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 1
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.Pay_Type,
        batch.invoice_id
		-- , batch.batch_id
		;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) as batch_id,
                 '87' AS category,
                 3 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'GL' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 'corporate_holiday' AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(tcg.work_state) AS state,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 MAX(tcg.work_state) AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Eo_Eor_Employee ee (Nolock) ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
                                                              AND ee.is_deleted = 0
      INNER JOIN [capspay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                              AND ps.is_deleted = 0
      INNER JOIN [capspay].Aa_Employee_Type et  (NOLOCK) ON et.employee_type_id = COALESCE(ps.employee_type_id, ee.employee_type_id)
                                                  AND et.is_deleted = 0
                                                  AND et.employee_type = 'CORP'
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        -- payType.is_taxable = 0 AND 
        payType.is_vacation = 0
        AND payType.is_holiday = 1
        AND batch.is_deleted = 0
      GROUP      BY
        --tch.timecard_header_id,
        --unLocal.description,
        --payType.description,
        --tcg.work_state,
        --payType.pay_type_id,
		payType.Pay_Type,
        batch.invoice_id
		-- , batch.batch_id
		;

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
              gl_account,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              item_amount,
              tax_state,
              rev_mask,
              exp_mask,
              rev_mask_corp,
              exp_mask_corp,
              gl_acct_deduction,
              lia_gl_acct,
              rev_gl_acct,
              exp_gl_acct,
			  Pay_Code,
			  Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 '88' AS category,
                 4 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id),
                 'GL' AS item_type,
                 MAX(payType.pay_type) AS item_code,
                 MAX(payType.description) AS item_description,
                 MAX(unLocal.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 tcg.work_state AS state,
                 isnull(MAX(COALESCE(tcg.exp_mask, tcg.exp_mask_corp, '5110-00-00')), '6850-00-00') AS exp_mask,
                 MAX(payType.sort_order) AS sort_order,
                 SUM(isnull(tcg.g_hours, 0)) AS billed_on,
                 MAX(tcg.pay_rate) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(tcg.g_gross, 0)), 2) AS item_amount,
                 tcg.work_state AS tax_state,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 payType.Pay_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].vw_Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Pay_Type payType (Nolock) ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal (Nolock) ON tcg.union_local_id = unLocal.union_local_id
      WHERE      -- batch.invoice_id = @P_Invoice_Id AND 
        payType.is_taxable = 0
        AND payType.is_vacation = 0
        AND payType.is_holiday = 0
        AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        unLocal.description,
        payType.description,
        tcg.work_state,
		payType.Pay_Type,
        -- payType.pay_type_id,
        batch.invoice_id
		-- , batch.batch_id
		;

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
                   gl_account,
                   sort_order,
                   billed_on,
                   calc_rate,
                   rate_type,
                   item_amount,
                   tax_state,
                   rev_mask,
                   exp_mask,
                   rev_mask_corp,
                   exp_mask_corp,
                   gl_acct_deduction,
                   lia_gl_acct,
                   rev_gl_acct,
                   exp_gl_acct,
			       Pay_Code,
			       Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 '89' AS category,
                 2 AS category_order,
                 MAX(tch.timecard_header_id) AS Pay_Card_Id,
                 MAX(tch.timecard_header_id) AS timecard_header_id,
                 'GL' AS item_type,
                 MAX(other_pay.other_pay_code) AS item_code,
                 other_pay.description AS item_description,
                 MAX(uLoc.description) AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 MAX(other.work_state) AS state,
                 isnull(MAX(COALESCE(other.exp_mask, other.exp_mask_corp, '5110-00-00')), '6850-00-00') AS exp_mask,
                 other.sort_order AS sort_order,
                 SUM(isnull(other.other_pay_total_gross, 0)) AS billed_on,
                 CONVERT(DECIMAL(18, 4), 0.00) AS calc_rate,
                 NULL AS rate_type,
                 ROUND(SUM(isnull(other.other_pay_total_gross, 0)), 2) AS amount,
                 MAX(other.work_state) AS tax_state,
                 isnull(MAX(other.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(other.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(other.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(other.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct,
				 other_pay.Other_Pay_Code,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON #tmpkeys.invoice_id = batch.invoice_id
                                                    AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON batch.batch_id = tch.batch_id
                                                            AND tch.is_deleted = 0
      INNER JOIN [CapsPay].vw_Tc_Other_Pay other (Nolock) ON tcH.timecard_header_id = other.timecard_header_id
                                                        AND other.is_deleted = 0
      INNER JOIN [CapsPay].As_Other_Pay_Definition other_pay (Nolock) ON other.other_pay_definition_id = other_pay.other_pay_definition_id
      LEFT JOIN  [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON other.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      LEFT JOIN  [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                         AND hgSch.is_deleted = 0
      LEFT JOIN  [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                 AND hgUnCon.is_deleted = 0
      LEFT JOIN  [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
                                                           AND uloc.is_deleted = 0
      WHERE      (other.is_misc = 1
                   OR other.is_taxable = 1)
                 AND batch.is_deleted = 0
      GROUP      BY
	    #tmpkeys.Invoice_Group_Id,
		#tmpkeys.invoice_id,
		tch.Timecard_Header_Id,
        batch.invoice_id,
        -- batch.batch_id,
		other_pay.Other_Pay_Code,
        other_pay.[other_pay_definition_id],
        other_pay.description,
        other.sort_order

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
                   gl_account,
                   sort_order,
                   billed_on,
                   calc_rate,
                   rate_type,
                   item_amount,
                   tax_state,
				   Pay_Code,
			       Type)
      SELECT     batch.invoice_id,
                 MAX(batch.batch_id) AS batch_id,
                 '91' AS category,
                 0 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'GL' AS item_type,
                 LEFT(taxType.tax_type, 50) AS item_code,
                 LEFT(taxType.description, 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 taxType.state AS state,
                 taxType.lia_gl_acct AS gl_account,
                 '01' AS sort_order,
                 -(SUM(isnull(tax.amount_calculated_on, 0))) AS billed_on,
                 NULL AS calc_rate,
                 '' AS rate_type,
                 -(ROUND(SUM(isnull(tax.amount, 0)), 2)) AS item_amount,
                 taxType.state AS tax_state,
				 taxType.Mastertax_Code,
				 'TAX'
      FROM       #tmpkeys (NOLOCK)
      INNER JOIN [CapsPay].Pa_Batch batch  (NOLOCK) ON #tmpkeys.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax tax  (NOLOCK) ON tch.timecard_header_id = tax.timecard_header_id
                                           AND tax.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType  (NOLOCK) ON tax.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 0
      WHERE      batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        taxType.description,
        taxType.state,
        taxType.tax_type_id,
        batch.invoice_id,
        -- batch.batch_id,
        taxType.tax_type,
        taxType.lia_gl_acct,
		taxType.Mastertax_Code;




	  select invoice_group_id, invoice_num, invoice_id, check_number, CONVERT(SMALLINT, 0) AS bank_id, SPACE(30) AS gl_acct, sum(amount) as net_pay 
	  INTO #tmp_net_pay
	  from [CapsPay].[Vw_Payroll_Check] where invoice_id in (SELECT DISTINCT invoice_id FROM #tmpKeys)
	  group by invoice_num, invoice_id, check_number, invoice_group_id


	  SELECT #tmp_net_pay.invoice_group_id, #tmp_net_pay.check_number, b.gl_acct, b.bank_id
	  INTO #tmp_bank_detail
	  FROM #tmp_net_pay (NOLOCK) 
	  JOIN [CapsPay].pr_invoice_group ig (NOLOCK) 
	  ON #tmp_net_pay.invoice_group_id = ig.invoice_group_id
	  JOIN [CapsPay].ps_pay_sheet ps  (NOLOCK) 
		ON ps.invoice_group_id = ig.invoice_group_id
		and ps.is_deleted = 0
	  JOIN [CapsPay].ps_payment chk (NOLOCK) 
		ON	ps.pay_sheet_id = chk.pay_sheet_id
		AND chk.is_deleted = 0
		AND chk.check_number IS NOT NULL
	  JOIN [CapsPay].aa_bank b  (NOLOCK) ON b.bank_id = COALESCE(chk.bank_id, ig.bank_id, ig.bank_dd_id)

	  UPDATE #tmp_net_pay
	  SET #tmp_net_pay.bank_id = #tmp_bank_detail.bank_id,
		#tmp_net_pay.gl_acct = #tmp_bank_detail.Gl_Acct
	  FROM #tmp_net_pay (NOLOCK) 
	  JOIN #tmp_bank_detail  (NOLOCK) ON #tmp_net_pay.invoice_group_id = #tmp_bank_detail.invoice_group_id
--	  AND #tmp_net_pay.check_number = #tmp_bank_detail.check_number;

	  UPDATE #tmp_net_pay set bank_id = 0, gl_acct = '4810-00-00' where LEN(RTRIM(ISNULL(gl_acct, '')))=0;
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
                   sort_order,
                   billed_on,
                   item_amount,
                   gl_account,
                   gl_acct_deduction,
				   Pay_Code,
			       Type)
      SELECT     #tmpkeys.invoice_id AS invoice_id,
                 0 AS batch_id,
                 '92' AS category,
                 1 AS category_order,
                 0 AS Pay_Card_Id,
                 0 AS Timecard_Header_Id,
                 LEFT('GL', 50) AS item_type,
                 LEFT(MAX(gt.garnishment_type), 50) AS item_code,
                 LEFT(concat('Garnishment - ', MAX(gt.garnishment_type_description)), 50) AS item_description,
                 '01' AS sort_order,
                 ROUND((SUM(isnull(ded.amount_calculated_on, 0)) / CASE WHEN ISNULL(MIN(#tmpKeys.invoice_id_count), 0) = 0 THEN 1 ELSE MIN(#tmpKeys.invoice_id_count) END), 2) AS billed_on,
                 ROUND(((-(isnull(ROUND(SUM(isnull(ded.amount, 0)), 2), 0))) / CASE WHEN ISNULL(MIN(#tmpKeys.invoice_id_count), 0) = 0 THEN 1 ELSE MIN(#tmpKeys.invoice_id_count) END), 2) AS item_amount,
                 LEFT(gt.gl_acct, 20) AS gl_acct_deduction,
                 LEFT(gt.gl_acct, 20) AS gl_acct_deduction,
				 'NET PAY',
				 'GARN'
      FROM       #tmpkeys (Nolock)
      JOIN       [CapsPay].Ps_Pay_Sheet ps (Nolock) ON #tmpkeys.invoice_group_id = ps.invoice_group_id
                                                       AND ps.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Deduction ded (Nolock) ON ps.pay_sheet_id = ded.pay_sheet_id
                                                        AND ded.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Garnishment eeg (Nolock) ON ded.eor_employee_garnishment_id = eeg.eor_employee_garnishment_id
                                                                       AND eeg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Garnishment_Type gt  (NOLOCK) ON eeg.garnishment_type_id = gt.garnishment_type_id
                                                     AND gt.is_deleted = 0
      GROUP      BY
        gt.garnishment_type,
        gt.gl_acct,
		#tmpkeys.invoice_id
        -- #tmpkeys.invoice_group_id;

/* temporarily remove until gc is working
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
                   sort_order,
                   billed_on,
                   item_amount,
                   gl_account,
                   gl_acct_deduction,
				   Pay_Code,
			       Type)
      SELECT     (#tmpkeys.invoice_id) AS invoice_id,
                 0 AS batch_id,
                 '92' AS category,
                 1 AS category_order,
                 0 AS Pay_Card_Id,
                 0 AS Timecard_Header_Id,
                 LEFT('GL', 50) AS item_type,
                 LEFT(MAX(gt.garnishment_type), 50) AS item_code,
                 LEFT(concat('Garnishment - ', MAX(gt.garnishment_type_description)), 50) AS item_description,
                 '01' AS sort_order,
                 ROUND((SUM(isnull(ded.amount, 0)) / CASE WHEN ISNULL(MIN(#tmpKeys.invoice_id_count), 0) = 0 THEN 1 ELSE MIN(#tmpKeys.invoice_id_count) END), 2) AS billed_on,
                 ROUND((isnull(ROUND(SUM(isnull(ded.amount, 0)), 2), 0) / CASE WHEN ISNULL(MIN(#tmpKeys.invoice_id_count), 0) = 0 THEN 1 ELSE MIN(#tmpKeys.invoice_id_count) END), 2) AS item_amount,
                 LEFT(gt.gl_acct, 20) AS gl_acct_deduction,
                 LEFT(gt.gl_acct, 20) AS gl_acct_deduction,
				 gt.Garnishment_Type,
				 'PAY'
      FROM       #tmpkeys (Nolock)
      JOIN       [CapsPay].Ps_Pay_Sheet ps (Nolock) ON #tmpkeys.invoice_group_id = ps.invoice_group_id
                                                       AND ps.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Garnishment_credit ded (Nolock) ON ded.pay_sheet_id = ps.pay_sheet_id
                                                                       AND ded.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Garnishment eeg (Nolock) ON ded.eor_employee_garnishment_id = eeg.eor_employee_garnishment_id
                                                                       AND eeg.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Garnishment_Type gt  (NOLOCK) ON eeg.garnishment_type_id = gt.garnishment_type_id
                                                     AND gt.is_deleted = 0
      GROUP      BY
        gt.garnishment_type,
        gt.gl_acct,
        #tmpkeys.invoice_id
--        #tmpkeys.invoice_group_id;
*/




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
                   sort_order,
                   billed_on,
                   item_amount,
                   gl_account,
                   gl_acct_deduction,
				   Pay_Code,
			       Type)
      SELECT     (#tmpkeys.invoice_id) AS invoice_id,
                 0 AS batch_id,
                 '92' AS category,
                 1 AS category_order,
                 0 AS Pay_Card_Id,
                 0 AS Timecard_Header_Id,
                 LEFT('GL', 50) AS item_type,
                 LEFT(MAX('Minor Trust'), 50) AS item_code,
                 LEFT(MAX(concat('Minor Trust - ', smt.state)), 50) AS item_description,
                 '01' AS sort_order,
                 ROUND((SUM(isnull(ded.amount_calculated_on, 0)) / CASE WHEN ISNULL(MIN(#tmpKeys.invoice_id_count), 0) = 0 THEN 1 ELSE MIN(#tmpKeys.invoice_id_count) END), 2) AS billed_on,
                 ROUND((-(isnull(ROUND(SUM(isnull(ded.amount, 0)), 2), 0)) / CASE WHEN ISNULL(MIN(#tmpKeys.invoice_id_count), 0) = 0 THEN 1 ELSE MIN(#tmpKeys.invoice_id_count) END), 2) AS item_amount,
                 LEFT(smt.gl_acct, 20) AS gl_acct_deduction,
                 LEFT(smt.gl_acct, 20) AS gl_acct_deduction,
				 'NET PAY',
				 'MTF'
      FROM       #tmpkeys (Nolock)
      JOIN       [CapsPay].Ps_Pay_Sheet ps (Nolock) ON #tmpkeys.invoice_group_id = ps.invoice_group_id
                                                       AND ps.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Deduction ded (Nolock) ON ps.pay_sheet_id = ded.pay_sheet_id
                                                        AND ded.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Minor_Trust_Fund emtf (Nolock) ON ded.eor_employee_minor_trust_fund_id = emtf.eor_employee_minor_trust_fund_id
                                                                             AND emtf.is_deleted = 0
      INNER JOIN [CapsPay].Su_Minor_Trust smt  (NOLOCK) ON emtf.state = smt.state
      GROUP      BY
        smt.state,
        smt.gl_acct,
		#tmpkeys.invoice_id
        -- #tmpkeys.invoice_group_id;




  /* end payroll checks */
      /* begin net pay from payroll checks */


	  SELECT invoice_group_id, MIN(invoice_id) invoice_id INTO #tmpKeysIG FROM #tmpKeys  (NOLOCK) GROUP BY invoice_group_id;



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
                   gl_account,
                   sort_order,
                   billed_on,
                   calc_rate,
                   rate_type,
                   item_amount,
                   tax_state,
				   Pay_Code,
			       Type)
      SELECT     invoice_id AS invoice_id,
                 -1 AS batch_id,
                 '95' AS category,
                 0 AS category_order,
                 0 AS Pay_Card_Id,
                 0 AS timecard_header_id,
                 'GL' AS item_type,
                 LEFT('Net Pay', 50) AS item_code,
                 LEFT('Total of all Payroll Checks', 50) AS item_description,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS schedule_code,
                 '' AS state,
                 gl_acct AS gl_account,
                 '01' AS sort_order,
                 -(ROUND(isnull(SUM(isnull(net_pay, 0)), 0), 2)) AS billed_on,
                 NULL AS calc_rate,
                 '' AS rate_type,
                 -(ROUND(isnull(SUM(isnull(net_pay, 0)), 0), 2)) AS item_amount,
                 '' AS tax_state,
				 'NET PAY',
				 'NET PAY'
      FROM       #tmp_net_pay (NOLOCK) 
	  GROUP BY invoice_group_id, invoice_id, bank_id, gl_acct

	  -- select * from #tmptx where item_code = 'WC Rebate'

      UPDATE #tmptx
      SET    #tmptx.invoice_group_id = Pr_Invoice.invoice_group_id
      FROM   #tmptx
             JOIN [CapsPay].Pr_Invoice  (NOLOCK) ON #tmptx.invoice_id = Pr_Invoice.invoice_id

	
      --  ------------------------------
      --  final resulset	
      --  ------------------------------
      SELECT invoice_id,
             category,
             category_order,
             item_type,
             --CASE
             --  WHEN category = 2 THEN
             --    item_description
             --  ELSE
             --    CASE
             --      WHEN isnull(state, '') = '' THEN
             --        item_description
             --      ELSE
             --        concat(item_description, ' - ', isnull(state, ''))
             --    END
             --END AS 
             item_description,
             sort_order,
             ROUND(SUM(item_amount), 2) AS item_amount,
             --#tmptx.pay_type_id,
             --#tmptx.deduction_type_id,
             --#tmptx.fringe_type_id,
             --#tmptx.fr_fringe_line_id,
             --#tmptx.fee_type_id,
             --#tmptx.wc_code_id,
             --tax_type_id,
             tax_state,
             gl_account,
             --rev_mask,
             --exp_mask,
             --rev_mask_corp,
             --exp_mask_corp,
             --gl_acct_deduction,
             --lia_gl_acct,
             --rev_gl_acct,
             --exp_gl_acct,
             invoice_group_id,
			 Pay_Code,
			 Type
      INTO   #tmptxout
      FROM   #tmptx (NOLOCK) 
      WHERE  item_amount != 0 OR item_type = 'Invoice total'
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
        --pay_type_id,
        --deduction_type_id,
        --#tmptx.fringe_type_id,
        --#tmptx.fr_fringe_line_id,
        --#tmptx.fee_type_id,
        --#tmptx.wc_code_id,
        --tax_type_id,
        tax_state,
        gl_account,
        --rev_mask,
        --exp_mask,
        --rev_mask_corp,
        --exp_mask_corp,
        --gl_acct_deduction,
        --lia_gl_acct,
        --rev_gl_acct,
        --exp_gl_acct,
        invoice_group_id,
        category,
        category_order,
        item_type,
        sort_order,
        union_name,
        state,
        item_description,
		pay_code,
		type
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

  /* ******************************* end invoice detail ****************************************************** */
  ALTER TABLE #tmpTxOut
  ADD
           [is_virtual_office]         [INT] NULL,
           [process_center_name]       [CHAR](45) NULL,
           [addr_line_1]               [CHAR](50) NULL,
           [addr_line_2]               [CHAR](50) NULL,
           [addr_city]                 [CHAR](50) NULL,
           [addr_state]                [CHAR](15) NULL,
           [addr_zip]                  [CHAR](10) NULL,
           [addr_country]              [CHAR](25) NULL,
           [phone]                     [CHAR](20) NULL,
           [fax]                       [CHAR](20) NULL,
           [email]                     [VARCHAR](100) NULL,
           [remit_process_center_name] [CHAR](45) NULL,
           [remit_addr_line_1]         [CHAR](45) NULL,
           [remit_addr_line_2]         [CHAR](45) NULL,
           [remit_addr_city]           [CHAR](45) NULL,
           [remit_addr_state]          [CHAR](15) NULL,
           [remit_addr_zip]            [CHAR](10) NULL,
           [remit_country]             [CHAR](25) NULL,
           [remit_phone]               [CHAR](20) NULL,
           [remit_fax]                 [CHAR](20) NULL,
           [remit_email]               [CHAR](35) NULL,
           [idclient]                  [INT] NULL,
           [am_customer_num]           [CHAR](15) NULL,
           [client_name]               [VARCHAR](100) NULL,
           [ccompany2]                 [VARCHAR] (100) NULL,
           [cpcustno]                  [CHAR] (15) NULL,
           [client_parent_id]          INT NULL,
           [ccurrcode]                 [CHAR] (3) NULL,
           [client_type]               [CHAR](20) NULL,
           [billto_addr_line_1]        [CHAR](50) NULL,
           [billto_addr_line_2]        [CHAR](50) NULL,
           [billto_addr_city]          [CHAR](50) NULL,
           [billto_addr_state]         [CHAR](15) NULL,
           [billto_addr_zip]           [CHAR](10) NULL,
           [billto_addr_country]       [CHAR](25) NULL,
           [billto_contact]            [CHAR](100) NULL,
           [proj_name]                 [VARCHAR](45) NULL,
           [job_number]                [VARCHAR](45) NULL,
           [idproject]                 [INT] NULL,
           [idinvoice_group]           [INT] NULL,
           [pay_date]                  [DATETIME] NULL,
           [idinvoice]                 [INT] NULL,
           [invoice_num]               [CHAR](10) NULL,
           [invoice_title]             [CHAR](100) NULL,
           [min_work_date]             [DATETIME] NULL,
           [max_work_date]             [DATETIME] NULL,
           [taxable_gross]             [MONEY] NULL,
           [taxable_vacation]          [MONEY] NULL,
           [taxable_holiday]           [MONEY] NULL,
           [corporate_gross]           [MONEY] NULL,
           [corporate_vacation]        [MONEY] NULL,
           [corporate_holiday]         [MONEY] NULL,
           [total_gross]               [MONEY] NULL,
           [total_billed]              [MONEY] NULL,
           [vacation_paid]             [MONEY] NULL,
           [holiday_accrued]           [MONEY] NULL,
           [username]                  [CHAR](100) NULL,
           [aggregate_by]              [CHAR](100) NULL,
           [logo_path]                 [CHAR](200) NULL,
           [comment]                   [VARCHAR](Max) NULL,
           [rev_mask]                  [CHAR](30) NULL,
           [exp_mask]                  [CHAR](30) NULL,
           [rev_mask_corp]             [CHAR](30) NULL,
           [exp_mask_corp]             [CHAR](30) NULL,
           [ideor]                     [INT] NULL,
           [accountmate_db]            [VARCHAR](45) NULL,
           [idproduct_line]            [INT] NULL,
           [acct_mask]                 [CHAR](30) NULL,
           [due_date]                  [DATETIME] NULL,
           [credit_terms]              [CHAR](15) NULL,
           [credit_limit]              [DECIMAL](18, 2) NULL,
           [batches]                   [VARCHAR](Max) NULL,
           [sbatches]                  [VARCHAR](Max) NULL,
           [idoffice]                  [INT] NULL,
           [product_line]              [VARCHAR] (10) NULL,
           [cc_prodco]                 [INT] NULL,
           [cc_project]                [INT] NULL,
           [pr_num]                    [INT] NULL,
           [pr_name]                   [VARCHAR] (50) NULL,
           [mj_num]                    [INT] NULL,
           [mj_name]                   [VARCHAR] (50) NULL,
           [ms_num]                    [INT] NULL,
           [ms_name]                   [VARCHAR] (50) NULL;


		   UPDATE #tmptxout 
		   set
         #tmpTxOut.[is_virtual_office] = #rp_Invoice_To_Am.[is_virtual_office],
         #tmpTxOut.[process_center_name] = #rp_Invoice_To_Am.[process_center_name]        ,
         #tmpTxOut.[addr_line_1] = #rp_Invoice_To_Am.[addr_line_1]               ,
         #tmpTxOut.[addr_line_2] = #rp_Invoice_To_Am.[addr_line_2]               ,
         #tmpTxOut.[addr_city] = #rp_Invoice_To_Am.[addr_city]                  ,
         #tmpTxOut.[addr_state] = #rp_Invoice_To_Am.[addr_state]                 ,
         #tmpTxOut.[addr_zip] = #rp_Invoice_To_Am.[addr_zip]                   ,
         #tmpTxOut.[addr_country] = #rp_Invoice_To_Am.[addr_country]               ,
         #tmpTxOut.[phone] = #rp_Invoice_To_Am.[phone]                     ,
         #tmpTxOut.[fax] = #rp_Invoice_To_Am.[fax]                       ,
         #tmpTxOut.[email] = #rp_Invoice_To_Am.[email]                      ,
         #tmpTxOut.[remit_process_center_name] = #rp_Invoice_To_Am.[remit_process_center_name]  ,
         #tmpTxOut.[remit_addr_line_1] = #rp_Invoice_To_Am.[remit_addr_line_1]          ,
         #tmpTxOut.[remit_addr_line_2] = #rp_Invoice_To_Am.[remit_addr_line_2]          ,
         #tmpTxOut.[remit_addr_city] = #rp_Invoice_To_Am.[remit_addr_city]            ,
         #tmpTxOut.[remit_addr_state] = #rp_Invoice_To_Am.[remit_addr_state]           ,
         #tmpTxOut.[remit_addr_zip] = #rp_Invoice_To_Am.[remit_addr_zip]             ,
         #tmpTxOut.[remit_country] = #rp_Invoice_To_Am.[remit_country]              ,
         #tmpTxOut.[remit_phone] = #rp_Invoice_To_Am.[remit_phone]               ,
         #tmpTxOut.[remit_fax] = #rp_Invoice_To_Am.[remit_fax]                 ,
         #tmpTxOut.[remit_email] = #rp_Invoice_To_Am.[remit_email]               ,
         #tmpTxOut.[idclient] = #rp_Invoice_To_Am.[idclient]                   ,
         #tmpTxOut.[am_customer_num] = #rp_Invoice_To_Am.[am_customer_num]            ,
         #tmpTxOut.[client_name] = #rp_Invoice_To_Am.[client_name]                ,
         #tmpTxOut.[ccompany2] = #rp_Invoice_To_Am.[ccompany2]                   ,
         #tmpTxOut.[cpcustno] = #rp_Invoice_To_Am.[cpcustno]                    ,
         #tmpTxOut.[client_parent_id] = #rp_Invoice_To_Am.[client_parent_id]          ,
         #tmpTxOut.[ccurrcode] = #rp_Invoice_To_Am.[ccurrcode]                 ,
         #tmpTxOut.[client_type] = #rp_Invoice_To_Am.[client_type]               ,
         #tmpTxOut.[billto_addr_line_1] = #rp_Invoice_To_Am.[billto_addr_line_1]         ,
         #tmpTxOut.[billto_addr_line_2] = #rp_Invoice_To_Am.[billto_addr_line_2]         ,
         #tmpTxOut.[billto_addr_city] = #rp_Invoice_To_Am.[billto_addr_city]           ,
         #tmpTxOut.[billto_addr_state] = #rp_Invoice_To_Am.[billto_addr_state]          ,
         #tmpTxOut.[billto_addr_zip] = #rp_Invoice_To_Am.[billto_addr_zip]            ,
         #tmpTxOut.[billto_addr_country] = #rp_Invoice_To_Am.[billto_addr_country]        ,
         #tmpTxOut.[billto_contact] = #rp_Invoice_To_Am.[billto_contact]             ,
         #tmpTxOut.[proj_name] = #rp_Invoice_To_Am.[proj_name]                  ,
         #tmpTxOut.[job_number] = #rp_Invoice_To_Am.[job_number]                 ,
         #tmpTxOut.[idproject] = #rp_Invoice_To_Am.[idproject]                  ,
         #tmpTxOut.[idinvoice_group] = #rp_Invoice_To_Am.[idinvoice_group]            ,
         #tmpTxOut.[pay_date] = #rp_Invoice_To_Am.[pay_date]                   ,
         #tmpTxOut.[idinvoice] = #rp_Invoice_To_Am.[idinvoice]                  ,
         #tmpTxOut.[invoice_num] = #rp_Invoice_To_Am.[invoice_num]                ,
         #tmpTxOut.[invoice_title] = #rp_Invoice_To_Am.[invoice_title]              ,
         #tmpTxOut.[min_work_date] = COALESCE(#rp_Invoice_To_Am.[min_work_date], #rp_Invoice_To_Am.[Pay_Date])              ,
         #tmpTxOut.[max_work_date] = COALESCE(#rp_Invoice_To_Am.[max_work_date], #rp_Invoice_To_Am.[Pay_Date])              ,
         #tmpTxOut.[taxable_gross] = #rp_Invoice_To_Am.[taxable_gross]              ,
         #tmpTxOut.[taxable_vacation] = #rp_Invoice_To_Am.[taxable_vacation]           ,
         #tmpTxOut.[taxable_holiday] = #rp_Invoice_To_Am.[taxable_holiday]            ,
         #tmpTxOut.[corporate_gross] = #rp_Invoice_To_Am.[corporate_gross]            ,
         #tmpTxOut.[corporate_vacation] = #rp_Invoice_To_Am.[corporate_vacation]         ,
         #tmpTxOut.[corporate_holiday] = #rp_Invoice_To_Am.[corporate_holiday]          ,
         #tmpTxOut.[total_gross] = #rp_Invoice_To_Am.[total_gross]                ,
         #tmpTxOut.[total_billed] = #rp_Invoice_To_Am.[total_billed]               ,
         #tmpTxOut.[vacation_paid] = #rp_Invoice_To_Am.[vacation_paid]              ,
         #tmpTxOut.[holiday_accrued] = #rp_Invoice_To_Am.[holiday_accrued]            ,
         #tmpTxOut.[username] = #rp_Invoice_To_Am.[username]                   ,
         #tmpTxOut.[aggregate_by] = #rp_Invoice_To_Am.[aggregate_by]               ,
         #tmpTxOut.[logo_path] = #rp_Invoice_To_Am.[logo_path]                  ,
         #tmpTxOut.[comment] = #rp_Invoice_To_Am.[comment]                    ,
         #tmpTxOut.[rev_mask] = #rp_Invoice_To_Am.[rev_mask]                   ,
         #tmpTxOut.[exp_mask] = #rp_Invoice_To_Am.[exp_mask]                   ,
         #tmpTxOut.[rev_mask_corp] = #rp_Invoice_To_Am.[rev_mask_corp]              ,
         #tmpTxOut.[exp_mask_corp] = #rp_Invoice_To_Am.[exp_mask_corp]              ,
         #tmpTxOut.[ideor] = #rp_Invoice_To_Am.[ideor]                      ,
         #tmpTxOut.[accountmate_db] = #rp_Invoice_To_Am.[accountmate_db]             ,
         #tmpTxOut.[idproduct_line] = #rp_Invoice_To_Am.[idproduct_line]             ,
         #tmpTxOut.[acct_mask] = #rp_Invoice_To_Am.[acct_mask]                  ,
         #tmpTxOut.[due_date] = #rp_Invoice_To_Am.[due_date]                   ,
         #tmpTxOut.[credit_terms] = #rp_Invoice_To_Am.[credit_terms]               ,
         #tmpTxOut.[credit_limit] = #rp_Invoice_To_Am.[credit_limit]               ,
         #tmpTxOut.[batches] = #rp_Invoice_To_Am.[batches]                    ,
         #tmpTxOut.[sbatches] = #rp_Invoice_To_Am.[sbatches]                   ,
         #tmpTxOut.[idoffice] = #rp_Invoice_To_Am.[idoffice]                   ,
         #tmpTxOut.[product_line] = #rp_Invoice_To_Am.[product_line]                ,
         #tmpTxOut.[cc_prodco] = #rp_Invoice_To_Am.[cc_prodco]                  ,
         #tmpTxOut.[cc_project] = #rp_Invoice_To_Am.[cc_project]                 ,
         #tmpTxOut.[pr_num] = #rp_Invoice_To_Am.[pr_num]                     ,
         #tmpTxOut.[pr_name] = #rp_Invoice_To_Am.[pr_name]                     ,
         #tmpTxOut.[mj_num] = #rp_Invoice_To_Am.[mj_num]                     ,
         #tmpTxOut.[mj_name] = #rp_Invoice_To_Am.[mj_name]                     ,
         #tmpTxOut.[ms_num] = #rp_Invoice_To_Am.[ms_num]                     ,
         #tmpTxOut.[ms_name] = #rp_Invoice_To_Am.[ms_name]                     
		   FROM #tmpTxOut (NOLOCK) 
		   JOIN #rp_Invoice_To_Am  (NOLOCK) ON #rp_Invoice_To_Am.idinvoice = #tmptxout.invoice_id


/* 2017-08-29		
	  SELECT DISTINCT idInvoice_group 
	  INTO #tmpExclude
	  FROM #tmpTxOut (NOLOCK) 
	  WHERE idInvoice_group IN (SELECT DISTINCT idinvoice_group FROM #tmpTxOut 
	  WHERE (item_type = 'Invoice total' AND item_amount != 0)
	   -- AND (item_type = 'Total of all Payroll Checks' AND item_amount != 0)
	  )
*/


/* 2017-08-29		
	DELETE FROM #tmpTxOut where idInvoice_group IN (SELECT idInvoice_group FROM #tmpExclude);
*/
		/*
      SELECT DISTINCT idInvoice_group 
	  INTO #tmpExclude2
	  FROM #tmpTxOut (NOLOCK) 
	  WHERE idInvoice_group NOT IN (SELECT DISTINCT idinvoice_group FROM #tmpTxOut WHERE item_type = 'Invoice total')
	  
	  DELETE FROM #tmpTxOut where idInvoice_group IN (SELECT idInvoice_group FROM #tmpExclude2);
	  */

	  UPDATE ig
	  SET Posted_To_AR = GETDATE()
	  FROM [CapsPay].pr_invoice_group ig
	  JOIN #tmpkeys k
	  ON ig.Invoice_Group_Id = k.invoice_group_id
	  AND ig.is_deleted = 0

	  -- select * from #tmpTx
      DELETE FROM #tmpTxOut WHERE item_amount = 0 AND item_type NOT IN ('Invoice total', 'Net Pay');

	  UPDATE #tmpTxOut
	  SET
             #tmpTxOut.pr_num = tca.Producer_Number,
             #tmpTxOut.pr_name = tca.Producer_Name,
             #tmpTxOut.mj_num = tca.Major_Client_Number,
             #tmpTxOut.mj_name = tca.Major_Client_Name
	  FROM #tmpTxOut
	  JOIN [CapsPay].Aa_Tca_Hierarchy tca
	  ON #tmpTxOut.cc_prodco = tca.cc_prodco;


	  --#16976: delete the "Total of all Payroll Checks" record if pension only invoice
	  DELETE A FROM #tmpTxOut A
	  join CapsPay.Pa_Batch C on C.Invoice_Id = A.invoice_id
	  WHERE C.Batch_Type = 'PensionOnly' and A.item_type = 'GL' and A.item_description = 'Total of all Payroll Checks'


	  /*
	  --Final output (formatted)
	  DROP TABLE IF EXISTS #tOut

	  CREATE TABLE #tOut (id BIGINT IDENTITY, data VARCHAR(MAX));

	  INSERT INTO #tOut (data) 
	  SELECT '"idclient","am_customer_num","client_name","client_type","Proj_Name","job_number","idproject","cpcustno","ccompany2","ccurrcode","cc_prodco","cc_project","addr_line_1","addr_line_2","addr_city","addr_state","addr_zip","addr_country","phone","fax","email","remit_process_center_name","billto_addr_line_1","billto_addr_line_2","billto_addr_city","billto_addr_state","billto_addr_zip","billto_addr_country","billTo_contact","credit_terms","pr_num","pr_name","mj_num","mj_name","ms_num","ms_name","ideor","accountmate_db","pay_date","invoice_num","min_work_date","max_work_date","idproduct_line","acct_mask","due_date","idinvoice_group","idinvoice","item_type","item_description","item_amount","GL_Account","Pay_Code","Type"'
	  
	  INSERT INTO #tOut (data) 
      SELECT '"' + ISNULL(rtrim(A.idclient), '') + '",' +
             '"' + ISNULL(rtrim(A.am_customer_num), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.client_name, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(A.client_type), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.proj_name, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(A.job_number), '') + '",' +
             '"' + ISNULL(rtrim(A.idproject), '') + '",' +
             '"' + ISNULL(rtrim(A.cpcustno), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.ccompany2, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(A.ccurrcode), '') + '",' +
             '"' + ISNULL(rtrim(A.cc_prodco), '') + '",' +
             '"' + ISNULL(rtrim(A.cc_project), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.addr_line_1, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.addr_line_2, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.addr_city, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(A.addr_state), '') + '",' +
             '"' + ISNULL(rtrim(A.addr_zip), '') + '",' +
             '"' + ISNULL(rtrim(A.addr_country), '') + '",' +
             '"' + ISNULL(rtrim(A.phone), '') + '",' +
             '"' + ISNULL(rtrim(A.fax), '') + '",' +
             '"' + ISNULL(rtrim(A.email), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.remit_process_center_name, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.billto_addr_line_1, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.billto_addr_line_2, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.billto_addr_city, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(A.billto_addr_state), '') + '",' +
             '"' + ISNULL(rtrim(A.billto_addr_zip), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.billto_addr_country, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.billto_contact, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(A.credit_terms), '') + '",' +
             '"' + ISNULL(rtrim(A.pr_num), '') + '",' +
             '"' + ISNULL(rtrim(A.pr_name), '') + '",' +
             '"' + ISNULL(rtrim(A.mj_num), '') + '",' +
             '"' + ISNULL(rtrim(A.mj_name), '') + '",' +
             '"' + ISNULL(rtrim(A.ms_num), '') + '",' +
             '"' + ISNULL(rtrim(A.ms_name), '') + '",' +
             '"' + ISNULL(rtrim(A.ideor), '') + '",' +
             '"' + ISNULL(rtrim(A.accountmate_db), '') + '",' +
             '"' + ISNULL(rtrim(CONVERT(varchar, A.pay_date, 23)), '') + '",' +  --to yyyy-mm-dd format
             '"' + ISNULL(rtrim(A.invoice_num), '') + '",' +
             '"' + ISNULL(rtrim(CONVERT(varchar, A.min_work_date, 23)), '') + '",' +  --to yyyy-mm-dd format
             '"' + ISNULL(rtrim(CONVERT(varchar, A.max_work_date, 23)), '') + '",' +  --to yyyy-mm-dd format
             '"' + ISNULL(rtrim(A.idproduct_line), '') + '",' +
             '"' + ISNULL(rtrim(CASE
									WHEN A.client_type = 'EXTRAS' THEN
										CASE 
											WHEN B.Extras_Project_Type_Id = 1 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '01')  -- commercial
											WHEN B.Extras_Project_Type_Id = 2 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '05')	-- feature
											WHEN B.Extras_Project_Type_Id = 3 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '07')  -- OTT
											WHEN B.Extras_Project_Type_Id = 4 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '06')	-- TV
											WHEN B.Extras_Project_Type_Id = 5 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '01')	-- Promo, same as commerical
											WHEN B.Extras_Project_Type_Id = 6 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '99')	-- Other
											ELSE A.acct_mask 
										END
									ELSE A.acct_mask
								 END), '') + '",' +
             '"' + ISNULL(rtrim(CONVERT(varchar, A.due_date, 23)), '') + '",' +  --to yyyy-mm-dd format
             '"' + ISNULL(rtrim(A.idinvoice_group), '') + '",' +
             '"' + ISNULL(rtrim(A.idinvoice), '') + '",' +
             '"' + ISNULL(rtrim(A.item_type), '') + '",' +
             '"' + ISNULL(rtrim(REPLACE(REPLACE(A.item_description, '''', ''), '"', '')), '') + '",' +
             '"' + ISNULL(rtrim(A.item_amount), '') + '",' +
             '"' + ISNULL(rtrim(CASE
               WHEN LEFT(A.gl_account, 1) = '4' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 1) = '5' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 1) = '6' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 1) = '8' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 2) = '99' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               ELSE
                 A.gl_account
             END), '') + '",' +
			 '"' + ISNULL(rtrim(A.Pay_Code), '') + '",' +
			 '"' + ISNULL(rtrim(A.Type), '') + '"'
      FROM   #tmpTxOut A (NOLOCK) 
	  INNER JOIN Capspay.Cl_Project B (NOLOCK) ON B.Project_Id = A.idProject
	  ORDER BY A.ideor, A.idinvoice_group, A.invoice_num, A.item_type, A.item_description, A.gl_account;

	  INSERT INTO #tOut (data) SELECT ''

	  SELECT data FROM #tOut ORDER BY id;
	  */
	 
	  --Final output
      SELECT A.idclient,
             A.am_customer_num,
             REPLACE(REPLACE(A.client_name, '''', ''), '"', '') AS client_name,
             A.client_type,
             REPLACE(REPLACE(A.proj_name, '''', ''), '"', '') AS Proj_Name,
             A.job_number,
             A.idproject,
             A.cpcustno,
             REPLACE(REPLACE(A.ccompany2, '''', ''), '"', '') AS ccompany2,
             A.ccurrcode,
             A.cc_prodco,
             A.cc_project,
             REPLACE(REPLACE(A.addr_line_1, '''', ''), '"', '') AS addr_line_1,
             REPLACE(REPLACE(A.addr_line_2, '''', ''), '"', '') AS addr_line_2,
             REPLACE(REPLACE(A.addr_city, '''', ''), '"', '') AS addr_city,
             A.addr_state,
             A.addr_zip,
             A.addr_country,
             A.phone,
             A.fax,
             A.email,
             REPLACE(REPLACE(A.remit_process_center_name, '''', ''), '"', '') AS remit_process_center_name,
             REPLACE(REPLACE(A.billto_addr_line_1, '''', ''), '"', '') AS billto_addr_line_1,
             REPLACE(REPLACE(A.billto_addr_line_2, '''', ''), '"', '') AS billto_addr_line_2,
             REPLACE(REPLACE(A.billto_addr_city, '''', ''), '"', '') AS billto_addr_city,
             A.billto_addr_state,
             A.billto_addr_zip,
             REPLACE(REPLACE(A.billto_addr_country, '''', ''), '"', '') AS billto_addr_country,
             REPLACE(REPLACE(A.billto_contact, '''', ''), '"', '') AS billTo_contact,
             A.credit_terms,
             A.pr_num,
             A.pr_name,
             A.mj_num,
             A.mj_name,
             A.ms_num,
             A.ms_name,
             A.ideor,
             A.accountmate_db,
             A.pay_date,
             A.invoice_num,
             A.min_work_date,
             A.max_work_date,
             A.idproduct_line,
			 --13190: if client is Extras replace last 2-digit acct_mask with Extra Project Type coding
             --acct_mask,
			 CASE
				WHEN A.client_type = 'EXTRAS' THEN
					CASE 
						WHEN B.Extras_Project_Type_Id = 1 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '01')	-- commercial
						WHEN B.Extras_Project_Type_Id = 2 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '05')	-- feature
						WHEN B.Extras_Project_Type_Id = 3 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '07')	-- OTT
						WHEN B.Extras_Project_Type_Id = 4 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '06')	-- TV
						WHEN B.Extras_Project_Type_Id = 5 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '01')	-- Promo, same as commerical
						WHEN B.Extras_Project_Type_Id = 6 THEN concat(SUBSTRING(A.acct_mask, 1, 8), '99')	-- Other
						ELSE A.acct_mask 
					END
				ELSE A.acct_mask
			 END as acct_mask,
             A.due_date,
             A.idinvoice_group,
             A.idinvoice,
             A.item_type,
             REPLACE(REPLACE(A.item_description, '''', ''), '"', '') AS item_description,
             A.item_amount,
             CASE
               WHEN LEFT(A.gl_account, 1) = '4' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 1) = '5' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 1) = '6' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 1) = '8' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               WHEN LEFT(A.gl_account, 2) = '99' THEN
                 concat(SUBSTRING(A.gl_account, 1, 8), SUBSTRING(A.acct_mask, 9, 2))
               ELSE
                 A.gl_account
             END AS GL_Account,
			 A.Pay_Code,
			 A.Type
      FROM   #tmpTxOut A (NOLOCK) 
	  INNER JOIN Capspay.Cl_Project B (NOLOCK) ON B.Project_Id = A.idProject
	  ORDER BY A.ideor, A.idinvoice_group, A.invoice_num, A.item_type, A.item_description, A.gl_account;

      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx

      IF OBJECT_ID('tempdb..#tmpTxOut') IS NOT NULL
        DROP TABLE #tmpTxOut

      IF OBJECT_ID('tempdb..#tmp_net_pay') IS NOT NULL
        DROP TABLE #tmp_net_pay

      IF OBJECT_ID('tempdb..#rp_invoice_to_am') IS NOT NULL
        DROP TABLE #rp_invoice_to_am

      IF OBJECT_ID('tempdb..#tmp_invoice_count') IS NOT NULL
        DROP TABLE #tmp_invoice_count

      IF OBJECT_ID('tempdb..#tmp_net_pay') IS NOT NULL
        DROP TABLE #tmp_net_pay

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysIG') IS NOT NULL
        DROP TABLE #tmpkeysIG

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..tmpKeys3') IS NOT NULL
        DROP TABLE Tmpkeys3

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals

	  IF OBJECT_ID('tempdb..#t_swrh') IS NOT NULL
        DROP TABLE #t_swrh

	  IF OBJECT_ID('tempdb..#t_swrr') IS NOT NULL
        DROP TABLE #t_swrr

	  IF OBJECT_ID('tempdb..#t_swrg') IS NOT NULL
        DROP TABLE #t_swrg

	  IF OBJECT_ID('tempdb..#t_swr') IS NOT NULL
        DROP TABLE #t_swr

	  IF OBJECT_ID('tempdb..#t_hf_rebate') IS NOT NULL
        DROP TABLE #t_hf_rebate

	  IF OBJECT_ID('tempdb..#t_hf_rebate_gross') IS NOT NULL
        DROP TABLE #t_hf_rebate_gross

	  IF OBJECT_ID('tempdb..#t_wc_rebate') IS NOT NULL
        DROP TABLE #t_wc_rebate

	  IF OBJECT_ID('tempdb..#t_wc_rebate_gross') IS NOT NULL
        DROP TABLE #t_wc_rebate_gross
  ----------------------------------------------------------------------------------------------------
END
GO