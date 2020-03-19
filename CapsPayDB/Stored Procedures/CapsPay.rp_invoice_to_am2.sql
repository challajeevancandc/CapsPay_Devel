SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [capspay].[rp_invoice_to_am2] @P_Office_Id_From INT,
    @P_Client_Name_From VARCHAR(100),
    @P_Client_Name_To VARCHAR(100),
    @P_Proj_Name_From VARCHAR(45),
    @P_Proj_Name_To VARCHAR(45),
    @P_Invoice_Group_Id_From INT,
    @P_Invoice_Group_Id_To INT,
    @P_Invoice_Number_From BIGINT,
    @P_Invoice_Number_To BIGINT,
    @P_Batch_Id_From INT,
    @P_Batch_Id_To INT,
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Work_Start_Date_From DATE,
    @P_Work_Start_Date_To DATE,
    @P_Invoice_State SMALLINT,    --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
    @P_Order_By VARCHAR(50),
    @P_Eor_Id TINYINT,
    @P_User_Id INT 
AS
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
/*


DECLARE @RC int
DECLARE @P_Office_Id_From int
DECLARE @P_Client_Name_From varchar(100)
DECLARE @P_Client_Name_To varchar(100)
DECLARE @P_Proj_Name_From varchar(45)
DECLARE @P_Proj_Name_To varchar(45)
DECLARE @P_Invoice_Group_Id_From int = 287154
DECLARE @P_Invoice_Group_Id_To int = 287154
DECLARE @P_Invoice_Number_From bigint 
DECLARE @P_Invoice_Number_To bigint
DECLARE @P_Batch_Id_From int
DECLARE @P_Batch_Id_To int
DECLARE @P_Invoice_Date_From date
DECLARE @P_Invoice_Date_To date
DECLARE @P_Work_Start_Date_From date
DECLARE @P_Work_Start_Date_To date
DECLARE @P_Invoice_State smallint
DECLARE @P_Order_By varchar(50)
DECLARE @P_Eor_Id tinyint = 1
DECLARE @P_User_Id int = 707

-- TODO: Set parameter values here.

EXECUTE @RC = [CapsPay].[rp_invoice_to_am2] 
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
  ,@P_Work_Start_Date_From
  ,@P_Work_Start_Date_To
  ,@P_Invoice_State
  ,@P_Order_By
  ,@P_Eor_Id 
  ,@P_User_Id 
GO









*/
CREATE TABLE #rp_invoice_to_am
(
	[is_virtual_office] [int] NULL,
	[Process_Center_Name] [char](45) NULL,
	[Addr_Line_1] [char](45) NULL,
	[Addr_Line_2] [char](45) NULL,
	[Addr_City] [char](45) NULL,
	[Addr_State] [char](15) NULL,
	[Addr_Zip] [char](10) NULL,
	[Addr_Country] [char](25) NULL,
	[phone] [char](20) NULL,
	[fax] [char](20) NULL,
	[email] [char](35) NULL,
	[remit_Process_Center_Name] [char](45) NULL,
	[remit_Addr_Line_1] [char](45) NULL,
	[remit_Addr_Line_2] [char](45) NULL,
	[remit_Addr_City] [char](45) NULL,
	[remit_Addr_State] [char](15) NULL,
	[remit_Addr_Zip] [char](10) NULL,
	[remit_Country] [char](25) NULL,
	[remit_phone] [char](20) NULL,
	[remit_fax] [char](20) NULL,
	[remit_email] [char](35) NULL,
	[idClient] [int] NULL,
	[am_customer_num] [char](15) NULL,
	[Client_Name] [char](45) NULL,
	[client_type] [char](20) NULL,
	[billTo_Addr_Line_1] [char](40) NULL,
	[billTo_Addr_Line_2] [char](40) NULL,
	[billTo_Addr_City] [char](20) NULL,
	[billTo_Addr_State] [char](15) NULL,
	[billTo_Addr_Zip] [char](10) NULL,
	[billTo_Addr_Country] [char](25) NULL,
	[billTo_contact] [char](61) NULL,
	[Proj_Name] [varchar](max) NULL,
	[job_number] [varchar](max) NULL,
	[idProject] [int] NULL,
	[idInvoice_group] [int] NULL,
	[pay_date] [datetime] NULL,
	[idInvoice] [int] NULL,
	[invoice_num] [char](10) NULL,
	[invoice_title] [char](100) NULL,
	[min_work_date] [datetime] NULL,
	[max_work_date] [datetime] NULL,
	[taxable_gross] [money] NULL,
	[taxable_vacation] [money] NULL,
	[taxable_holiday] [money] NULL,
	[corporate_gross] [money] NULL,
	[corporate_vacation] [money] NULL,
	[corporate_holiday] [money] NULL,
	[total_gross] [money] NULL,
	[total_billed] [money] NULL,
	[vacation_paid] [money] NULL,
	[holiday_accrued] [money] NULL,
	[UserName] [char](100) NULL,
	[aggregate_by] [char](10) NULL,
	[logo_path] [char](200) NULL,
	[comment] [varchar](max) NULL,
	[rev_mask] [char](30) NULL,
	[exp_mask] [char](30) NULL,
	[rev_mask_corp] [char](30) NULL,
	[exp_mask_corp] [char](30) NULL,
	[ideor] [int] NULL,
	[accountmate_db] [varchar](45) NULL,
	[idproduct_line] [int] NULL,
	[acct_mask] [char](30) NULL,
	[due_date] [datetime] NULL,
	[credit_terms] [char](15) NULL,
	[credit_limit] [decimal](18, 2) NULL,
	[batches] [varchar](max) NULL,
	[sbatches] [varchar](max) NULL,
	[idOffice] [int] NULL,
	[product_line] [varchar] (10) NULL
) ;


   IF ISNULL(@P_Eor_Id,0) = 0
   BEGIN
      SET @P_Office_Id_From = NULL
      SET @P_Client_Name_From = NULL
      SET @P_Client_Name_To = NULL
      SET @P_Proj_Name_From = NULL
      SET @P_Proj_Name_To = NULL
      SET @P_Invoice_Group_Id_From = NULL
      SET @P_Invoice_Group_Id_To = NULL
      SET @P_Invoice_Number_From = NULL
      SET @P_Invoice_Number_To = NULL
      SET @P_Batch_Id_From = '56817'
      SET @P_Batch_Id_To = '56817'
      SET @P_Invoice_Date_From = NULL
      SET @P_Invoice_Date_To = NULL
      SET @P_Work_Start_Date_From = NULL
      SET @P_Work_Start_Date_To = NULL
      SET @P_Invoice_State = NULL    --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
      SET @P_Order_By = NULL
      SET @P_Eor_Id = 1
      SET @P_User_Id =(SELECT Security_User_id FROM sys_security_user WHERE user_id = 'manusd' AND Is_Deleted = 0)
   END


   IF @P_Invoice_State IS NULL
      SET @P_Invoice_State = 3  --  'Any State'/don't care


   IF @P_Order_By IS NULL
      SET @P_Order_By = 'Invoice'

	----------------------------------------------------------------------------------------------------
	-- Temp tables
   IF object_id('tempdb..#tmpKeys') IS NOT NULL
      DROP TABLE   #tmpKeys
   IF object_id('tempdb..#tmpKeys2') IS NOT NULL
      DROP TABLE   #tmpKeys2
   IF object_id('tempdb..tmpKeys3') IS NOT NULL
      DROP TABLE   tmpKeys3
   IF object_id('tempdb..#tmpTotals') IS NOT NULL
      DROP TABLE   #tmpTotals
	----------------------------------------------------------------------------------------------------

--  --------------------------
--  Grab the keys
--  --------------------------
   SELECT * INTO #tmpKeys FROM(SELECT inv_grp.Invoice_Group_Id,
    inv.Invoice_Id
      FROM [CapsPay].pr_invoice_group inv_grp
      INNER JOIN [CapsPay].pr_invoice inv
      ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
      AND inv.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch
      ON inv.Invoice_Id = batch.Invoice_Id
      AND batch.Is_Deleted = 0
      INNER JOIN [CapsPay].pr_invoice inv2
      ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
      AND inv2.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch2
      ON inv2.Invoice_Id = batch2.Invoice_Id
      AND batch2.Is_Deleted = 0
      LEFT JOIN [CapsPay].ps_pay_sheet sheet
      ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
      AND inv_grp.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_project proj
      ON batch.Project_Id = proj.Project_Id
      AND proj.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_client cli
      ON proj.Client_Id = cli.Client_Id
      AND cli.Is_Deleted = 0
      INNER JOIN [CapsPay].ax_office office
      ON batch.Office_Id = office.Office_Id
      AND office.Is_Deleted = 0
	  LEFT JOIN [CapsPay].tc_timecard_header tch on tch.pay_sheet_id = sheet.pay_sheet_id
		and tch.Is_Deleted = 0
      LEFT JOIN [CapsPay].tc_timecard_gross tcg
		ON tch.timecard_header_id = tcg.timecard_header_id
			AND tcg.Is_Deleted = 0
      WHERE -- inv_grp.Eor_Id = peorAND -- no EOR filtering
    (@P_Invoice_Group_Id_From IS NULL OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
      AND (@P_Invoice_Number_From IS NULL OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.invoice_num <= @P_Invoice_Number_To))
      AND (@P_Batch_Id_From IS NULL OR (batch.Batch_Id >= @P_Batch_Id_From AND batch.Batch_Id <= @P_Batch_Id_To))
      AND (@P_Office_Id_From IS NULL OR (office.Process_Center_Name = @P_Office_Id_From))
      AND (@P_Client_Name_From IS NULL OR (cli.am_customer_num >= @P_Client_Name_From AND cli.am_customer_num <= @P_Client_Name_To))
      AND (@P_Proj_Name_From IS NULL OR (proj.proj_name >= @P_Proj_Name_From AND proj.proj_name <= @P_Proj_Name_To))
      AND (@P_Invoice_Date_From IS NULL OR (inv_grp.pay_date >= @P_Invoice_Date_From AND inv_grp.pay_date <= @P_Invoice_Date_To))
      AND (@P_Work_Start_Date_From IS NULL OR (tcg.work_start_date >= @P_Work_Start_Date_From AND tcg.work_start_date <= @P_Work_Start_Date_To))
      AND (
            (@P_Invoice_State = 0 AND inv_grp.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND inv_grp.is_finalized = 1)   -- finalized only
      OR
            (@P_Invoice_State = 2 AND inv_grp.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)   -- don't care
        )
      AND inv_grp.Is_Deleted = 0
      UNION   --  
      SELECT inv_grp.Invoice_Group_Id,
    inv.Invoice_Id
      FROM [CapsPay].pr_invoice_group inv_grp
      INNER JOIN pr_invoice inv
      ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
      AND inv.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch
      ON inv.Invoice_Id = batch.Invoice_Id
      AND batch.Is_Deleted = 0
      INNER JOIN [CapsPay].pr_invoice inv2
      ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
      AND inv2.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch2
      ON inv2.Invoice_Id = batch2.Invoice_Id
      AND batch2.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_project proj
      ON batch.Project_Id = proj.Project_Id
      AND proj.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_client cli
      ON proj.Client_Id = cli.Client_Id
      AND cli.Is_Deleted = 0
      INNER JOIN [CapsPay].ax_office office
      ON batch.Office_Id = office.Office_Id
      AND office.Is_Deleted = 0
      WHERE inv_grp.Eor_Id = @P_Eor_Id
      AND (@P_Invoice_Group_Id_From IS NULL OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
      AND (@P_Invoice_Number_From IS NULL OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.invoice_num <= @P_Invoice_Number_To))
      AND (@P_Batch_Id_From IS NULL OR (batch.Batch_Id >= @P_Batch_Id_From AND batch.Batch_Id <= @P_Batch_Id_To))
      AND (@P_Office_Id_From IS NULL OR (office.Process_Center_Name = @P_Office_Id_From))
      AND (@P_Client_Name_From IS NULL OR (cli.am_customer_num >= @P_Client_Name_From AND cli.am_customer_num <= @P_Client_Name_To))
      AND (@P_Proj_Name_From IS NULL OR (proj.proj_name >= @P_Proj_Name_From AND proj.proj_name <= @P_Proj_Name_To))
      AND (@P_Invoice_Date_From IS NULL OR (inv_grp.pay_date >= @P_Invoice_Date_From AND inv_grp.pay_date <= @P_Invoice_Date_To))
      AND (
            (@P_Invoice_State = 0 AND inv_grp.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND inv_grp.is_finalized = 1)   -- finalized only
      OR
            (@P_Invoice_State = 2 AND inv_grp.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)   -- don't care
        )
      AND inv_grp.Is_Deleted = 0
      GROUP BY inv_grp.Invoice_Group_Id,inv.Invoice_Id
      
) AS TabAl


INSERT INTO #rp_invoice_to_am
           ([idInvoice_group]
           ,[idInvoice]
		   ,[idClient]
		   ,[idProject]
		   ,[invoice_num]
		   ,[idOffice]
           ,[taxable_gross]
           ,[taxable_vacation]
           ,[taxable_holiday]
           ,[corporate_gross]
           ,[corporate_vacation]
           ,[corporate_holiday]
           ,[total_gross]
           ,[exp_mask]
           ,[exp_mask_corp]
           ,[rev_mask]
           ,[rev_mask_corp]
           ,[ideor]
           )
SELECT invoice_group_id,
	invoice_id, 
	Client_Id,
	Project_Id,
	invoice_num,
	Office_Id,
	SUM(taxable_gross) taxable_gross,
	SUM(taxable_vacation) taxable_vacation,
	SUM(taxable_holiday) taxable_holiday,
	SUM(corporate_gross) corporate_gross,
	SUM(corporate_vacation) corporate_vacation,
	SUM(corporate_holiday) corporate_holiday,
	SUM(total_gross) total_gross,
	MIN(Exp_Mask) Exp_Mask,
	MIN(Exp_Mask_Corp) Exp_Mask_Corp,
	MIN(Rev_Mask) Rev_Mask,
	MIN(Rev_Mask_Corp) Rev_Mask_Corp,
	eor_id
FROM
(
SELECT 
	ig.eor_id,
	cli.Client_Id,
	proj.Project_Id,
	inv.invoice_num,
	ig.office_id,
	ba.Batch_id, ba.invoice_id, ig.invoice_group_id, 
	CASE WHEN pt.Is_Holiday = 1 AND emt.Employee_Type = 'CORP' THEN  ISNULL(g_gross, CONVERT(MONEY, 0)) ELSE CONVERT(MONEY, 0) END AS corp_holiday,
	CASE WHEN pt.Is_Holiday = 1 AND emt.Employee_Type != 'CORP' THEN  ISNULL(g_gross, CONVERT(MONEY, 0)) ELSE CONVERT(MONEY, 0) END AS ee_holiday,
	CASE WHEN pt.Is_Vacation = 1 AND emt.Employee_Type = 'CORP' THEN  ISNULL(g_gross, CONVERT(MONEY, 0)) ELSE CONVERT(MONEY, 0) END AS corp_vacation,
	CASE WHEN pt.Is_Vacation = 1 AND emt.Employee_Type != 'CORP' THEN  ISNULL(g_gross, CONVERT(MONEY, 0)) ELSE CONVERT(MONEY, 0) END AS ee_vacation,
	CASE WHEN pt.Is_Expense = 1 AND emt.Employee_Type = 'CORP' THEN  ISNULL(g_gross, CONVERT(MONEY, 0)) ELSE CONVERT(MONEY, 0) END AS corp_expense,
	CASE WHEN pt.Is_Expense = 1 AND emt.Employee_Type != 'CORP' THEN  ISNULL(g_gross, CONVERT(MONEY, 0)) ELSE CONVERT(MONEY, 0) END AS ee_expense,
	CASE WHEN (pt.Is_Holiday = 1 OR pt.Is_Vacation = 1 OR pt.Is_Expense = 1  OR pt.Is_Holiday = 1) AND emt.Employee_Type = 'CORP' THEN  ISNULL(g_gross, CONVERT(MONEY, 0)) ELSE 0 END AS corp_taxable,
	CASE WHEN (pt.Is_Holiday = 1 OR pt.Is_Vacation = 1 OR pt.Is_Expense = 1  OR pt.Is_Holiday = 1) AND emt.Employee_Type != 'CORP' THEN  0 ELSE ISNULL(g_gross, CONVERT(MONEY, 0)) END AS ee_taxable,
    (CASE WHEN pt.is_taxable = 1 AND ISNULL(ps.eor_loan_out_corp_id, 0) = 0 AND NOT(ISNULL(pt.is_holiday,0) = 1 OR ISNULL(pt.is_vacation,0) = 1)
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS taxable_gross,
    (CASE WHEN pt.is_taxable = 1 AND ISNULL(ps.eor_loan_out_corp_id,0) = 0 AND ISNULL(pt.is_vacation,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS taxable_vacation,
    (CASE WHEN pt.is_taxable = 1 AND ISNULL(ps.eor_loan_out_corp_id,0) = 0 AND ISNULL(pt.is_holiday,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS taxable_holiday,
    (CASE WHEN pt.is_taxable = 1 AND ISNULL(ps.eor_loan_out_corp_id,0) != 0 AND NOT(ISNULL(pt.is_holiday,0) = 1 OR ISNULL(pt.is_vacation,0) = 1)
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS corporate_gross,
    (CASE WHEN pt.is_taxable = 1 AND ISNULL(ps.eor_loan_out_corp_id,0) != 0 AND ISNULL(pt.is_vacation,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS corporate_vacation,
    (CASE WHEN pt.is_taxable = 1 AND ISNULL(ps.eor_loan_out_corp_id,0) != 0 AND ISNULL(pt.is_holiday,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS corporate_holiday,
    (CASE WHEN pt.is_taxable = 1 THEN ISNULL(tcg.G_Gross,0) ELSE 0  END) AS total_gross,
	(COALESCE(pt.[Exp_Mask], '5110-00-00')) AS exp_mask,
	(COALESCE(pt.[Exp_Mask_Corp], '6810-00-00')) AS exp_mask_corp,
	(COALESCE(pt.[Rev_Mask], '4010-00-00')) AS rev_mask,
	(COALESCE(pt.[Rev_Mask_Corp], '4710-00-00')) AS rev_mask_corp
FROM [CapsPay].pr_invoice_group ig (NOLOCK)
JOIN [CapsPay].pr_invoice inv (NOLOCK) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
	AND ig.Is_Deleted = 0
	AND inv.Is_Deleted = 0
JOIN [CapsPay].pa_batch ba (NOLOCK) ON inv.Invoice_Id = ba.Invoice_Id
	AND ba.Is_Deleted = 0
JOIN [CapsPay].cl_project proj (NOLOCK) ON proj.Project_Id = ba.Project_Id
	AND proj.Is_Deleted = 0
JOIN [CapsPay].cl_client cli (NOLOCK) ON proj.Client_Id = cli.Client_Id
	AND cli.Is_Deleted = 0
left JOIN [CapsPay].ps_pay_sheet ps (NOLOCK) on ig.Invoice_Group_Id = ps.Invoice_Group_Id
	AND ps.Is_Deleted = 0
left JOIN [CapsPay].tc_timecard_header tch (NOLOCK) on ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
	AND tch.Is_Deleted = 0
	AND ba.batch_id = tch.batch_id 
	AND ba.Is_Deleted = 0
left JOIN [CapsPay].tc_timecard_gross tcg (NOLOCK) ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
	AND tcg.Is_Deleted = 0
left JOIN [CapsPay].pr_pay_type pt (NOLOCK) ON tcg.Pay_Type_Id = pt.Pay_Type_Id
	AND pt.Is_Deleted = 0
left JOIN [CapsPay].eo_eor_employee ee (NOLOCK) on ps.Eor_Employee_Id = ee.Eor_Employee_Id
	AND ee.Is_Deleted = 0
left JOIN [CapsPay].eo_eor_employee_master emast (NOLOCK) on ee.Eor_Employee_Master_Id = emast.Eor_Employee_Master_Id
	AND emast.Is_Deleted = 0
left JOIN [CapsPay].hg_schedule_occupation hgSchOcc (NOLOCK) ON tcg.Schedule_Occupation_Id = hgSchOcc.Schedule_Occupation_Id
left JOIN [CapsPay].hg_schedule hgSch (NOLOCK) ON hgSchOcc.Schedule_Id = hgSch.Schedule_Id
            AND hgSch.Is_Deleted = 0
left JOIN [CapsPay].hg_union_contract hgUnCon (NOLOCK) ON hgSch.Union_Contract_Id = hgUnCon.Union_Contract_Id
            AND hgUnCon.Is_Deleted = 0
left JOIN [CapsPay].ax_union_local uloc (NOLOCK) ON hgUnCon.Union_Local_Id = uloc.Union_Local_Id
           AND uloc.Is_Deleted = 0
LEFT JOIN [CapsPay].cl_client_type clt (NOLOCK) ON cli.Client_Type_Id = clt.Client_Type_Id
	AND clt.Is_Deleted = 0
LEFT JOIN [CapsPay].aa_employee_type emt (NOLOCK) ON ee.Employee_Type_Id = emt.Employee_Type_Id
	AND emt.Is_Deleted = 0
LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (NOLOCK) ON ee.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
	AND corp.Is_Deleted = 0
WHERE ig.is_sent_to_accounting = 1 AND ig.invoice_group_id = @P_Invoice_group_id_from -- 204470 -- 212605 -- 204470

) agg
GROUP BY eor_id,
	invoice_group_id, 
	invoice_id, 
	invoice_num,
	Client_Id,
	Office_Id,
	Project_Id;

	UPDATE #rp_invoice_to_am
	SET is_virtual_office = office_remit.[Is_Virtual_Office],
    #rp_invoice_to_am.Process_Center_Name = left(office_remit.Process_Center_Name, 45),
    #rp_invoice_to_am.Addr_Line_1 = left(clAddr.[Addr_Line_1], 45),
    #rp_invoice_to_am.Addr_Line_2 = left(clAddr.[Addr_Line_2], 45),
    #rp_invoice_to_am.Addr_City = left(clAddr.[City], 45),
    #rp_invoice_to_am.Addr_State = left(clAddr.[State], 15),
    #rp_invoice_to_am.Addr_Zip = left(clAddr.[Zip], 10),
    Addr_Country = left(clAddr.[Country], 25),
    #rp_invoice_to_am.phone = left(clAddr.[Phone1], 20),
    #rp_invoice_to_am.fax = left(clAddr.[Fax], 20),
    #rp_invoice_to_am.email = left(clAddr.[Email], 35),
    #rp_invoice_to_am.remit_Process_Center_Name = left(office_remit.[Process_Center_Name], 45),
    #rp_invoice_to_am.remit_Addr_Line_1 = left(office_remit.[Addr_Line_1], 45),
    #rp_invoice_to_am.remit_Addr_Line_2 = left(office_remit.[Addr_Line_2], 45),
    #rp_invoice_to_am.remit_Addr_City = left(office_remit.[Addr_City], 45),
    #rp_invoice_to_am.remit_Addr_State = left(office_remit.[Addr_State], 15),
    #rp_invoice_to_am.remit_Addr_Zip = left(office_remit.[Addr_Zip], 10),
    #rp_invoice_to_am.remit_Country = left(office_remit.[Addr_Country], 25),
    #rp_invoice_to_am.remit_phone = left(office_remit.[Phone], 20),
    #rp_invoice_to_am.remit_fax = left(office_remit.[Fax], 20),
    #rp_invoice_to_am.remit_email = ''
	FROM #rp_invoice_to_am inv (nolock)
	LEFT JOIN [CapsPay].pa_batch ba (nolock) on ba.Invoice_Id = inv.idInvoice
		AND ba.Is_Deleted = 0
   LEFT JOIN [CapsPay].cl_client_billing_contact clAddr
   ON inv.idClient = clAddr.Client_Id
   AND clAddr.addr_type = 'P'
   AND clAddr.Is_Deleted = 0
   LEFT JOIN [CapsPay].ax_office office_remit
   ON inv.idOffice = office_remit.Office_Id
   AND office_remit.Is_Deleted = 0

   -- select * from information_schema.columns where column_name like '%product_line_id%';  ax_product_line, cl_client
   UPDATE #rp_invoice_to_am
		SET
		#rp_invoice_to_am.am_customer_num = cli.[Am_Customer_Num],
			#rp_invoice_to_am.Client_Name = left(cli.Client_Name, 45),
			#rp_invoice_to_am.client_type =  left(clt.Client_Type, 20),
			#rp_invoice_to_am.billTo_Addr_Line_1 = left(con.Addr_Line_1, 40),
			#rp_invoice_to_am.billTo_Addr_Line_2 = left(con.Addr_Line_2, 40),
			#rp_invoice_to_am.billTo_Addr_City = left(con.City, 20) ,
			#rp_invoice_to_am.billTo_Addr_State = left(con.State, 15),
			#rp_invoice_to_am.billTo_Addr_Zip = left(con.Zip, 10),
			#rp_invoice_to_am.billTo_Addr_Country = left(con.Country, 25),
			#rp_invoice_to_am.billTo_Contact = LEFT(CONCAT(con.Contact_First_Name, SPACE(1) , con.Contact_Last_Name, ', ' , con.Contact_Title), 60),
			#rp_invoice_to_am.Proj_Name = proj.Proj_Name,
			#rp_invoice_to_am.Job_Number = proj.Job_Number,
			#rp_invoice_to_am.credit_terms = COALESCE(CASE WHEN LEN(RTRIM(LTRIM(proj.Credit_Terms))) = 0 THEN NULL ELSE proj.Credit_Terms END, cli.credit_terms),
			#rp_invoice_to_am.credit_limit = cli.Credit_Limit,
			#rp_invoice_to_am.UserName = LEFT(CONCAT(ISNULL(sys_security_user.First_Name, ''), ' ', ISNULL(sys_security_user.Last_Name, '')), 100),
			#rp_invoice_to_am.accountmate_db = aa_eor.accountmate_db,
			#rp_invoice_to_am.logo_path = aa_eor.logo_path,
			#rp_invoice_to_am.comment = '' /*invmsg.Message*/,
			#rp_invoice_to_am.idproduct_line = Ax_Product_Line.Product_Line_Id,
			#rp_invoice_to_am.product_line = Ax_Product_Line.Product_Line,
			#rp_invoice_to_am.acct_mask = ax_product_line.acct_mask
   FROM  #rp_invoice_to_am inv
   JOIN [CapsPay].Cl_Client_Billing_Contact con
   ON inv.idClient = con.Client_Id
	AND con.Is_Deleted = 0
    JOIN Cl_client cli on inv.idClient = cli.Client_Id
		AND cli.Is_Deleted = 0
	JOIN cl_client_type clt on cli.Client_Type_Id = clt.Client_Type_Id
		AND clt.Is_Deleted = 0
   JOIN Cl_Project proj ON inv.idProject = proj.Project_Id
	AND proj.Is_Deleted = 0
	join Ax_Product_Line on cli.Product_Line_Id = Ax_Product_Line.Product_Line_Id
   JOIN aa_eor ON inv.ideor = aa_eor.Eor_Id
	AND aa_eor.is_Deleted = 0
	LEFT JOIN [CapsPay].sys_security_user ON security_user_id = @P_User_Id;


	UPDATE #rp_invoice_to_am 
		SET #rp_invoice_to_am.due_date = agg.due_date,
			#rp_invoice_to_am.pay_date = agg.pay_date,
			#rp_invoice_to_am.min_work_date = agg.min_work_date,
			#rp_invoice_to_am.max_work_date = agg.max_work_date
	FROM #rp_invoice_to_am
	JOIN
	(
	SELECT 
		#rp_invoice_to_am.idInvoice_group,
		MAX(ba.due_date) due_date,
		MAX(ig.pay_date) pay_date,
		MIN(tcd.[G_Date]) min_work_date,
		MAX(tcd.[G_Date]) max_work_date
	FROM #rp_invoice_to_am
	JOIN pr_invoice_group ig ON #rp_invoice_to_am.idInvoice_group = ig.invoice_group_id
		AND ig.Is_Deleted = 0
	JOIN pr_invoice inv ON #rp_invoice_to_am.idInvoice_group = inv.invoice_group_id
		AND inv.Is_Deleted = 0
	JOIN pa_batch ba on inv.Invoice_Id = ba.Invoice_Id
		AND ba.Is_Deleted = 0
	LEFT JOIN tc_timecard_header tch ON ba.Batch_Id = tch.Batch_Id
		AND tch.Is_Deleted = 0
	LEFT JOIN tc_timecard_day tcd on tch.timecard_header_id = tcd.timecard_header_id
		AND tch.Is_Deleted = 0
	GROUP BY #rp_invoice_to_am.idInvoice_group
	) agg
	ON #rp_invoice_to_am.idInvoice_group = agg.idInvoice_group;





	SELECT * FROM #rp_invoice_to_am;
	----------------------------------------------------------------------------------------------------
	-- Temp tables
   IF object_id('tempdb..#rp_invoice_to_am') IS NOT NULL
      DROP TABLE   #tmpKeys
   IF object_id('tempdb..#tmpKeys') IS NOT NULL
      DROP TABLE   #tmpKeys
   IF object_id('tempdb..#tmpKeys2') IS NOT NULL
      DROP TABLE   #tmpKeys2
   IF object_id('tempdb..tmpKeys3') IS NOT NULL
      DROP TABLE   tmpKeys3
   IF object_id('tempdb..#tmpTotals') IS NOT NULL
      DROP TABLE   #tmpTotals
	----------------------------------------------------------------------------------------------------
END

GO
GRANT EXECUTE ON  [capspay].[rp_invoice_to_am2] TO [db_executor]
GO
