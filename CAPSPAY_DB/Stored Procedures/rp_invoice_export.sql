SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_invoice_export] @P_Office_Id VARCHAR(MAX),
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Invoice_Group_From VARCHAR(50),
    @P_Invoice_Group_To VARCHAR(50),
    @P_Invoice_From VARCHAR(50),
    @P_Invoice_To VARCHAR(50),
    @P_Batch_From BIGINT,
    @P_Batch_To BIGINT,
    @P_Invoice_Date_From DATETIME,
    @P_Invoice_Date_To DATETIME,
    @P_Work_Date_From DATETIME,
    @P_Work_Date_To DATETIME,
    @P_Invoice_State SMALLINT,    --  0 = sent to A/C; 1 = finalized only (default), but not sent to A/C; 2 = unfinalized; 3 = Any State 
    @P_Order_By VARCHAR(50),
    @P_Rpt_Fmt VARCHAR(50),
    @P_User_Id BIGINT,
    @P_Eor BIGINT 
AS

BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


-- --------------------------------------------------------------------------------
-- Target DB:   CAPS_PAY_PAYROLL
--
-- Description: Basic Invoice export
--
-- Params:      see above
--
-- Test:       
/*
rp_invoice_export
   NULL, -- pOffice VARCHAR(50),
   NULL, -- pClient_from VARCHAR(50),
   NULL, -- pClient_to VARCHAR(50),
   NULL, -- pProject_from VARCHAR(50),
   NULL, -- pProject_to VARCHAR(50),
   NULL, -- pInvoiceGroup_from VARCHAR(50),
   NULL, -- pInvoiceGroup_to VARCHAR(50),
   1000475511, -- pInvoice_from VARCHAR(50),
   1000475511, -- pInvoice_to VARCHAR(50),
   NULL, -- pBatch_from BIGINT,
   NULL, -- pBatch_to BIGINT,
   NULL, -- pInvoiceDate_from DATETIME,
   NULL, -- pInvoiceDate_to DATETIME,
   NULL, -- pWorkDate_from DATETIME,
   NULL, -- pWorkDate_to DATETIME,
   NULL, -- pInvoiceState SMALLINT,
   NULL, -- pOrderBy VARCHAR(50),
   NULL, -- pRptFmt VARCHAR(50),
   6737, -- pUserId BIGINT,
   1 -- peor BIGINT 
*/

-- --------------------------------------------------------------------------------
   DECLARE @IdBenefit_Group VARCHAR(50)
   DECLARE @Benefit_Group VARCHAR(50)
   DECLARE @Field_Delimiter VARCHAR(50)
   IF ISNULL(@P_Eor,0) = 0 -- test/dev  
   BEGIN
      SET @P_Office_Id = NULL
      SET @P_Client_Id = NULL
      SET @P_Project_Id = NULL
      SET @P_Invoice_Group_From = NULL
      SET @P_Invoice_Group_To = NULL
      SET @P_Invoice_From = NULL
      SET @P_Invoice_To = NULL
      SET @P_Batch_From = NULL
      SET @P_Batch_To = NULL
      SET @P_Invoice_Date_From = NULL
      SET @P_Invoice_Date_To = NULL
      SET @P_Work_Date_From = NULL
      SET @P_Work_Date_To = NULL
      SET @P_Invoice_State = NULL    --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
      SET @P_Order_By = NULL
      SET @P_Rpt_Fmt = 'CSV'
      SET @P_Eor = 1
      SET @P_User_Id =(SELECT Security_User_Id FROM CapsPay.Sys_Security_User WHERE user_id = 'manusd' AND Is_Deleted = 0)
   END

	----------------------------------------------------------------------------------------------------
	-- Temp tables
		IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL DROP TABLE #tmpKeys;
		IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL DROP TABLE #tmpTx;
		IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL DROP TABLE #tmpExport;
		IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL DROP TABLE #tmp_client_id
		IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL DROP TABLE #tmp_office_id
		IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL DROP TABLE #tmp_project_id
	----------------------------------------------------------------------------------------------------



	  -- --------------------------------------
	  -- Find Clients and projects
	  -- --------------------------------------
	  DECLARE @Sql NVARCHAR(MAX)

	  CREATE TABLE #tmp_office_id
	    (
	       office_id INT
	    )
	  IF @P_Office_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_office_id Select '
	           + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

	  CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )
	  IF @P_Project_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

	  CREATE TABLE #tmp_client_id
	    (
	       client_id INT
	    )
	  IF @P_Client_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_client_id Select '
	           + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

--  --------------------------
--  temp tables and variables
--  --------------------------
   SET @IdBenefit_Group = CAST(0 AS VARCHAR(10))
   SET @Benefit_Group = 'MPIPHP'
   SET @IdBenefit_Group = (SELECT Benefit_Group_Id FROM CapsPay.Cc_Benefit_Group WHERE benefit_group = 'MPIPHP') 
   IF UPPER(@P_Rpt_Fmt) = 'CSV'
      SET @Field_Delimiter = '|' 
ELSE
   SET @Field_Delimiter = '' 

   IF @P_Invoice_State IS NULL
      SET @P_Invoice_State = 0  --  default to 'sent to accounting'

   IF @P_Order_By IS NULL
      SET @P_Order_By = 'Invoice'

--  --------------------------
--  Grab the keys
--  --------------------------
SELECT * INTO #tmpKeys FROM(
--
--Gross
--   
	SELECT 
			batch.Batch_Id
      FROM CapsPay.Pr_Invoice_Group prgroup
      INNER JOIN CapsPay.Pr_Invoice inv			ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
												AND inv.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch			ON inv.Invoice_Id = batch.Invoice_Id
												AND batch.Is_Deleted = 0
--  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN CapsPay.Pr_Invoice inv2		ON prgroup.Invoice_Group_Id = inv2.Invoice_Group_Id
												AND inv2.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch2		ON inv2.Invoice_Id = batch2.Invoice_Id
												AND batch2.Is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_sheet sheet		ON sheet.Invoice_Group_Id = prgroup.Invoice_Group_Id
												AND prgroup.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project proj		ON prgroup.Project_Id = proj.Project_Id
      INNER JOIN CapsPay.Cl_Client cli			ON proj.Client_Id = cli.Client_Id
      INNER JOIN CapsPay.Ax_Office office		ON batch.Office_Id = office.Office_Id
      INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON batch.Batch_Id = tcHed.Batch_Id
													AND tcHed.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Gross tcGross	ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
													AND tcGross.IS_Deleted = 0
      WHERE prgroup.Eor_Id = @P_Eor
      AND (@P_Invoice_Group_From IS NULL OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_To))
      AND (@P_Invoice_From IS NULL OR (inv.invoice_num >= @P_Invoice_From AND inv.invoice_num <= @P_Invoice_To))
      AND (@P_Batch_From IS NULL OR (batch.Batch_Id >= @P_Batch_From AND batch.Batch_Id <= @P_Batch_To))
      AND (@P_Office_Id IS NULL OR (office.Office_Id IN (SELECT * FROM   #tmp_office_id)) )
      AND (@P_Client_Id IS NULL OR (prgroup.Client_Id IN (SELECT * FROM   #tmp_client_id)) )
      AND (@P_Project_Id IS NULL OR (proj.Project_Id IN (SELECT * FROM   #tmp_project_id)) )
      AND (CAST(@P_Invoice_Date_From AS VARCHAR(30)) IS NULL OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30)) AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
      AND (CAST(@P_Work_Date_From AS VARCHAR(30)) IS NULL OR (tcGross.work_start_date >= CAST(@P_Work_Date_From AS VARCHAR(30)) AND tcGross.work_start_date <= CAST(@P_Work_Date_To AS VARCHAR(30))))
      AND (
            (@P_Invoice_State = 0 AND prgroup.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND (prgroup.is_finalized = 1 AND prgroup.is_sent_to_accounting = 0))   -- finalized, not sent
      OR
            (@P_Invoice_State = 2 AND prgroup.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)   -- don't care
        )
      AND prgroup.Is_Deleted = 0
      GROUP BY batch.Batch_Id
--
--Expense
--
UNION ALL
	SELECT 
			batch.Batch_Id
      FROM CapsPay.Pr_Invoice_Group prgroup
      INNER JOIN CapsPay.Pr_Invoice inv			ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
												AND inv.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch			ON inv.Invoice_Id = batch.Invoice_Id
												AND batch.Is_Deleted = 0
--  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN CapsPay.Pr_Invoice inv2		ON prgroup.Invoice_Group_Id = inv2.Invoice_Group_Id
												AND inv2.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch2		ON inv2.Invoice_Id = batch2.Invoice_Id
												AND batch2.Is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_sheet sheet		ON sheet.Invoice_Group_Id = prgroup.Invoice_Group_Id
												AND prgroup.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project proj		ON prgroup.Project_Id = proj.Project_Id
      INNER JOIN CapsPay.Cl_Client cli			ON proj.Client_Id = cli.Client_Id
      INNER JOIN CapsPay.Ax_Office office		ON batch.Office_Id = office.Office_Id
      INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON batch.Batch_Id = tcHed.Batch_Id
													AND tcHed.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Expense expense	ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
													AND expense.IS_Deleted = 0
      WHERE prgroup.Eor_Id = @P_Eor
      AND (@P_Invoice_Group_From IS NULL OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_To))
      AND (@P_Invoice_From IS NULL OR (inv.invoice_num >= @P_Invoice_From AND inv.invoice_num <= @P_Invoice_To))
      AND (@P_Batch_From IS NULL OR (batch.Batch_Id >= @P_Batch_From AND batch.Batch_Id <= @P_Batch_To))
      AND (@P_Office_Id IS NULL OR (office.Office_Id IN (SELECT * FROM   #tmp_office_id)) )
      AND (@P_Client_Id IS NULL OR (prgroup.Client_Id IN (SELECT * FROM   #tmp_client_id)) )
      AND (@P_Project_Id IS NULL OR (proj.Project_Id IN (SELECT * FROM   #tmp_project_id)) )
      AND (CAST(@P_Invoice_Date_From AS VARCHAR(30)) IS NULL OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30)) AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
      AND (CAST(@P_Work_Date_From AS VARCHAR(30)) IS NULL OR (expense.expense_date >= CAST(@P_Work_Date_From AS VARCHAR(30)) AND expense.expense_date <= CAST(@P_Work_Date_To AS VARCHAR(30))))
      AND (
            (@P_Invoice_State = 0 AND prgroup.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND (prgroup.is_finalized = 1 AND prgroup.is_sent_to_accounting = 0))   -- finalized, not sent
      OR
            (@P_Invoice_State = 2 AND prgroup.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)  
        )
      AND prgroup.Is_Deleted = 0
      GROUP BY batch.Batch_Id
--
--Expense
--
UNION ALL
	SELECT 
			batch.Batch_Id
      FROM CapsPay.Pr_Invoice_Group prgroup
      INNER JOIN CapsPay.Pr_Invoice inv			ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
												AND inv.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch			ON inv.Invoice_Id = batch.Invoice_Id
												AND batch.Is_Deleted = 0
--  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN CapsPay.Pr_Invoice inv2		ON prgroup.Invoice_Group_Id = inv2.Invoice_Group_Id
												AND inv2.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch2		ON inv2.Invoice_Id = batch2.Invoice_Id
												AND batch2.Is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_sheet sheet		ON sheet.Invoice_Group_Id = prgroup.Invoice_Group_Id
												AND prgroup.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project proj		ON prgroup.Project_Id = proj.Project_Id
      INNER JOIN CapsPay.Cl_Client cli			ON proj.Client_Id = cli.Client_Id
      INNER JOIN CapsPay.Ax_Office office		ON batch.Office_Id = office.Office_Id
      INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON batch.Batch_Id = tcHed.Batch_Id
													AND tcHed.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Other_Pay other	ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
													AND other.IS_Deleted = 0
      WHERE prgroup.Eor_Id = @P_Eor
      AND (@P_Invoice_Group_From IS NULL OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_To))
      AND (@P_Invoice_From IS NULL OR (inv.invoice_num >= @P_Invoice_From AND inv.invoice_num <= @P_Invoice_To))
      AND (@P_Batch_From IS NULL OR (batch.Batch_Id >= @P_Batch_From AND batch.Batch_Id <= @P_Batch_To))
      AND (@P_Office_Id IS NULL OR (office.Office_Id IN (SELECT * FROM   #tmp_office_id)) )
      AND (@P_Client_Id IS NULL OR (prgroup.Client_Id IN (SELECT * FROM   #tmp_client_id)) )
      AND (@P_Project_Id IS NULL OR (proj.Project_Id IN (SELECT * FROM   #tmp_project_id)) )
      AND (CAST(@P_Invoice_Date_From AS VARCHAR(30)) IS NULL OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30)) AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
      AND (CAST(@P_Work_Date_From AS VARCHAR(30)) IS NULL OR (other.Other_Pay_Date >= CAST(@P_Work_Date_From AS VARCHAR(30)) AND other.Other_Pay_Date <= CAST(@P_Work_Date_To AS VARCHAR(30))))
      AND (
            (@P_Invoice_State = 0 AND prgroup.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND (prgroup.is_finalized = 1 AND prgroup.is_sent_to_accounting = 0))   -- finalized, not sent
      OR
            (@P_Invoice_State = 2 AND prgroup.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)  
        )
      AND prgroup.Is_Deleted = 0
      GROUP BY batch.Batch_Id

      UNION   --  ignore Invoice State if Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
      SELECT batch.Batch_Id
      FROM CapsPay.Pr_Invoice_Group prgroup
      INNER JOIN CapsPay.Pr_Invoice inv		ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
											AND inv.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch		ON inv.Invoice_Id = batch.Invoice_Id
											AND batch.Is_Deleted = 0
--  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN CapsPay.Pr_Invoice inv2	ON  prgroup.Invoice_Group_Id = inv2.Invoice_Group_Id
											AND inv2.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch2	ON inv2.Invoice_Id = batch2.Invoice_Id
											AND batch2.Is_Deleted = 0
      WHERE prgroup.Eor_Id = @P_Eor
      AND (
        (prgroup.Invoice_Group_Id >= @P_Invoice_Group_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_To)
      OR (inv.invoice_num >= @P_Invoice_From AND inv.invoice_num <= @P_Invoice_To)
      OR (batch.Batch_Id >= @P_Batch_From AND batch.Batch_Id <= @P_Batch_To))
      AND prgroup.Is_Deleted = 0
      GROUP BY batch.Batch_Id
UNION   --  no gross pay (e.g., fee only invoice)
      SELECT batch.Batch_Id
      FROM CapsPay.Pr_Invoice_Group prgroup				
	  INNER JOIN CapsPay.Pr_Invoice inv		ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
											AND inv.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch		ON inv.Invoice_Id = batch.Invoice_Id
											AND batch.Is_Deleted = 0
--  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN CapsPay.Pr_Invoice inv2	ON  prgroup.Invoice_Group_Id = inv2.Invoice_Group_Id
											AND inv2.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch2	ON inv2.Invoice_Id = batch2.Invoice_Id
											AND batch2.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project proj	ON prgroup.Project_Id = proj.Project_Id
      INNER JOIN CapsPay.Cl_Client cli		ON proj.Client_Id = cli.Client_Id
      INNER JOIN CapsPay.Ax_Office office	ON batch.Office_Id = office.Office_Id
      WHERE prgroup.Eor_Id = @P_Eor
      AND (@P_Invoice_Group_From IS NULL OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_To))
      AND (@P_Invoice_From IS NULL OR (inv.invoice_num >= @P_Invoice_From AND inv.invoice_num <= @P_Invoice_To))
      AND (@P_Batch_From IS NULL OR (batch.Batch_Id >= @P_Batch_From AND batch.Batch_Id <= @P_Batch_To))
      AND (@P_Office_Id IS NULL OR (office.Office_Id IN (SELECT * FROM   #tmp_office_id)) )
      AND (@P_Client_Id IS NULL OR (prgroup.Client_Id IN (SELECT * FROM   #tmp_client_id)) )
      AND (@P_Project_Id IS NULL OR (proj.Project_Id IN (SELECT * FROM   #tmp_project_id)) )
      AND (CAST(@P_Invoice_Date_From AS VARCHAR(30))IS NULL OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30)) AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
      AND (
            (@P_Invoice_State = 0 AND prgroup.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND (prgroup.is_finalized = 1 AND prgroup.is_sent_to_accounting = 0))   -- finalized, not sent
      OR
            (@P_Invoice_State = 2 AND prgroup.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)   -- don't care
        )
      AND prgroup.Is_Deleted = 0
      GROUP BY batch.Batch_Id
      
) AS TabAl
-- -------------------------------------
--  Union Fringes
-- -------------------------------------
   SELECT batch.Batch_Id,
    CONCAT(ISNULL(unLocal.description,''), ' - ',ISNULL(frType.fringe_sub_type,'')) AS item_description,
    MAX(unLocal.union_id) AS union_id,
    unLocal.description AS union_name,
    ctype.contract_type,
    cont.contract_name,
    MAX(unContBenefit.production_code) AS Signatory,
     (
	select sum(pay_amount)
	from
	(
	select g_gross as pay_amount
	FROM CapsPay.Tc_Timecard_Gross tcgross
	JOIN CapsPay.Pr_Pay_Type payType	on tcGross.Pay_Type_Id = payType.Pay_Type_Id
	where tcgross.Timecard_header_id = max(tcHed.Timecard_Header_Id) and payType.Is_Fringeable =1 and tcgross.Is_Deleted = 0
	UNION ALL
	select	Other_Pay_Total_Gross as pay_amount
	FROM CapsPay.Tc_Other_Pay other
	JOIN CapsPay.Pr_Pay_Type payType	on other.Pay_Type_Id = payType.Pay_Type_Id
	where other.Timecard_header_id = max(tcHed.Timecard_Header_Id) and payType.Is_Fringeable =1 and other.Is_Deleted = 0)zz) AS pen_gross,
    SUM(ISNULL(billing.fringe_quantity,0)) AS billed_on,
    (billing.fringe_rate*100) AS actual_rate,
    billing.calc_by AS rate_type,
    SUM(ISNULL(billing.fringe_amount,0)) AS amount
   INTO #tmpTx 
   FROM 
			#tmpKeys
   INNER JOIN CapsPay.Pa_Batch batch					ON #tmpKeys.Batch_Id = batch.Batch_Id
														AND batch.Is_Deleted = 0
   INNER JOIN CapsPay.Tc_Timecard_Header tcHed			ON Batch.Batch_id = tcHed.Batch_Id
														AND tcHed.Is_Deleted = 0
   INNER JOIN CapsPay.Tc_Fringe billing					ON tcHed.Timecard_Header_Id = billing.Timecard_Header_Id
														AND billing.Is_Deleted = 0
   INNER JOIN CapsPay.Fr_Fringe_Line frLine				ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
														AND frLine.Is_Bill_To_Client = 1
   INNER JOIN CapsPay.Fr_Fringe_Type frType				ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
   INNER JOIN CapsPay.Tc_Timecard_day tcDay				ON billing.Timecard_Day_Id = tcDay.Timecard_Day_Id
														AND tcDay.Is_Deleted = 0
   INNER JOIN CapsPay.Hg_Schedule_Occupation hgScheduleOcc						ON COALESCE(billing.Schedule_Occupation_Id,tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
   INNER JOIN CapsPay.Hg_Schedule hgSchedule			ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
   INNER JOIN CapsPay.Hg_Union_Contract unCont			ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
   INNER JOIN CapsPay.Ax_Union_Local unLocal			ON unCont.Union_Local_Id = unLocal.Union_Local_Id
   INNER JOIN CapsPay.Hg_Contract cont					ON unCont.Contract_Id = cont.Contract_Id
   LEFT JOIN CapsPay.Hg_Union_Contract_Benefit_Group unContBenefit				ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
																				AND unContBenefit.Is_Deleted = 0
   LEFT JOIN CapsPay.Cc_Benefit_Group BenefitGroup								ON unContBenefit.Benefit_Group_Id = BenefitGroup.Benefit_Group_Id
																				AND BenefitGroup.Is_Deleted = 0
   LEFT JOIN CapsPay.Su_Lookup lu						ON lu.lookup_name = 'RATE_TYPE'	
														AND lu.value = billing.calc_by
   LEFT JOIN CapsPay.Hg_Contract_Type ctype				on cont.Contract_Type_Id = ctype.Contract_Type_Id
   WHERE frType.is_holiday = 0
   AND frType.is_vacation = 0
   AND batch.Is_Deleted = 0
   GROUP BY batch.Batch_Id,unLocal.description,ctype.contract_type,cont.contract_name,
  CONCAT(ISNULL(unLocal.description,''),' - ',ISNULL(frType.fringe_sub_type,'')),(billing.fringe_rate*100),
   billing.calc_by


--  --------------------------
--  final resultset
--  --------------------------
CREATE TABLE  #tmpExport  
   (
      record_order  INT   NOT NULL,
      ouput_sort  VARCHAR(100),
      output_record  VARCHAR(1000) DEFAULT ''  NOT NULL 
   )
    
   INSERT #tmpExport
   SELECT 0,
    'aaaaa',
   CONCAT('Inv #', @Field_Delimiter,
    'Inv Date' ,@Field_Delimiter,
    'Client',@Field_Delimiter,
    'Batch #',@Field_Delimiter,
    'Inv Grp #',@Field_Delimiter,
    'Job Name',@Field_Delimiter,
    'Union #',@Field_Delimiter,
    'Union Name',@Field_Delimiter,
    'Amount',@Field_Delimiter) AS output_record
    

   INSERT #tmpExport
   SELECT 1,
   CONCAT(
    CASE  WHEN  @P_Order_By  =  'Invoice'  THEN  MAX(inv.invoice_num)
         WHEN  @P_Order_By  =  'Invoice Date'  THEN  CAST(MAX(prgroup.pay_date) AS VARCHAR(30))
         WHEN  @P_Order_By  =  'Client'  THEN  MAX(cli.client_name)
         WHEN  @P_Order_By  =  'Union'  THEN  union_id
     END,
    CONCAT(MAX(inv.invoice_num),batch.Batch_Id),
    union_id) AS ouput_sort,
    CONCAT(MAX(inv.invoice_num), @Field_Delimiter,CAST(MAX(prgroup.pay_date) AS VARCHAR(30)), @Field_Delimiter,
    MAX(cli.client_name), @Field_Delimiter,
    MAX(batch.Batch_Id), @Field_Delimiter,
    MAX(prgroup.Invoice_Group_Id), @Field_Delimiter,
    MAX(proj.proj_name), @Field_Delimiter,
    union_id , @Field_Delimiter,
    union_name, @Field_Delimiter,
    SUM(amount)) AS output_record
   FROM #tmpKeys
   INNER JOIN CapsPay.Pa_Batch batch
   ON #tmpKeys.Batch_Id = batch.Batch_Id
   AND batch.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Invoice inv
   ON batch.Invoice_Id = inv.Invoice_Id
   AND inv.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Invoice_Group prgroup
   ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
   AND prgroup.Is_Deleted = 0
   INNER JOIN CapsPay.Cl_Project proj
   ON batch.Project_Id = proj.Project_Id
   INNER JOIN CapsPay.Cl_Client cli
   ON proj.Client_Id = cli.Client_Id
   INNER JOIN #tmpTx
   ON #tmpKeys.Batch_Id = #tmpTx.Batch_Id
   GROUP BY batch.Batch_Id,union_id,union_name
   ORDER BY
   CASE WHEN @P_Order_By = 'Invoice' THEN MAX(inv.invoice_num)
   WHEN @P_Order_By = 'Invoice Date' THEN CAST(MAX(prgroup.pay_date) AS VARCHAR(30))
   WHEN @P_Order_By = 'Client' THEN MAX(cli.client_name)
   WHEN @P_Order_By = 'Union' THEN union_id
   END,MAX(inv.invoice_num),batch.Batch_Id,union_id
    
--  replace any commas with space, then replace any '|' with comma (for CSV)
   SELECT   REPLACE((REPLACE(output_record,',',' ')),'|',',') AS output_record
   FROM #tmpExport
   ORDER BY record_order,ouput_sort 
	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables
		IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL DROP TABLE #tmpKeys;
		IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL DROP TABLE #tmpTx;
		IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL DROP TABLE #tmpExport;
		IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL DROP TABLE #tmp_client_id
		IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL DROP TABLE #tmp_office_id
		IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL DROP TABLE #tmp_project_id
	----------------------------------------------------------------------------------------------------
   
END




















