SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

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


	  DECLARE @Debug INT = 1;

      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      CREATE TABLE #rp_invoice
        (
           [accountmate_db]            [VARCHAR](45) NULL,
		   [invoice_num]               [CHAR](10) NULL,
		   [ar_date]                  [DATETIME] NULL,
           [min_work_date]             [DATETIME] NULL,
           [max_work_date]             [DATETIME] NULL,
           [cc_prodco]                 [INT] NULL,
           [cc_project]                [INT] NULL,
           [am_customer_num]           [CHAR](15) NULL,
           [Invoice_group]           [INT] NULL,
           [Batch]                  [BIGINT] NULL,
           [Proj_Name]                 [VARCHAR](45) NULL,
           [Client_Name]               [VARCHAR](100) NULL,
           [remit_Process_Center_Name] [CHAR](45) NULL,
           [client_type]               [CHAR](20) NULL,
           [TYPE]                      [CHAR](20) NULL,
		   [Employee_Name]             [VARCHAR](100) NULL,
		   [SSN]                       [VARCHAR](11) NULL,
		   [Amount]                    [DECIMAL](18, 2) NULL,
		   [Vendor_No]                 [VARCHAR] (15) NULL,
		   [Vendor_Name]               [VARCHAR] (50) NULL,
		   [Vendor_No2]                [VARCHAR] (15) NULL,
		   [Vendor_Name2]              [VARCHAR] (50) NULL,
		   [Additional_Info]           [CHAR](50) NULL,
           [state]         [CHAR](15) NULL,
           [lia_gl_acct]                  [CHAR](30) NULL,
           [exp_gl_acct]                  [CHAR](30) NULL,
		   [eor_id]					INT NULL,
		   [invoice_group_id]			BIGINT NULL,
		   [pay_sheet_id]				BIGINT NULL,
		   [eor_employee_id]			BIGINT NULL,
		   [check_number]				BIGINT NULL,
		   [timecard_header_id]	BIGINT NULL,
		   [timecard_deduction_id]	BIGINT NULL,
		   [ps_deduction_id]			BIGINT NULL,
		   [ps_eor_tax_id]			BIGINT NULL,
		   [timecard_billing_tax_id]	BIGINT NULL,
		   [timecard_billing_deduction_id]	BIGINT NULL,
		   [timecard_billing_workers_comp_id]	BIGINT NULL,
		   [eor_employee_minor_trust_fund_id]	BIGINT NULL,
		   [Eor_Employee_Garnishment_Id] BIGINT NULL,
		   [Eor_Employee_Deduction_Id] BIGINT NULL,
		   [tc_fringe_id]	BIGINT NULL
        );

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  'sent to G/L
      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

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

      ----------------------------------------------------------------------------------------------------
      --  --------------------------
      --  Grab the keys
      --  --------------------------
      SELECT *
      INTO   #tmpkeys
      FROM   (SELECT     inv_grp.invoice_group_id,
                         inv.invoice_id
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
              LEFT JOIN  [CapsPay].Tc_Timecard_Gross tcg  (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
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
              INNER JOIN Pr_Invoice inv  (NOLOCK) ON inv_grp.invoice_group_id = inv.invoice_group_id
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
                inv_grp.invoice_group_id,
                inv.invoice_id) AS TabAl


			SELECT DISTINCT #tmpkeys.invoice_id, #tmpkeys.invoice_group_id, ba.batch_id, ba.batch_type 
			INTO #tmpbatch_types
			FROM #tmpkeys JOIN CapsPay.pa_batch ba ON ba.invoice_id = #tmpkeys.invoice_id;


/* begin minor trust fund */
  SELECT *
  INTO #tmp_detail_mtf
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
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch  (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d  (NOLOCK) ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
											and d.is_not_taken = 0
											and d.amount != 0
  JOIN   Capspay.Pr_Deduction_Type dt  (NOLOCK) ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
										 AND dt.Is_Send_To_Ap = 1
  JOIN   [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf  (NOLOCK) on d.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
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
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch (NOLOCK)  ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Deduction d  (NOLOCK) ON tch.pay_sheet_id = d.pay_sheet_id
                                   AND d.is_deleted = 0
								   and d.amount != 0
  JOIN   [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf  (NOLOCK) on d.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
	and mtf.is_deleted = 0
	and d.is_not_taken = 0
	) detail
   ORDER BY invoice_group_id, check_number

   INSERT INTO #rp_invoice (eor_id, invoice_group_id, pay_sheet_id, eor_employee_id, check_number, timecard_deduction_id, ps_deduction_id, eor_employee_minor_trust_fund_id, amount, TYPE)
   SELECT eor_id, invoice_group_id, pay_sheet_id, eor_employee_id, check_number, timecard_deduction_id, ps_deduction_id, eor_employee_minor_trust_fund_id, amount, 'TRUST'
   FROM #tmp_detail_mtf (NOLOCK) ;


   UPDATE #rp_invoice
   SET
	#rp_invoice.accountmate_db = eor.Accountmate_Db,
	#rp_invoice.invoice_num = inv.Invoice_Num,
	#rp_invoice.AR_Date = ps.pay_date,
	#rp_invoice.CC_ProdCo = cli.CC_ProdCo,
	#rp_invoice.CC_Project = proj.CC_Project,
	#rp_invoice.invoice_group = ig.invoice_group_id,
	#rp_invoice.am_customer_num = cli.am_customer_num,
	#rp_invoice.Batch = ba.batch_id, 
	#rp_invoice.Proj_Name = LEFT(proj.Proj_Name, 45), 
	#rp_invoice.Client_Name = LEFT(cli.client_name, 100),
	#rp_invoice.remit_Process_Center_Name = left(office.[Process_Center_Name], 45),
	#rp_invoice.client_type = ct.client_type , 
	#rp_invoice.TYPE = CASE WHEN #rp_invoice.tc_fringe_id IS NOT NULL THEN 'PEN' WHEN #rp_invoice.eor_employee_minor_trust_fund_id IS NOT NULL THEN 'TRUST' WHEN #rp_invoice.ps_eor_tax_id IS NOT NULL THEN 'TAX' WHEN #rp_invoice.timecard_billing_tax_id IS NOT NULL THEN 'TAX' WHEN #rp_invoice.timecard_billing_workers_comp_id IS NOT NULL THEN 'WC' WHEN #rp_invoice.eor_employee_garnishment_id IS NOT NULL THEN 'GARN' WHEN #rp_invoice.timecard_deduction_id IS NOT NULL THEN 'DED' WHEN #rp_invoice.ps_deduction_id IS NOT NULL THEN 'DED' WHEN eor_employee_deduction_id IS NOT NULL THEN 'DED' END,
	#rp_invoice.Employee_Name = CONCAT(eem.last_name, ' ', eem.first_name),
	#rp_invoice.SSN = eem.ssn,
	#rp_invoice.Vendor_No = left(COALESCE(vend.[Am_Vendor_No], ''), 15),
	#rp_invoice.Vendor_Name = LEFT(COALESCE(vend.[Vendor_Name], ''), 50),
	#rp_invoice.Vendor_No2 = left(COALESCE(vend2.[Am_Vendor_No], ''), 15),
	#rp_invoice.Vendor_Name2= LEFT(COALESCE(vend2.[Vendor_Name], ''), 50),
	#rp_invoice.Additional_Info = LEFT(COALESCE(mtf.[Account_Number], ''), 50),
	#rp_invoice.State = COALESCE(mtf.[State], ''),
	#rp_invoice.Lia_Gl_Acct = COALESCE(gl.[Gl_Acct], ''),
	#rp_invoice.Exp_Gl_Acct = COALESCE(gl.[Gl_Acct], '')
	FROM #rp_invoice (NOLOCK) 
	JOIN CapsPay.pr_invoice_group ig (NOLOCK) 
	ON #rp_invoice.invoice_group_id = ig.invoice_group_id
		AND ig.is_deleted = 0
	JOIN CapsPay.pr_invoice inv  (NOLOCK) 
		ON inv.invoice_group_id = ig.invoice_group_id
			AND inv.is_deleted = 0
	JOIN Capspay.pa_batch ba (NOLOCK) 
		ON inv.invoice_id = ba.invoice_id
		AND ba.is_deleted = 0
	JOIN Capspay.ps_pay_sheet ps (NOLOCK) 
		on ps.invoice_group_id = ig.invoice_group_id
		and ps.is_deleted = 0
	JOIN CapsPay.tc_timecard_header tch (NOLOCK) 
		ON tch.pay_sheet_id = ps.pay_sheet_id
		AND tch.is_deleted = 0
	JOIN CapsPay.cl_project proj (NOLOCK) 
		ON proj.project_id = ba.project_id
		AND proj.is_deleted = 0
	JOIN Capspay.cl_client cli (NOLOCK) 
		ON proj.client_id = cli.client_id
		AND cli.is_deleted = 0
	join capspay.Cl_Client_Type ct (NOLOCK)
		on cli.client_type_id = ct.Client_Type_Id
		and ct.is_deleted = 0
	JOIN capspay.hg_contract_type con (NOLOCK)
		ON proj.Contract_Type_Id = con.contract_type_id
		AND con.is_deleted = 0
	JOIN [CapsPay].Ax_Office office  (NOLOCK) 
		ON ba.office_id = office.office_id
             AND office.is_deleted = 0
	JOIN CapsPay.aa_eor eor (NOLOCK) 
		ON eor.eor_id = ig.eor_id
		AND eor.is_deleted = 0
	JOIN Capspay.eo_eor_employee ee (NOLOCK) 
		ON ee.eor_employee_id = #rp_invoice.eor_employee_id
		AND ee.is_deleted = 0
	JOIN Capspay.eo_eor_employee_master eem (NOLOCK) 
		ON ee.eor_employee_master_id = eem.eor_employee_master_id
		AND eem.is_deleted = 0
    LEFT JOIN [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] mtf (NOLOCK) 
		ON #rp_invoice.[Eor_Employee_Minor_Trust_Fund_Id] = mtf.[Eor_Employee_Minor_Trust_Fund_Id]
		and mtf.is_deleted = 0
	LEFT JOIN [CapsPay].[Pr_Vendor] vend (NOLOCK) 
		ON vend.[Pr_Vendor_Id] = mtf.[Pr_Vendor_Id]
		and vend.is_deleted = 0
	LEFT JOIN [CapsPay].[Pr_Vendor] vend2 (NOLOCK) 
		ON vend2.[Pr_Vendor_Id] = mtf.[Pr_Vendor2_Id]
		and vend2.is_deleted = 0
    LEFT JOIN CapsPay.su_minor_trust gl  (NOLOCK) ON  mtf.state = gl.state
	WHERE #rp_invoice.type = 'TRUST'
		;



/* end minor trust fund */

/* begin garnishments */
  SELECT *
  INTO #tmp_detail_garn
  FROM
  (
  SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 d.timecard_deduction_id,
		 -1 as ps_deduction_id,
		 d.[Eor_Employee_Garnishment_Id],
         d.amount AS amount
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba (NOLOCK)  ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header  (NOLOCK) tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d (NOLOCK)  ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
											and d.is_not_taken = 0
											and d.amount != 0
  JOIN   Capspay.Pr_Deduction_Type dt  (NOLOCK) ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
										 AND dt.Is_Send_To_AP = 1
  JOIN   [CapsPay].[Eo_Eor_Employee_Garnishment] garn  (NOLOCK) on d.[Eor_Employee_Garnishment_Id] = garn.[Eor_Employee_Garnishment_Id]
	and garn.is_deleted = 0
  UNION ALL
  SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
     	 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 -1 as timecard_deduction_id,
		 d.ps_deduction_id,
		 d.[Eor_Employee_Garnishment_Id],
         d.amount AS amount
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv (NOLOCK)  ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch  (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps (NOLOCK)  ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Deduction d  (NOLOCK) ON tch.pay_sheet_id = d.pay_sheet_id
                                   AND d.is_deleted = 0
								   and d.amount != 0
  JOIN   [CapsPay].[Eo_Eor_Employee_Garnishment] garn (NOLOCK)  on d.[Eor_Employee_Garnishment_Id] = garn.[Eor_Employee_Garnishment_Id]
	and garn.is_deleted = 0
	and d.is_not_taken = 0
  UNION ALL
  SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
     	 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 -1 as timecard_deduction_id,
		 d.[Eor_Employee_Garnishment_Credit_Id] as ps_deduction_id,
		 d.[Eor_Employee_Garnishment_Id],
         -d.amount AS amount
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch  (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.[Eo_Eor_Employee_Garnishment_Credit] d (NOLOCK)  ON tch.pay_sheet_id = d.pay_sheet_id
                                   AND d.is_deleted = 0
								   and d.amount != 0
  JOIN   [CapsPay].[Eo_Eor_Employee_Garnishment] garn  (NOLOCK) on d.[Eor_Employee_Garnishment_Id] = garn.[Eor_Employee_Garnishment_Id]
	and garn.is_deleted = 0
	) detail
   ORDER BY invoice_group_id, check_number

   INSERT INTO #rp_invoice (eor_id, invoice_group_id, pay_sheet_id, eor_employee_id, check_number, timecard_deduction_id, ps_deduction_id, [Eor_Employee_Garnishment_Id], amount, TYPE)
   SELECT eor_id, invoice_group_id, pay_sheet_id, eor_employee_id, check_number, timecard_deduction_id, ps_deduction_id, [Eor_Employee_Garnishment_Id] , amount, 'GARN'
   FROM #tmp_detail_garn (NOLOCK) ;


   UPDATE #rp_invoice
   SET
	#rp_invoice.accountmate_db = eor.Accountmate_Db,
	#rp_invoice.invoice_num = inv.Invoice_Num,
	#rp_invoice.AR_Date = ps.pay_date,
	#rp_invoice.CC_ProdCo = cli.CC_ProdCo,
	#rp_invoice.CC_Project = proj.CC_Project,
	#rp_invoice.invoice_group = ig.invoice_group_id,
	#rp_invoice.am_customer_num = cli.am_customer_num,
	#rp_invoice.Batch = ba.batch_id, 
	#rp_invoice.Proj_Name = LEFT(proj.Proj_Name, 45), 
	#rp_invoice.Client_Name = LEFT(cli.client_name, 100),
	#rp_invoice.remit_Process_Center_Name = left(office.[Process_Center_Name], 45),
	#rp_invoice.client_type = ct.client_type , 
	#rp_invoice.TYPE = CASE WHEN #rp_invoice.tc_fringe_id IS NOT NULL THEN 'PEN' WHEN #rp_invoice.eor_employee_minor_trust_fund_id IS NOT NULL THEN 'TRUST' WHEN #rp_invoice.ps_eor_tax_id IS NOT NULL THEN 'TAX' WHEN #rp_invoice.timecard_billing_tax_id IS NOT NULL THEN 'TAX' WHEN #rp_invoice.timecard_billing_workers_comp_id IS NOT NULL THEN 'WC' WHEN #rp_invoice.eor_employee_garnishment_id IS NOT NULL THEN 'GARN' WHEN #rp_invoice.timecard_deduction_id IS NOT NULL THEN 'DED' WHEN #rp_invoice.ps_deduction_id IS NOT NULL THEN 'DED' WHEN eor_employee_deduction_id IS NOT NULL THEN 'DED' END,
	#rp_invoice.Employee_Name = CONCAT(eem.last_name, ' ', eem.first_name),
	#rp_invoice.SSN = eem.ssn,
	#rp_invoice.Vendor_No = left(COALESCE(vend.[Am_Vendor_No], ''), 15),
	#rp_invoice.Vendor_Name = LEFT(COALESCE(vend.[Vendor_Name], ''), 50),
	#rp_invoice.Vendor_No2 = left(COALESCE(gt.garnishment_type, ''), 15),
	#rp_invoice.Vendor_Name2= LEFT(COALESCE('', ''), 50),
	#rp_invoice.Additional_Info = LEFT(COALESCE(garn.[Case_Identifier], garn.[Identifier], garn.[Account_Number], garn.[Employee_Ganishment_Description],  garn.[Doc_Id], garn.[Order_Identifier],  ''), 50),
	#rp_invoice.State = COALESCE(garn.[State], ''),
	#rp_invoice.Lia_Gl_Acct = COALESCE(gt.[Gl_Acct], ''),
	#rp_invoice.Exp_Gl_Acct = COALESCE('', '')
	FROM #rp_invoice (NOLOCK) 
	JOIN CapsPay.pr_invoice_group ig (NOLOCK) 
	ON #rp_invoice.invoice_group_id = ig.invoice_group_id
		AND ig.is_deleted = 0
	JOIN CapsPay.pr_invoice inv  (NOLOCK) 
		ON inv.invoice_group_id = ig.invoice_group_id
			AND inv.is_deleted = 0
	JOIN Capspay.pa_batch ba (NOLOCK) 
		ON inv.invoice_id = ba.invoice_id
		AND ba.is_deleted = 0
	JOIN Capspay.ps_pay_sheet ps (NOLOCK) 
		on ps.invoice_group_id = ig.invoice_group_id
		and ps.is_deleted = 0
	JOIN CapsPay.tc_timecard_header tch (NOLOCK) 
		ON tch.pay_sheet_id = ps.pay_sheet_id
		AND tch.is_deleted = 0
	JOIN CapsPay.cl_project proj (NOLOCK) 
		ON proj.project_id = ba.project_id
		AND proj.is_deleted = 0
	JOIN Capspay.cl_client cli (NOLOCK) 
		ON proj.client_id = cli.client_id
		AND cli.is_deleted = 0
	join capspay.Cl_Client_Type ct (NOLOCK)
		on cli.client_type_id = ct.Client_Type_Id
		and ct.is_deleted = 0
	JOIN capspay.hg_contract_type con (NOLOCK)
		ON proj.Contract_Type_Id = con.contract_type_id
		AND con.is_deleted = 0
	JOIN [CapsPay].Ax_Office office  (NOLOCK) 
		ON ba.office_id = office.office_id
             AND office.is_deleted = 0
	JOIN CapsPay.aa_eor eor (NOLOCK) 
		ON eor.eor_id = ig.eor_id
		AND eor.is_deleted = 0
	JOIN Capspay.eo_eor_employee ee (NOLOCK) 
		ON ee.eor_employee_id = #rp_invoice.eor_employee_id
		AND ee.is_deleted = 0
	JOIN Capspay.eo_eor_employee_master eem (NOLOCK) 
		ON ee.eor_employee_master_id = eem.eor_employee_master_id
		AND eem.is_deleted = 0
    JOIN [CapsPay].[Eo_Eor_Employee_Garnishment] garn (NOLOCK) 
		ON #rp_invoice.[Eor_Employee_Garnishment_Id] = garn.[Eor_Employee_Garnishment_Id]
		and garn.is_deleted = 0
	JOIN [CapsPay].[Pr_Garnishment_Type] gt (NOLOCK) 
		ON garn.garnishment_type_id = gt.garnishment_type_id
		and gt.is_deleted = 0
	LEFT JOIN [CapsPay].[Pr_Vendor] vend (NOLOCK) 
		ON vend.[Pr_Vendor_Id] = garn.[Pr_Vendor_Id]
		and vend.is_deleted = 0
	WHERE #rp_invoice.type = 'GARN'
		;
/* end garnishments */



/* begin taxes */
  SELECT *
  INTO #tmp_detail_tax
  FROM
  (
  SELECT DISTINCT ig.eor_id,
		 ps.pay_date,
         ig.invoice_group_id,
		 inv.invoice_num,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 t.timecard_header_id,
		 t.[ps_Eor_tax_Id],
         t.amount AS amount,
		 tt.lia_gl_acct,
		 tt.Exp_Gl_Acct,
		 tt.mastertax_code,
		 tt.description,
		 tt.tax_type,
		 tt.state
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch  (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps (NOLOCK)  ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.ps_eor_tax t  (NOLOCK) ON tch.timecard_header_id = t.timecard_header_id
                                            AND t.is_deleted = 0
											and t.amount != 0
  JOIN   Capspay.Pr_tax_Type tt  (NOLOCK) ON t.tax_type_id = tt.tax_type_id
                                         AND tt.is_deleted = 0
										 AND tt.is_employer = 1
	) detail
   

   INSERT INTO #rp_invoice (eor_id, ar_date, invoice_group, invoice_group_id, invoice_num, pay_sheet_id, eor_employee_id, check_number, timecard_header_id, ps_eor_tax_id, amount, TYPE, vendor_name, additional_info, state, lia_gl_acct, exp_gl_acct)
   SELECT eor_id, MIN(pay_date), invoice_group_id, invoice_group_id, invoice_num, MIN(pay_sheet_id), MIN(eor_employee_id), MIN(check_number), MIN(timecard_header_id), MIN(ps_eor_tax_id), -(SUM(amount)), 'TAX', LEFT(ISNULL(description, SPACE(50)), 50), LEFT(ISNULL(mastertax_code, SPACE(45)), 45), state, ISNULL(lia_gl_acct, SPACE(20)), SPACE(20)
   FROM #tmp_detail_tax (NOLOCK) 
   GROUP BY #tmp_detail_tax.eor_id, #tmp_detail_tax.invoice_group_id, #tmp_detail_tax.invoice_num, #tmp_detail_tax.description, #tmp_detail_tax.mastertax_code, #tmp_detail_tax.state, #tmp_detail_tax.lia_gl_acct
   HAVING SUM(#tmp_detail_tax.amount) != 0

   INSERT INTO #rp_invoice (eor_id, ar_date, invoice_group, invoice_group_id, invoice_num, pay_sheet_id, eor_employee_id, check_number, timecard_header_id, ps_eor_tax_id, amount, TYPE, vendor_name, additional_info, state, lia_gl_acct, exp_gl_acct)
   SELECT eor_id, MIN(pay_date), invoice_group_id, invoice_group_id, invoice_num, MIN(pay_sheet_id), MIN(eor_employee_id), MIN(check_number), MIN(timecard_header_id), MIN(ps_eor_tax_id), (SUM(amount)), 'TAX', LEFT(ISNULL(description, SPACE(50)), 50), LEFT(ISNULL(mastertax_code, SPACE(45)), 45), state, SPACE(20), ISNULL(exp_gl_acct, SPACE(20))
   FROM #tmp_detail_tax (NOLOCK) 
   GROUP BY #tmp_detail_tax.eor_id, #tmp_detail_tax.invoice_group_id, #tmp_detail_tax.invoice_num, #tmp_detail_tax.description, #tmp_detail_tax.mastertax_code, #tmp_detail_tax.state, #tmp_detail_tax.exp_gl_acct
   HAVING SUM(#tmp_detail_tax.amount) != 0


   UPDATE #rp_invoice
   SET
	#rp_invoice.accountmate_db = eor.Accountmate_Db,
	#rp_invoice.CC_ProdCo = cli.CC_ProdCo,
	#rp_invoice.CC_Project = proj.CC_Project,
	#rp_invoice.am_customer_num = cli.am_customer_num,
	#rp_invoice.Batch = ba.batch_id, 
	#rp_invoice.Proj_Name = LEFT(proj.Proj_Name, 45), 
	#rp_invoice.Client_Name = LEFT(cli.client_name, 100),
	#rp_invoice.remit_Process_Center_Name = left(office.[Process_Center_Name], 45),
	#rp_invoice.client_type = ct.client_type , 
	#rp_invoice.Employee_Name = '',
	#rp_invoice.SSN = '',
	#rp_invoice.Vendor_No = left(COALESCE('', ''), 15),
	#rp_invoice.Vendor_No2 = left(COALESCE('', ''), 15),
	#rp_invoice.Vendor_Name2= LEFT(COALESCE('', ''), 50)
	FROM #rp_invoice (NOLOCK) 
	JOIN CapsPay.pr_invoice_group ig (NOLOCK) 
	ON #rp_invoice.invoice_group_id = ig.invoice_group_id
		AND ig.is_deleted = 0
	JOIN CapsPay.pr_invoice inv  (NOLOCK) 
		ON inv.invoice_group_id = ig.invoice_group_id
			AND inv.is_deleted = 0
	JOIN Capspay.pa_batch ba (NOLOCK) 
		ON inv.invoice_id = ba.invoice_id
		AND ba.is_deleted = 0
	JOIN CapsPay.cl_project proj (NOLOCK) 
		ON proj.project_id = ba.project_id
		AND proj.is_deleted = 0
	JOIN Capspay.cl_client cli (NOLOCK) 
		ON proj.client_id = cli.client_id
		AND cli.is_deleted = 0
	join capspay.Cl_Client_Type ct (NOLOCK)
		on cli.client_type_id = ct.Client_Type_Id
		and ct.is_deleted = 0
	JOIN capspay.hg_contract_type con (NOLOCK)
		ON proj.Contract_Type_Id = con.contract_type_id
		AND con.is_deleted = 0
	JOIN [CapsPay].Ax_Office office  (NOLOCK) 
		ON ba.office_id = office.office_id
             AND office.is_deleted = 0
	JOIN CapsPay.aa_eor eor (NOLOCK) 
		ON eor.eor_id = ig.eor_id
		AND eor.is_deleted = 0
	WHERE #rp_invoice.type = 'TAX'
		;

/* end taxes */

/* begin deductions */



/*

  SELECT *
  INTO #tmp_detail_ded
  FROM
  (
  SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
		 inv.invoice_num,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 d.timecard_deduction_id,
		 -1 as ps_deduction_id,
		 d.[Eor_Employee_Deduction_Id],
         d.amount AS amount,
		 dt.deduction_type as deduction_type,
		 dt.short_description as deduction_type_short_description,
		 dt.description as deduction_type_description,
		 dc.description as deduction_class_description,
		 dt.gl_acct,
		 dt.gl_acct_debit,
		 dt.gl_acct_credit,
		 ISNULL(ul.Union_Id, SPACE(20)) AS union_id,
		 ISNULL(ul.description, SPACE(255)) as union_description
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header  (NOLOCK) tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d  (NOLOCK) ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
											and d.is_not_taken = 0
											and d.amount != 0
  JOIN   Capspay.Pr_Deduction_Type dt  (NOLOCK) ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
										 AND dt.Is_Send_To_AP = 1
  JOIN   [CapsPay].[Eo_Eor_Employee_Deduction] eed  (NOLOCK) on eed.[Eor_Employee_Deduction_Id] = d.[Eor_Employee_Deduction_Id]
	and eed.is_deleted = 0
  JOIN [CapsPay].Pr_Deduction_Class dc  (NOLOCK) on dt.Deduction_Class_Id = dc.Deduction_Class_Id
	and dc.is_deleted = 0
  JOIN [CapsPay].[Hg_Union_Contract_Deduction] ucd (NOLOCK) 
	on d.union_contract_deduction_id = ucd.union_contract_deduction_id
	AND ucd.is_deleted = 0
  JOIN [CapsPay].[Ax_Union_Local] ul (NOLOCK) 
	ON ul.Union_Local_Id = tch.Union_Local_Id
	AND ul.is_deleted = 0
  JOIN [CapsPay].[Hg_Union_Contract] uc (NOLOCK) 
	ON uc.union_contract_id = ucd.union_contract_id
  JOIN [CapsPay].[Hg_Contract] con (NOLOCK) 
	on uc.contract_id = con.contract_id
		and con.is_deleted = 0
   UNION ALL
SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
		 inv.invoice_num,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 d.timecard_deduction_id,
		 -1 as ps_deduction_id,
		 d.[Eor_Employee_Deduction_Id],
         d.amount AS amount,
		 dt.deduction_type as deduction_type,
		 dt.short_description as deduction_type_short_description,
		 dt.description as deduction_type_description,
		 dc.description as deduction_class_description,
		 dt.gl_acct,
		 dt.gl_acct_debit,
		 dt.gl_acct_credit,
		 ul.union_id,
		 ul.description as union_description,
		 con.contract_name
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON  (NOLOCK) inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch  (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps (NOLOCK)  ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d  (NOLOCK) ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
											and d.is_not_taken = 0
											and d.amount != 0
  JOIN   Capspay.Pr_Deduction_Type dt  (NOLOCK) ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
										 AND dt.Is_Send_To_AP = 1
  JOIN [CapsPay].[Hg_Contract] con (NOLOCK) 
	on tch.contract_id = con.contract_id
		and con.is_deleted = 0
  JOIN [CapsPay].Pr_Deduction_Class dc  (NOLOCK) on dt.Deduction_Class_Id = dc.Deduction_Class_Id
	and dc.is_deleted = 0
  JOIN [CapsPay].[Hg_Union_Contract] uc (NOLOCK) 
	ON uc.contract_id = con.contract_id
	AND uc.is_deleted = 0
   JOIN [CapsPay].[Ax_Union_Local] ul (NOLOCK) 
	on uc.union_local_id = ul.union_local_id
	and ul.is_deleted = 0
	) detail
   ORDER BY invoice_group_id, check_number
*/

/*
drop table #tmpkeys
select distinct ig.invoice_group_id, inv.invoice_id
into #tmpkeys
from capspay.pr_invoice_group ig
join capspay.pr_invoice inv
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
-- and inv.invoice_num = '1000666729'
and ig.pay_date between '2017-02-25' and '2017-03-31'
and ig.is_sent_to_accounting = 1

select * from information_schema.columns where column_name = 'Batch_Type' and table_schema = 'CapsPay'
SELECT * FROM #TMPKEYS
SELECT DISTINCT #tmpkeys.invoice_id, #tmpkeys.invoice_group_id, ba.batch_id, ba.batch_type into #batch_types FROM CapsPay.pa_batch ba join #tmpkeys on ba.invoice_id = #tmpkeys.invoice_id
select count(*) from #tmpkeys
select count(*) from #batch_types
select distinct batch_type from #batch_types
SELECT DISTINCT #tmpkeys.invoice_id, #tmpkeys.invoice_group_id, ba.batch_id, ba.batch_type into #adjustment_batches FROM CapsPay.pa_batch ba join #tmpkeys on ba.invoice_id = #tmpkeys.invoice_id
and ba.batch_type NOT IN ('FeeOnly', 'Reissue-Checks', 'Adjustment')
select * from #adjustment_batches;





select  deduction_type_description, sum(amount) amount from #tmp_detail_ded group by deduction_type_description;

drop table #tmp_detail_ded
*/
  SELECT *
  INTO #tmp_detail_ded
  FROM
  (
  select distinct * from
  (
  SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
		 inv.invoice_num,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 d.timecard_deduction_id,
		 -1 as ps_deduction_id,
		 d.[Eor_Employee_Deduction_Id],
         d.amount AS amount,
		 dt.deduction_type as deduction_type,
		 dt.short_description as deduction_type_short_description,
		 dt.description as deduction_type_description,
--		 dc.description as deduction_class_description,
		 dt.gl_acct,
		 dt.gl_acct_debit,
		 dt.gl_acct_credit,
--		 ISNULL(ul.Union_Id, SPACE(20)) AS union_id,
--		 ISNULL(ul.description, SPACE(255)) as union_description,
--		 con.Contract_Name
		 SPACE(20) AS union_id,
		 SPACE(255) AS union_description,
		 SPACE(128) AS Contract_Name,
		 d.union_contract_deduction_id,
		 d.eor_employee_garnishment_id,
		 d.eor_employee_minor_trust_fund_id
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv (NOLOCK)  ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch  (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d  (NOLOCK) ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
											and d.is_not_taken = 0
											and d.amount != 0
  JOIN   Capspay.Pr_Deduction_Type dt  (NOLOCK) ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
										 AND dt.Is_Send_To_AP = 1
  JOIN   [CapsPay].[Eo_Eor_Employee_Deduction] eed on eed.[Eor_Employee_Deduction_Id] = d.[Eor_Employee_Deduction_Id]
	and eed.is_deleted = 0
 -- JOIN [CapsPay].Pr_Deduction_Class dc on dt.Deduction_Class_Id = dc.Deduction_Class_Id
	--and dc.is_deleted = 0
 -- JOIN [CapsPay].[Hg_Union_Contract_Deduction] ucd
	--on d.union_contract_deduction_id = ucd.union_contract_deduction_id
	--AND ucd.is_deleted = 0
 -- JOIN [CapsPay].[Ax_Union_Local] ul
	--ON ul.Union_Local_Id = tch.Union_Local_Id
	--AND ul.is_deleted = 0
 -- JOIN [CapsPay].[Hg_Union_Contract] uc
	--ON uc.union_contract_id = ucd.union_contract_id
 -- JOIN [CapsPay].[Hg_Contract] con
	--on uc.contract_id = con.contract_id
	--	and con.is_deleted = 0
   UNION ALL
SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
		 inv.invoice_num,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 d.timecard_deduction_id,
		 -1 as ps_deduction_id,
		 d.[Eor_Employee_Deduction_Id],
         d.amount AS amount,
		 dt.deduction_type as deduction_type,
		 dt.short_description as deduction_type_short_description,
		 dt.description as deduction_type_description,
--		 dc.description as deduction_class_description,
		 dt.gl_acct,
		 dt.gl_acct_debit,
		 dt.gl_acct_credit,
		 --ul.union_id,
		 --ul.description as union_description,
		 --con.contract_name
		 SPACE(20) AS union_id,
		 SPACE(255) AS union_description,
		 SPACE(128) AS Contract_Name,
		 d.union_contract_deduction_id,
		 d.eor_employee_garnishment_id,
		 d.eor_employee_minor_trust_fund_id
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch  (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d  (NOLOCK) ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
											and d.is_not_taken = 0
											and d.amount != 0
  JOIN   Capspay.Pr_Deduction_Type dt  (NOLOCK) ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
										 AND dt.Is_Send_To_AP = 1
 -- JOIN [CapsPay].[Hg_Contract] con
	--on tch.contract_id = con.contract_id
	--	and con.is_deleted = 0
 -- JOIN [CapsPay].Pr_Deduction_Class dc on dt.Deduction_Class_Id = dc.Deduction_Class_Id
	--and dc.is_deleted = 0
 -- JOIN [CapsPay].[Hg_Union_Contract] uc
	--ON uc.contract_id = con.contract_id
	--AND uc.is_deleted = 0
 --  JOIN [CapsPay].[Ax_Union_Local] ul
	--on uc.union_local_id = ul.union_local_id
	--and ul.is_deleted = 0
) detail
) distinct_detail

ORDER BY invoice_group_id, check_number

UPDATE d
SET	d.union_id = ISNULL(ul.union_id, space(20)),
	d.union_description = ISNULL(ul.[Description], SPACE(255)),
	d.Contract_Name = ISNULL(hc.contract_name, SPACE(128))
FROM #tmp_detail_ded d
JOIN [CapsPay].[Hg_Union_Contract_Deduction] hud (NOLOCK) 
ON d.[Union_Contract_Deduction_Id] = hud.[Union_Contract_Deduction_Id]
	AND hud.is_deleted = 0
JOIN [CapsPay].[Hg_Union_Contract] uc (NOLOCK) 
	on hud.union_contract_id = uc.union_contract_id
	and uc.is_deleted = 0
JOIN [CapsPay].[Hg_Contract] hc (NOLOCK) 
	on hc.contract_id = uc.contract_id
	and hc.is_deleted = 0
JOIN [CapsPay].[Ax_Union_Local] ul (NOLOCK) 
	on uc.union_local_id = ul.union_local_id
	and ul.is_deleted = 0


   
   INSERT INTO #rp_invoice (eor_id, invoice_group_id, invoice_group, invoice_num, pay_sheet_id, eor_employee_id, 
		check_number, timecard_deduction_id, ps_deduction_id, [Eor_Employee_Deduction_Id], amount, 
		TYPE, vendor_no, vendor_name, vendor_no2, vendor_Name2, lia_gl_acct,
		exp_gl_acct, employee_name, ssn, Additional_Info, state)
   SELECT eor_id, invoice_group_id, invoice_group_id, invoice_num, MIN(pay_sheet_id), MIN(eor_employee_id), 
		MIN(check_number), MIN(timecard_deduction_id), MIN(ps_deduction_id), MIN([Eor_Employee_Deduction_Id]) , SUM(amount), 
		'DED', left(deduction_type, 15), LEFT(deduction_type_description, 50), left(union_id, 15), LEFT(union_description, 50), 
		gl_acct_debit, '', '', '', LEFT(Contract_Name, 50), ''
   FROM #tmp_detail_ded  (NOLOCK) group by eor_id, invoice_group_id, invoice_num, deduction_type, deduction_type_description, union_id, union_description, gl_acct_debit, Contract_Name;


   UPDATE #rp_invoice
   SET
	#rp_invoice.accountmate_db = eor.Accountmate_Db,
	#rp_invoice.invoice_num = inv.Invoice_Num,
	#rp_invoice.AR_Date = ps.pay_date,
	#rp_invoice.CC_ProdCo = cli.CC_ProdCo,
	#rp_invoice.CC_Project = proj.CC_Project,
	#rp_invoice.am_customer_num = cli.am_customer_num,
	#rp_invoice.Batch = ba.batch_id, 
	#rp_invoice.Proj_Name = LEFT(proj.Proj_Name, 45), 
	#rp_invoice.Client_Name = LEFT(cli.client_name, 100),
	#rp_invoice.remit_Process_Center_Name = left(office.[Process_Center_Name], 45),
	#rp_invoice.client_type = ct.client_type , 
	#rp_invoice.Employee_Name = '',
	#rp_invoice.SSN = ''
	FROM #rp_invoice (NOLOCK) 
	JOIN CapsPay.pr_invoice_group ig
	ON #rp_invoice.invoice_group_id = ig.invoice_group_id
		AND ig.is_deleted = 0
	JOIN CapsPay.pr_invoice inv  (NOLOCK) 
		ON inv.invoice_group_id = ig.invoice_group_id
			AND inv.is_deleted = 0
	JOIN Capspay.pa_batch ba (NOLOCK) 
		ON inv.invoice_id = ba.invoice_id
		AND ba.is_deleted = 0
	JOIN Capspay.ps_pay_sheet ps (NOLOCK) 
		on ps.invoice_group_id = ig.invoice_group_id
		and ps.is_deleted = 0
	JOIN CapsPay.tc_timecard_header tch (NOLOCK) 
		ON tch.pay_sheet_id = ps.pay_sheet_id
		AND tch.is_deleted = 0
	JOIN CapsPay.cl_project proj (NOLOCK) 
		ON proj.project_id = ba.project_id
		AND proj.is_deleted = 0
	JOIN Capspay.cl_client cli (NOLOCK) 
		ON proj.client_id = cli.client_id
		AND cli.is_deleted = 0
	join capspay.Cl_Client_Type ct (NOLOCK)
		on cli.client_type_id = ct.Client_Type_Id
		and ct.is_deleted = 0
	JOIN capspay.hg_contract_type con (NOLOCK)
		ON proj.Contract_Type_Id = con.contract_type_id
		AND con.is_deleted = 0
	JOIN [CapsPay].Ax_Office office  (NOLOCK) 
		ON ba.office_id = office.office_id
             AND office.is_deleted = 0
	JOIN CapsPay.aa_eor eor (NOLOCK) 
		ON eor.eor_id = ig.eor_id
		AND eor.is_deleted = 0
	WHERE #rp_invoice.type = 'DED'
		;

/* end deductions */

/* begin pensions */

  SELECT *
  INTO #tmp_detail_fringes
  FROM
  (
SELECT DISTINCT ig.eor_id,
         ig.invoice_group_id,
		 inv.invoice_num,
		 ps.pay_sheet_id,
		 ps.eor_employee_id,
		 ps.check_number,
		 ul.union_id,
		 ul.description as union_description,
		 con.[Contract_Name],
         f.fringe_amount,
		 f.Tc_Fringe_Id,
		 ft.fringe_type ,
		 ft.fringe_sub_type,
		 ft.description as fringe_description,
		 CASE WHEN LEN(RTRIM(ISNULL(ft.lia_gl_acct, '')))=0 THEN '2640-00-00' ELSE ft.lia_gl_acct END AS lia_gl_acct,
		 ct.contract_type,
		 CONVERT(SMALLINT, 0) AS remap_gl_acct
  FROM   #tmpKeys k (NOLOCK) 
  JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) 
	ON k.invoice_group_id = ig.invoice_group_id
	AND ig.is_deleted = 0
  JOIN   Capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba  (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch (NOLOCK)  ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps  (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   CapsPay.Tc_Fringe f  (NOLOCK) on tch.timecard_header_id = f.timecard_header_id
	and f.is_deleted = 0
  JOIN   CapsPay.fr_fringe_line fl  (NOLOCK) on f.fr_fringe_line_id = fl.fr_fringe_line_id
	and fl.is_deleted = 0
	and fl.is_bill_to_client = 1
  JOIN [CapsPay].[Fr_Fringe_Type] ft  (NOLOCK) on fl.fr_fringe_type_id = ft.fr_fringe_type_id
	and ft.is_deleted = 0
  join [CapsPay].[Hg_Schedule_Occupation] hsco  (NOLOCK) on hsco.schedule_occupation_id = f.Schedule_Occupation_Id
	and hsco.is_deleted = 0
   join [CapsPay].[Hg_Schedule] sch  (NOLOCK) on hsco.schedule_id = sch.schedule_id
	and sch.is_deleted = 0
   join [CapsPay].[Hg_Union_Contract] huc  (NOLOCK) on sch.[Union_Contract_Id] = huc.[Union_Contract_Id]
	and huc.is_deleted = 0
   join [CapsPay].[Hg_Contract] con  (NOLOCK) on con.[Contract_Id] = huc.[Contract_Id]
	and huc.is_deleted = 0
   join [CapsPay].[Hg_Contract_Type] ct  (NOLOCK) on con.contract_type_id = ct.contract_type_id
	and ct.is_deleted = 0
   join [CapsPay].[Ax_Union_Local] ul  (NOLOCK) on huc.union_local_id = ul.union_local_id
	and ul.is_deleted = 0
	) detail

	UPDATE #tmp_detail_fringes
	SET remap_gl_acct = 1 
	FROM #tmp_detail_fringes (NOLOCK) 
	JOIN #tmpbatch_types  (NOLOCK) on #tmp_detail_fringes.invoice_group_id = #tmpbatch_types.invoice_group_id
	WHERE lia_gl_acct = '2640-00-00' and #tmpbatch_types.batch_type not in ('Adjustment', 'FeeOnly', 'Reissue-Checks');

	UPDATE #tmp_detail_fringes SET lia_gl_acct = '5850-00-00' WHERE remap_gl_acct = 1;

   INSERT INTO #rp_invoice (eor_id, invoice_group_id, invoice_group, invoice_num, pay_sheet_id, eor_employee_id, 
		check_number,  amount, 
		TYPE, vendor_no, vendor_name, vendor_no2, vendor_Name2, lia_gl_acct,
		exp_gl_acct, employee_name, ssn, Additional_Info, state)
   SELECT eor_id, invoice_group_id, invoice_group_id, invoice_num, MIN(pay_sheet_id), MIN(eor_employee_id), 
		MIN(check_number), SUM(fringe_amount), 
		'PEN', LEFT(fringe_sub_type, 15), LEFT(fringe_description, 50), LEFT(union_id, 15), LEFT(union_description, 50), lia_gl_acct,
		 '', contract_type, '', LEFT(contract_name, 50), ''
   FROM #tmp_detail_fringes (NOLOCK) 
   group by eor_id, invoice_group_id, invoice_num, fringe_sub_type, fringe_description, union_id, union_description, contract_name, lia_gl_acct, contract_type

   UPDATE #rp_invoice
   SET
	#rp_invoice.accountmate_db = eor.Accountmate_Db,
	#rp_invoice.invoice_num = inv.Invoice_Num,
	#rp_invoice.AR_Date = ps.pay_date,
	#rp_invoice.CC_ProdCo = cli.CC_ProdCo,
	#rp_invoice.CC_Project = proj.CC_Project,
	#rp_invoice.am_customer_num = cli.am_customer_num,
	#rp_invoice.Batch = ba.batch_id, 
	#rp_invoice.Proj_Name = LEFT(proj.Proj_Name, 45), 
	#rp_invoice.Client_Name = LEFT(cli.client_name, 100),
	#rp_invoice.remit_Process_Center_Name = left(office.[Process_Center_Name], 45),
	#rp_invoice.client_type = ct.client_type , 
	#rp_invoice.SSN = ''
	FROM #rp_invoice (NOLOCK) 
	JOIN CapsPay.pr_invoice_group ig (NOLOCK) 
	ON #rp_invoice.invoice_group_id = ig.invoice_group_id
		AND ig.is_deleted = 0
	JOIN CapsPay.pr_invoice inv  (NOLOCK) 
		ON inv.invoice_group_id = ig.invoice_group_id
			AND inv.is_deleted = 0
	JOIN Capspay.pa_batch ba (NOLOCK) 
		ON inv.invoice_id = ba.invoice_id
		AND ba.is_deleted = 0
	JOIN Capspay.ps_pay_sheet ps (NOLOCK) 
		on ps.invoice_group_id = ig.invoice_group_id
		and ps.is_deleted = 0
	JOIN CapsPay.tc_timecard_header tch (NOLOCK) 
		ON tch.pay_sheet_id = ps.pay_sheet_id
		AND tch.is_deleted = 0
	JOIN CapsPay.cl_project proj (NOLOCK) 
		ON proj.project_id = ba.project_id
		AND proj.is_deleted = 0
	JOIN Capspay.cl_client cli (NOLOCK) 
		ON proj.client_id = cli.client_id
		AND cli.is_deleted = 0
	join capspay.Cl_Client_Type ct (NOLOCK)
		on cli.client_type_id = ct.Client_Type_Id
		and ct.is_deleted = 0
	JOIN capspay.hg_contract_type con (NOLOCK)
		ON proj.Contract_Type_Id = con.contract_type_id
		AND con.is_deleted = 0
	JOIN [CapsPay].Ax_Office office  (NOLOCK) 
		ON ba.office_id = office.office_id
             AND office.is_deleted = 0
	JOIN CapsPay.aa_eor eor (NOLOCK) 
		ON eor.eor_id = ig.eor_id
		AND eor.is_deleted = 0
	WHERE #rp_invoice.type = 'PEN'
		;

/* end pensions */

   UPDATE #rp_invoice
   SET
		#rp_invoice.min_work_date = min_work_start_date,
		#rp_invoice.max_work_date = max_work_start_date
	FROM #rp_invoice
	JOIN
	( 
    SELECT
		ps.pay_sheet_id,
		MIN(tcg.work_start_date) AS min_work_start_date,
		MAX(tcg.work_start_date) AS max_work_start_date 
	FROM #rp_invoice (NOLOCK) 
	JOIN CapsPay.pr_invoice_group ig (NOLOCK) 
	ON #rp_invoice.invoice_group_id = ig.invoice_group_id
		AND ig.is_deleted = 0
	JOIN CapsPay.pr_invoice inv  (NOLOCK) 
		ON inv.invoice_group_id = ig.invoice_group_id
			AND inv.is_deleted = 0
	JOIN Capspay.pa_batch ba (NOLOCK) 
		ON inv.invoice_id = ba.invoice_id
		AND ba.is_deleted = 0
	JOIN Capspay.ps_pay_sheet ps (NOLOCK) 
		ON ps.invoice_group_id = ig.invoice_group_id
			AND ps.is_deleted = 0
	JOIN CapsPay.tc_timecard_header tch (NOLOCK) 
		ON tch.pay_sheet_id = ps.pay_sheet_id
		AND tch.is_deleted = 0
	JOIN CapsPay.tc_timecard_gross tcg (NOLOCK) 
		ON tch.timecard_header_id = tcg.timecard_header_id
		AND tcg.is_deleted = 0
	GROUP BY ps.pay_sheet_id
	) agg
	ON agg.Pay_Sheet_Id = #rp_invoice.pay_sheet_id;


      IF OBJECT_ID('tempdb.dbo.zzz_rp_ap_to_oracle_out') IS NOT NULL
        DROP TABLE tempdb.dbo.zzz_rp_ap_to_oracle_out

	  IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'zzz_rp_ap_to_oracle_out')
			DROP TABLE dbo.zzz_rp_ap_to_oracle_out



    UPDATE #rp_invoice 
		SET Proj_Name = REPLACE(REPLACE(Proj_Name, '''', ''), '"', ''),
			Client_Name = REPLACE(REPLACE(Client_Name, '''', ''), '"', ''),
			remit_Process_Center_Name = REPLACE(REPLACE(remit_Process_Center_Name, '''', ''), '"', ''),
			Employee_Name = REPLACE(REPLACE(Employee_Name, '''', ''), '"', ''),
			Vendor_No = REPLACE(REPLACE(Vendor_No, '''', ''), '"', ''),
			Vendor_No2 = REPLACE(REPLACE(Vendor_No2, '''', ''), '"', ''),
			Vendor_Name = REPLACE(REPLACE(Vendor_Name, '''', ''), '"', ''),
			Vendor_Name2 = REPLACE(REPLACE(Vendor_Name2, '''', ''), '"', ''),
			Additional_Info = REPLACE(REPLACE(Additional_Info, '''', ''), '"', '');



    SELECT accountmate_db,
	invoice_num AS [INVOICE#],
	AR_Date,
	min_work_date,
	max_work_date, 
	CC_ProdCo AS ProdCo,
	CC_Project as Project,
	am_customer_num,
	Invoice_group,
	Batch, 
	Proj_Name, 
	Client_Name,
	remit_Process_Center_Name,
	client_type, 
	TYPE,
	Employee_Name,
	SSN,
	Amount,
	Vendor_No,
	Vendor_Name,
	Vendor_No2,
	Vendor_Name2,
	Additional_Info,
	State,
	Lia_Gl_Acct,
	Exp_Gl_Acct
	FROM #rp_invoice  (NOLOCK) 
	WHERE
		ISNULL(Amount, 0) != 0
	ORDER BY invoice_num, vendor_no2, vendor_no, vendor_name

END