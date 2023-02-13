SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go
CREATE PROCEDURE [CapsPay].[rp_ap_interface_to_oracle_rebates] (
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
                                                       @P_Invoice_Date_From     DATE='2023-04-01',
                                                       @P_Invoice_Date_To       DATE='2023-06-30',
                                                       @P_Check_Date_From       DATE,
                                                       @P_Check_Date_To         DATE,
                                                       @P_Invoice_State         SMALLINT,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
                                                       @P_Order_By              VARCHAR(100),
                                                       @P_Eor_Id                TINYINT,
                                                       @P_User_Id               INT=707
													   )
AS
BEGIN
      DECLARE
        @P_Work_Start_Date_From DATE,
        @P_Work_Start_Date_To   DATE,
		@P_AR_Date DATE;
      DECLARE @Debug INT = 1;
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
	  -- 2021-06-17 1001004062
	  SET @P_AR_Date = FORMAT(GETDATE(), 'yyyy-MM-05');
	  SET @P_AR_Date = FORMAT(DATEADD(DAY, 5, @P_Invoice_Date_To), 'yyyy-MM-05');

	  SET @P_Work_Start_Date_From = @P_Invoice_Date_From;
	  SET @P_Work_Start_Date_To = @P_Invoice_Date_To;


/*
SELECT GETDATE()

DECLARE @RC int
DECLARE @P_Office_Id_From int
DECLARE @P_Client_Name_From varchar(100)
DECLARE @P_Client_Name_To varchar(100)
DECLARE @P_Proj_Name_From varchar(100)
DECLARE @P_Proj_Name_To varchar(100)
DECLARE @P_Invoice_Group_Id_From int
DECLARE @P_Invoice_Group_Id_To int
DECLARE @P_Invoice_Number_From bigint -- =1001003539
DECLARE @P_Invoice_Number_To bigint -- =1001003539
DECLARE @P_Batch_Id_From int
DECLARE @P_Batch_Id_To int
DECLARE @P_Invoice_Date_From date ='2022-10-01'
DECLARE @P_Invoice_Date_To date ='2022-12-31'
DECLARE @P_Check_Date_From date
DECLARE @P_Check_Date_To date
DECLARE @P_Invoice_State smallint
DECLARE @P_Order_By varchar(100)
DECLARE @P_Eor_Id tinyint
DECLARE @P_User_Id int=707

EXECUTE @RC = #rp_ap_interface_to_oracle_rebates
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


	  IF OBJECT_ID('tempdb..#t_hf_rebate_gross') IS NOT NULL
        DROP TABLE #t_hf_rebate_gross

	  IF OBJECT_ID('tempdb..#t_wc_rebate_gross') IS NOT NULL
        DROP TABLE #t_wc_rebate_gross

      IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
        DROP TABLE #tmpbatch_types

      IF OBJECT_ID('tempdb..#tmpKeys_rebates') IS NOT NULL
        DROP TABLE #tmpkeys_rebates

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..tmpKeys3') IS NOT NULL
        DROP TABLE Tmpkeys3

      IF OBJECT_ID('tempdb..#tmptx_rebates') IS NOT NULL
        DROP TABLE #tmptx_rebates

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


      /* ******************************* begin invoice detail ****************************************************** */
      CREATE TABLE #tmptx_rebates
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


      CREATE TABLE #rp_invoice_rebates
        (
           [accountmate_db]                   [VARCHAR](45) NULL,
           [invoice_num]                      [CHAR](10) NULL,
           [pay_date]                         [DATE] NULL,
           [ar_date]                          [DATETIME] NULL,
           [min_work_date]                    [DATETIME] NULL,
           [max_work_date]                    [DATETIME] NULL,
           [cc_prodco]                        [VARCHAR] (10) null,
           [cc_project]                       [VARCHAR] (10) null,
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
           [vendor_no2]                       [VARCHAR] (30) NULL,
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
		   [client_id]					      BIGINT NULL,
		   [project_id]					      BIGINT NULL,
		   [idproduct_line]					  BIGINT NULL,
		   [product_line]					  [VARCHAR] (10) NULL,
		   [acct_mask]						  [VARCHAR] (30) NULL,
           [item_type]						  [VARCHAR] (50) NULL,
		   [Pay_Code]						  [VARCHAR] (50) NULL,
		   [Rebate]                           DECIMAL (16, 4) NULL,
		   [Pay_Code_Type]                    [VARCHAR](20) NULL,
		   [Ap_Rebate_Invoice_Id]             [BIGINT] NULL,
		   [AP_Invoice_Id]                    [BIGINT] NULL,
		   [AP_Invoice_Row_Number]            [BIGINT] NULL,
		   [AP_Invoice_Detail_Line_Id]        [BIGINT] NULL,
   		   [Is_Deleted]						  [BIT] NULL,
		   [Created_By]						  [INT] NULL,
			[Created_On]						  [DATETIME] NULL,
			[Updated_By]						  [INT] NULL,
			[Updated_On]					      [DATETIME] NULL
        );
		-- alter table #rp_invoice add [AP_Invoice_Line_Id] BIGINT;
		-- alter table #rp_invoice add [AP_Invoice_Detail_Id] BIGINT;
      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  'sent to G/L

      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

	  
	INSERT INTO #rp_invoice_rebates
	(
           [accountmate_db], --                   [VARCHAR](45) NULL,
           [invoice_num], --                      [CHAR](10) NULL,
           [ar_date], --                          [DATETIME] NULL,
           [min_work_date], --                    [DATETIME] NULL,
           [max_work_date], --                    [DATETIME] NULL,
           [cc_prodco], --                        [INT] NULL,
           [cc_project], --                       [INT] NULL,
           [am_customer_num], --                  [CHAR](15) NULL,
           [invoice_group], --                    [INT] NULL,
           [batch], --                            [BIGINT] NULL,
           [proj_name], --                        [VARCHAR](45) NULL,
           [client_name], --                      [VARCHAR](100) NULL,
           [remit_process_center_name], --        [CHAR](45) NULL,
           [client_type], --                      [CHAR](20) NULL,
           [type], --                             [CHAR](20) NULL,
		   [employee_name],  --                    [VARCHAR](100) NULL,
           [ssn], --                              [VARCHAR](11) NULL,
           [amount] --                           [DECIMAL](18, 2) NULL,
           ,[vendor_no], --                        [VARCHAR] (15) NULL,
           [vendor_name], --                      [VARCHAR] (50) NULL,
           [vendor_no2], --                       [VARCHAR] (30) NULL,
           [vendor_name2], --                     [VARCHAR] (50) NULL,
           [additional_info], --                  [CHAR](50) NULL,
           [state]  , --                            [CHAR](15) NULL,
           [lia_gl_acct], --                      [CHAR](30) NULL,
           [exp_gl_acct], --                      [CHAR](30) NULL,
		   [project_id], --					      BIGINT NULL,
		   [idproduct_line], --					  BIGINT NULL,
		   [invoice_id],
		   [acct_mask], --						  [VARCHAR] (30) NULL,
		   [Pay_Code], --						  [VARCHAR] (50) NULL,
           [item_type], --						  [VARCHAR] (50) NULL,
		   [Rebate], --                           DECIMAL (16, 2) NULL,
		   [Pay_Code_Type] --                    [VARCHAR](20) NULL,
		) 
		
	
																						
																								 
														   
  
	   select
		accountmate_db AS accountmate_db,
		invoice_id as invoice_num,
		null as ar_date,
		@P_Work_Start_Date_From as min_work_date,
		@P_Work_Start_Date_to as max_work_date,
		-- '00000' as ProdCo,
		'00000' as ProdCo,
		'00000' as Project,
		am_customer_num as am_customer_num,
		invoice_group_id as invoice_group,
		invoice_id as batch,
		'FINANCE DEFAULT PROJECT' as proj_name,
		'FINANCE DEFAULT PROJECT' as client_name,
		 remit_process_center_name as remit_process_center_name,
		client_type as client_type,
		type as type,
		'customer name' as employee_name
		,null as ssn,
		-(t.item_amount) as amount
		, 'cust_zip' as vendor_no,
		'cust_addr_line_1' as vendor_name,
		CASE WHEN t.Pay_Code = 'WC Rebate' THEN 'Workers Comp Rebate' ELSE 'Handling Fee Rebate' END AS vendor_no2,
		left('cust addr line #2',15) as vendor_name2,
		'cust city' as additional_info,
		'STATE' as state,
		gl_account as lia_gl_acct,
		gl_account as exp_gl_acct,
		null as project_id
		, null as idproduct_line,
		t.invoice_id as invoice_id,
		null as acct_mask,
		t.Pay_Code as pay_code,
		t.item_type as item_type,
		SUBSTRING(item_description, PATINDEX('%[0-9]%', item_description), PATINDEX('%[%]%', item_description)- PATINDEX('%[0-9]%', item_description)) as rebate,
		type as pay_code_type
	   from [CapsPay].[Pr_AR_Invoice] t
	   where pay_date between @P_Invoice_Date_From AND @P_Invoice_Date_To
	   AND pay_code like '%rebate%'
	   and gl_account like '2%'
	   -- SELECT PATINDEX('%[0-9]%', 'Handling Fee Rebate 1.125%'), PATINDEX('%[%]%', 'Handling Fee Rebate 1.125%'), SUBSTRING('Handling Fee Rebate 1.125%', PATINDEX('%[0-9]%', 'Handling Fee Rebate 1.125%'), PATINDEX('%[%]%', 'Handling Fee Rebate 1.125%')- PATINDEX('%[0-9]%', 'Handling Fee Rebate 1.125%'))

	 UPDATE i
	 set i.invoice_group_id = ig.Invoice_Group_Id,
	 i.invoice_group = ig.Invoice_Group_Id,
	 i.pay_date = ig.pay_date
	 FROM 	 #rp_invoice_rebates i
	 join capspay.pa_batch ba
	 on i.invoice_id = ba.invoice_id
	 and ba.is_deleted = 0
	 JOIN capspay.pr_invoice inv
	 on ba.invoice_id = inv.Invoice_id
	 and ba.is_deleted = 0
	 join capspay.pr_invoice_group ig
	 on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	 and ig.is_deleted = 0
-- select * from #rp_invoice	 

      UPDATE r
      SET    r.accountmate_db = eor.accountmate_db,
             r.invoice_num = inv.invoice_num,
             r.ar_date = ig.pay_date,
             r.cc_prodco = '00000', -- cli.cc_prodco,
             r.cc_project = '00000', -- proj.cc_project,
             r.am_customer_num = cli.am_customer_num,
             r.batch = ba.batch_id,
             -- #rp_invoice.proj_name = LEFT(proj.proj_name, 45),
             -- #rp_invoice.client_name = LEFT(cli.client_name, 100),
             r.remit_process_center_name = LEFT(office.[process_center_name], 45),
             r.client_type = ct.client_type,
             r.ssn = null,
			 r.project_id = proj.project_id
	  FROM   #rp_invoice_rebates r (Nolock)
             JOIN Capspay.Pr_Invoice_Group ig (Nolock) ON r.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
             JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
--													 AND #rp_invoice.invoice_id= inv.Invoice_id
             JOIN Capspay.Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
             --JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.invoice_group_id = ig.invoice_group_id
             --                                         AND ps.is_deleted = 0
             --JOIN Capspay.Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
             --                                                AND tch.is_deleted = 0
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
--      WHERE  #rp_Invoice.type = 'PEN';


  /*    UPDATE #rp_invoice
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
                   JOIN   CapsPay.vw_tc_timecard_gross tcg (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                    AND tcg.is_deleted = 0
                   GROUP  BY
                    ps.pay_sheet_id) agg ON agg.pay_sheet_id = #rp_Invoice.pay_sheet_id;
*/
      UPDATE #rp_invoice_rebates
      SET    proj_name = REPLACE(REPLACE(proj_name, '''', ''), '"', ''),
             client_name = REPLACE(REPLACE(client_name, '''', ''), '"', ''),
             remit_process_center_name = REPLACE(REPLACE(remit_process_center_name, '''', ''), '"', ''),
             employee_name = REPLACE(REPLACE(employee_name, '''', ''), '"', ''),
             vendor_no = REPLACE(REPLACE(vendor_no, '''', ''), '"', ''),
             vendor_no2 = REPLACE(REPLACE(vendor_no2, '''', ''), '"', ''),
             vendor_name = REPLACE(REPLACE(vendor_name, '''', ''), '"', ''),
             vendor_name2 = REPLACE(REPLACE(vendor_name2, '''', ''), '"', ''),
             additional_info = REPLACE(REPLACE(additional_info, '''', ''), '"', '');

    /*
	SELECT invoice_group_id,
             invoice_num
      INTO   #invoice_list_id
      FROM   #rp_invoice
      GROUP  BY
        invoice_group_id,
        invoice_num;
		*/
/*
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
*/
      UPDATE I
      SET   i.product_line = pl.Product_Line,
			i.acct_mask = pl.Acct_Mask,
			i.idproduct_line = pl.Product_Line_Id
      FROM   #rp_invoice_rebates i
             JOIN Capspay.Cl_Project p ON i.project_id = p.project_id
                                          AND p.is_deleted = 0
             JOIN Capspay.Cl_Client c ON p.client_id = c.client_id
                                         AND c.is_deleted = 0
			 JOIN Capspay.Ax_Product_Line pl ON COALESCE(p.product_line_id, c.product_line_id) = pl.product_line_id



      UPDATE I
      SET   i.am_customer_num = cli.am_customer_num,
			i.remit_process_center_name = office_remit.Process_Center_Name,
			i.employee_name = cli.Client_Name,
			i.vendor_no = claddr.Zip,
			i.vendor_name = claddr.Addr_Line_1,
			i.vendor_name2 = claddr.Addr_Line_2,
			i.additional_info = claddr.City,
			i.state = claddr.State,
			i.client_type = clt.Client_Type,
			i.cc_prodco = cli.CC_ProdCo,
			i.eor_id = cli.Eor_Id,
			i.client_id = cli.Client_Id
      FROM   #rp_invoice_rebates i
		     JOIN [Capspay].[pr_invoice] inv
			 on i.invoice_id = inv.Invoice_Id
			 and inv.Is_Deleted = 0
			 join [Capspay].[pr_invoice_group] ig
			 on inv.Invoice_Group_Id = ig.Invoice_Group_Id
			 and ig.is_deleted = 0
             JOIN [CapsPay].Pa_Batch ba (Nolock) ON ba.invoice_id = inv.invoice_id
                                                         AND ba.is_deleted = 0
             JOIN [CapsPay].cl_project proj (Nolock) ON proj.project_id = ba.project_id
                                                         AND proj.is_deleted = 0
             JOIN [CapsPay].cl_client cli (Nolock) ON proj.client_id = cli.client_id
                                                         AND cli.is_deleted = 0
             LEFT JOIN [CapsPay].Cl_Client_Billing_Contact clAddr  (NOLOCK) ON cli.client_id = clAddr.client_id
                                                                     AND clAddr.addr_type = 'P'
                                                                     AND clAddr.is_deleted = 0
             LEFT JOIN [CapsPay].Ax_Office office_remit  (NOLOCK) ON ba.Invoice_Office_Id = office_remit.office_id
                                                           AND office_remit.is_deleted = 0
            LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                                 AND clt.is_deleted = 0


	update #rp_invoice_rebates set ar_date = @P_AR_Date, 
		invoice_group = null, 
		invoice_group_id = null, 
		batch = null, 
		project_id=null, 
		idproduct_line = null,
	    min_work_date = @P_Work_Start_Date_From,
	    max_work_date = @P_Work_Start_Date_To


	/*  UPDATE CapsPay.Pr_Invoice_Group
	  SET posted_to_AP = GETDATE()
	  FROM CapsPay.Pr_Invoice_Group
	  JOIN #rp_invoice
	  ON Pr_Invoice_Group.invoice_group_id = #rp_invoice.invoice_group_id;
	  */
	  /*
	  select * from CapsPay.Ap_Rebate_Invoice
	  truncate table CapsPay.Ap_Rebate_Invoice
	  -- DROP TABLE CapsPay.Ap_Rebate_Invoice
	  CREATE TABLE CapsPay.Ap_Rebate_Invoice (
		Ap_Rebate_Invoice_Id [bigint] IDENTITY(1500,1) NOT FOR REPLICATION NOT NULL,
		AP_Invoice_Id [bigint] NULL,
		Eor_Id [tinyint] NULL,
		CC_ProdCo [VARCHAR] (10) NULL,
		Client_Id [int] NOT NULL,
		AR_Date [date] NULL,
	    [Pay_Code] [VARCHAR] (50) NULL,
		Is_Deleted [bit] NULL,
		Created_By [int] NULL,
		Created_On [datetime] NULL,
		Updated_By [int] NULL,
		Updated_On [datetime] NULL
		);
		 

	truncate table CapsPay.Ap_Rebate_invoice_detail

	  DROP TABLE CapsPay.Ap_Rebate_Invoice_Detail
		
      CREATE TABLE CapsPay.Ap_Rebate_Invoice_Detail
        (
		   [Ap_Rebate_Invoice_Detail_Id]      [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		   [Ap_Rebate_Invoice_Id]			  [bigint] NULL,
           [accountmate_db]                   [VARCHAR](45) NULL,
           [invoice_num]                      [CHAR](10) NULL,
		   [pay_date]                         [DATE] NULL,
           [ar_date]                          [DATETIME] NULL,
           [min_work_date]                    [DATETIME] NULL,
           [max_work_date]                    [DATETIME] NULL,
           [cc_prodco]                        [VARCHAR] (10) null,
           [cc_project]                       [VARCHAR] (10) null,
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
           [vendor_no2]                       [VARCHAR] (30) NULL,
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
		   [AP_Invoice_Id]                    [BIGINT] NULL,
		   [AP_Invoice_Row_Number]            [BIGINT] NULL,
		   [AP_Invoice_Detail_Line_Id]        [BIGINT] NULL,
		   [Is_Deleted]						  [bit] NULL,
		   [Created_By]						  [int] NULL,
		   [Created_On]						  [datetime] NULL,
		   [Updated_By]						  [int] NULL,
		   [Updated_On]					      [datetime] NULL

        );

		alter table #rp_in
	  select ap_rebate_invoice_id from CapsPay.ap_rebate_invoice
	  select * from #rp_invoice order by eor_id, invoice_num, cc_prodco

	  */


     UPDATE r
	 SET ap_invoice_detail_line_Id = agg.ap_invoice_detail_line_id
	 FROM #rp_invoice_rebates r
	 join
	 (
     SELECT eor_id, cc_prodco, invoice_num, r.Pay_Code, client_id,
	 ROW_NUMBER() OVER (PARTITION BY CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date), client_id) ORDER BY eor_id, cc_prodco, invoice_num, pay_code) AS AP_Invoice_Detail_Line_Id
	 FROM #rp_invoice_rebates r
	 --order by eor_id, cc_prodco, invoice_num, pay_code
	 ) agg
	 on r.invoice_num = agg.invoice_num
	 and r.eor_id = agg.eor_id
	 and r.cc_prodco = agg.cc_prodco
	 and r.Pay_Code = agg.Pay_Code
	 and r.client_id = agg.client_id;


	 /*
     UPDATE r
	 SET AP_Invoice_Detail_Id = agg.ap_invoice_detail_id
	 FROM #rp_invoice r
	 join
	 (
     SELECT eor_id, cc_prodco, invoice_num, r.Pay_Code,
	 ROW_NUMBER() OVER (PARTITION BY invoice_num, CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date)) ORDER BY eor_id, cc_prodco, invoice_num, pay_code) AS AP_Invoice_Detail_Id
	 FROM #rp_invoice r
--	 order by invoice_num, pay_code
	 ) agg
	 on r.invoice_num = agg.invoice_num
	 and r.Pay_Code = agg.Pay_Code
	 */

     UPDATE r
	 SET r.AP_Invoice_Row_Number = agg.ap_invoice_row_number
	 FROM #rp_invoice_rebates r
	 join
	 (
     SELECT eor_id, cc_prodco, invoice_num, pay_code, ar_period, client_id,
	 ROW_NUMBER() OVER (PARTITION BY ar_period, eor_id, cc_prodco, client_id ORDER BY ar_period, eor_id, cc_prodco, invoice_num) AS AP_Invoice_Row_Number
	 from
	 (
	 select cc_prodco, eor_id, invoice_num, pay_code, CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date)) as ar_period, client_id
	 FROM #rp_invoice_rebates r
--	 where r.cc_prodco=8038
	 group by cc_prodco, eor_id, invoice_num, pay_code, CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date)), client_id
	 ) agg1
	-- order by eor_id, cc_prodco, invoice_num, pay_code
	 ) agg
	 on r.eor_id = agg.eor_id
	 and r.cc_prodco = agg.cc_prodco
	 and r.Pay_Code = agg.Pay_Code
     and r.invoice_num = agg.invoice_num
	 and CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date)) = agg.ar_period
	 AND r.client_id = agg.client_id;


-- select distinct ap_invoice_id from #rp_invoice
     UPDATE r
	 SET AP_Invoice_Id = agg.ap_invoice_id
	 FROM #rp_invoice_rebates r
	 join
	 (
     SELECT eor_id, cc_prodco, ar_period, pay_code, client_id,
	 ROW_NUMBER() OVER (PARTITION BY ar_period ORDER BY eor_id, cc_prodco, client_id) AS AP_Invoice_Id
	 from
	 (
	 select cc_prodco, eor_id, CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date)) as ar_period, pay_code, client_id
	 FROM #rp_invoice_rebates r
	 group by cc_prodco, eor_id, CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date)), pay_code, client_id
--	 order by cc_prodco, pay_code
	 ) agg1
-- order by cc_prodco, pay_code
	 ) agg
	 on r.cc_prodco = agg.cc_prodco
	 and r.eor_id = agg.eor_id
	 and r.pay_code = agg.pay_code
	 and CONCAT(DATEPART(year, ar_date), '-', DATEPART(quarter, ar_date)) = agg.ar_period
	 and r.client_id = agg.client_id


	 UPDATE #rp_invoice_rebates
	 set Is_Deleted = 0,
	 Created_By = @P_User_Id,
	 Created_On = GETDATE(),
	 Updated_By = @P_User_Id,
	 Updated_On = GETDATE(),
	 acct_mask = NULL
	 -- select * from #rp_invoice

	 BEGIN TRANSACTION
	  DECLARE @AP_Invoice_Id [BIGINT],
	    @ap_rebate_invoice_id [BIGINT],
		@Eor_Id [SMALLINT],
		@CC_ProdCo [VARCHAR] (10),
		@Client_Id [int],
		@AR_Date [date],
		@Pay_Code [VARCHAR] (50),
		@am_customer_num [VARCHAR] (20);
	  
	  --DECLARE @P_User_Id int = 707



/* DO I EVEN NEED THIS? YES */
	 DECLARE C1 CURSOR FOR 
	 SELECT DISTINCT AP_Invoice_Id, -- [bigint] NULL,
		Eor_Id,
		CC_ProdCo, -- [VARCHAR] (10) NULL,
		-- MAX(Client_Id) AS client_id, -- [int] NOT NULL,
		Client_Id AS client_id, -- [int] NOT NULL,
		AR_Date, -- [date] NULL,
		pay_code,
		am_customer_num
		--Is_Deleted, -- [bit] NULL,
		--Created_By, -- [int] NULL,
		--Created_On, -- [datetime] NULL,
		--Updated_By, -- [int] NULL,
		--Updated_On -- [datetime] NULL
	FROM #rp_invoice_rebates
--	GROUP BY ap_invoice_id, eor_id, cc_prodco, ar_date, pay_code, client_id, am_customer_num
	ORDER BY AP_Invoice_Id;

	OPEN C1;
	FETCH NEXT FROM C1 INTO @ap_invoice_id, @eor_id, @cc_prodco, @client_id, @ar_date, @pay_code, @am_customer_num;
	WHILE @@FETCH_STATUS = 0
	BEGIN
	      INSERT INTO [CapsPay].[Pr_Ap_Rebate_Invoice_Detail]
		  (
			AP_Invoice_Id, -- [bigint] NULL,
			Eor_Id,
			CC_ProdCo, -- [VARCHAR] (10) NULL,
			-- client, -- [int] NOT NULL,
			AR_Date, -- [date] NULL,
		   [Pay_Code],
		   [am_customer_num],
			Is_Deleted, -- [bit] NULL,
			Created_By, -- [int] NULL,
			Created_On, -- [datetime] NULL,
			Updated_By, -- [int] NULL,
			Updated_On -- [datetime] NULL
		)
		SELECT	@AP_Invoice_Id, -- [bigint] NULL,
			@Eor_Id,
			@CC_ProdCo, -- [VARCHAR] (10) NULL,
			-- @Client_Id, -- [int] NOT NULL,
			@AR_Date, -- [date] NULL,
			@Pay_code,
			@am_customer_num,
			0, -- [bit] NULL,
			@P_User_Id, -- [int] NULL,
			GETDATE() AS Created_On, -- [datetime] NULL,
			@P_User_Id AS Updated_By, -- [int] NULL,
			GETDATE() AS Updated_On -- [datetime] NULL
	    SET @ap_rebate_invoice_id = SCOPE_IDENTITY();
		UPDATE #rp_invoice_rebates SET Ap_Rebate_Invoice_Id = @ap_rebate_invoice_id WHERE ap_invoice_id = @ap_invoice_id;
		FETCH NEXT FROM C1 INTO @ap_invoice_id, @eor_id, @cc_prodco, @client_id, @ar_date, @pay_code, @am_customer_num;
	END
	CLOSE C1;
	DEALLOCATE C1;

	-- select * from #rp_invoice
	-- select DISTINCT ap_invoice_id from Capspay.Ap_Rebate_Invoice
	-- select * from Capspay.Ap_Rebate_Invoice_Detail

/*
select * from #rp_invoice order by ap_invoice_detail_line_id
-- where cc_prodco = 8038
order by cc_prodco, invoice_num, Pay_Code
*/

	   INSERT INTO [CapsPay].[Pr_Ap_Rebate_Invoice_Detail]
	   (
           [accountmate_db], --                   [VARCHAR](45) NULL,
           [invoice_num], --                      [CHAR](10) NULL,
		   [pay_date], --                         [DATE] NULL,
           [ar_date], --                          [DATETIME] NULL,
           [min_work_date], --                    [DATETIME] NULL,
           [max_work_date], --                    [DATETIME] NULL,
           [cc_prodco], --                        [VARCHAR] (10) null,
           [cc_project], --                       [VARCHAR] (10) null,
           [am_customer_num], --                  [CHAR](15) NULL,
           [invoice_group], --                    [INT] NULL,
           [batch], --                            [BIGINT] NULL,
           [proj_name], --                        [VARCHAR](45) NULL,
           [client_name], --                      [VARCHAR](100) NULL,
           [remit_process_center_name], --        [CHAR](45) NULL,
           [client_type], --                      [CHAR](20) NULL,
           [type], --                             [CHAR](20) NULL,
           [employee_name], --                    [VARCHAR](100) NULL,
           [ssn], --                              [VARCHAR](11) NULL,
           [amount], --                           [DECIMAL](18, 2) NULL,
           [vendor_no], --                        [VARCHAR] (15) NULL,
           [vendor_name], --                      [VARCHAR] (50) NULL,
           [vendor_no2], --                       [VARCHAR] (30) NULL,
           [vendor_name2], --                     [VARCHAR] (50) NULL,
           [additional_info], --                  [CHAR](50) NULL,
           [state], --                            [CHAR](15) NULL,
           [lia_gl_acct], --                      [CHAR](30) NULL,
           [exp_gl_acct], --                      [CHAR](30) NULL,
           [eor_id], --                           INT NULL,
           [invoice_group_id], --                 BIGINT NULL,
           [pay_sheet_id], --                     BIGINT NULL,
           [eor_employee_id], --                  BIGINT NULL,
           [check_number], --                     BIGINT NULL,
           [timecard_header_id], --               BIGINT NULL,
           [timecard_deduction_id], --            BIGINT NULL,
           [ps_deduction_id], --                  BIGINT NULL,
           [ps_eor_tax_id], --                    BIGINT NULL,
           [timecard_billing_tax_id], --          BIGINT NULL,
           [timecard_billing_deduction_id], --    BIGINT NULL,
           [timecard_billing_workers_comp_id], -- BIGINT NULL,
           [eor_employee_minor_trust_fund_id], -- BIGINT NULL,
           [eor_employee_garnishment_id], --      BIGINT NULL,
           [eor_employee_deduction_id], --        BIGINT NULL,
           [tc_fringe_id], --                     BIGINT NULL,
           [invoice_id], --                       BIGINT NULL,
		   [project_id], --					      BIGINT NULL,
		   [idproduct_line], --					  BIGINT NULL,
		   [product_line], --					  [VARCHAR] (10) NULL,
		   [acct_mask], --						  [VARCHAR] (30) NULL,
           [item_type], --						  [VARCHAR] (50) NULL,
		   [Pay_Code], --						  [VARCHAR] (50) NULL,
		   [Rebate], --                           DECIMAL (16, 2) NULL,
		   [Pay_Code_Type], --                    [VARCHAR](20) NULL,
		   [AP_Rebate_Invoice_Id], --                    [BIGINT] NULL
		   [AP_Invoice_Id], --                    [BIGINT] NULL
		   [AP_Invoice_Row_Number], --            [BIGINT] NULL,
		   [AP_Invoice_Detail_Line_Id], --        [BIGINT] NULL
		   [Is_Deleted], --						  [bit] NULL,
		   [Created_By], --						  [int] NULL,
		   [Created_On], --						  [datetime] NULL,
		   [Updated_By], --						  [int] NULL,
		   [Updated_On] --					      [datetime] NULL
	   )
      SELECT accountmate_db,
             invoice_num,
			 pay_date,
             ar_date,
             min_work_date,
             max_work_date,
             cc_prodco,
             cc_project,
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
             ROUND(amount, 16, 2) AS amount,
             vendor_no,
             vendor_name,
             vendor_no2,
             vendor_name2,
             additional_info,
             state,
             lia_gl_acct,
             exp_gl_acct,
           [eor_id], --                           INT NULL,
           [invoice_group_id], --                 BIGINT NULL,
           [pay_sheet_id], --                     BIGINT NULL,
           [eor_employee_id], --                  BIGINT NULL,
           [check_number], --                     BIGINT NULL,
           [timecard_header_id], --               BIGINT NULL,
           [timecard_deduction_id], --            BIGINT NULL,
           [ps_deduction_id], --                  BIGINT NULL,
           [ps_eor_tax_id], --                    BIGINT NULL,
           [timecard_billing_tax_id], --          BIGINT NULL,
           [timecard_billing_deduction_id], --    BIGINT NULL,
           [timecard_billing_workers_comp_id], -- BIGINT NULL,
           [eor_employee_minor_trust_fund_id], -- BIGINT NULL,
           [eor_employee_garnishment_id], --      BIGINT NULL,
           [eor_employee_deduction_id], --        BIGINT NULL,
           [tc_fringe_id], --                     BIGINT NULL,
           [invoice_id], --                       BIGINT NULL,
		   [project_id], --					      BIGINT NULL,
		   [idproduct_line], --					  BIGINT NULL,
		   [product_line], --					  [VARCHAR] (10) NULL,
		   [acct_mask], --						  [VARCHAR] (30) NULL,
           [item_type], --						  [VARCHAR] (50) NULL,
		   [Pay_Code], --						  [VARCHAR] (50) NULL,
		   [Rebate], --                           DECIMAL (16, 2) NULL,
		   [Pay_Code_Type], --                    [VARCHAR](20) NULL,
		   [AP_Rebate_Invoice_Id], --                    [BIGINT] NULL
		   [AP_Invoice_Id], --                    [BIGINT] NULL
		   [AP_Invoice_Row_Number], --            [BIGINT] NULL,
		   [AP_Invoice_Detail_Line_Id], --        [BIGINT] NULL
		   [Is_Deleted], --						  [bit] NULL,
		   [Created_By], --						  [int] NULL,
		   [Created_On], --						  [datetime] NULL,
		   [Updated_By], --						  [int] NULL,
		   [Updated_On] --					      [datetime] NULL
      FROM   #rp_invoice_rebates (Nolock)
      WHERE  isnull(amount, 0) != 0
      ORDER  BY
			 AP_Invoice_Id,
		     [AP_Invoice_Row_Number],
		     [AP_Invoice_Detail_Line_Id],
	    cc_prodco,
        invoice_num,
        vendor_no2,
        vendor_no,
        vendor_name,
		item_type,
		pay_code;
COMMIT


	-- select * from #rp_invoice
	-- select * from Capspay.Ap_Rebate_Invoice
	-- select * from Capspay.Ap_Rebate_Invoice_Detail where invoice_num = 1001003539
	-- select * from Capspay.Ap_Rebate_Invoice_Detail where am_customer_num = 'RSET01'

      SELECT accountmate_db,
             ap_rebate_invoice_id as [INVOICE#],
             ar_date,
             MIN(min_work_date) AS min_work_date,
             MAX(max_work_date) AS max_work_date,
             '0000' AS ProdCo,
             MAX(cc_project) as Project,
             -- MAX(am_customer_num) AS am_custmer_num,
			 am_customer_num AS am_custmer_num,
             MAX(invoice_group) AS invoice_group,
             MAX(batch) AS batch,
             MAX(proj_name) AS proj_name,
             MAX(client_name) AS client_name,
             MAX(remit_process_center_name) AS remit_process_center_name,
             MAX(client_type) AS client_type,
             MAX(type) AS type,
             MAX(employee_name) AS employee_name,
             MAX(ssn) AS ssn,
             sum(amount) as amount,
             MAX(vendor_no) AS vendor_no,
             MAX(vendor_name) AS vendor_name,
             MAX(vendor_no2) AS vendor_no2,
             MAX(vendor_name2) AS vendor_name2,
             MAX(additional_info) AS additional_info,
             MAX(state) AS state,
             MAX(lia_gl_acct) AS lia_gl_acct,
             MAX(exp_gl_acct) AS exp_gl_acct,
			 MAX(project_id) AS project_id,
			 MAX(idproduct_line) AS idproduct_line,
			 MAX(acct_mask) AS acct_mask,
			 Pay_Code,
			 MAX(item_type) AS item_type,
			 MAX(Rebate) AS Rebate,
			 MAX(Pay_Code_Type) AS Pay_Code_Type
      FROM   #rp_invoice_rebates (Nolock)
--      WHERE  isnull(amount, 0) != 0
		group by accountmate_db,
             ap_rebate_invoice_id,
             ar_date,
--             min_work_date,
--             max_work_date,
             cc_prodco,
--             cc_project,
             am_customer_num,
--             invoice_group,
--             batch,
--             proj_name,
--             client_name,
--             remit_process_center_name,
--             client_type,
--             type,
--             employee_name,
--             ssn,
--             amount,
--             vendor_no,
--             vendor_name,
--             vendor_no2,
--             vendor_name2,
--             additional_info,
--             state,
--             lia_gl_acct,
--             exp_gl_acct,
--			 project_id,
--			 idproduct_line,
--			 acct_mask,
			 Pay_Code,
--			 item_type,
--			 Rebate,
--			 Pay_Code_Type,
				client_id
      ORDER  BY
		ap_rebate_invoice_id,
--		am_customer_num,
--		client_name,
		cc_prodco,
--        vendor_no2,
--        vendor_no,
--        vendor_name,
--		item_type,
		pay_code;





		/*
										
																				  
																				  
																				  
																			  
			
			
			


		select * from Capspay.Ap_Rebate_Invoice where ap_rebate_invoice_id = 2014
		select sum(amount)
		from
		(
		select invoice_num, amount from Capspay.Ap_Rebate_Invoice_detail where ap_rebate_invoice_id = 2014 order by invoice_id
		) a
		*/
		-- select * from #rp_invoice --2794
		-- select * from #rp_invoice where isnull(amount, 0) != 0 --2631
		-- truncate table  Capspay.Ap_Rebate_Invoice_detail -- 2631
		-- truncate table  Capspay.Ap_Rebate_Invoice
		/*
      INSERT INTO Capspay.Ap_Rebate_Invoice
	  (
		AP_Invoice_Id, -- [bigint] NULL,
		Eor_Id,
		CC_ProdCo, -- [VARCHAR] (10) NULL,
		Client_Id, -- [int] NOT NULL,
		AR_Date, -- [date] NULL,
		Is_Deleted, -- [bit] NULL,
		Created_By, -- [int] NULL,
		Created_On, -- [datetime] NULL,
		Updated_By, -- [int] NULL,
		Updated_On -- [datetime] NULL
		)
	  SELECT
			 AP_Invoice_Id,
			 Eor_Id,
			 cc_prodco,
			 client_id,
			 ar_date,
			 0,
			 MIN(created_by) as created_by,
			 MIN(created_on) as created_on,
			 MIN(updated_by) as updated_by,
			 MIN(updated_on) as updated_on
      FROM   #rp_invoice (Nolock)
	  GROUP BY AP_Invoice_id,
	  Eor_Id,
	  cc_prodco,
	  client_id,
	  ar_date;
	  */

-- select * from #t_wc_rebate_gross
-- select round(sum(rebate_amount), 16, 2) from #t_hf_rebate_gross


      IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
        DROP TABLE #tmpbatch_types

	  IF OBJECT_ID('tempdb..#t_hf_rebate_gross') IS NOT NULL
        DROP TABLE #t_hf_rebate_gross

	  IF OBJECT_ID('tempdb..#t_wc_rebate_gross') IS NOT NULL
        DROP TABLE #t_wc_rebate_gross
		
      IF OBJECT_ID('tempdb..#tmpKeys_rebates') IS NOT NULL
        DROP TABLE #tmpkeys_rebates

      IF OBJECT_ID('tempdb..#tmpKeys_rebates') IS NOT NULL
        DROP TABLE #tmpkeys_rebates


      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..tmpKeys3') IS NOT NULL
        DROP TABLE Tmpkeys3

      IF OBJECT_ID('tempdb..#tmptx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmptx_rebates') IS NOT NULL
        DROP TABLE #tmptx_rebates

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

      IF OBJECT_ID('tempdb..#invoice_list_id') IS NOT NULL
        DROP TABLE #invoice_list_id

      IF OBJECT_ID('tempdb..#rp_invoice') IS NOT NULL
        DROP TABLE #rp_invoice

      IF OBJECT_ID('tempdb..#rp_invoice_rebates') IS NOT NULL
        DROP TABLE #rp_invoice_rebates
		-- select * from #rp_invoice_rebates
 END
 Go

