SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_wci_subject_vs_gross_wages] @P_Office              TINYINT,
                                        @P_Client_Id           VARCHAR(Max),
                                        @P_Project_Id          VARCHAR(Max),
                                        @P_Invoice_Group_From  BIGINT,
                                        @P_Invoice_Group_To    BIGINT,
                                        @P_Invoice_Num_From    BIGINT,
                                        @P_Invoice_Num_To      BIGINT,
                                        @P_Batch_Id_From       BIGINT,
                                        @P_Batch_Id_To         BIGINT,
                                        @P_Invoice_Date_From   DATE,
                                        @P_Invoice_Date_To     DATE,
                                        @P_Work_Date_From      DATE,
                                        @P_Work_Date_To        DATE,
                                        @P_Invoice_State       TINYINT,--  0 = sent to A/C; 1 = finalized only (default), but not sent to A/C; 2 = unfinalized; 3 = Any State 
                                        @P_Show_Batch_Comments SMALLINT,-- show batch comments (0 = default)
                                        @P_Order_By            VARCHAR(50),
										@P_Rpt_Fmt			   VARCHAR(50),
                                        @P_Eor                 TINYINT,
                                        @P_User_Id             INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Includecomments SMALLINT
      DECLARE @Sql NVARCHAR(Max);
	  DECLARE @P_Text VARCHAR(Max);
	  DECLARE @P_Name VARCHAR(MAX);
	  DECLARE @P_Field_Delimiter VARCHAR(8000);

  	DECLARE
	@Field_Delimiter               VARCHAR(256),
	@Str_Field_Delimiter_Fbeginend VARCHAR(256),
	@Str_Field_Delimiter_Fterm     VARCHAR(256),
	@Str_Field_Delimiter_Rterm     VARCHAR(256);


   IF UPPER(@P_Rpt_Fmt) IN ('ABC', 'CSV', 'TXT')
	   BEGIN
		  SET @P_Field_Delimiter = ',';
		  SET @Str_Field_Delimiter_Fbeginend = '"';
		  SET @Str_Field_Delimiter_Fterm = '",';
		  SET @Str_Field_Delimiter_Rterm = '"';
	   END
   ELSE
	   BEGIN
		  SET @P_Field_Delimiter = CHAR(9)
		  SET @Field_Delimiter = 'CHAR(9)';
		  SET @Str_Field_Delimiter_Fbeginend = '';
		  SET @Str_Field_Delimiter_Fterm = '';
		  SET @Str_Field_Delimiter_Rterm = '';
	   END



	  /*





			SELECT ig.eor_id, ig.invoice_group_id, inv.invoice_num, ba.batch_id, ig.invoice_amount
			FROM capspay.pr_invoice_group ig
			join capspay.pr_invoice inv
			on ig.invoice_group_id = inv.invoice_group_id
				and ig.is_deleted = 0
				and inv.is_deleted =0
			join capspay.pa_batch ba
				on inv.invoice_id = ba.invoice_id
				and ba.is_deleted = 0
			where ig.pay_date between '2018-03-01' and '2018-03-31'
			and ig.is_sent_to_accounting = 1
			







			DECLARE @RC int
			DECLARE @P_Office tinyint
			DECLARE @P_Client_Id varchar(max)
			DECLARE @P_Project_Id varchar(max)
			DECLARE @P_Invoice_Group_From bigint
			DECLARE @P_Invoice_Group_To bigint
			DECLARE @P_Invoice_Num_From bigint
			DECLARE @P_Invoice_Num_To bigint
			DECLARE @P_Batch_Id_From bigint = 646461
			DECLARE @P_Batch_Id_To bigint = 646461
			DECLARE @P_Invoice_Date_From date
			DECLARE @P_Invoice_Date_To date
			DECLARE @P_Work_Date_From date
			DECLARE @P_Work_Date_To date
			DECLARE @P_Invoice_State tinyint
			DECLARE @P_Show_Batch_Comments smallint
			DECLARE @P_Order_By varchar(50)
			DECLARE @P_Rpt_Fmt VARCHAR(50) = 'TSV'
			DECLARE @P_Eor tinyint = 1
			DECLARE @P_User_Id int = 707

			EXECUTE @RC = [CapsPay].[rp_wci_subject_vs_gross_wages] 
			   @P_Office
			  ,@P_Client_Id
			  ,@P_Project_Id
			  ,@P_Invoice_Group_From
			  ,@P_Invoice_Group_To
			  ,@P_Invoice_Num_From
			  ,@P_Invoice_Num_To
			  ,@P_Batch_Id_From
			  ,@P_Batch_Id_To
			  ,@P_Invoice_Date_From
			  ,@P_Invoice_Date_To
			  ,@P_Work_Date_From
			  ,@P_Work_Date_To
			  ,@P_Invoice_State
			  ,@P_Show_Batch_Comments
			  ,@P_Order_By
			  ,@P_Rpt_Fmt
			  ,@P_Eor
			  ,@P_User_Id

	  */

      IF isnull(@P_Eor, 0) = 0 -- test/dev  
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_From = NULL
            SET @P_Invoice_Group_To = NULL
            SET @P_Invoice_Num_From = NULL
            SET @P_Invoice_Num_To = NULL
            SET @P_Batch_Id_From = '56415'
            SET @P_Batch_Id_To = '56415'
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Invoice_State = NULL --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
            SET @P_Order_By = NULL
            SET @P_Eor = 1
            SET @P_User_Id =(SELECT security_user_id
                             FROM   Sys_Security_User
                             WHERE  user_id = 'manusd'
                                    AND is_deleted = 0)
        END

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  default to 'Sent to A/C'

      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

      SET @Swgv_Includecomments = isnull(@P_Show_Batch_Comments, 0)

      ----------------------------------------------------------------------------------------------------
      -- temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmppengross;

      IF OBJECT_ID('tempdb..#sub1') IS NOT NULL
        DROP TABLE #sub1;

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;

      ----------------------------------------------------------------------------------------------------
   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(MAX),
      PRIMARY KEY(rec_id)
   )

		CREATE TABLE #tResultsFinal
		([Payroll Company]	VARCHAR(50),
		[Employee SSN]	VARCHAR(10),
		[Corp ID]	VARCHAR(10),
		[Employee Name] VARCHAR(100),
		[WC Classification] VARCHAR(50),
		[WC Code] VARCHAR(10),
		[Hire State] CHAR(2),
		[Resident State] CHAR(2),
		[Resident Country] VARCHAR(20),
		[Work State] CHAR(2),
		[Work Country] VARCHAR(20),
		[ProdCo #] BIGINT,
		[Production Company Name] VARCHAR(100),
		[Project #] BIGINT,
		[Project Name] VARCHAR(100),
		[WCI Pay Codes] VARCHAR(20),
		[Supplemental WCI Pay Codes] VARCHAR(20),
		[Medicare (941) Subject Wages] DECIMAL (18, 2),
		[Cafeteria Plans] DECIMAL (18, 2),
		[Corporation Earnings]	DECIMAL (18, 2),
		[N-Corp Earnings] DECIMAL(18, 2),
		[Foreign Earnings]	DECIMAL (18, 2),
		[ITIDN Earnings] DECIMAL(18, 2),
		[Pending SSN Earnings] DECIMAL(18, 2),
		[Tax Waiver] DECIMAL(18, 2),
		[Total Gross Wages] DECIMAL(18, 2),
		[Variance 941 to Gross] DECIMAL(18, 2),
		[Self Insured Reduction] DECIMAL(18, 2),
		[Overtime WCI Reduction] DECIMAL(18, 2),
		[Over Limit WCI Reduction] DECIMAL(18, 2),
		[Non-subject WCI Reduction] DECIMAL(18, 2),
		[Subject Reimbursements] DECIMAL(18, 2),
		[Total WCI Subject Wages] DECIMAL(18, 2),
		[Variance WCI Subject to Gross] DECIMAL(18, 2),
		[Monopolistic WCI Subject Wages] DECIMAL(18, 2),
		[Non-monopolistic WCI Subject Wages] DECIMAL(18, 2),
		[Foreign WCI Subject Wages] DECIMAL(18, 2),
		[eor_employee_id] BIGINT,
		[invoice_group_id] BIGINT
		);

      CREATE TABLE #tmpkeys
        (
           invoice_group_id BIGINT,
           invoice_id       BIGINT,
           client_id        BIGINT
        )

      CREATE INDEX Ix_tmpkeys_invoice_id
        ON #tmpkeys(invoice_id)

      CREATE INDEX Ix_tmpkeys_client_id
        ON #tmpkeys(client_id)

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --  --------------------------
      --  Grab the keys
      --  --------------------------
      INSERT #tmpkeys
      SELECT invoice_group_id,
             invoice_id,
             MAX(client_id) AS Client_Id
      FROM   (SELECT     inv_grp.invoice_group_id AS Invoice_Group_Id,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              --  capture all invoices/batches when a single invoice number/batch is supplied            
              INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                    AND inv2.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                    AND batch2.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                       AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                     AND office.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                              AND tcgross.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_Num_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office IS NULL
                               OR (office.office_id = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcgross.work_start_date >= @P_Work_Date_From
                                   AND tcgross.work_start_date <= @P_Work_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND (inv_grp.is_sent_to_accounting = 0
                                        AND inv_grp.is_finalized = 1)) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
              UNION --  ignore Invoice State if a single Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
              SELECT     inv_grp.invoice_group_id AS Invoice_Id_group,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              --  capture all invoices/batches when a single invoice number/batch is supplied            
              INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                    AND inv2.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                    AND batch2.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND ((@P_Invoice_Group_From = @P_Invoice_Group_To
                               AND inv_grp.invoice_group_id = @P_Invoice_Group_From
                               AND @P_Invoice_Num_From IS NULL)
                               OR (@P_Invoice_Num_From = @P_Invoice_Num_To
                                   AND inv.invoice_num = @P_Invoice_Num_From)
                               OR (@P_Batch_Id_From = @P_Batch_Id_To
                                   AND batch.batch_id = @P_Batch_Id_From))
                         AND inv_grp.is_deleted = 0
              UNION --  no gross pay (e.g., fee only invoice)
              SELECT     inv_grp.invoice_group_id AS Invoice_Group_Id,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              --  capture all invoices/batches when a single invoice number/batch is supplied            
              INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                    AND inv2.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = inv2.invoice_id
                                                    AND batch2.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                     AND office.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_Num_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office IS NULL
                               OR (office.Office_Id = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND (inv_grp.is_sent_to_accounting = 0
                                        AND inv_grp.is_finalized = 1)) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0) k
      GROUP BY k.Invoice_Group_Id, k.Invoice_Id


      CREATE TABLE #tmptx
        (
           invoice_id          BIGINT,
           category_name      VARCHAR(60),
           category           SMALLINT,
           category_order     SMALLINT,
           fee_type           VARCHAR(10),
           item_description   VARCHAR(100),
           state              VARCHAR(20),
           union_id           VARCHAR(20),
           union_name         VARCHAR(50),
           contract_type      VARCHAR(50),
           contract_name      VARCHAR(50),
           sort_order         BIGINT,
           pen_gross          DECIMAL(18, 2),
           billed_on          DECIMAL(18, 2),
           actual_rate        DECIMAL(18, 4),
           rate_type          VARCHAR(50),
           is_single_pct_rate SMALLINT,
           amount             DECIMAL(18, 2),
           effective_rate     DECIMAL(18, 4),
		   wc_code            VARCHAR(10),
		   timecard_header_id BIGINT
        );

      CREATE INDEX Ix_tmptx_idinvoice
        ON #tmptx( invoice_id );

      --
      -- Salary Advance
      --
	  
      INSERT INTO #tmptx
	  (invoice_id, category_name, category, category_order, fee_type, item_description, state, union_id, union_name, 
	  contract_type, contract_name, sort_order, pen_gross, billed_on, actual_rate, rate_type,
	  is_single_pct_rate, amount, effective_rate, timecard_header_id)
      SELECT     batch.invoice_id,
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
                 NULL AS effective_rate,
				 tcHed.timecard_header_id
      FROM       #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
--      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
--                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction deduct ON tcHed.timecard_header_id = deduct.timecard_header_id
                                                                 AND deduct.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON deduct.deduction_type_id = dedType.deduction_type_id
                                                      AND dedType.is_deleted = 0
      WHERE     deduct.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        isnull((dedType.description), ''),
        deduct.deduction_type_id,
		tched.Timecard_Header_Id

      INSERT INTO #tmptx
	  (invoice_id, category_name, category, category_order, fee_type, item_description, state, union_id, union_name, 
	  contract_type, contract_name, sort_order, pen_gross, billed_on, actual_rate, rate_type,
	  is_single_pct_rate, amount, effective_rate, timecard_header_id)
      SELECT     batch.invoice_id,
                 'employee deductions' AS category_name,
                 1 AS category,
                 1 AS category_order,
                 w2_code AS fee_type,
                 isnull((dedType.description), '') AS item_description,
                 NULL AS state,
                 NULL AS union_id,
                 NULL AS union_name,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 deduct.deduction_type_id AS sort_order,
                 SUM(ISNULL(deduct.Amount_Calculated_On, 0)) AS pen_gross,
                 sum(isnull(deduct.Amount_Calculated_On, 0)) AS billed_on,
                 NULL AS actual_rate,
                 NULL AS rate_type,
                 0 AS is_single_pct_rate,
                 SUM(isnull(deduct.amount, 0)) AS amount,
                 NULL AS effective_rate,
				 tcHed.timecard_header_id
      FROM       #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
--      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
--                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduct ON tcHed.timecard_header_id = deduct.timecard_header_id
                                                                 AND deduct.is_deleted = 0
																 AND deduct.is_not_taken = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON deduct.deduction_type_id = dedType.deduction_type_id
                                                      AND dedType.is_deleted = 0
      WHERE     deduct.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        isnull((dedType.description), ''),
        deduct.deduction_type_id,
		tched.Timecard_Header_Id,
		dedType.W2_Code




      --
      -- 	Gross Non-Taxable
      --
      INSERT INTO #tmptx
                  (invoice_id,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount,
				   timecard_header_id)
      SELECT     batch.invoice_id,
                 'Miscellaneous & Advances' AS category_name,
                 1 AS category,
                 2 AS category_order,
                 payType.description AS item_description,
                 NULL AS state,
                 payType.sort_order AS sort_order,
                 SUM(isnull(tcGross.g_gross, 0)) AS amount,
				 tched.timecard_header_id
      FROM              #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                      AND tcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON tcGross.pay_type_id = payType.pay_type_id
      WHERE   (payType.is_misc = 1
                       OR payType.is_taxable = 0)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        payType.description,
        payType.sort_order,
		tched.Timecard_Header_Id


      --
      -- 	Expense Non-Taxable
      --
      INSERT INTO #tmptx
                  (invoice_id,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount,
				   timecard_header_id)
      SELECT     batch.invoice_id,
                 'Miscellaneous & Advances' AS category_name,
                 1 AS category,
                 2 AS category_order,
                 expense.expense_description AS item_description,
                 NULL AS state,
                 tcExpense.sort_order AS sort_order,
                 SUM(isnull(tcExpense.expense_amount, 0)) AS amount,
				 tched.timecard_header_id
      FROM              #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Expense tcExpense ON tcHed.timecard_header_id = tcExpense.timecard_header_id
                                                 AND tcExpense.is_deleted = 0
      INNER JOIN Capspay.As_Expense_Definition expense ON tcExpense.expense_definition_id = expense.expense_definition_id
      WHERE    (tcExpense.is_misc = 1
                       OR tcExpense.is_taxable = 0)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        expense.expense_description,
        tcExpense.sort_order,
		tched.timecard_header_id

      --
      -- 	Other Pay Non-Taxable
      --
      INSERT INTO #tmptx
                  (invoice_id,
                   category_name,
                   category,
                   category_order,
                   item_description,
                   state,
                   sort_order,
                   amount,
				   timecard_header_id)
      SELECT     batch.invoice_id,
                 'Miscellaneous & Advances' AS category_name,
                 1 AS category,
                 2 AS category_order,
                 other_pay.description AS item_description,
                 NULL AS state,
                 other.sort_order AS sort_order,
                 SUM(isnull(other.other_pay_total_gross, 0)) AS amount,
				 tched.timecard_header_id
      FROM       #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.As_Other_Pay_Definition other_pay ON other.other_pay_definition_id = other_pay.other_pay_definition_id
      WHERE (other.is_misc = 1
                       OR other.is_taxable = 0)
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        other_pay.description,
        other.sort_order,
		tched.timecard_header_id

      -- 
      --  Union Fringes
      -- 
      INSERT INTO #tmptx
                  (invoice_id,
                   category_name,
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
                   amount,
				   timecard_header_id)
      SELECT     batch.invoice_id,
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
                          FROM       Capspay.Tc_Timecard_Gross tcG
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tcG.pay_type_id = payType.pay_type_id
                          WHERE      tcG.timecard_header_id = MAX(tcHed.timecard_header_id)
                                     AND PayType.is_fringeable = 1
                                     AND tcG.is_deleted = 0
                          UNION ALL
                          SELECT SUM(expense_amount) AS pay_amount
                          FROM   Capspay.Tc_Expense
                          WHERE  timecard_header_id = MAX(tcHed.timecard_header_id)
                                 AND is_fringeable = 1
                                 AND is_deleted = 0
                          UNION ALL
                          SELECT SUM(other_pay_total_gross) AS pay_amount
                          FROM   Capspay.Tc_Other_Pay
                          WHERE  timecard_header_id = MAX(tcHed.timecard_header_id)
                                 AND is_fringeable = 1)zz) AS pen_gross,
                 SUM(isnull(fringe.fringe_quantity, 0)) AS billed_on,
                 (fringe.fringe_rate * 100) AS actual_rate,
                 fringe.calc_by AS rate_type,
                 SUM(isnull(fringe.fringe_amount, 0)) AS bill_amount,
				 tched.timecard_header_id
      FROM       #tmpkeys k
		INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe fringe ON tcHed.timecard_header_id = fringe.timecard_header_id
                                             AND fringe.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON fringe.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON fringe.timecard_day_id = tcDay.timecard_day_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hso ON COALESCE(fringe.schedule_occupation_id, tcDay.schedule_occupation_id) = hso.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hg ON hso.schedule_id = hg.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hg.union_contract_id = unCont.union_contract_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = fringe.calc_by
      WHERE frType.is_holiday = 0
                 AND frType.is_vacation = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        unLocal.union_id,
        unLocal.description,
        contType.contract_type,
        cont.contract_name,
        fringe.calc_by,
        concat(isnull(CONVERT(VARCHAR, unLocal.description), ''), ' - ', isnull((frType.fringe_sub_type), '')),
        (fringe.fringe_rate * 100),
		tched.timecard_header_id
      --
      -- Union Pensionable Gross
      --
      SELECT invoice_id,
             union_id AS union_id,
             description AS union_name,
             SUM(pay_amount) AS pen_gross,
			 timecard_header_id
      INTO   #tmppengross
      FROM   (SELECT     batch.invoice_id,
                         unLocal.union_id,
                         unLocal.description,
                         SUM(isnull(tcGross.g_gross, 0)) AS pay_amount,
						 tched.timecard_header_id
              FROM              #tmpkeys k
				INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Day tcDay ON tcGross.timecard_day_id = tcDay.timecard_day_id
                                                          AND tcDay.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type payType ON tcGross.pay_type_id = payType.pay_type_id
              INNER JOIN Capspay.Hg_Schedule_Occupation hso ON COALESCE(tcGross.schedule_occupation_id, tcDay.schedule_occupation_id) = hso.schedule_occupation_id
              INNER JOIN Capspay.Hg_Schedule hg ON hso.schedule_id = hg.schedule_id
              INNER JOIN Capspay.Hg_Union_Contract unCont ON hg.union_contract_id = unCont.union_contract_id
              INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
              WHERE    batch.is_deleted = 0
                         AND payType.is_fringeable = 1
              GROUP      BY
                batch.invoice_id,
                unLocal.union_id,
                unLocal.description,
				tched.timecard_header_id
              UNION ALL
              SELECT     batch.invoice_id,
                         '' AS Union_Id,
                         '' AS Description,
                         SUM(isnull(expense.expense_amount, 0)) AS pay_amount,
						 tched.timecard_header_id
              FROM  #tmpkeys k
				INNER JOIN Capspay.Pa_Batch batch
					ON k.invoice_id = batch.invoice_id
					AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              WHERE  batch.is_deleted = 0
                         AND expense.is_fringeable = 1
              GROUP      BY
                batch.invoice_id,
				tched.timecard_header_id
              UNION ALL
              SELECT     batch.invoice_id,
                         '' AS Union_Id,
                         '' AS Description,
                         SUM(isnull(other.other_pay_total_gross, 0)) AS pay_amount,
						 tched.timecard_header_id
              FROM         #tmpkeys k
				INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              WHERE   batch.is_deleted = 0
                         AND other.is_fringeable = 1
              GROUP      BY
                batch.invoice_id,
				tched.timecard_header_id
				)zz
      GROUP  BY
        invoice_id,
        union_id,
        description,
		timecard_header_id

      --
      -- Taxes - billed
      --
      INSERT INTO #tmptx
                  (invoice_id,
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
				   timecard_header_id)
      SELECT     batch.invoice_id,
                 'Employer Taxes' AS category_name,
                 3 AS category,
                 1 AS category_order,
                 taxType.description AS item_description,
                 isnull(taxes.work_state, ''),
                 taxType.sort_order AS sort_order,
                 SUM(isnull(taxes.amount_billed_on, 0)) AS billed_on,
                 isnull(taxes.tax_rate, 0.0000) AS actual_rate,
                 COALESCE(taxes.calc_by, '%') AS rate_type,
                 SUM(isnull(taxes.amount, 0)) AS amount,
				 tched.timecard_header_id
      FROM              #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax taxes ON tcHed.timecard_header_id = taxes.timecard_header_id
                                                          AND taxes.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON taxes.tax_type_id = taxType.tax_type_id
      WHERE    batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        taxType.description,
        isnull(taxes.work_state, ''),
        taxType.sort_order,
        COALESCE(taxes.calc_by, '%'),
        isnull(taxes.tax_rate, 0.0000),
		tched.timecard_header_id


      --
      -- Taxes - employee
      --
      INSERT INTO #tmptx
                  (invoice_id,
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
				   timecard_header_id)
      SELECT     batch.invoice_id,
                 'Employee Taxes' AS category_name,
                 3 AS category,
                 1 AS category_order,
                 taxType.description AS item_description,
                 isnull(taxes.state, ''),
                 max(isnull(taxType.sort_order, '')) AS sort_order,
                 SUM(isnull(taxes.amount_calculated_on, 0)) AS billed_on,
                 isnull(max(taxes.tax_rate), 0.0000) AS actual_rate,
                 null AS rate_type,
                 SUM(isnull(taxes.amount, 0)) AS amount,
				 tched.timecard_header_id
      FROM              #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.ps_eor_tax taxes ON tcHed.timecard_header_id = taxes.timecard_header_id
                                                          AND taxes.is_deleted = 0
														  and taxes.Is_Employee_Tax = 1
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON taxes.tax_type_id = taxType.tax_type_id
      WHERE    batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        taxType.description,
        isnull(taxes.state, ''),
		tched.timecard_header_id

      --
      -- FEES
      --
      INSERT INTO #tmptx
                  (invoice_id,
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
				   timecard_header_id)
      SELECT     batch.invoice_id,
                 'Handling Fees' AS category_name,
                 5 AS category,
                 3 AS category_order,
                 feeType.description AS item_description,
                 isnull(fees.work_state, ''),
                 0 AS sort_order,
                 SUM(isnull(fees.amount_billed_on, 0)) AS billed_on,
                 iif(clientfee.rate != 0, isnull(clientfee.rate, feeType.rate), feeType.rate) AS actual_rate,
                 feeType.rate_type AS rate_type,
                 SUM(isnull(fees.amount, 0)) AS amount,
				 tched.timecard_header_id
      FROM         #tmpkeys k
		INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0     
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
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON fees.fee_type_id = clientfee.fee_type_id
                                                    AND clc.client_id = clientfee.client_id
                                                    AND clientfee.is_deleted = 0
      WHERE    batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        feeType.description,
        isnull(fees.work_state, ''),
        feeType.rate_type,
        iif(clientfee.rate != 0, isnull(clientfee.rate, feeType.rate), feeType.rate),
		tched.timecard_header_id

      INSERT INTO #tmptx
                  (invoice_id,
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
				   wc_code,
				   timecard_header_id)
      SELECT     batch.invoice_id,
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
				 wcType.Wc_Code, 
				 tched.timecard_header_id
      FROM              #tmpkeys k
	  INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client clc ON inv_grp.client_id = clc.client_id
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp comp ON tcHed.timecard_header_id = comp.timecard_header_id
                                                                  AND comp.is_deleted = 0
      INNER JOIN Capspay.Cf_Wc_Code wcType ON comp.wc_code_id = wcType.wc_code_id
                                              AND wcType.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Wc_State wcState ON wcstate.wc_state_id = comp.wc_state_id
                                                AND wcState.is_deleted = 0
                                                AND isnull(wcState.is_employee_workers_comp, 0) = 0
      WHERE    batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        concat(iif(comp.work_state = 'WA', 'Washington Industrial Insurance- Employer', 'Workers Compensation'), ' ', CONCAT(ISNULL(wcState.sub_wc_code,''),'-',ISNULL(wctype.description, ''))),
        isnull(comp.work_state, ''),
        comp.calc_by,
		tched.timecard_header_id,
		wctype.Wc_Code
/*


select * from [CapsPay].[Cf_Wc_Code] WHERE is_deleted = 0 order by description;

select * from information_schema.columns where column_name = 'WC_CODE_ID'

*/		

      --
      -- Batch Fees
      --
      INSERT INTO #tmptx
                  (invoice_id,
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
      FROM              #tmpkeys k
				INNER JOIN Capspay.Pa_Batch batch
				ON k.invoice_id = batch.invoice_id
				AND batch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch_Billing billing ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
      LEFT JOIN  Capspay.Cc_Overhead_Type ohType ON feeType.overhead_type_id = ohType.overhead_type_id
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Fee clientFee ON billing.fee_type_id = clientFee.fee_type_id
													AND proj.client_id = clientfee.client_id
                                                    AND clientFee.is_deleted = 0
      WHERE     batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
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
                                                           AND sul.value = #tmptx.rate_type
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
                                         WHERE  sul.lookup_name = 'RATE_TYPE'
                                                AND sul.value = MAX(#tmptx.rate_type)
                                         FOR Xml Path( '' ), Type).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '') AS RATE_TYPES
                        FROM      #tmptx
                        LEFT JOIN Capspay.Su_Lookup LU ON LU.lookup_name = 'RATE_TYPE'
                                                          AND LU.value = #tmptx.rate_type
                        WHERE     category = 2
                        GROUP     BY
                         category,
                         union_id) RC ON #tmptx.category = RC.category
                                         AND #tmptx.union_id = RC.union_id
                                         AND rate_types = '%';


										 /*
     INSERT INTO #tResultsFinal ([Payroll Company], [Employee SSN], [Corp ID], [Employee Name], [ProdCo #], [Production Company Name], [Project #], [Project Name], [eor_employee_id], [invoice_group_id])
	 SELECT eor.Corp_Code, eem.SSN, 
	 FROM #tmpTx t
	 JOIN CapsPay.tc_timecard_header tch
	 ON t.timecard_header_id = tch.timecard_header_id
	 AND tch.is_deleted = 0
	 JOIN Capspay.pa_batch ba
	 ON tch.batch_id = ba.batch_id
	 AND ba.is_deleted = 0
	 JOIN CapsPay.cl_project proj
		ON ba.project_id = proj.project_id
		AND proj.is_deleted = 0
	 JOIN CapsPay.cl_client cli
	    ON cli.client_id = proj.client_id
	 JOIN CapsPay.aa_eor eor
		ON cli.eor_id = eor.eor_id
		AND eor.is_deleted = 0
	 JOIN CapsPay.Eo_Eor_Employee ee
		ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
		AND ee.is_deleted = 0
	 JOIN Capspay.Eo_Eor_Employee_Master eem
	    ON ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
		AND eem.is_deleted = 0
	 JOIN Capspay.ps_pay_sheet ps
		on ps.pay_sheet_id = tch.Pay_Sheet_Id
		AND ps.is_deleted = 0
	 LEFT JOIN [CapsPay].[Eo_Eor_Loan_Out_Corp] corp
		ON corp.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
		AND corp.is_deleted = 0
	 GROUP BY 
	 capspay.aa_eor eor
	 */
      --
      --	casting commission gets it's own category for the Invoice
      --
/*      IF @P_Is_Feedetail = 0 -- Invoice level
        UPDATE #tmptx
        SET    category_name = 'Casting Commission',
               category = 6
        WHERE  UPPER(fee_type) = 'CST'
                OR UPPER(RTRIM(LTRIM(item_description))) = 'CASTING COMMISSION';
*/
      --  --------------------------
      --  invoice totals
      --  --------------------------
      --  total billed
      SELECT invoice_id,
             CAST(0 AS DECIMAL(18, 2)) AS total_billed,
             CAST(0 AS DECIMAL(18, 2)) AS vacation_paid,
             CAST(0 AS DECIMAL(18, 2)) AS holiday_accrued
      INTO   #tmptotals
      FROM   #tmpkeys
      GROUP  BY
        invoice_id






/*
		select
		from #tmptx t
		join capspay.pa_batch ba
		on t.invoice_id = ba.invoice_id
		and ba.is_deleted = 0
		join capspay.Cl_Project proj
		on ba.project_id = proj.project_id
		and proj.is_deleted = 0
		join capspay.cl_client cli
		on proj.client_id = cli.client_id
		and cli.is_deleted = 0
		join capspay.aa_eor eor
		on cli.eor_id = eor.eor_id
		and eor.is_deleted = 0
		join capspay.tc_timecard_header tch
		on t.timecard_header_id = tch.timecard_header_id
		and tch.is_deleted = 0
		join capspay.Eo_Eor_Employee ee
		on tch.Eor_Employee_Id = ee.Eor_Employee_Id
		and ee.is_deleted = 0
*/	


      --  --------------------------
      --  final resultset
      --  --------------------------
	  /*
      SELECT TOP 0 *
      INTO   #tmpkeys2
      FROM   #tmpkeys

      INSERT #tmpkeys2
      SELECT *
      FROM   #tmpkeys

      SELECT TOP 0 *
      INTO   #tmpkeys3
      FROM   #tmpkeys

      INSERT #tmpkeys3
      SELECT *
      FROM   #tmpkeys

      SELECT     isnull(office_inv.is_virtual_office, 0) AS is_virtual_office,
                 office_inv.process_center_name AS Process_Center_Name,
                 isnull(office_inv.addr_line_1, '') AS Addr_Line_1,
                 isnull(office_inv.addr_line_2, '') AS Addr_Line_2,
                 isnull(office_inv.addr_city, '') AS Addr_City,
                 isnull(office_inv.addr_state, '') AS Addr_State,
                 isnull(office_inv.addr_zip, '') AS Addr_Zip,
                 isnull(office_inv.addr_country, '') AS Addr_Country,
                 isnull(office_inv.phone, '') AS phone,
                 isnull(office_inv.fax, '') AS fax,
                 '' AS email,
                 isnull(office_remit.process_center_name, '') AS remit_Process_Center_Name,
                 isnull(office_remit.addr_line_1, '') AS remit_Addr_Line_1,
                 isnull(office_remit.addr_line_2, '') AS remit_Addr_Line_2,
                 isnull(office_remit.addr_city, '') AS remit_Addr_City,
                 isnull(office_remit.addr_state, '') AS remit_Addr_State,
                 isnull(office_remit.addr_zip, '') AS remit_Addr_Zip,
                 isnull(office_remit.addr_country, '') AS remit_Country,
                 isnull(office_remit.phone, '') AS remit_phone,
                 isnull(office_remit.fax, '') AS remit_fax,
                 '' AS remit_email,
                 cli.client_id AS idclient,
                 cli.am_customer_num AS am_customer_num,
                 CASE
                   WHEN isnull(clAddr.production_company, '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 hg.contract_type AS client_type,
                 COALESCE(pjAddr.addr_line_1, clAddr.addr_line_1, '') AS billTo_Addr_Line_1,
                 COALESCE(pjAddr.addr_line_2, clAddr.addr_line_2, '') AS billTo_Addr_Line_2,
                 COALESCE(pjAddr.city, clAddr.city, '') AS billTo_Addr_City,
                 COALESCE(pjAddr.state, clAddr.state, '') AS billTo_Addr_State,
                 COALESCE(pjAddr.zip, clAddr.zip, '') AS billTo_Addr_Zip,
                 COALESCE(pjAddr.country, clAddr.country, '') AS billTo_Addr_Country,
                 CASE
                   WHEN pjAddr.contact_first_name IS NOT NULL THEN
                     concat(isnull(concat(pjAddr.contact_first_name, ' '), ''), isnull(pjAddr.contact_last_name, ''))
                   ELSE
                     concat(isnull(concat(clAddr.contact_first_name, ' '), ''), isnull(clAddr.contact_last_name, ''))
                 END AS billTo_contact,
                 REPLACE((STUFF((SELECT DISTINCT
                                        concat(',', proj3.proj_name)
                                 FROM   Capspay.Cl_Project proj3
                                 WHERE  MAX(batch.project_id) = proj3.project_id
                                 FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
                 STUFF((SELECT DISTINCT
                               concat(',', proj3.job_number)
                        FROM   Capspay.Cl_Project proj3
                        WHERE  MAX(batch.project_id) = proj3.project_id
                        FOR Xml Path ('')), 1, 1, '') AS job_number,
                 STUFF((SELECT DISTINCT
                               concat(',', batch1.batch_id)
                        FROM   Capspay.Pa_Batch batch1
                        WHERE  inv.invoice_id = batch1.invoice_id
                               AND MAX(CAST(batch.is_deleted AS TINYINT)) = 0
                        FOR Xml Path ('')), 1, 1, '') AS batches,
                 inv_grp.invoice_group_id AS idinvoice_group,
                 inv_grp.pay_date AS pay_date,
                 inv.invoice_id AS invoice_id,
                 inv.invoice_num AS invoice_num,
                 CASE
                   WHEN isnull(inv_grp.is_finalized, 0) = 1 THEN
                     'Invoice'
                   ELSE
                     'Pre-Invoice'
                 END AS invoice_title,
                 dates.min_work_date AS min_work_date,
                 dates.max_work_date AS max_work_date,
                 isnull(gross.taxable_gross, 0) AS taxable_gross,
                 isnull(gross.taxable_vacation, 0) AS taxable_vacation,
                 isnull(gross.taxable_holiday, 0) AS taxable_holiday,
                 isnull(gross.corporate_gross, 0) AS corporate_gross,
                 isnull(gross.corporate_vacation, 0) AS corporate_vacation,
                 isnull(gross.corporate_holiday, 0) AS corporate_holiday,
                 isnull(gross.total_gross, 0) AS total_gross,
                 SUM(#tmptotals.total_billed) AS total_billed,
                 SUM(#tmptotals.vacation_paid) AS vacation_paid,
                 SUM(#tmptotals.holiday_accrued) AS holiday_accrued,
                 concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
                 inv.invoice_num AS aggregate_by,
                 CASE
                   WHEN eor.logo_path IS NULL
                         OR eor.logo_path = '' THEN
                     ''
                   ELSE
                     eor.logo_path
                 END AS logo_path,
                 CASE
					WHEN eor.Eor_Id = 1 AND (office_inv.process_center_name = 'NEW YORK' OR office_inv.process_center_name = 'LA OFFICE') THEN
						'NEW C.A.P.S., LLC'
					ELSE
						eor.corp_name
                 END AS eor_name,
                 invMsg.inv_comment AS COMMENT
      FROM       #tmpkeys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN #tmptotals ON #tmpkeys.invoice_id = #tmptotals.invoice_id
      INNER JOIN Capspay.Cl_Client cli ON #tmpkeys.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      INNER JOIN Capspay.Cl_Project pj ON pj.project_id = inv_grp.project_id
                                          AND pj.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact pjAddr ON pj.client_billing_contact_id = pjAddr.client_billing_contact_id
      LEFT JOIN  (SELECT invoice_id AS Invoice_Id,
                         MIN(min_work_date) AS min_work_date,
                         MAX(max_work_date) AS max_work_date
                  FROM   (SELECT     inv1.invoice_id,
                                     MIN(tcGross.work_start_date) AS min_work_date,
                                     MAX(tcGross.work_end_date) AS max_work_date
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys3.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                                          AND tcgross.is_deleted = 0
                          GROUP      BY
                            inv1.invoice_id
                          UNION
                          SELECT     inv1.invoice_id,
                                     tce.expense_date AS min_work_date,
                                     tce.expense_date AS max_work_date
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys3.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Expense tce ON tched.timecard_header_id = tce.timecard_header_id
                                                               AND tce.is_deleted = 0
                          UNION
                          SELECT     inv1.invoice_id,
                                     tco.other_pay_date AS min_work_date,
                                     tco.other_pay_date AS max_work_date
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys3.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Other_Pay tco ON tched.timecard_header_id = tco.timecard_header_id
                                                                 AND tco.is_deleted = 0)zz
                  GROUP  BY
                   invoice_id) dates ON inv.invoice_id = dates.invoice_id
      LEFT JOIN  (SELECT invoice_id,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 0
                                    AND NOT(isnull(is_holiday, 0) = 1
                                             OR isnull(is_vacation, 0) = 1) THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS taxable_gross,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 0
                                    AND isnull(is_vacation, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS taxable_vacation,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 0
                                    AND isnull(is_holiday, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS taxable_holiday,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 1
                                    AND NOT(isnull(is_holiday, 0) = 1
                                             OR isnull(is_vacation, 0) = 1) THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS corporate_gross,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 1
                                    AND isnull(is_vacation, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS corporate_vacation,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 1
                                    AND isnull(is_holiday, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS corporate_holiday,
                         SUM(isnull(pay_amount, 0)) AS total_gross
                  FROM   (SELECT     #tmpkeys3.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     payType.is_holiday,
                                     payType.is_vacation,
                                     payType.is_taxable,
                                     tcgross.pay_type_id,
                                     ROUND(SUM(tcgross.g_gross), 2) pay_amount
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys3.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                                          AND tcgross.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id
                          WHERE      tcgross.is_misc = 0
                                     AND tcgross.is_taxable = 1
                          GROUP      BY
                            #tmpkeys3.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            payType.is_holiday,
                            payType.is_vacation,
                            payType.is_taxable,
                            tcgross.pay_type_id
                          UNION ALL
                          SELECT     #tmpkeys3.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     tce.is_holiday,
                                     tce.is_vacation,
                                     tce.is_taxable,
                                     tce.pay_type_id,
                                     ROUND(SUM(tce.expense_amount), 2) pay_amount
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys3.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Expense tce ON tched.timecard_header_id = tce.timecard_header_id
                                                               AND tce.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
                          WHERE      tce.is_misc = 0
                                     AND tce.is_taxable = 1
                          GROUP      BY
                            #tmpkeys3.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            tce.is_holiday,
                            tce.is_vacation,
                            tce.is_taxable,
                            tce.pay_type_id
                          UNION ALL
                          SELECT     #tmpkeys3.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     tco.is_holiday,
                                     tco.is_vacation,
                                     tco.is_taxable,
                                     tco.pay_type_id,
                                     ROUND(SUM(tco.other_pay_total_gross), 2) pay_amount
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys3.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Other_Pay tco ON tched.timecard_header_id = tco.timecard_header_id
                                                                 AND tco.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
                          WHERE      tco.is_misc = 0
                                     AND tco.is_taxable = 1
                          GROUP      BY
                            #tmpkeys3.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            tco.is_holiday,
                            tco.is_vacation,
                            tco.is_taxable,
                            tco.pay_type_id)zz
                  GROUP  BY
                   invoice_id) gross ON inv.invoice_id = gross.invoice_id
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type hg ON proj.contract_type_id = hg.contract_type_id
      INNER JOIN Capspay.Ax_Office office_remit ON batch.office_id = office_remit.office_id
                                                   AND office_remit.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office_inv ON COALESCE(inv_grp.Invoice_Office_Id, batch.office_id, inv_grp.office_id) = office_inv.office_id
                                                 AND office_inv.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  (SELECT     #tmpkeys2.invoice_id,
                             REPLACE(STUFF((SELECT DISTINCT
                                                   concat(';', MAX(s.comment))
                                            FROM   Capspay.Su_Text s1
                                            WHERE  MAX(b.batch_id) = s1.parent_key
                                            FOR Xml Path ('')), 1, 1, ''), '&amp;', '&')
                             /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT s.comment SEPARATOR '; ')*/ AS inv_comment
                  FROM       #tmpkeys2
                  INNER JOIN Capspay.Pa_Batch b ON #tmpkeys2.invoice_id = b.invoice_id
                                                   AND b.is_deleted = 0
                  INNER JOIN Capspay.Su_Text s ON b.batch_id = s.parent_key
                                                  AND s.parent_table IN('VABN', 'BAT')
                                                  AND (s.is_show_on_invoice = 1
                                                        OR @Swgv_Includecomments = 1)
                                                  AND s.is_deleted = 0
                  GROUP      BY
                   #tmpkeys2.invoice_id) invMsg ON #tmpkeys.invoice_id = invMsg.invoice_id
      INNER JOIN Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
      GROUP      BY
        isnull(office_inv.is_virtual_office, 0),
        office_inv.process_center_name,
        isnull(office_inv.addr_line_1, ''),
        isnull(office_inv.addr_line_2, ''),
        isnull(office_inv.addr_city, ''),
        isnull(office_inv.addr_state, ''),
        isnull(office_inv.addr_zip, ''),
        isnull(office_inv.addr_country, ''),
        isnull(office_inv.phone, ''),
        isnull(office_inv.fax, ''),
        isnull(office_remit.process_center_name, ''),
        isnull(office_remit.addr_line_1, ''),
        isnull(office_remit.addr_line_2, ''),
        isnull(office_remit.addr_city, ''),
        isnull(office_remit.addr_state, ''),
        isnull(office_remit.addr_zip, ''),
        isnull(office_remit.addr_country, ''),
        isnull(office_remit.phone, ''),
        isnull(office_remit.fax, ''),
        cli.client_id,
        cli.am_customer_num,
        CASE
          WHEN isnull(clAddr.production_company, '') != '' THEN
            clAddr.production_company
          ELSE
            cli.client_name
        END,
        hg.contract_type,
        COALESCE(pjAddr.addr_line_1, clAddr.addr_line_1, ''),
        COALESCE(pjAddr.addr_line_2, clAddr.addr_line_2, ''),
        COALESCE(pjAddr.city, clAddr.city, ''),
        COALESCE(pjAddr.state, clAddr.state, ''),
        COALESCE(pjAddr.zip, clAddr.zip, ''),
        COALESCE(pjAddr.country, clAddr.country, ''),
        CASE
          WHEN pjAddr.contact_first_name IS NOT NULL THEN
            concat(isnull(concat(pjAddr.contact_first_name, ' '), ''), isnull(pjAddr.contact_last_name, ''))
          ELSE
            concat(isnull(concat(clAddr.contact_first_name, ' '), ''), isnull(clAddr.contact_last_name, ''))
        END,
        --REPLACE((STUFF((SELECT DISTINCT
        --                       concat(',', proj3.Proj_Name)
        --                FROM   CapsPay.Cl_Project proj3
        --                WHERE  batch.Project_Id = proj3.Project_Id
        --                FOR XML PATH ('')), 1, 1, '')), '&amp;', '&'),
        --STUFF((SELECT DISTINCT
        --              concat(',', proj3.job_number)
        --       FROM   CapsPay.Cl_Project proj3
        --       WHERE  batch.Project_Id = proj3.Project_Id
        --       FOR XML PATH ('')), 1, 1, ''),
        --STUFF((SELECT DISTINCT
        --              concat(',', batch1.Batch_Id)
        --       FROM   CapsPay.Pa_Batch batch1
        --       WHERE  inv.Invoice_Id = batch1.Invoice_Id
        --              AND batch.Is_Deleted = 0
        --       FOR XML PATH ('')), 1, 1, ''),
        inv_grp.invoice_group_id,
        inv_grp.pay_date,
        inv.invoice_id,
        inv.invoice_num,
        CASE
          WHEN isnull(inv_grp.is_finalized, 0) = 1 THEN
            'Invoice'
          ELSE
            'Pre-Invoice'
        END,
        dates.min_work_date,
        dates.max_work_date,
        isnull(gross.taxable_gross, 0),
        isnull(gross.taxable_vacation, 0),
        isnull(gross.taxable_holiday, 0),
        isnull(gross.corporate_gross, 0),
        isnull(gross.corporate_vacation, 0),
        isnull(gross.corporate_holiday, 0),
        isnull(gross.total_gross, 0),
        concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')),
        inv.invoice_num,
        CASE
          WHEN eor.logo_path IS NULL
                OR eor.logo_path = '' THEN
            ''
          ELSE
            eor.logo_path
        END,
        CASE
		  WHEN eor.Eor_Id = 1 AND (office_inv.process_center_name = 'NEW YORK' OR office_inv.process_center_name = 'LA OFFICE') THEN
			'NEW C.A.P.S., LLC'
		  ELSE
			eor.corp_name
        END,
        invMsg.inv_comment
      ORDER      BY
        CASE
          WHEN @P_Order_By = 'Invoice' THEN
            inv.invoice_num
        END

		*/

--		select * from #tResultsFinal
-- select * from INFORMATION_SCHEMA.TABLES


		DECLARE C1 CURSOR FOR SELECT name from tempdb.sys.columns where object_id = object_id('tempdb..#tResultsFinal') ORDER BY column_id
		OPEN C1;
		FETCH NEXT FROM C1 INTO @P_Name;
		SET @SQL = CONCAT('',  @P_Name, CHAR(9));
		SET @P_Text = CONCAT('INSERT INTO #tExport (record_order, data_record) SELECT 20, ', @Str_Field_Delimiter_Fbeginend, 'CONCAT(ISNULL(CONVERT(VARCHAR, [', @P_Name, ']), SPACE(0)),', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter);
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			PRINT @P_Name;
  		    FETCH NEXT FROM C1 INTO @P_Name;
			IF @P_Name IS NOT NULL
				SET @SQL = CONCAT(@SQL, @Str_Field_Delimiter_Fbeginend, @P_Name, @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter)
				SET @P_Text = CONCAT(@P_Text, @Str_Field_Delimiter_Fbeginend, ', ISNULL(CONVERT(VARCHAR, [', @P_Name, ']), SPACE(0)), ', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter);
		END;
		SET @P_Text = CONCAT(@P_Text, ') FROM #tResultsFinal; ');
		CLOSE C1;
		DEALLOCATE C1;

		INSERT INTO #tExport(record_order, data_record) SELECT 10, @SQL;

		-- EXECUTE(@P_Text)
		PRINT @SQL;
		PRINT @P_Text;

		SELECT data_record FROM #tExport ORDER BY record_order;
		


 --  INSERT #tExport(record_order, data_record)
 --  SELECT
 --  20 AS record_order,
 --  CONCAT(
 --	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	--@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,SUM(ISNULL(#tResultFinal.transaction_amount, 0))),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	--@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,'PAYROLL FRINGES'),''),  @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	--@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk2_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	--@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk3_val),''), @Str_Field_Delimiter_Fbeginend) 




      ----------------------------------------------------------------------------------------------------
      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tResultsFinal') IS NOT NULL
        DROP TABLE #tResultsFinal;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpPenGross') IS NOT NULL
        DROP TABLE #tmppengross;

      IF OBJECT_ID('tempdb..#sub1') IS NOT NULL
        DROP TABLE #sub1;

  ----------------------------------------------------------------------------------------------------	  
  END
>>>>>>> df6020be01... re: #5078 new WCI export report
