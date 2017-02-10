SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO 
-- 
-- SELECT * FROM capspay.tc_timecard_header where is_deleted = 0 and eor_employee_id is null
-- SELECT COUNT(*) FROM capspay.tc_timecard_header where is_deleted = 0 and eor_employee_id is null
-- SELECT COUNT(*) FROM capspay.tc_timecard_header where is_deleted = 0 and eor_employee_id is not null
CREATE PROCEDURE [capspay].[rp_invoice_to_oracle] @P_Office_Id_From INT,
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
select * from capspay.pr_deduction_type where is_deleted = 0 and description like '%trust%';
select * from capspay.

DECLARE @RC int
DECLARE @P_Office_Id_From int
DECLARE @P_Client_Name_From varchar(100)
DECLARE @P_Client_Name_To varchar(100)
DECLARE @P_Proj_Name_From varchar(45)
DECLARE @P_Proj_Name_To varchar(45)
DECLARE @P_Invoice_Group_Id_From int = 273704 
DECLARE @P_Invoice_Group_Id_To int  = 273704 
DECLARE @P_Invoice_Number_From bigint 
DECLARE @P_Invoice_Number_To bigint
DECLARE @P_Batch_Id_From int
DECLARE @P_Batch_Id_To int
DECLARE @P_Invoice_Date_From date -- = '2016-09-12'
DECLARE @P_Invoice_Date_To date -- = '2016-09-12'
DECLARE @P_Work_Start_Date_From date
DECLARE @P_Work_Start_Date_To date
DECLARE @P_Invoice_State smallint
DECLARE @P_Order_By varchar(50)
DECLARE @P_Eor_Id tinyint = 1
DECLARE @P_User_Id int = 707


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
      SET @P_Invoice_State = 0  --  'sent to G/L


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
   SELECT * INTO #tmpKeys FROM (SELECT inv_grp.Invoice_Group_Id,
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
      WHERE (@P_Eor_Id IS NULL OR inv_grp.Eor_Id = @P_Eor_Id)
		AND -- no EOR filtering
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
      WHERE (@P_Eor_Id IS NULL OR inv_grp.Eor_Id = @P_Eor_Id)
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
FROM #tmpkeys k (NOLOCK)
JOIN [CapsPay].pr_invoice_group ig (NOLOCK)
ON ig.invoice_group_id = k.invoice_group_id
	AND ig.is_deleted = 0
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
-- WHERE ig.is_sent_to_accounting = 1 AND ig.invoice_group_id = @P_Invoice_group_id_from 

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
           [item_amount]        [MONEY] NULL,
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
           [distribution]       [DECIMAL](18, 6) NULL
        );
	  print '1';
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
          tax_state,
		  gl_account,
          rev_mask,
          exp_mask,
          rev_mask_corp,
          exp_mask_corp,
          gl_acct_deduction,
          lia_gl_acct,
          rev_gl_acct,
          exp_gl_acct)
      SELECT 
          batch.Invoice_Id,
          batch.Batch_Id,
          '1' AS category,
          1 AS category_order,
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
          '01' AS sort_order,
          -SUM(ISNULL(billing.Amount_billed_on,0)) AS billed_on,
      	NULL AS calc_rate,
          NULL AS rate_type,
          ROUND(SUM(ISNULL(billing.amount,0)), 2) AS item_amount,
          SPACE(30) AS acct_id,
          SPACE(2) AS tax_state,
		   LEFT(dedType.gl_acct, 20) AS gl_acct_deduction,
      	  '0000-00-00' AS rev_mask,
      	  '0000-00-00' AS exp_mask,
      	  '0000-00-00' AS rev_mask_corp,
      	  '0000-00-00' AS exp_mask_corp,
          LEFT(dedType.gl_acct, 20) AS gl_acct_deduction,
          '0000-00-00' AS lia_gl_acct,
          '0000-00-00' AS rev_gl_acct,
          '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (NoLock)
		JOIN [CapsPay].pa_batch batch (NoLock)
		ON #tmpKeys.invoice_id = batch.invoice_id
			AND batch.is_deleted = 0
      	JOIN [CapsPay].pr_invoice (NoLock)
			on batch.Invoice_id = pr_invoice.Invoice_Id
      		and pr_invoice.is_deleted = 0
      		and batch.is_deleted = 0
          INNER JOIN [CapsPay].Tc_Timecard_Header TCH (NoLock)
				ON tch.batch_id = Batch.batch_id
                                          AND tch.is_deleted = 0
                                          AND Batch.is_deleted = 0
          INNER JOIN [CapsPay].tc_timecard_billing_Deduction billing (NoLock)
              ON tch.Timecard_Header_Id = billing.Timecard_Header_Id
                  AND billing.Is_Deleted = 0
          INNER JOIN [CapsPay].pr_deduction_type dedType (NoLock)
              ON billing.Deduction_Type_Id = dedType.Deduction_Type_Id
      WHERE batch.Is_Deleted = 0
      GROUP BY tch.Timecard_Header_Id,
          dedType.description,
          billing.Deduction_Type_Id,
          dedType.gl_acct,
      	batch.Invoice_Id,
      	batch.Batch_Id,
      	billing.work_state
      ;
	  print '2';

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
              distribution)
      SELECT    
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
      NULL AS distribution
      FROM      #tmpKeys (Nolock)
	  JOIN [CapsPay].Pr_Invoice_Group ig (Nolock)
		ON #tmpKeys.invoice_group_id = ig.invoice_group_id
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
      LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                         AND clt.is_deleted = 0
      LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
                                                           AND emt.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
                                                                AND corp.is_deleted = 0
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


		print '3';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 1 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 isnull(MAX(COALESCE(tcg.rev_mask, tcg.rev_mask_corp, '4010-00-00')), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type != 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
		batch.batch_id
      ;
print '4';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 2 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type != 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id,
		batch.batch_id
      ;

print '5';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 3 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type != 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id,
		batch.batch_id
      ;


print '6';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 2 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type = 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id, 
		batch.batch_id
      ;

print '7';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 1 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type = 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
		batch.batch_id
      ;



print '8';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 3 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type = 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id, 
		batch.batch_id
      ;


print '9';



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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 1 AS category,
                 4 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
				payType.is_taxable = 0
                 AND payType.is_vacation = 0
                 AND payType.is_holiday = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        unLocal.description,
        payType.description,
        tcg.work_state,
        -- payType.pay_type_id,
        batch.invoice_id, 
		batch.batch_id
      ;
print '10';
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
                 '0000-00-00' AS exp_gl_acct
      FROM      #tmpKeys (Nolock)
	  INNER JOIN Capspay.Pa_Batch batch (Nolock)
		ON #tmpKeys.invoice_id = batch.invoice_id
			AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch  (Nolock)
					ON batch.batch_id = tch.batch_id
                                                     AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay other  (Nolock)
						ON tcH.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.As_Other_Pay_Definition other_pay  (Nolock)
			 ON other.other_pay_definition_id = other_pay.other_pay_definition_id
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON other.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                        AND hgSch.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                AND hgUnCon.is_deleted = 0
      LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
                                                          AND uloc.is_deleted = 0


      WHERE     (other.is_misc = 1
                       OR other.is_taxable = 1)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		batch.batch_id,
		other_pay.[Other_Pay_Definition_Id],
        other_pay.description,
        other.sort_order



print '10';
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
              distribution)
      SELECT    inv.invoice_id,
                0 as batch_id,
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
                NULL AS distribution
      FROM            #tmpKeys (Nolock)
	  INNER JOIN Capspay.Pa_Batch ba (Nolock)
		ON #tmpKeys.invoice_id = ba.invoice_id
			AND ba.is_deleted = 0
	  INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) -- ON ig.invoice_group_id = inv.invoice_group_id                                                      AND ig.is_deleted = 0                                                      AND inv.is_deleted = 0
		ON ba.invoice_id = inv.invoice_id
			AND ba.is_deleted = 0
			AND inv.is_deleted = 0
	  JOIN      [CapsPay].cl_project proj (NOLOCK) on ba.project_id = proj.project_id
						AND proj.is_deleted = 0
      JOIN      [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                             AND tch.is_deleted = 0
      JOIN      [CapsPay].Tc_Fringe tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                    AND tcb.is_deleted = 0
      JOIN      [Capspay].Fr_Fringe_Line frLine (Nolock) ON tcb.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                            AND frLine.is_bill_to_client = 1
                                                            AND tcb.is_deleted = 0
      JOIN      [Capspay].Fr_Fringe_Type frType (Nolock) ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                            AND frType.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON tcb.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                        AND hgSch.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                AND hgUnCon.is_deleted = 0
      LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id

      GROUP     BY
        inv.invoice_id,
        inv.invoice_group_id,
        uloc.description,
        frType.lia_gl_acct
      ORDER     BY
        uloc.description
print '11';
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
                   exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 4 AS category,
                 0 AS category_order,
                 tch.timecard_header_id AS Pay_Card_Id,
                 tch.timecard_header_id,
                 'Handling Fees' AS item_type,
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
                 taxType.exp_gl_acct AS exp_gl_acct
      FROM      #tmpKeys
	  INNER JOIN Capspay.Pa_Batch batch
		ON #tmpKeys.invoice_id = batch.invoice_id
		AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      WHERE     batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        taxType.description,
        billing.work_state,
        taxType.tax_type_id,
        batch.invoice_id,
        batch.batch_id,
        taxType.tax_type,
        taxType.lia_gl_acct,
        taxType.rev_gl_acct,
        taxType.exp_gl_acct
      ;
print '12';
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
                   [distribution] -- [decimal](18, 6) NULL
      )
      SELECT    inv.invoice_id,
                0 as batch_id,
                '5' AS category,
                2 AS category_order,
                'Employer Fringes' AS item_type,
                LEFT(concat('Workers Compensation - ', LEFT(isnull(tcb.work_state, ''), 3)), 50) AS item_description,
                tcb.work_state AS sort_order,
                -ROUND(SUM(isnull(tcb.amount, 0)), 2) AS item_amount,
                LEFT(tcb.work_state, 3) AS state,
				'4310-00-00' as gl_account,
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
      FROM      #tmpKeys
	  JOIN [CapsPay].Pr_Invoice_Group ig (Nolock)
		ON #tmpKeys.invoice_group_id = ig.invoice_group_id
			AND ig.is_deleted = 0
      JOIN      [CapsPay].Pr_Invoice inv (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
                                                     AND inv.is_deleted = 0
      JOIN      [CapsPay].Pa_Batch ba (Nolock) ON inv.invoice_id = ba.invoice_id
                                                  AND ba.is_deleted = 0
      JOIN      [CapsPay].Ps_Pay_Sheet ps (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                      AND ps.is_deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Header tch (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND tch.is_deleted = 0
															AND ba.batch_id = tch.batch_id 
															AND ba.Is_Deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Billing_Workers_Comp tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                                           AND tcb.is_deleted = 0
      GROUP     BY
        ig.invoice_group_id,
        inv.invoice_id,
        tcb.work_state,
        tcb.wc_code_id
print '13';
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
              tax_state,
			  gl_account,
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
                 '0000-00-00' AS exp_gl_acct
      FROM  #tmpKeys
		JOIN Capspay.Pa_Batch batch
		ON #tmpKeys.invoice_id = batch.invoice_id
			AND batch.is_deleted = 0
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
        batch.batch_id,
        lu.description,
        feeType.rate_type
      ;
print '14';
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
                 COALESCE(CASE
                            WHEN (clientfee.rate != 0) THEN
                              clientfee.rate
                            ELSE
                              NULL
                          END, feeType.rate) AS actual_rate,
                 LEFT(COALESCE(feeType.rate_type, billing.calc_by), 10) AS rate_type,
                 -ROUND(SUM(isnull(billing.amount, 0)), 2) AS item_amount,
                 SPACE(2) AS tax_state,
				 LEFT(gl.Gl_Acct, 20) AS gl_account,
                 '0000-00-00' AS rev_mask,
                 '0000-00-00' AS exp_mask,
                 '0000-00-00' AS rev_mask_corp,
                 '0000-00-00' AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 LEFT(gl.Gl_Acct, 20) AS lia_gl_acct,
                 LEFT(gl.Gl_Acct, 20) AS rev_gl_acct,
                 LEFT(gl.Gl_Acct, 20) AS exp_gl_acct
      FROM      #tmpKeys
	  INNER JOIN Capspay.Pa_Batch batch
		ON #tmpKeys.invoice_id = batch.invoice_id
			AND batch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch_Billing billing ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
 	  INNER JOIN [CapsPay].[Pr_Gl_Acct] gl on feetype.Glacct_Id = gl.Glacct_Id
				and gl.Is_Deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON proj.client_id = clientfee.client_id
                                                    AND billing.fee_type_id = clientfee.fee_type_id
                                                    AND clientfee.is_deleted = 0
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
        batch.batch_id,
        feeType.fee_type,
        gl.Gl_Acct
      ;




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
              exp_gl_acct)
      SELECT     #tmpKeys.invoice_id,
                 MAX(#tmpTx.batch_id) batch_id,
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
                 LEFT('0000-00-00', 20) AS exp_gl_acct
      FROM      #tmpKeys JOIN
	  #tmptx
	  ON #tmpKeys.invoice_id = #tmptx.invoice_id
      GROUP      BY
        #tmpKeys.invoice_id;

/* end invoice total */


        

/* begin payroll checks */


	  print '1';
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
          sort_order ,
          billed_on ,
          item_amount,
		  gl_account,
          gl_acct_deduction
		  )
      SELECT 
          batch.Invoice_Id,
          batch.Batch_Id,
          '80' AS category,
          1 AS category_order,
      	  tch.Timecard_Header_Id AS Pay_Card_Id, 
          tch.Timecard_Header_Id, 
		  LEFT('GL', 50) AS item_type,
          LEFT(MAX(dedType.deduction_type), 50) AS item_code,
          LEFT(MAX(dedType.description), 50) AS item_description,
          '01' AS sort_order,
          SUM(ISNULL(ded.Amount_calculated_on,0)) AS billed_on,
          -(ISNULL(ROUND(SUM(ISNULL(ded.amount,0)), 2), 0)) AS item_amount,
		   LEFT(dedType.gl_acct, 20) AS gl_acct_deduction,
          LEFT(dedType.gl_acct, 20) AS gl_acct_deduction
      FROM #tmpKeys (NoLock)
		JOIN [CapsPay].pa_batch batch (NoLock)
		ON #tmpKeys.invoice_id = batch.invoice_id
			AND batch.is_deleted = 0
      	JOIN [CapsPay].pr_invoice (NoLock)
			on batch.Invoice_id = pr_invoice.Invoice_Id
      		and pr_invoice.is_deleted = 0
      		and batch.is_deleted = 0
          INNER JOIN [CapsPay].Tc_Timecard_Header TCH (NoLock)
				ON tch.batch_id = Batch.batch_id
                                          AND tch.is_deleted = 0
                                          AND Batch.is_deleted = 0
          INNER JOIN [CapsPay].tc_timecard_Deduction ded (NoLock)
              ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
                  AND ded.Is_Deleted = 0
          INNER JOIN [CapsPay].pr_deduction_type dedType (NoLock)
              ON ded.Deduction_Type_Id = dedType.Deduction_Type_Id
      WHERE batch.Is_Deleted = 0
      GROUP BY tch.Timecard_Header_Id,
          dedType.description,
          ded.Deduction_Type_Id,
          dedType.gl_acct,
      	batch.Invoice_Id,
      	batch.Batch_Id
      ;
	  print '2';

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
              invoice_group_id)
      SELECT    
      ba.invoice_id,
      ba.batch_id,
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
      ig.invoice_group_id
      FROM      #tmpKeys (Nolock)
	  JOIN [CapsPay].Pr_Invoice_Group ig (Nolock)
		ON #tmpKeys.invoice_group_id = ig.invoice_group_id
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
      LEFT JOIN [CapsPay].Cl_Client_Type clt (Nolock) ON cli.client_type_id = clt.client_type_id
                                                         AND clt.is_deleted = 0
      LEFT JOIN [CapsPay].Aa_Employee_Type emt (Nolock) ON ee.employee_type_id = emt.employee_type_id
                                                           AND emt.is_deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Loan_Out_Corp corp (Nolock) ON ee.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
                                                                AND corp.is_deleted = 0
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


		print '3';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '82' AS category,
                 1 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 isnull(MAX(COALESCE(tcg.exp_mask, tcg.exp_mask_corp, '5110-00-00')), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask), '4010-00-00') AS rev_mask,
                 isnull(MAX(tcg.exp_mask), '5110-00-00') AS exp_mask,
                 isnull(MAX(tcg.rev_mask_corp), '4750-00-00') AS rev_mask_corp,
                 isnull(MAX(tcg.exp_mask_corp), '6850-00-00') AS exp_mask_corp,
                 '0000-00-00' AS gl_acct_deduction,
                 '0000-00-00' AS lia_gl_acct,
                 '0000-00-00' AS rev_gl_acct,
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type != 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
		batch.batch_id
      ;
print '4';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '83' AS category,
                 2 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type != 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id,
		batch.batch_id
      ;

print '5';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '84' AS category,
                 3 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type != 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id,
		batch.batch_id
      ;


print '6';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '85' AS category,
                 2 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type = 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id, 
		batch.batch_id
      ;

print '7';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '86' AS category,
                 1 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type = 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
		batch.batch_id
      ;



print '8';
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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '87' AS category,
                 3 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
	  INNER JOIN [capspay].ps_pay_sheet ps 
			on tch.pay_sheet_id = ps.pay_sheet_id
			and ps.is_deleted = 0
	  INNER JOIN [capspay].aa_employee_type et on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		AND et.employee_type = 'CORP'
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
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
        batch.invoice_id, 
		batch.batch_id
      ;


print '9';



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
              exp_gl_acct)
      SELECT     batch.invoice_id,
                 batch.batch_id,
                 '88' AS category,
                 4 AS category_order,
                 max(tch.timecard_header_id) AS Pay_Card_Id,
                 max(tch.timecard_header_id),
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
                 '0000-00-00' AS exp_gl_acct
      FROM #tmpKeys (Nolock)
	  INNER JOIN Pa_Batch batch (Nolock)
		ON batch.invoice_id = #tmpKeys.Invoice_id
			AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch  (Nolock)
								ON tch.batch_id = Batch.batch_id
                                                     AND tch.is_deleted = 0
                                                     AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Gross tcg  (Nolock)
							ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
      INNER JOIN Pr_Pay_Type payType  (Nolock)
				ON tcg.pay_type_id = payType.pay_type_id
      INNER JOIN Ax_Union_Local unLocal  (Nolock)
				ON tcg.union_local_id = unLocal.union_local_id
      WHERE     -- batch.invoice_id = @P_Invoice_Id AND 
				payType.is_taxable = 0
                 AND payType.is_vacation = 0
                 AND payType.is_holiday = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        unLocal.description,
        payType.description,
        tcg.work_state,
        -- payType.pay_type_id,
        batch.invoice_id, 
		batch.batch_id
      ;
print '10';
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
              exp_gl_acct)
      SELECT          batch.invoice_id,
                 batch.batch_id AS batch_id,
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
                 '0000-00-00' AS exp_gl_acct
      FROM      #tmpKeys (Nolock)
	  INNER JOIN Capspay.Pa_Batch batch (Nolock)
		ON #tmpKeys.invoice_id = batch.invoice_id
			AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch  (Nolock)
					ON batch.batch_id = tch.batch_id
                                                     AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay other  (Nolock)
						ON tcH.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.As_Other_Pay_Definition other_pay  (Nolock)
			 ON other.other_pay_definition_id = other_pay.other_pay_definition_id
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON other.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                        AND hgSch.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                AND hgUnCon.is_deleted = 0
      LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id
                                                          AND uloc.is_deleted = 0


      WHERE     (other.is_misc = 1
                       OR other.is_taxable = 1)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
		batch.batch_id,
		other_pay.[Other_Pay_Definition_Id],
        other_pay.description,
        other.sort_order


/*
print '10';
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
              distribution)
      SELECT    inv.invoice_id,
                0 as batch_id,
                '90' AS category,
                1 AS category_order,
                'GL' AS item_type,
                MAX(frType.fringe_sub_type) AS item_code,
                uloc.description AS item_description,
                uloc.description AS union_name,
                MAX(frType.print_order) AS sort_order,
                SUM(isnull(tcb.fringe_quantity, 0)) AS billed_on,
                -ROUND(SUM(isnull(tcb.fringe_amount, 0)), 2) AS item_amount,
                SPACE(2) AS tax_state,
				COALESCE(frType.lia_gl_acct, '2610-00-00') AS gl_account,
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
      FROM            #tmpKeys (Nolock)
	  INNER JOIN Capspay.Pa_Batch ba (Nolock)
		ON #tmpKeys.invoice_id = ba.invoice_id
			AND ba.is_deleted = 0
	  INNER JOIN [CapsPay].Pr_Invoice inv (Nolock) -- ON ig.invoice_group_id = inv.invoice_group_id                                                      AND ig.is_deleted = 0                                                      AND inv.is_deleted = 0
		ON ba.invoice_id = inv.invoice_id
			AND ba.is_deleted = 0
			AND inv.is_deleted = 0
	  JOIN      [CapsPay].cl_project proj (NOLOCK) on ba.project_id = proj.project_id
						AND proj.is_deleted = 0
      JOIN      [CapsPay].Cl_Client cli (Nolock) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
      JOIN      [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = ba.batch_id
                                                             AND tch.is_deleted = 0
      JOIN      [CapsPay].Tc_Fringe tcb (Nolock) ON tch.timecard_header_id = tcb.timecard_header_id
                                                    AND tcb.is_deleted = 0
      JOIN      [Capspay].Fr_Fringe_Line frLine (Nolock) ON tcb.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                            AND frLine.is_bill_to_client = 0
                                                            AND tcb.is_deleted = 0
      JOIN      [Capspay].Fr_Fringe_Type frType (Nolock) ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                            AND frType.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation hgSchOcc (Nolock) ON tcb.schedule_occupation_id = hgSchOcc.schedule_occupation_id
      LEFT JOIN [CapsPay].Hg_Schedule hgSch (Nolock) ON hgSchOcc.schedule_id = hgSch.schedule_id
                                                        AND hgSch.is_deleted = 0
      LEFT JOIN [CapsPay].Hg_Union_Contract hgUnCon (Nolock) ON hgSch.union_contract_id = hgUnCon.union_contract_id
                                                                AND hgUnCon.is_deleted = 0
      LEFT JOIN [CapsPay].Ax_Union_Local uloc (Nolock) ON hgUnCon.union_local_id = uloc.union_local_id

      GROUP     BY
        inv.invoice_id,
        inv.invoice_group_id,
        uloc.description,
        frType.lia_gl_acct
      ORDER     BY
        uloc.description
*/
print '11';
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
                   tax_state)
      SELECT     batch.invoice_id,
                 batch.batch_id,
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
                 taxType.state AS tax_state
      FROM      #tmpKeys
	  INNER JOIN Capspay.Pa_Batch batch
		ON #tmpKeys.invoice_id = batch.invoice_id
		AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.ps_eor_tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                            AND tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON tax.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 0
      WHERE     batch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        taxType.description,
        taxType.state,
        taxType.tax_type_id,
        batch.invoice_id,
        batch.batch_id,
        taxType.tax_type,
		taxType.lia_gl_acct
      ;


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
          sort_order ,
          billed_on ,
          item_amount,
		  gl_account,
          gl_acct_deduction
		  )
      SELECT 
          MAX(#tmpKeys.Invoice_Id) AS invoice_id,
          0 AS batch_id,
          '92' AS category,
          1 AS category_order,
      	  0 AS Pay_Card_Id, 
          0 AS Timecard_Header_Id, 
		  LEFT('GL', 50) AS item_type,
          LEFT(MAX(gt.garnishment_type), 50) AS item_code,
          LEFT(CONCAT('Garnishment - ', MAX(gt.Garnishment_Type_Description)), 50) AS item_description,
          '01' AS sort_order,
          SUM(ISNULL(ded.Amount_calculated_on,0)) AS billed_on,
          -(ISNULL(ROUND(SUM(ISNULL(ded.amount,0)), 2), 0)) AS item_amount,
		   LEFT(gt.gl_acct, 20) AS gl_acct_deduction,
          LEFT(gt.gl_acct, 20) AS gl_acct_deduction
      FROM #tmpKeys (NoLock)
		JOIN [CapsPay].ps_pay_sheet ps (NoLock)
		ON #tmpKeys.invoice_group_id = ps.invoice_group_id
			AND ps.is_deleted = 0
          INNER JOIN [CapsPay].ps_Deduction ded (NoLock)
              ON ps.pay_sheet_Id = ded.pay_sheet_Id
                  AND ded.Is_Deleted = 0
		  INNER JOIN [CapsPay].eo_eor_employee_garnishment eeg (nolock)
			on ded.eor_employee_garnishment_id = eeg.eor_employee_garnishment_id
				and eeg.is_deleted = 0
		  INNER JOIN [CapsPay].pr_garnishment_type gt
			on eeg.garnishment_type_id = gt.garnishment_type_id
				and gt.is_deleted = 0
      GROUP BY gt.garnishment_type,
          gt.gl_acct,
		  #tmpKeys.invoice_group_id
      ;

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
          sort_order ,
          billed_on ,
          item_amount,
		  gl_account,
          gl_acct_deduction
		  )
      SELECT 
          MAX(#tmpKeys.Invoice_Id) AS invoice_id,
          0 AS batch_id,
          '92' AS category,
          1 AS category_order,
      	  0 AS Pay_Card_Id, 
          0 AS Timecard_Header_Id, 
		  LEFT('GL', 50) AS item_type,
          LEFT(MAX('Minor Trust'), 50) AS item_code,
          LEFT(MAX(CONCAT('Minor Trust - ', smt.state)), 50) AS item_description,
          '01' AS sort_order,
          SUM(ISNULL(ded.Amount_calculated_on,0)) AS billed_on,
          -(ISNULL(ROUND(SUM(ISNULL(ded.amount,0)), 2), 0)) AS item_amount,
		   LEFT(smt.gl_acct, 20) AS gl_acct_deduction,
          LEFT(smt.gl_acct, 20) AS gl_acct_deduction
      FROM #tmpKeys (NoLock)
		JOIN [CapsPay].ps_pay_sheet ps (NoLock)
		ON #tmpKeys.invoice_group_id = ps.invoice_group_id
			AND ps.is_deleted = 0
          INNER JOIN [CapsPay].ps_Deduction ded (NoLock)
              ON ps.pay_sheet_Id = ded.pay_sheet_Id
                  AND ded.Is_Deleted = 0
		  INNER JOIN [CapsPay].eo_eor_employee_minor_trust_fund emtf (nolock)
			on ded.eor_employee_minor_trust_fund_id = emtf.eor_employee_minor_trust_fund_id
				and emtf.is_deleted = 0
		  INNER JOIN [CapsPay].su_minor_trust smt
			on emtf.State = smt.State
      GROUP BY smt.state,
          smt.gl_acct,
		  #tmpKeys.invoice_group_id
      ;

/* end payroll checks */


/* begin net pay from payroll checks */


print '11';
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
                   tax_state)
      SELECT     max(batch.invoice_id) as invoice_id,
                 max(batch.batch_id) as batch_id,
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
				 b.[Gl_Acct] AS gl_account,
                 '01' AS sort_order,
                 -(ROUND(ISNULL(SUM(isnull(chk.amount, 0)), 0), 2)) AS billed_on,
                 NULL AS calc_rate,
                 '' AS rate_type,
                 -(ROUND(ISNULL(SUM(isnull(chk.amount, 0)), 0), 2)) AS item_amount,
                 '' AS tax_state
      FROM      #tmpKeys
	  INNER JOIN capspay.pr_invoice_group ig
		on #tmpKeys.invoice_group_id = ig.invoice_group_id
			AND ig.is_deleted = 0
	  INNER JOIN Capspay.Pa_Batch batch
		ON #tmpKeys.invoice_id = batch.invoice_id
		AND batch.is_deleted = 0
  --    INNER JOIN Capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
  --                                                 AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                            AND ps.is_deleted = 0
	  INNER JOIN Capspay.ps_payment chk on ps.pay_sheet_id = chk.pay_sheet_id
		and chk.is_deleted = 0
	  INNER JOIN Capspay.aa_bank b ON
		b.bank_id = COALESCE(chk.bank_id, ig.bank_id, ig.bank_dd_id)
		AND b.is_deleted = 0
      WHERE     batch.is_deleted = 0
      GROUP      BY
		ig.invoice_group_id,
        --batch.invoice_id,
        --batch.batch_id,
		b.[Gl_Acct]
      ;



/*


	  CREATE TABLE #tmpKeys (invoice_group_id BIGINT, invoice_id BIGINT, bank_id BIGINT, bank_dd_id BIGINT);
	  INSERT INTO #tmpKeys SELECT ig.invoice_group_id, inv.invoice_id, ig.bank_id, bank_dd_id FROM capspay.pr_invoice_group ig join capspay.pr_invoice inv on ig.invoice_group_id = inv.invoice_group_id where invoice_num = 1000617997;

	  SELECT SUM(chk.amount) net_amount
	  FROM  #tmpKeys 
	 -- INNER JOIN Capspay.Pa_Batch batch
		--ON #tmpKeys.invoice_id = batch.invoice_id
		--AND batch.is_deleted = 0
  --    INNER JOIN Capspay.Tc_Timecard_Header tch ON Batch.batch_id = tch.batch_id
  --                                                 AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpKeys.invoice_group_id = ps.invoice_group_id
                                            AND ps.is_deleted = 0
	  INNER JOIN Capspay.ps_payment chk on ps.pay_sheet_id = chk.pay_sheet_id
		and chk.is_deleted = 0
	  INNER JOIN Capspay.aa_bank b ON
		b.bank_id = COALESCE(chk.bank_id, #tmpKeys.bank_id, #tmpKeys.bank_dd_id)
		AND b.is_deleted = 0
      GROUP      BY
	    #tmpKeys.invoice_id,
        #tmpKeys.invoice_group_id,
		b.[Gl_Acct]


	SELECT SUM(chk.amount) net_pay
	FROM capspay.pr_invoice_group ig
	JOIN capspay.ps_pay_sheet ps on ig.invoice_group_id = ps.invoice_group_id
	AND ig.is_deleted = 0
	AND ps.is_deleted = 0
	JOIN capspay.ps_payment chk on ps.pay_sheet_id = chk.pay_sheet_id
		AND chk.is_deleted = 0
	  INNER JOIN Capspay.aa_bank b ON
		b.bank_id = COALESCE(chk.bank_id, ig.bank_id, ig.bank_dd_id)
		AND b.is_deleted = 0
	WHERE ig.invoice_group_id = 273704




*/



/* end net pay payroll checks */


	  /*
       UPDATE #tmptx
       SET    fr_fringe_line_id = 999999999
       WHERE  fr_fringe_line_id IS NULL;
	  
      UPDATE #tmptx
      SET    #tmptx.rev_gl_acct = 'NO COLUMN',
             #tmptx.lia_gl_acct = Fr_Fringe_Type.lia_gl_acct,
             #tmptx.fringe_type_id = Fr_Fringe_Type.fr_fringe_type_id
      FROM   #tmptx
             JOIN Fr_Fringe_Line ON #tmptx.fr_fringe_line_id = Fr_Fringe_Line.fr_fringe_line_id
             JOIN Fr_Fringe_Type ON Fr_Fringe_Line.fr_fringe_type_id = Fr_Fringe_Type.fr_fringe_type_id
      WHERE  #tmptx.fr_fringe_line_id NOT IN (0, 999999999);
	  */
      UPDATE #tmptx
      SET    #tmptx.invoice_group_id = Pr_Invoice.invoice_group_id
      FROM   #tmptx
             JOIN Pr_Invoice ON #tmptx.invoice_id = Pr_Invoice.invoice_id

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
/*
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
*/

	/* ******************************* end invoice detail ****************************************************** */

select #rp_invoice_to_am.*, #tmptxout.*
FROM #rp_invoice_to_am
JOIN #tmptxout ON #rp_invoice_to_am.idinvoice = #tmptxout.invoice_id

/*
	SELECT idClient, am_customer_num,	Client_Name,	client_type,	Proj_Name,	
		job_number,	idProject,	cpcustno,	ccompany2,	ccurrcode,	
		CC_ProdCo,	CC_Project,	Addr_Line_1,	Addr_Line_2,	Addr_City,
		Addr_State,	Addr_Zip,	Addr_Country,	phone,	fax,	
		email,	remit_Process_Center_Name,	billTo_Addr_Line_1,	billTo_Addr_Line_2,	billTo_Addr_City,
		billTo_Addr_State,	billTo_Addr_Zip,	billTo_Addr_Country,	billTo_contact,	credit_terms,
		PR_num,	PR_name,	MJ_num,	MJ_name,	MS_num,
		MS_name,	ideor,	accountmate_db,	pay_date,	invoice_num,	
		min_work_date,	max_work_date,	idproduct_line,	acct_mask,	due_date,
		idInvoice_group,	idInvoice,	item_type,	item_description,	item_amount,
		GL_Account
	FROM #rp_invoice_to_am;
	*/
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
GRANT EXECUTE ON  [capspay].[rp_invoice_to_oracle] TO [db_executor]
GO
