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
-- 2. Subtotal the report by grouping the employee, state, and WC class code
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	SET QUOTED_IDENTIFIER ON;
	SET ANSI_NULLS ON 
	  -- UPDATE capspay.rp_report SET report_formats = 'CSV,TXT' where report_code = 'TJ_WCIVSGRS'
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
		  SET @P_Field_Delimiter = '","'
		  SET @Field_Delimiter = ',';
		  SET @Str_Field_Delimiter_Fbeginend = '"';
		  SET @Str_Field_Delimiter_Fterm = '"';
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
	  PAI:  50 seconds
			DECLARE @RC int
			DECLARE @P_Office tinyint
			DECLARE @P_Client_Id varchar(max)
			DECLARE @P_Project_Id varchar(max)
			DECLARE @P_Invoice_Group_From bigint
			DECLARE @P_Invoice_Group_To bigint
			DECLARE @P_Invoice_Num_From bigint
			DECLARE @P_Invoice_Num_To bigint
			DECLARE @P_Batch_Id_From bigint
			DECLARE @P_Batch_Id_To bigint
			DECLARE @P_Invoice_Date_From date='2020-01-01'
			DECLARE @P_Invoice_Date_To date='2020-12-31'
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
                             FROM   CapsPay.Sys_Security_User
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

      IF OBJECT_ID('tempdb..#tResults') IS NOT NULL
        DROP TABLE #tResults;

      IF OBJECT_ID('tempdb..#tResultsFinal') IS NOT NULL
        DROP TABLE #tResultsFinal;

      IF OBJECT_ID('tempdb..#tmpTC_No_WC') IS NOT NULL
        DROP TABLE #tmpTC_No_WC;

      IF OBJECT_ID('tempdb..#tmpTC_Tax_Waiver') IS NOT NULL
        DROP TABLE #tmpTC_Tax_Waiver;

      IF OBJECT_ID('tempdb..#wci_list') IS NOT NULL
        DROP TABLE #wci_list;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#medicare_hack') IS NOT NULL
        DROP TABLE #medicare_hack;

      ----------------------------------------------------------------------------------------------------
   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(MAX),
      PRIMARY KEY(rec_id)
   )


   		CREATE TABLE #tResults
		([Payroll Company]	VARCHAR(50) DEFAULT (''),
		[Employee SSN]	VARCHAR(10) DEFAULT (''),
		[Corp ID]	VARCHAR(11) DEFAULT (''),
		[Employee Name] VARCHAR(100) DEFAULT (''),
		[WC Classification] VARCHAR(50) DEFAULT (''),
		[WC Code] VARCHAR(10) DEFAULT (''),
		[Hire State] CHAR(2) DEFAULT (''),
		[Resident State] CHAR(2) DEFAULT (''),
		[Resident Country] VARCHAR(20) DEFAULT (''),
		[Work State] VARCHAR(2) DEFAULT (''),
		[Work Country] VARCHAR(20) DEFAULT (''),
		[ProdCo #] BIGINT DEFAULT (0),
		[Production Company Name] VARCHAR(100) DEFAULT (''),
		[Project #] BIGINT  DEFAULT (0),
		[Project Name] VARCHAR(100) DEFAULT (''),
		[WCI Pay Codes] VARCHAR(10)  DEFAULT (''),
		[Supplemental WCI Pay Codes] VARCHAR(20) DEFAULT (''),
		[Medicare (941) Subject Wages] DECIMAL (18, 2) DEFAULT(0),
		[Cafeteria Plans] DECIMAL (18, 2) DEFAULT(0),
		[Corporation Earnings]	DECIMAL (18, 2) DEFAULT(0),
		[N-Corp Earnings] DECIMAL(18, 2) DEFAULT(0),
		[Foreign Earnings]	DECIMAL (18, 2) DEFAULT(0),
		[ITIDN Earnings] DECIMAL(18, 2) DEFAULT(0),
		[Pending SSN Earnings] DECIMAL(18, 2) DEFAULT(0),
		[Tax Waiver] DECIMAL(18, 2) DEFAULT(0),
		[Total Gross Wages] DECIMAL(18, 2) DEFAULT(0),
		[Variance 941 to Gross] DECIMAL(18, 2) DEFAULT(0),
		[Self Insured Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Overtime WCI Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Over Limit WCI Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Non-subject WCI Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Subject Reimbursements] DECIMAL(18, 2) DEFAULT(0),
		[Total WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[Variance WCI Subject to Gross] DECIMAL(18, 2) DEFAULT(0),
		[Monopolistic WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[Non-monopolistic WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[Foreign WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[eor_employee_id] BIGINT DEFAULT(0),
		[invoice_group_id] BIGINT DEFAULT(0),
		[invoice_id] BIGINT DEFAULT(0),
		[client_id] BIGINT DEFAULT(0),
		[timecard_header_id] BIGINT DEFAULT(0),
		[wci_pay_code_count] BIGINT DEFAULT(0),
		[wci_class_count] BIGINT DEFAULT(0),
		[wc_group_id] BIGINT DEFAULT(0),
		[WC Sub Code] VARCHAR(10) DEFAULT (''),
		[amount] DECIMAL(18,2) DEFAULT(0),
		[amount_billed_on] DECIMAL(18,2) DEFAULT(0),
		[wc_wage_limit] DECIMAL(16,4) DEFAULT(0),
		[Record_Type] VARCHAR(20) DEFAULT (''),
		[Record_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL
		);


		CREATE TABLE #tResultsFinal
		([Payroll Company]	VARCHAR(50) DEFAULT (''),
		[Employee SSN]	VARCHAR(10) DEFAULT (''),
		[Corp ID]	VARCHAR(11) DEFAULT (''),
		[Employee Name] VARCHAR(100) DEFAULT (''),
		[WC Classification] VARCHAR(50) DEFAULT (''),
		[WC Code] VARCHAR(10) DEFAULT (''),
		[Hire State] CHAR(2) DEFAULT (''),
		[Resident State] CHAR(2) DEFAULT (''),
		[Resident Country] VARCHAR(20) DEFAULT (''),
		[Work State] VARCHAR(MAX) DEFAULT (''),
		[Work Country] VARCHAR(MAX) DEFAULT (''),
		[ProdCo #] BIGINT DEFAULT (0),
		[Production Company Name] VARCHAR(100) DEFAULT (''),
		[Project #] BIGINT  DEFAULT (0),
		[Project Name] VARCHAR(100) DEFAULT (''),
		[WCI Pay Codes] VARCHAR(MAX)  DEFAULT (''),
		[Supplemental WCI Pay Codes] VARCHAR(MAX) DEFAULT (''),
		[Medicare (941) Subject Wages] DECIMAL (18, 2) DEFAULT(0),
		[Cafeteria Plans] DECIMAL (18, 2) DEFAULT(0),
		[Corporation Earnings]	DECIMAL (18, 2) DEFAULT(0),
		[N-Corp Earnings] DECIMAL(18, 2) DEFAULT(0),
		[Foreign Earnings]	DECIMAL (18, 2) DEFAULT(0),
		[ITIDN Earnings] DECIMAL(18, 2) DEFAULT(0),
		[Pending SSN Earnings] DECIMAL(18, 2) DEFAULT(0),
		[Tax Waiver] DECIMAL(18, 2) DEFAULT(0),
		[Total Gross Wages] DECIMAL(18, 2) DEFAULT(0),
		[Variance 941 to Gross] DECIMAL(18, 2) DEFAULT(0),
		[Self Insured Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Overtime WCI Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Over Limit WCI Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Non-subject WCI Reduction] DECIMAL(18, 2) DEFAULT(0),
		[Subject Reimbursements] DECIMAL(18, 2) DEFAULT(0),
		[Total WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[Variance WCI Subject to Gross] DECIMAL(18, 2) DEFAULT(0),
		[Monopolistic WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[Non-monopolistic WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[Foreign WCI Subject Wages] DECIMAL(18, 2) DEFAULT(0),
		[eor_employee_id] BIGINT DEFAULT(0),
		[invoice_group_id] BIGINT DEFAULT(0),
		[invoice_id] BIGINT DEFAULT(0),
		[client_id] BIGINT DEFAULT(0),
		[timecard_header_id] BIGINT DEFAULT(0),
		[wci_pay_code_count] BIGINT DEFAULT(0),
		[wci_class_count] BIGINT DEFAULT(0),
		[wc_group_id] BIGINT DEFAULT(0),
		[WC Sub Code] VARCHAR(10) DEFAULT (''),
		[amount] DECIMAL(18,2) DEFAULT(0),
		[amount_billed_on] DECIMAL(18,2) DEFAULT(0),
		[wc_wage_limit] DECIMAL(16,4) DEFAULT(0),
		[Record_Type] VARCHAR(20) DEFAULT (''),
		[Record_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL
		);

      CREATE TABLE #tmpkeys
        (
           invoice_group_id BIGINT,
           invoice_id       BIGINT,
           client_id        BIGINT,
		   timecard_header_id BIGINT,
		   wc_group_id      BIGINT,
		   is_ot_premium    INT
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
	  -- select * from #tmpkeys
      INSERT #tmpkeys 
			(invoice_group_id,
             invoice_id,
             client_id,
			 timecard_header_id,
			 wc_group_id,
			 is_ot_premium
			 )
      SELECT invoice_group_id,
             invoice_id,
             client_id,
			 timecard_header_id,
			 wc_group_id,
			 IIF(is_ot_premium = 1, 1, 0)
      FROM   (SELECT     inv_grp.invoice_group_id AS Invoice_Group_Id,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id,
						 tched.timecard_header_id,
						 inv_grp.Wc_Group_Id,
						 ISNULL(wcg.Is_Ot_Premium, 0) AS is_ot_premium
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
              LEFT JOIN Capspay.Tc_Timecard_Billing_Workers_Comp wc ON tched.timecard_header_id = wc.timecard_header_id
                                                              AND wc.is_deleted = 0
			  left JOIN Capspay.Cf_Wc_Code wcc
					ON wcc.Wc_Code_Id = wc.Wc_Code_Id
			  left JOIN [CapsPay].[Cf_Wc_Group] wcg
					ON inv_grp.Wc_Group_Id = wcg.Wc_Group_Id
					and wcg.is_deleted = 0
			  left JOIN [CapsPay].[Cf_Wc_State] wcs
					ON wc.Wc_state_Id = wcs.Wc_state_Id
					AND wcs.is_deleted = 0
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
                               OR (wc.work_date >= @P_Work_Date_From
                                   AND wc.work_date <= @P_Work_Date_To))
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
						 ) k
      WHERE k.Timecard_Header_Id is not null
      GROUP BY k.Invoice_Group_Id, k.Invoice_Id, k.Client_Id, k.timecard_header_id, k.Wc_Group_Id, k.is_ot_premium; -- , k.wc_code_id, k.sub_wc_code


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

	  INSERT INTO #tResults (timecard_header_id, [Work State], [Work Country], [Monopolistic WCI Subject Wages], [Non-monopolistic WCI Subject Wages], [Total WCI Subject Wages], [Foreign WCI Subject Wages], [WC Code], [WC Sub Code], [amount], [amount_billed_on], [WC Classification], [WCI Pay Codes], [wc_wage_limit], [record_type])
	  SELECT wci_wages.timecard_header_id,
	    wci_wages.work_state,
		wci_wages.Country,
		case when wci_wages.Work_State in ('ND', 'OH', 'WA', 'WY') and wci_wages.country = 'US' then wci_wages.amount_billed_on else 0 end as monopolistic_state_wages,
		case when wci_wages.Work_State in ('ND', 'OH', 'WA', 'WY') and wci_wages.country = 'US' then 0 else wci_wages.amount_billed_on end as nonmonopolistic_state_wages,
		wci_wages.amount_billed_on,
		case 
			when wci_wages.sub_wc_code like '%F'
				OR wci_wages.sub_wc_code like '%FDC1'
				OR wci_wages.sub_wc_code like '%HF'
				OR wci_wages.sub_wc_code like '%PF'
				OR wci_wages.sub_wc_code like '%SF'
				OR wci_wages.sub_wc_code like '%TF'
			then wci_wages.amount_billed_on 
			when wci_wages.country != 'US'
			then wci_wages.amount_billed_on 
			else 0 
			end 
		as foreign_wci_wages,
		wci_wages.wc_code,
	    wci_wages.sub_wc_code,
	    wci_wages.amount,
		wci_wages.amount_billed_on,
		wci_wages.[wc classification],
		CONCAT('WCI', ISNULL(wci_wages.work_state, '')) AS pay_code,
		wci_wages.Limit,
		'BILLING'
	   FROM 
	  (SELECT t.timecard_header_id, SUM(wc.amount) amount, SUM(wc.amount_billed_on) amount_billed_on, isnull(wc.Work_State, '') AS work_state, isnull(wc.state, '') as state, isnull(wc.Country, '') as country, ISNULL(wcc.Wc_Code, '') wc_code, ISNULL(wcs.sub_wc_code, '')  sub_wc_code, ISNULL(wcc.Description, '') AS [wc classification], max(isnull(wcs.Limit, 0)) as limit
	  FROM #tmpkeys t
	  JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
	  ON t.timecard_header_id = wc.timecard_header_id
		AND wc.is_deleted = 0
	  JOIN Capspay.Cf_Wc_Code wcc
	  ON wcc.Wc_Code_Id = wc.Wc_Code_Id
	  INNER JOIN [CapsPay].[Cf_Wc_Group] wcg
	  ON t.Wc_Group_Id = wcg.Wc_Group_Id
	  and wcg.is_deleted = 0
	  INNER JOIN [CapsPay].[Cf_Wc_State] wcs
	  ON wc.Wc_state_Id = wcs.Wc_state_Id
	  AND wcs.is_deleted = 0
	  GROUP BY t.timecard_header_id, ISNULL(wcc.Wc_Code, ''), isnull(wc.Work_State, ''), isnull(wc.State, ''), isnull(wc.country, '') , ISNULL(wcs.sub_wc_code, ''), ISNULL(wcc.description, '')
	  ) wci_wages

	  SELECT t.timecard_header_id, SUM(wc.amount) amount, SUM(wc.amount_billed_on) amount_billed_on, isnull(wc.Work_State, '') AS work_state, isnull(wc.state, '') as state, isnull(wc.Country, '') as country, ISNULL(wcc.Wc_Code, '') wc_code, ISNULL(wcs.sub_wc_code, '')  sub_wc_code, ISNULL(wcc.Description, '') AS [wc classification],
	  concat('WCI', isnull(wc.Work_State, '')) as pay_code,
	  max(wcs.Limit) as wc_wage_limit
	  INTO #wci_list
	  FROM #tmpkeys t
	  JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
	  ON t.timecard_header_id = wc.timecard_header_id
		AND wc.is_deleted = 0
	  JOIN Capspay.Cf_Wc_Code wcc
	  ON wcc.Wc_Code_Id = wc.Wc_Code_Id
	  INNER JOIN [CapsPay].[Cf_Wc_Group] wcg
	  ON t.Wc_Group_Id = wcg.Wc_Group_Id
	  and wcg.is_deleted = 0
	  INNER JOIN [CapsPay].[Cf_Wc_State] wcs
	  ON wc.Wc_state_Id = wcs.Wc_state_Id
	  AND wcs.is_deleted = 0
	  GROUP BY t.timecard_header_id, ISNULL(wcc.Wc_Code, ''), isnull(wc.Work_State, ''), isnull(wc.State, ''), isnull(wc.country, '') , ISNULL(wcs.sub_wc_code, ''), ISNULL(wcc.description, '')
	  

	 select distinct k.timecard_header_id, et.employee_type 
	 into #tmpTC_Tax_Waiver 
	 from #tmpkeys k
	 join capspay.tc_timecard_header tch
	 on k.timecard_header_id = tch.Timecard_Header_Id
	 and tch.is_deleted = 0
	 join capspay.Eo_Eor_Employee ee
	 on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	 and ee.is_deleted = 0
	 join capspay.Aa_Employee_Type et
	 on ee.Employee_Type_Id = et.Employee_Type_Id
	 and et.Is_Deleted = 0
	 and et.Is_Exempt_Fica = 1
	 and et.Employee_Type != 'CORP'

	  INSERT INTO #tResults (timecard_header_id, [Total Gross Wages], [Foreign Earnings], [Work State], [Work Country], [amount], [amount_billed_on], [Corporation Earnings], [Non-subject WCI Reduction], [Subject Reimbursements], [Overtime WCI Reduction], [record_type])
	  SELECT taxable_wages.timecard_header_id,
	    taxable_wages.g_gross,
		taxable_wages.foreign_gross,
	    taxable_wages.work_state,
		taxable_wages.work_country,
		taxable_wages.g_gross,
		taxable_wages.g_gross,
		case when Employee_Type = 'CORP' then taxable_wages.g_gross else 0 end as corp_earnings,
		case when taxable_wages.is_expense = 1 and taxable_wages.Is_Taxable = 0 then g_gross else 0 end as nonsubject_reimbursements, 
		case when taxable_wages.is_expense = 1 and taxable_wages.Is_Taxable = 1 then g_gross else 0 end as reimbursements, 
		case when taxable_wages.Is_Overtime_Pay = 1 then (ISNULL(g_gross, 0) - ISNULL(Compable_Amount, 0)) else 0 end as overtimepay, 
		'GROSS'
	  FROM 
	  (-- select * from capspay.su_location where is_deleted = 0;  select * from capspay.cl_project_location where is_deleted = 0
		SELECT t.timecard_header_id, 
		case when COALESCE(ltrim(rtrim(isnull(sloc.country, NULL))), ltrim(rtrim(isnull(ploc.Country, '')))) != 'US' THEN (tcg.g_gross) else 0 end as foreign_gross,
		COALESCE(
		case when len(ltrim(rtrim(isnull(tcg.work_state, '')))) = 0 then null else tcg.work_state end,
		case when len(ltrim(rtrim(isnull(sloc.Loc_State, '')))) = 0 then null else sloc.Loc_State end, 
		case when len(ltrim(rtrim(isnull(ploc.State, '')))) = 0 then null else ploc.state end , 
		case when len(ltrim(rtrim(isnull(sloc2.Loc_State, '')))) = 0 then null else sloc2.Loc_State end, 
		case when len(ltrim(rtrim(isnull(ploc2.State, '')))) = 0 then null else ploc2.state end
		)
		as work_state, 
		COALESCE(sloc.country, ploc.Country) as work_country,
		(tcg.g_gross) g_gross,
        CASE
		    WHEN tcg.Is_Compable = 0 THEN
				0
            WHEN ISNULL(t.is_ot_premium, 0) = 0 THEN
                ISNULL(tcg.g_gross, 0)
            WHEN tcg.is_expense = 1 THEN
                ISNULL(tcg.g_gross, 0)
            WHEN tcg.actual_work_hours = 0
                    AND tcg.g_hours = 0 THEN
                ISNULL(tcg.g_gross, 0)
            WHEN tcg.pay_type = '940'
                    OR tcg.pay_type = '47' THEN
                ISNULL(tcg.g_gross, 0)
            WHEN tcg.pay_type = '950' THEN
                (ISNULL(tcg.g_gross, 0) * 0.666667)
            WHEN tcg.pay_rate = tcg.hourly_pay_rate
                    AND tch.rate_units = 'D'
                    AND ISNULL(tch.timecard_type_id, 0) != 5
                    AND tcg.scale = 1 THEN
                ISNULL(tcg.g_gross, 0)
            WHEN tch.rate_units = 'W'
                    AND tcg.actual_work_hours = 1
                    AND ISNULL(tch.timecard_type_id, 0) != 5 THEN
                ISNULL(tcg.g_gross, 0)
            WHEN tcg.actual_work_hours > 0 THEN
                ROUND((tcg.actual_work_hours * tcg.hourly_pay_rate), 2)
            WHEN tcg.scale = 1 THEN
                ISNULL(tcg.g_gross, 0)
            WHEN tcg.scale > 1 THEN
                (ISNULL(tcg.g_gross, 0) / tcg.scale)
            ELSE
                (ISNULL(tcg.g_hours, 0) * tcg.hourly_pay_rate)
            END AS Compable_Amount,
		et.Employee_Type,
		tcg.Is_Taxable,
		tcg.Is_Expense,
		pt.Is_Overtime_Pay
	  FROM #tmpkeys t
	  JOIN capspay.tc_timecard_header tch
	  on t.timecard_header_id = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN CapsPay.vw_tc_timecard_gross tcg
	  ON t.timecard_header_id = tcg.timecard_header_id
		AND tcg.is_deleted = 0
	  JOIN Capspay.pr_pay_type pt
	  on  tcg.pay_type_id = pt.pay_type_id
	  and pt.is_deleted = 0
	  JOIN capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = tch.eor_employee_id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  join capspay.em_occupation occ
	  on occ.Occupation_Id = tch.Occupation_Id
	  and occ.is_deleted = 0
	  join capspay.Hg_Schedule_Occupation hsco 
	  on hsco.Schedule_Occupation_Id = coalesce(tcg.Schedule_Occupation_Id, occ.schedule_occupation_id)
	  and hsco.is_deleted = 0
	  LEFT JOIN capspay.Su_Location sloc
	  on tcg.Location_Id = sloc.Location_Id
	  LEFT JOIN capspay.Su_Location sloc2
	  on tch.Location_Id = sloc2.Location_Id
	  LEFT JOIN capspay.Cl_Project_Location ploc
	  on tcg.Project_Location_Id = ploc.Project_Location_Id
	  LEFT JOIN capspay.Cl_Project_Location ploc2
	  on tch.Project_Location_Id = ploc2.Location_Id
	  UNION ALL
		SELECT t.timecard_header_id, 
		case when COALESCE(ltrim(rtrim(isnull(sloc.country, NULL))), ltrim(rtrim(isnull(ploc.Country, '')))) != 'US' THEN (tce.Expense_Amount) else 0 end as foreign_gross,
		COALESCE(
		case when len(ltrim(rtrim(isnull(tce.work_state, '')))) = 0 then null else tce.work_state end,
		case when len(ltrim(rtrim(isnull(sloc.Loc_State, '')))) = 0 then null else sloc.Loc_State end, 
		case when len(ltrim(rtrim(isnull(ploc.State, '')))) = 0 then null else ploc.state end , 
		case when len(ltrim(rtrim(isnull(sloc2.Loc_State, '')))) = 0 then null else sloc2.Loc_State end, 
		case when len(ltrim(rtrim(isnull(ploc2.State, '')))) = 0 then null else ploc2.state end
		)
		as work_state, 
		COALESCE(sloc.country, ploc.Country) as work_country,
		(tce.Expense_Amount) g_gross,
		case when tce.Is_Compable = 1 then (tce.Expense_Amount) else 0 end as compable_amount,
		et.Employee_Type,
		tce.Is_Taxable,
		tce.Is_Expense,
		pt.Is_Overtime_Pay
	  FROM #tmpkeys t
	  JOIN capspay.tc_timecard_header tch
	  on t.timecard_header_id = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN CapsPay.vw_tc_expense tce
	  ON t.timecard_header_id = tce.timecard_header_id
		AND tce.is_deleted = 0
	  JOIN Capspay.pr_pay_type pt
	  on  tce.pay_type_id = pt.pay_type_id
	  and pt.is_deleted = 0
	  JOIN capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = tch.eor_employee_id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  join capspay.em_occupation occ
	  on occ.Occupation_Id = tch.Occupation_Id
	  and occ.is_deleted = 0
	  join capspay.Hg_Schedule_Occupation hsco 
	  on hsco.Schedule_Occupation_Id =  coalesce(tce.Schedule_Occupation_Id, occ.schedule_occupation_id)
	  and hsco.is_deleted = 0
	  LEFT JOIN capspay.Su_Location sloc
	  on tce.Location_Id = sloc.Location_Id
	  LEFT JOIN capspay.Su_Location sloc2
	  on tch.Location_Id = sloc2.Location_Id
	  LEFT JOIN capspay.Cl_Project_Location ploc
	  on tce.Project_Location_Id = ploc.Project_Location_Id
	  LEFT JOIN capspay.Cl_Project_Location ploc2
	  on tch.Project_Location_Id = ploc2.Location_Id
	  UNION ALL
		SELECT t.timecard_header_id, 
		case when COALESCE(ltrim(rtrim(isnull(sloc.country, NULL))), ltrim(rtrim(isnull(ploc.Country, '')))) != 'US' THEN (tco.Other_Pay_Total_Gross) else 0 end as foreign_gross,
		COALESCE(
		case when len(ltrim(rtrim(isnull(tco.work_state, '')))) = 0 then null else tco.work_state end,
		case when len(ltrim(rtrim(isnull(sloc.Loc_State, '')))) = 0 then null else sloc.Loc_State end, 
		case when len(ltrim(rtrim(isnull(ploc.State, '')))) = 0 then null else ploc.state end
		)
		as work_state, 
		COALESCE(sloc.country, ploc.Country) as work_country,
		(tco.Other_Pay_Total_Gross) g_gross,
		case when tco.Is_Compable = 1 then (tco.Other_Pay_Total_Gross) else 0 end as compable_amount,
		et.Employee_Type,
		tco.Is_Taxable,
		tco.Is_Expense,
		pt.Is_Overtime_Pay
	  FROM #tmpkeys t
	  JOIN capspay.tc_timecard_header tch
	  on t.timecard_header_id = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN CapsPay.vw_Tc_Other_Pay tco
	  ON t.timecard_header_id = tco.timecard_header_id
		AND tco.is_deleted = 0
	  join capspay.em_occupation occ
	  on occ.Occupation_Id = tch.Occupation_Id
	  and occ.is_deleted = 0
	  JOIN Capspay.pr_pay_type pt
	  on  tco.pay_type_id = pt.pay_type_id
	  and pt.is_deleted = 0
	  JOIN capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = tch.eor_employee_id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  join capspay.Hg_Schedule_Occupation hsco 
	  on hsco.Schedule_Occupation_Id = coalesce(tco.Schedule_Occupation_Id, occ.schedule_occupation_id)
	  and hsco.is_deleted = 0
	  LEFT JOIN capspay.Su_Location sloc
	  on tch.Location_Id = sloc.Location_Id
	  LEFT JOIN capspay.Cl_Project_Location ploc
	  on tch.Project_Location_Id = ploc.Project_Location_Id
	  ) taxable_wages

	 UPDATE f
	 SET f.[Tax Waiver] = f.[Total Gross Wages]
	 FROM #tResults f
	 JOIN #tmpTC_Tax_Waiver N
	 on f.timecard_header_id = n.timecard_header_id;




		

	  INSERT INTO #tResults (timecard_header_id, [Medicare (941) Subject Wages], [Work State], [Work Country], [amount], [amount_billed_on], [Corporation Earnings], [Subject Reimbursements], [record_type])
	  SELECT medicare_wages.timecard_header_id, wages, medicare_wages.state, medicare_wages.country, medicare_wages.amount, medicare_wages.wages, 0, 0, 'MEDICARE_WAGES'
	  FROM 
	  (SELECT t.timecard_header_id, SUM(amount) AS amount, SUM(amount_calculated_on) AS wages, ISNULL(tax.State, '') AS state, ISNULL(tax.Country, 'US') country
	  FROM #tmpkeys t
	  JOIN CapsPay.ps_eor_tax tax
	  ON t.timecard_header_id = tax.timecard_header_id
	  and tax.is_deleted = 0
	  JOIN
	  (SELECT tax_type_id FROM capspay.pr_tax_type where is_deleted = 0 and is_fed = 1 and is_employer = 0 and tax_type = '00-000-0000-MEDI-000') medicare
	  ON tax.tax_type_id = medicare.Tax_Type_Id
	  GROUP BY t.timecard_header_id, isnull(tax.state, ''), isnull(tax.Country, 'US')
	  ) medicare_wages

	  SELECT [timecard_header_id], [work state], [work country], sum([Total Gross Wages])  [Total Gross Wages]
	  INTO #medicare_hack
	  from #tresults 
	  where record_type = 'GROSS'
	  group by [timecard_header_id], [Work State], [Work Country]
	  order by [timecard_header_id], sum([Total Gross Wages]) 

	  UPDATE t
	  SET t.[Work State] = h.[Work State]
	  from #tResults t
	  join #medicare_hack h
	  on t.timecard_header_id = h.timecard_header_id
	  and t.Record_Type = 'MEDICARE_WAGES';

			INSERT INTO #tResults (timecard_header_id, [Cafeteria Plans], [Work State], [Work Country], [amount], [amount_billed_on], [record_type])
			select k.timecard_header_id, tcd.Amount, coalesce(ploc.State, sloc.loc_state, '') AS loc_state, COALESCE(ploc.Country, sloc.country, '') AS country, tcd.Amount, tcd.Amount_Calculated_On, 'S125'
			FROM #tmpkeys k
            JOIN       CapsPay.Tc_Timecard_Header tch ON k.timecard_header_id = tch.timecard_header_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Deduction tcd (NOLOCK) ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                                                            AND tcd.is_not_taken = 0
            JOIN       CapsPay.Pr_Deduction_Type dt (NOLOCK) ON tcd.deduction_type_id = dt.deduction_type_id
                                                       AND dt.is_deleted = 0
            JOIN       CapsPay.Pr_Deduction_Class dc (NOLOCK) ON dt.deduction_class_id = dc.deduction_class_id
            JOIN       CapsPay.Eo_Eor_Employee ee (NOLOCK) ON ee.eor_employee_id = tch.eor_employee_id
                                                     AND ee.is_deleted = 0
            LEFT JOIN       capspay.Cl_Project_Location ploc (NOLOCK) on ploc.Project_Location_Id = tch.Project_Location_Id
			                                         AND ploc.Is_Deleted=0
            LEFT JOIN       capspay.Su_Location sloc (NOLOCK) on sloc.Location_Id = tch.Location_Id
			                                         AND sloc.Is_Deleted=0
            LEFT JOIN		Capspay.Eo_Eor_Employee_Master emp_master (NOLOCK) ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE      dc.Description = 'S125'
			order by tch.Batch_Id



	  UPDATE t
	  SET [Employee SSN] = LEFT(ISNULL(eem.SSN, ''), 10),
	  [Corp ID] = ISNULL(corp.fed_id, ''),
	  [Employee Name] = CONCAT(ISNULL(eem.last_name, ''), ',', SPACE(1), ISNULL(eem.first_name, ''), SPACE(1), ISNULL(eem.middle_initial, '')),
--	  [WC Classification] = pe.wcomp_type_code,
	  [Hire State] = COALESCE(CASE WHEN ee_eor.corp_code = 'PAI' THEN paddr.state ELSE NULL END,
								CASE WHEN LEN(LTRIM(tcloc.Loc_State)) > 0 THEN tcloc.Loc_State ELSE NULL END,
								CASE WHEN LEN(LTRIM(tcloc.State)) > 0 THEN tcloc.state  ELSE NULL END,
								'' 
								),
	  [Resident State] = ISNULL(paddr.state, ''),
	  [Resident Country] = ISNULL(paddr.country, ''),
	  --[Work State] = COALESCE(CASE WHEN LEN(LTRIM(tcloc.Loc_State)) = 0 THEN NULL ELSE tcloc.Loc_State END,
			--			      CASE WHEN LEN(LTRIM(tcloc.State)) = 0 THEN NULL ELSE tcloc.state END,
			--				  CASE WHEN LEN(LTRIM(peloc.Loc_State)) = 0 THEN NULL ELSE peloc.Loc_State END, 
			--				  CASE WHEN LEN(LTRIM(peloc.state)) = 0 THEN NULL ELSE peloc.state END, 
			--				  ''),
	  --[Work Country] = COALESCE(CASE WHEN LEN(LTRIM(tcloc.Country)) = 0 THEN NULL ELSE tcloc.Country END,
			--				  CASE WHEN LEN(LTRIM(tcloc.Loc_Code)) = 0 THEN NULL ELSE tcloc.Loc_Code END),
	  [ProdCo #] = cli.CC_ProdCo,
	  [Production Company Name] = LEFT(cli.client_name, 100),
	  [Project #] = proj.CC_Project,
	  [Project Name] = LEFT(proj.proj_name, 100),
      eor_employee_id = tch.Eor_Employee_Id,
	  [Payroll Company] = eor.Corp_Code
	  FROM #tResults t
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
	  JOIN CapsPay.aa_eor ee_eor 
	  ON ee.eor_id = ee_eor.eor_id
	  and eor.is_deleted = 0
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

	  UPDATE t
	  SET t.[WC Code] = wci.wc_code,
	  t.[WC Sub Code] = wci.sub_wc_code,
	  t.[wc Classification] = wci.[wc classification],
	  t.[wci pay codes] = wci.pay_code
--	  select t.*
	  FROM #tResults t
	  JOIN #wci_list wci
	  on t.timecard_header_id = wci.timecard_header_id
	  and t.[Work State] = wci.work_state
	  AND ISNULL(t.[WC Code], '') = ''

	  UPDATE t
	  SET t.[WC Code] = wci.wc_code,
	  t.[WC Sub Code] = wci.sub_wc_code,
	  t.[wc Classification] = wci.[wc classification],
	  t.[wci pay codes] = wci.pay_code
	  FROM #tResults t
	  JOIN #wci_list wci
	  on t.timecard_header_id = wci.timecard_header_id
	  AND ISNULL(t.[WC Code], '') = ''

      --  --------------------------
      --  final resultset
      --  --------------------------
INSERT INTO #tResultsFinal (
[Payroll Company], 
[Employee SSN], 
[Corp ID], 
[Employee Name], 
[WC Classification], 
[WC Code], 
[WC Sub Code], 
[Hire State], 
[Resident State], 
[Resident Country], 
[Work State], 
[Work Country], 
[ProdCo #], 
[Production Company Name], 
[Project #], 
[Project Name], 
[WCI Pay Codes], 
[Supplemental WCI Pay Codes], 
[Medicare (941) Subject Wages], 
[Cafeteria Plans], 
[Corporation Earnings], 
[N-Corp Earnings], 
[Foreign Earnings], 
[ITIDN Earnings], 
[Pending SSN Earnings], 
[Tax Waiver], 
[Total Gross Wages], 
[Variance 941 to Gross], 
[Self Insured Reduction], 
[Overtime WCI Reduction], 
[Over Limit WCI Reduction], 
[Non-subject WCI Reduction], 
[Subject Reimbursements], 
[Total WCI Subject Wages], 
[Variance WCI Subject to Gross], 
[Monopolistic WCI Subject Wages], 
[Non-monopolistic WCI Subject Wages], 
[Foreign WCI Subject Wages],
[wc_wage_limit])
SELECT
[Payroll Company], 
[Employee SSN], 
[Corp ID], 
[Employee Name], 
[WC Classification], 
[WC Code], 
[WC Sub Code], 
[Hire State], 
[Resident State], 
[Resident Country], 
[Work State], 
[Work Country], 
[ProdCo #], 
[Production Company Name], 
[Project #], 
[Project Name], 
[WCI Pay Codes], 
[Supplemental WCI Pay Codes], 
SUM([Medicare (941) Subject Wages]), 
SUM([Cafeteria Plans]), 
SUM([Corporation Earnings]), 
SUM([N-Corp Earnings]), 
SUM([Foreign Earnings]), 
SUM([ITIDN Earnings]), 
SUM([Pending SSN Earnings]), 
SUM([Tax Waiver]), 
SUM([Total Gross Wages]), 
SUM([Variance 941 to Gross]), 
SUM([Self Insured Reduction]), 
SUM([Overtime WCI Reduction]), 
SUM([Over Limit WCI Reduction]), 
SUM([Non-subject WCI Reduction]), 
SUM([Subject Reimbursements]), 
SUM([Total WCI Subject Wages]), 
SUM([Variance WCI Subject to Gross]), 
SUM([Monopolistic WCI Subject Wages]), 
SUM([Non-monopolistic WCI Subject Wages]), 
SUM([Foreign WCI Subject Wages]),
MAX(wc_wage_limit) as wc_wage_limit
FROM #tResults
GROUP BY 
[Payroll Company], 
[Employee Name], 
[WC Classification], 
[Hire State], 
[Resident State], 
[Resident Country], 
[Work State], 
[Work Country], 
[WC Code], 
[WC Sub Code], 
[Employee SSN],
[Corp ID], 
[ProdCo #], 
[Production Company Name], 
[Project #], 
[Project Name], 
[WCI Pay Codes], 
[Supplemental WCI Pay Codes],
[Work Country]
ORDER BY [Payroll Company], 
[Employee Name], 
[WC Classification], 
[Hire State], 
[Resident State], 
[Resident Country], 
[Work State], 
[Work Country], 
[WC Code], 
[WC Sub Code], 
[Employee SSN],
[Corp ID], 
[ProdCo #], 
[Production Company Name], 
[Project #], 
[Project Name], 
[WCI Pay Codes], 
[Supplemental WCI Pay Codes];


UPDATE #tResultsFinal
SET [Self Insured Reduction] = ISNULL([Total Gross Wages], 0) - ISNULL([Non-subject WCI Reduction], 0)
WHERE ISNULL([Total WCI Subject Wages], 0) = 0;

UPDATE #tResultsFinal
SET [Variance 941 to Gross] = ISNULL([Total Gross Wages], 0) - ISNULL([Medicare (941) Subject Wages], 0);

UPDATE #tResultsFinal
SET [Variance WCI Subject to Gross] = ISNULL([Total Gross Wages], 0) - ISNULL([Total WCI Subject Wages], 0);

UPDATE #tResultsFinal
SET [Over Limit WCI Reduction] = ISNULL([Total Gross Wages], 0) - ISNULL([wc_wage_limit], 0)
WHERE ISNULL([wc_wage_limit], 0) != 0
AND ISNULL([Total Gross Wages], 0) > ISNULL([wc_wage_limit], 0);

        INSERT INTO #tExport
               (record_order,
                data_record)
        SELECT 1 AS Record_order,
CONCAT(@Str_Field_Delimiter_Fterm,
'Payroll Company', @p_field_delimiter,
'Employee SSN', @p_field_delimiter,
'Corp ID', @p_field_delimiter,
'Employee Name', @p_field_delimiter,
'WC Classification', @p_field_delimiter,
'WC Code', @p_field_delimiter,
'Sub WC Code', @p_field_delimiter,
'Hire State', @p_field_delimiter,
'Resident State', @p_field_delimiter,
'Resident Country', @p_field_delimiter,
'Work State', @p_field_delimiter,
'Work Country', @p_field_delimiter,
'ProdCo #', @p_field_delimiter,
'Production Company Name', @p_field_delimiter,
'Project #', @p_field_delimiter,
'Project Name', @p_field_delimiter,
'WCI Pay Codes', @p_field_delimiter,
'Supplemental WCI Pay Codes', @p_field_delimiter,
'Medicare (941) Subject Wages', @p_field_delimiter,
'Cafeteria Plans', @p_field_delimiter,
'Corporation Earnings', @p_field_delimiter,
'N-Corp Earnings', @p_field_delimiter,
'Foreign Earnings', @p_field_delimiter,
'ITIDN Earnings', @p_field_delimiter,
'Pending SSN Earnings', @p_field_delimiter,
'Tax Waiver', @p_field_delimiter,
'Total Gross Wages', @p_field_delimiter,
'Variance 941 to Gross', @p_field_delimiter,
'Self Insured Reduction', @p_field_delimiter,
'Overtime WCI Reduction', @p_field_delimiter,
'Over Limit WCI Reduction', @p_field_delimiter,
'Non-subject WCI Reduction', @p_field_delimiter,
'Subject Reimbursements', @p_field_delimiter,
'Total WCI Subject Wages', @p_field_delimiter,
'Variance WCI Subject to Gross', @p_field_delimiter,
'Monopolistic WCI Subject Wages', @p_field_delimiter,
'Non-monopolistic WCI Subject Wages', @p_field_delimiter,
'Foreign WCI Subject Wages', @Str_Field_Delimiter_Fterm);

        INSERT INTO #tExport
               (record_order,
                data_record)
        SELECT 2 AS Record_order,
CONCAT(@Str_Field_Delimiter_Fterm,
[Payroll Company], @p_field_delimiter,
[Employee SSN], @p_field_delimiter,
[Corp ID], @p_field_delimiter,
[Employee Name], @p_field_delimiter,
[WC Classification], @p_field_delimiter,
[WC Code], @p_field_delimiter,
[WC Sub Code], @p_field_delimiter,
[Hire State], @p_field_delimiter,
[Resident State], @p_field_delimiter,
[Resident Country], @p_field_delimiter,
STRING_AGG([Work State], ', ') WITHIN GROUP (ORDER BY [Work State]), @p_field_delimiter,
STRING_AGG([Work Country], ', '), @p_field_delimiter,
[ProdCo #], @p_field_delimiter,
[Production Company Name], @p_field_delimiter,
[Project #], @p_field_delimiter,
[Project Name], @p_field_delimiter,
STRING_AGG([WCI Pay Codes], ', '),  @p_field_delimiter,
STRING_AGG([Supplemental WCI Pay Codes], ', '),  @p_field_delimiter,
SUM([Medicare (941) Subject Wages]), @p_field_delimiter,
SUM([Cafeteria Plans]), @p_field_delimiter,
SUM([Corporation Earnings]), @p_field_delimiter,
SUM([N-Corp Earnings]), @p_field_delimiter,
SUM([Foreign Earnings]), @p_field_delimiter,
SUM([ITIDN Earnings]), @p_field_delimiter,
SUM([Pending SSN Earnings]), @p_field_delimiter,
SUM([Tax Waiver]), @p_field_delimiter,
SUM([Total Gross Wages]), @p_field_delimiter,
SUM([Variance 941 to Gross]), @p_field_delimiter,
SUM([Self Insured Reduction]), @p_field_delimiter,
SUM([Overtime WCI Reduction]), @p_field_delimiter,
SUM([Over Limit WCI Reduction]), @p_field_delimiter,
SUM([Non-subject WCI Reduction]), @p_field_delimiter,
SUM([Subject Reimbursements]), @p_field_delimiter,
SUM([Total WCI Subject Wages]), @p_field_delimiter,
SUM([Variance WCI Subject to Gross]), @p_field_delimiter,
SUM([Monopolistic WCI Subject Wages]), @p_field_delimiter,
SUM([Non-monopolistic WCI Subject Wages]), @p_field_delimiter,
SUM([Foreign WCI Subject Wages]), @Str_Field_Delimiter_Fterm)
FROM #tResultsFinal
GROUP BY 
[Payroll Company], 
[Employee Name], 
[WC Classification], 
[Hire State], 
[Resident State], 
[Resident Country], 
-- [Work State], 
[Work Country], 
[WC Code], [WC Sub Code], 
[Employee SSN],[Corp ID], 
[ProdCo #], 
[Production Company Name], 
[Project #], 
[Project Name]
-- ,[WCI Pay Codes], 
-- [Supplemental WCI Pay Codes]
ORDER BY [Payroll Company], 
[Employee Name], 
[WC Classification], 
[Hire State], 
[Resident State], 
[Resident Country], 
-- [Work State], [Work Country], 
[WC Code], [WC Sub Code], 
[Employee SSN],[Corp ID], 
[ProdCo #], 
[Production Company Name], 
[Project #], 
[Project Name]
-- ,[WCI Pay Codes], 
-- [Supplemental WCI Pay Codes];


		SELECT data_record FROM #tExport ORDER BY record_order, rec_id;
      ----------------------------------------------------------------------------------------------------
      -- Drop temp tables

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tResults') IS NOT NULL
        DROP TABLE #tResults;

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

      IF OBJECT_ID('tempdb..#tmpTC_No_WC') IS NOT NULL
        DROP TABLE #tmpTC_No_WC;

      IF OBJECT_ID('tempdb..#tmpTC_Tax_Waiver') IS NOT NULL
        DROP TABLE #tmpTC_Tax_Waiver;

      IF OBJECT_ID('tempdb..#wci_list') IS NOT NULL
        DROP TABLE #wci_list;

      IF OBJECT_ID('tempdb..#medicare_hack') IS NOT NULL
        DROP TABLE #medicare_hack;

  ----------------------------------------------------------------------------------------------------	  
END
