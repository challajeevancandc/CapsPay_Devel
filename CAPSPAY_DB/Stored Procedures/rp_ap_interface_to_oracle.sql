CREATE PROCEDURE [capspay].[rp_ap_interface_to_oracle] (@P_Office_Id_From        INT,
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
                                                   @P_Invoice_State         SMALLINT,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
                                                   @P_Order_By              VARCHAR(100),
                                                   @P_Eor_Id                TINYINT,
                                                   @P_User_Id               INT)
AS
  BEGIN
       DECLARE @P_Work_Start_Date_From  DATE,  
		@P_Work_Start_Date_To    DATE;

      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      /*


     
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
           [ms_name]                   [VARCHAR] (50) NULL
        );

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  'sent to G/L
      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..tmpKeys3') IS NOT NULL
        DROP TABLE Tmpkeys3

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals

      ----------------------------------------------------------------------------------------------------
      --  --------------------------
      --  Grab the keys
      --  --------------------------
      SELECT *
      INTO   #tmpkeys
      FROM   (SELECT     inv_grp.invoice_group_id,
                         inv.invoice_id
              FROM       [CapsPay].Pr_Invoice_Group inv_grp
              INNER JOIN [CapsPay].Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                     AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                     AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                      AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                      AND batch2.is_deleted = 0
              LEFT JOIN  [CapsPay].Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                         AND inv_grp.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj ON batch.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office ON batch.office_id = office.office_id
                                                       AND office.is_deleted = 0
              LEFT JOIN  [CapsPay].Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                             AND tch.is_deleted = 0
              LEFT JOIN  [CapsPay].Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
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
              INNER JOIN Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                     AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                      AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                      AND batch2.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj ON batch.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office ON batch.office_id = office.office_id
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



  SELECT *
  INTO #tmp_detail
  FROM
  (
  SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 d.timecard_deduction_id,
		 -1 as ps_deduction_id,
		 d.eor_employee_minor_trust_fund_id,
         d.amount AS amount
  FROM   #tmpKeys k
  JOIN Capspay.Pr_Invoice_Group ig
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
											and d.is_not_taken = 0
											and d.amount != 0
  JOIN   Capspay.Pr_Deduction_Type dt ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
  JOIN   [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf on d.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
	and mtf.is_deleted = 0
  UNION ALL
  SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
     	 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 -1 as timecard_deduction_id,
		 d.ps_deduction_id,
		 d.eor_employee_minor_trust_fund_id,
         d.amount AS amount
  FROM   #tmpKeys k
  JOIN Capspay.Pr_Invoice_Group ig
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Deduction d ON tch.pay_sheet_id = d.pay_sheet_id
                                   AND d.is_deleted = 0
								   and d.amount != 0
  JOIN   [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf on d.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
	and mtf.is_deleted = 0
	and d.is_not_taken = 0
	) detail
   ORDER BY invoice_group_id, check_number

   SELECT * FROM #tmp_detail;

	/*
  GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
	ps.check_number
	*/
END