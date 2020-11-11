SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_wci_subject_vs_gross_wages] 
(
										@P_Office              TINYINT,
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
                                        @P_Order_By            VARCHAR(50),
										@P_Rpt_Fmt			   VARCHAR(50),
                                        @P_User_Id             VARCHAR(50),
                                        @P_Eor                 VARCHAR(50)
)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	SET QUOTED_IDENTIFIER OFF
	SET ANSI_NULLS ON 
	  -- select * from capspay.rp_report where is_deleted = 0 and report_name like '%wci%';
	  -- UPDATE capspay.rp_report SET report_formats = 'TXT,CSV' where report_id = 1040;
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


   IF UPPER(@P_Rpt_Fmt) IN ('ABC', 'CSV', 'ABD')
	   BEGIN
--		  SET @P_Field_Delimiter = ',';
		  --SET @Str_Field_Delimiter_Fbeginend = '"';
		  --SET @Str_Field_Delimiter_Fterm = '",';
		  --SET @Str_Field_Delimiter_Rterm = '"';
		  SET @P_Field_Delimiter = ','
		  SET @Field_Delimiter = ',';
		  SET @Str_Field_Delimiter_Fbeginend = '';
		  SET @Str_Field_Delimiter_Fterm = '';
		  SET @Str_Field_Delimiter_Rterm = '';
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
exec CapsPay.rp_wci_subject_vs_gross_wages NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'646461',N'646461',NULL,NULL,NULL,NULL,N'3',N'Invoice',N'txt',N'707',N'1'	  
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
			DECLARE @P_Order_By varchar(50)
			DECLARE @P_Rpt_Fmt VARCHAR(50) = 'CSV'
			DECLARE @P_User_Id int = 707
			DECLARE @P_Eor tinyint = 1
		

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
			  ,@P_Order_By
			  ,@P_Rpt_Fmt
			  ,@P_User_Id
			  ,@P_Eor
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
		[Corp ID]	VARCHAR(11),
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
		[Project #] BIGINT ,
		[Project Name] VARCHAR(100),
		[WCI Pay Codes] VARCHAR(20) ,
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
		[invoice_group_id] BIGINT,
		[invoice_id] BIGINT,
		[client_id] BIGINT,
		[timecard_header_id] BIGINT,
		[wci_pay_code_count] BIGINT,
		[wci_class_count] BIGINT
		);

      CREATE TABLE #tmpkeys
        (
           invoice_group_id BIGINT,
           invoice_id       BIGINT,
           client_id        BIGINT,
		   timecard_header_id BIGINT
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
             client_id,
			 timecard_header_id
      FROM   (SELECT     inv_grp.invoice_group_id AS Invoice_Group_Id,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id,
						 tched.timecard_header_id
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
                         cli.client_id AS Client_Id,
						 null as timecard_header_id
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
                         cli.client_id AS Client_Id,
						 null as timecard_header_id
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
      WHERE k.Timecard_Header_Id is not null
      GROUP BY k.Invoice_Group_Id, k.Invoice_Id, k.Client_Id, k.timecard_header_id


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


	  INSERT INTO #tResultsFinal (invoice_group_id, invoice_id, client_id, timecard_header_id)
	  SELECT invoice_group_id, invoice_id, client_id, timecard_header_id
	  FROM #tmpkeys;

	  UPDATE #tResultsFinal
	  SET [Employee SSN] = LEFT(ISNULL(eem.SSN, ''), 10),
	  [Corp ID] = ISNULL(corp.fed_id, ''),
	  [Employee Name] = CONCAT(ISNULL(eem.last_name, ''), ',', SPACE(1), ISNULL(eem.first_name, ''), SPACE(1), ISNULL(eem.middle_initial, '')),
	  [WC Classification] = pe.wcomp_type_code,
	  [Hire State] = COALESCE(CASE WHEN LEN(LTRIM(peloc.Loc_State)) = 0 THEN NULL ELSE peloc.Loc_State END, 
							  CASE WHEN LEN(LTRIM(peloc.state)) = 0 THEN NULL ELSE peloc.state END, 
							  CASE WHEN LEN(LTRIM(tcloc.Loc_State)) = 0 THEN NULL ELSE tcloc.Loc_State END,
							  CASE WHEN LEN(LTRIM(tcloc.State)) = 0 THEN NULL ELSE tcloc.state END),
	  [Resident State] = ISNULL(paddr.state, ''),
	  [Resident Country] = ISNULL(paddr.country, ''),
	  [Work State] = COALESCE(CASE WHEN LEN(LTRIM(peloc.Loc_State)) = 0 THEN NULL ELSE peloc.Loc_State END, 
							  CASE WHEN LEN(LTRIM(peloc.state)) = 0 THEN NULL ELSE peloc.state END, 
							  CASE WHEN LEN(LTRIM(tcloc.Loc_State)) = 0 THEN NULL ELSE tcloc.Loc_State END,
							  CASE WHEN LEN(LTRIM(tcloc.State)) = 0 THEN NULL ELSE tcloc.state END),
	  [Work Country] = COALESCE(CASE WHEN LEN(LTRIM(tcloc.Country)) = 0 THEN NULL ELSE tcloc.Country END,
							  CASE WHEN LEN(LTRIM(tcloc.Loc_Code)) = 0 THEN NULL ELSE tcloc.Loc_Code END),
	  [ProdCo #] = cli.CC_ProdCo,
	  [Production Company Name] = LEFT(cli.client_name, 100),
	  [Project #] = proj.CC_Project,
	  [Project Name] = LEFT(proj.proj_name, 100),
      eor_employee_id = tch.Eor_Employee_Id,
	  [Payroll Company] = eor.Corp_Code
	  FROM #tResultsFinal t
	  JOIN CapsPay.tc_timecard_header tch
	  ON t.timecard_header_id = tch.timecard_header_id
	  AND tch.is_deleted = 0
	  JOIN CapsPay.pa_batch ba
		ON tch.batch_id = ba.batch_id
		AND ba.is_deleted = 0
	  JOIN Capspay.Cl_Project proj
		ON ba.project_id = proj.project_id
		AND proj.is_deleted = 0
	  JOIN CapsPay.Cl_Client cli
	  on proj.client_id = cli.client_id
	  and cli.is_deleted = 0
	  JOIN CapsPay.aa_eor eor
		on cli.eor_id = eor.eor_id
		and eor.is_deleted = 0
	  JOIN CapsPay.eo_eor_employee ee
	  ON ee.Eor_Employee_Id = tch.Eor_Employee_Id
	  AND ee.is_deleted = 0
	  JOIN CapsPay.eo_eor_employee_master eem
	  ON ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  AND eem.is_deleted = 0
	  LEFT JOIN CapsPay.Em_Project_Employee pe
	  ON tch.Project_Employee_Id = pe.Project_Employee_Id
	  AND pe.is_deleted = 0
	  LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
	  ON ee.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
	  AND corp.is_deleted = 0
	  LEFT JOIN Capspay.Su_Location peloc
	  ON peloc.Location_Id = pe.Hire_Location_Id
	  AND peloc.is_deleted = 0
	  LEFT JOIN CapsPay.Su_Location tcloc
	  ON tch.Location_Id = tcloc.Location_Id
	  AND tcloc.is_deleted = 0
	  LEFT JOIN Capspay.Eo_Eor_Employee_Address paddr
	  on ee.Eor_Employee_Id = paddr.Eor_Employee_Id
	  AND paddr.Is_Latest = 1
	  AND paddr.Addr_Type = 'P'

	  UPDATE #tResultsFinal
		SET [Monopolistic WCI Subject Wages] = wci_wages.amount_billed_on
	  FROM #tResultsFinal t
	  JOIN
	  (SELECT t.timecard_header_id, SUM(amount_billed_on) amount_billed_on
	  FROM #tResultsFinal t
	  JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
	  ON t.timecard_header_id = wc.timecard_header_id
		AND wc.is_deleted = 0
	  WHERE wc.work_state IN ('ND', 'OH', 'WA', 'WY') AND Country = 'US'
	  GROUP BY t.timecard_header_id
	  ) wci_wages
	  ON t.timecard_header_id = wci_wages.timecard_header_id

	  UPDATE #tResultsFinal
	  SET [Non-monopolistic WCI Subject Wages] = wci_wages.amount_billed_on
	  FROM #tResultsFinal t
	  JOIN
	  (SELECT t.timecard_header_id, SUM(amount_billed_on) amount_billed_on
	  FROM #tResultsFinal t
	  JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
	  ON t.timecard_header_id = wc.timecard_header_id
		AND wc.is_deleted = 0
	  WHERE wc.work_state NOT IN ('ND', 'OH', 'WA', 'WY') AND Country = 'US'
	  GROUP BY t.timecard_header_id
	  ) wci_wages
	  ON t.timecard_header_id = wci_wages.timecard_header_id

	  UPDATE #tResultsFinal
	  SET [Foreign WCI Subject Wages] = wci_wages.amount_billed_on
	  FROM #tResultsFinal t
	  JOIN
	  (SELECT t.timecard_header_id, SUM(amount_billed_on) amount_billed_on
	  FROM #tResultsFinal t
	  JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
	  ON t.timecard_header_id = wc.timecard_header_id
		AND wc.is_deleted = 0
	  WHERE ISNULL(wc.Country, '') <> 'US'
	  GROUP BY t.timecard_header_id
	  ) wci_wages
	  ON t.timecard_header_id = wci_wages.timecard_header_id

	  UPDATE #tResultsFinal
		SET [Total WCI Subject Wages] = wci_wages.amount_billed_on
	  FROM #tResultsFinal t
	  JOIN
	  (SELECT t.timecard_header_id, SUM(amount_billed_on) amount_billed_on
	  FROM #tResultsFinal t
	  JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
	  ON t.timecard_header_id = wc.timecard_header_id
		AND wc.is_deleted = 0
	  GROUP BY t.timecard_header_id
	  ) wci_wages
	  ON t.timecard_header_id = wci_wages.timecard_header_id






	  UPDATE #tResultsFinal
	  set [WC Classification] = wci_codes_agg.description,
	  [WC Code] = wci_codes_agg.wc_code
	  FROM #tResultsFinal t
	  JOIN
	  (
	  SELECT timecard_header_id, MAX(wc_code) wc_code, MAX(description) description
	  FROM
	  (
	  SELECT DISTINCT t.timecard_header_id, wcc.Wc_Code, wcc.Description
	  FROM #tResultsFinal t
	  JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
	  ON t.timecard_header_id = wc.timecard_header_id
	  JOIN Capspay.Cf_Wc_Code wcc
	  ON wcc.Wc_Code_Id = wc.Wc_Code_Id
	  GROUP BY t.timecard_header_id, wcc.Wc_Code, wcc.Description
	  ) wci_codes
	  GROUP BY timecard_header_id
	  ) wci_codes_agg
	  ON t.timecard_header_id = wci_codes_agg.timecard_header_id


-- select * from capspay.pr_tax_type where is_deleted = 0 and is_fed = 1;

	  UPDATE #tResultsFinal
		SET [Medicare (941) Subject Wages] = medicare_wages.wages
	  FROM #tResultsFinal t
	  JOIN
	  (SELECT t.timecard_header_id, SUM(amount_calculated_on) AS wages
	  FROM #tResultsFinal t
	  JOIN CapsPay.ps_eor_tax tax
	  ON t.timecard_header_id = tax.timecard_header_id
	  and tax.is_deleted = 0
	  JOIN
	  (SELECT tax_type_id FROM capspay.pr_tax_type where is_deleted = 0 and is_fed = 1 and is_employer = 0 and tax_type = '00-000-0000-MEDI-000') medicare
	  ON tax.tax_type_id = medicare.Tax_Type_Id
	  GROUP BY t.timecard_header_id
	  ) medicare_wages
	  ON t.timecard_header_id = medicare_wages.timecard_header_id

      --  --------------------------
      --  final resultset
      --  --------------------------

		ALTER TABLE #tResultsFinal DROP COLUMN eor_employee_id, invoice_group_id, invoice_id, client_id, timecard_header_id, wci_pay_code_count, wci_class_count;

		DECLARE C1 CURSOR FOR SELECT name from tempdb.sys.columns where object_id = object_id('tempdb..#tResultsFinal') ORDER BY column_id
		OPEN C1;
		FETCH NEXT FROM C1 INTO @P_Name;
		SET @SQL = CONCAT('',  @P_Name, CHAR(9));
		IF @P_Rpt_Fmt = 'CSV'
		BEGIN
			SET @P_Text = CONCAT('INSERT INTO #tExport (record_order, data_record) SELECT 20, ', 'CONCAT(ISNULL(CONVERT(VARCHAR, [', @P_Name, ']), SPACE(0)),', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter);
			INSERT INTO #tExport (record_order, data_record) SELECT 0, 'Payroll Company,Employee SSN,Corp ID,Employee Name,WC Classification,WC Code,Hire State,Resident State,Resident Country,Work State,Work Country,ProdCo #,Production Company Name,Project #,Project Name,WCI Pay Codes,Supplemental WCI Pay Codes,Medicare (941) Subject Wages,Cafeteria Plans,Corporation Earnings,N-Corp Earnings,Foreign Earnings,ITIDN Earnings,Pending SSN Earnings,Tax Waiver,Total Gross Wages,Variance 941 to Gross,Self Insured Reduction,Overtime WCI Reduction,Over Limit WCI Reduction,Non-subject WCI Reduction,Subject Reimbursements,Total WCI Subject Wages,Variance WCI Subject to Gross,Monopolistic WCI Subject Wages,Non-monopolistic WCI Subject Wages,Foreign WCI Subject Wages,Foreign WCI Subject Wages';
		END
		ELSE
			SET @P_Text = CONCAT('INSERT INTO #tExport (record_order, data_record) SELECT 20, ', @Str_Field_Delimiter_Fbeginend, 'CONCAT(ISNULL(CONVERT(VARCHAR, [', @P_Name, ']), SPACE(0)),', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter);
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			PRINT @P_Name;
  		    FETCH NEXT FROM C1 INTO @P_Name;
			IF @P_Name IS NOT NULL
				IF @P_Rpt_Fmt = 'CSV'
				BEGIN
					SET @SQL = CONCAT(@SQL, @Str_Field_Delimiter_Fbeginend, @P_Name, @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter)
					SET @P_Text = CONCAT(@P_Text, '"', ', ISNULL(CONVERT(VARCHAR, [', @P_Name, ']), SPACE(0)), ', '",');
					INSERT INTO #tExport (record_order, data_record) SELECT 20, CONCAT('"',ISNULL(CONVERT(VARCHAR, [Payroll Company]), SPACE(0)),'","',ISNULL(CONVERT(VARCHAR, [Employee SSN]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Corp ID]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Employee Name]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [WC Classification]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [WC Code]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Hire State]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Resident State]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Resident Country]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Work State]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Work Country]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [ProdCo #]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Production Company Name]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Project #]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Project Name]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [WCI Pay Codes]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Supplemental WCI Pay Codes]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Medicare (941) Subject Wages]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Cafeteria Plans]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Corporation Earnings]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [N-Corp Earnings]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Foreign Earnings]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [ITIDN Earnings]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Pending SSN Earnings]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Tax Waiver]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Total Gross Wages]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Variance 941 to Gross]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Self Insured Reduction]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Overtime WCI Reduction]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Over Limit WCI Reduction]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Non-subject WCI Reduction]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Subject Reimbursements]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Total WCI Subject Wages]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Variance WCI Subject to Gross]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Monopolistic WCI Subject Wages]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Non-monopolistic WCI Subject Wages]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Foreign WCI Subject Wages]), SPACE(0)), '","', ISNULL(CONVERT(VARCHAR, [Foreign WCI Subject Wages]), SPACE(0)), '"') FROM #tResultsFinal; 
				END
				ELSE
				BEGIN
					SET @SQL = CONCAT(@SQL, @Str_Field_Delimiter_Fbeginend, @P_Name, @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter)
					SET @P_Text = CONCAT(@P_Text, @Str_Field_Delimiter_Fbeginend, ', ISNULL(CONVERT(VARCHAR, [', @P_Name, ']), SPACE(0)), ', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter);
				END
			IF @P_Name IS NULL AND @P_Rpt_Fmt = 'CSV'
				SET @P_Text = SUBSTRING(@P_Text, 1, LEN(@P_Text) - 7)
		END;
		SET @P_Text = CONCAT(@P_Text, ') FROM #tResultsFinal; ');
		CLOSE C1;
		DEALLOCATE C1;

		IF @P_Rpt_Fmt != 'CSV'
			INSERT INTO #tExport(record_order, data_record) SELECT 10, @SQL;

		-- EXECUTE(@P_Text)
		PRINT @SQL;
		PRINT @P_Text;
--		SELECT * FROM #tResultsFinal;
		IF @P_Rpt_Fmt != 'CSV'
				EXECUTE(@P_Text);

		SELECT data_record FROM #tExport ORDER BY record_order;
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
