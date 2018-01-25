SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [CapsPay].[rp_dga_vacation] @pOffice             VARCHAR(50),
                                        @pClient_from        VARCHAR(50),
                                        @pClient_to          VARCHAR(50),
                                        @pUnion_from         VARCHAR(50),
                                        @pUnion_to           VARCHAR(50),
                                        @pContract_from      VARCHAR(50),
                                        @pContract_to        VARCHAR(50),
                                        @pProject_from       VARCHAR(50),
                                        @pProject_to         VARCHAR(50),
                                        @pInvoice_from       VARCHAR(50),
                                        @pInvoice_to         VARCHAR(50),
                                        @pBatch_from         VARCHAR(50),
                                        @pBatch_to           VARCHAR(50),
                                        @pInvoiceDate_from   VARCHAR(50),
                                        @pInvoiceDate_to     VARCHAR(50),
                                        @pCheckDate_from     VARCHAR(50),
                                        @pCheckDate_to       VARCHAR(50),
                                        @pLiquidatedDamages  DECIMAL(6, 2),
                                        @pDepositCheckNumber VARCHAR(50),
                                        @pPreparedBy         VARCHAR(50),
                                        @pUserId             BIGINT,
                                        @peor                BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  /*

USE [Caps_Pay_Payroll_Dev_Redesign]
GO

DECLARE @RC int
DECLARE @pOffice varchar(50)
DECLARE @pClient_from varchar(50)
DECLARE @pClient_to varchar(50)
DECLARE @pUnion_from varchar(50) = N'731,734,937'
DECLARE @pUnion_to varchar(50) = N'731,734,937'
DECLARE @pContract_from varchar(50)
DECLARE @pContract_to varchar(50)
DECLARE @pProject_from varchar(50)
DECLARE @pProject_to varchar(50)
DECLARE @pInvoice_from varchar(50)
DECLARE @pInvoice_to varchar(50)
DECLARE @pBatch_from varchar(50)
DECLARE @pBatch_to varchar(50)
DECLARE @pInvoiceDate_from varchar(50)
DECLARE @pInvoiceDate_to varchar(50)
DECLARE @pCheckDate_from varchar(50) = '2016-09-25'
DECLARE @pCheckDate_to varchar(50) = '2016-10-01'
DECLARE @pLiquidatedDamages decimal(6,2)
DECLARE @pDepositCheckNumber varchar(50)
DECLARE @pPreparedBy varchar(50) = 'Tom Gaida'
DECLARE @pUserId bigint = 707
DECLARE @peor bigint = 1

-- TODO: Set parameter values here.

EXECUTE @RC = [CapsPay].[rp_dga_vacation] 
   @pOffice
  ,@pClient_from
  ,@pClient_to
  ,@pUnion_from
  ,@pUnion_to
  ,@pContract_from
  ,@pContract_to
  ,@pProject_from
  ,@pProject_to
  ,@pInvoice_from
  ,@pInvoice_to
  ,@pBatch_from
  ,@pBatch_to
  ,@pInvoiceDate_from
  ,@pInvoiceDate_to
  ,@pCheckDate_from
  ,@pCheckDate_to
  ,@pLiquidatedDamages
  ,@pDepositCheckNumber
  ,@pPreparedBy
  ,@pUserId
  ,@peor
GO


	  */
      --  check parameters/variables
      -- Development
      DECLARE @SWGV_reportTitle Varchar(500)
      DECLARE @SWGV_DGAname Varchar(8000)
      DECLARE @SWGV_DGAaddress Varchar(8000)
	  DECLARE @Sql NVARCHAR(Max);

      IF isnull(@peor, '') = '' -- running from CR, not Application
        BEGIN
            SET @pOffice = NULL
            SET @pClient_from = NULL
            SET @pClient_to = NULL
            SET @pUnion_from = NULL
            SET @pUnion_to = NULL
            SET @pContract_from = NULL
            SET @pContract_to = NULL
            SET @pProject_from = NULL
            SET @pProject_to = NULL
            SET @pInvoice_from = '1000421457'
            SET @pInvoice_to = '1000421457'
            SET @pBatch_from = NULL
            SET @pBatch_to = NULL
            SET @pInvoiceDate_from = '2014-04-06'
            SET @pInvoiceDate_to = '2014-04-12'
            SET @pCheckDate_from = NULL
            SET @pCheckDate_to = NULL
            SET @pPreparedBy = 'Test Preparer'
            SET @peor = '1'
            SET @pUserId =(SELECT Security_user_Id
                           FROM   [CapsPay].sys_security_user
                           WHERE  user_id = 'manusd'
                                  AND Is_Deleted = 0)
        END

	   --Handling empty string and zeoroes
	   IF @pOffice = ''
		  SET @pOffice = NULL;
	   IF @pClient_from = ''
		  SET @pClient_from = NULL;
	   IF @pClient_to = ''
		  SET @pClient_to = NULL;
	   IF @pUnion_from = ''
		  SET @pUnion_from = NULL;
	   IF @pUnion_to = ''
		  SET @pUnion_to = NULL;
	   IF @pContract_from = ''
		  SET @pContract_from = NULL;
	   IF @pContract_to = ''
		  SET @pContract_to = NULL;
	   IF @pProject_from = ''
		  SET @pProject_from = NULL;
	   IF @pProject_to = ''
		  SET @pProject_to = NULL;
	   IF @pInvoice_from = ''
		  SET @pInvoice_from = NULL;
	   IF @pInvoice_to = ''
		  SET @pInvoice_to = NULL;
	   IF @pBatch_from = ''
		  SET @pBatch_from = NULL;
	   IF @pBatch_to = ''
		  SET @pBatch_to = NULL;
	   IF @pInvoiceDate_from = ''
		  SET @pInvoiceDate_from = NULL;
	   IF @pInvoiceDate_to = ''
		  SET @pInvoiceDate_to = NULL;
	   IF @pCheckDate_from = ''
		  SET @pCheckDate_from = NULL;
	   IF @pCheckDate_to = ''
		  SET @pCheckDate_to = NULL;
	   IF CONVERT(VARCHAR(MAX), @pLiquidatedDamages) = ''
		  SET @pLiquidatedDamages = NULL;
	   IF @pDepositCheckNumber = ''
		  SET @pDepositCheckNumber = NULL;

	   --Handling empty to parameter
	   IF @pInvoice_to IS NULL SET @pInvoice_to=@pInvoice_from
        IF @pBatch_to IS NULL SET @pBatch_to=@pBatch_from

      -- Temp tables
      --	tables created in called SP
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
        DROP TABLE #generic_union_keys

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data

      --	local tables
      IF OBJECT_ID('tempdb..#tmpAddr') IS NOT NULL
        DROP TABLE #tmpaddr

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      
        CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        )

      SET @Sql='INSERT INTO #tmp_union_local_id Select '
               + REPLACE(@pUnion_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql
	  

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@pContract_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


	  If Object_id('tempdb..#treport') is not null
	     Drop Table #treport

      CREATE TABLE #treport
        (
           cinvno             VARCHAR(20),
           idTimecard_header  BIGINT,
           ccompany           VARCHAR(150),
           cphone1            VARCHAR(150),
           cjobname           VARCHAR(150),
           cdescript          VARCHAR(150),
           caddress           VARCHAR(250),
           clname             VARCHAR(50),
           cfname             VARCHAR(50),
           cssn               VARCHAR(20),
           vac_or_cop         CHAR(1),
           dworkstart         DATETIME,
           dworkend           DATETIME,
           ndays              INT,
           cperfcode          VARCHAR(50),
           npaid              DECIMAL(18, 2),
           hp_rate            DECIMAL(18, 4),
           nF010amt           DECIMAL(18, 2),
           is_basic_agreement INT,
           reportTitle        VARCHAR(250),
           DGAname            VARCHAR(150),
           DGAaddress         VARCHAR(150)
        )

      SET @SWGV_reportTitle = 'Commercial Agreement' -- default to Commercial
      SET @SWGV_DGAname = 'Directors Guild of America Producer Pension and Health Plans Contributions Report: Vacation Pay'
      SET @SWGV_DGAaddress = '5055 Wilshire Boulevard, 6th Floor, Los Angeles, CA 90036'

      IF @peor IS NULL
        BEGIN
            SELECT cinvno,
                   idTimecard_header,
                   ccompany,
                   cphone1,
                   cjobname,
                   cdescript,
                   caddress,
                   clname,
                   cfname,
                   cssn,
                   vac_or_cop,
                   dworkstart,
                   dworkend,
                   ndays,
                   cperfcode,
                   npaid,
                   hp_rate,
                   nF010amt,
                   0 AS is_basic_agreement,
                   'Commercial Agreement OR Basic Agreement/Freelance Live & Tape Television Agreement' AS reportTitle,
                   @SWGV_DGAname AS DGAname,
                   @SWGV_DGAaddress AS DGAaddress
            FROM   #treport

            RETURN
        END

      -- pay type IDs associated with DGA vac etc	  
	  If Object_id('tempdb..#payTypeIDs') is not null
	     Drop Table #payTypeIDs

      SELECT Pay_type_id,
             CASE
               WHEN description = 'DGA COMPLETION OF ASSIGNMENT' THEN
                 'C'
               ELSE
                 'V'
             END AS vac_or_cop
      INTO   #payTypeIDs
      FROM   [CapsPay].pr_pay_type
      WHERE  description IN('DGA VACATION', 'DGA COMPLETION OF ASSIGNMENT')
             AND Is_Deleted = 0

      --  ----------------------------------
      --  look for fringe transactions based
      --  on check date, invoice, batch...
      --  ----------------------------------
      --    tcHeader.startOfWeek,
      INSERT #treport
      SELECT inv.invoice_num AS cinvno,
             tcHeader.Timecard_Header_Id as idTimecard_header,
             cli.client_name AS ccompany,
             clAddr.phone1 AS cphone1,
             proj.proj_name AS cjobname,
             Max(Concat(isnull((office.Addr_City), ''), ', ',isnull((office.Addr_State), ''))) AS cdescript,
             Max(Concat(isnull((office.Addr_Line_1), ''),
			               (CASE WHEN (isnull((office.Addr_Line_2), '') = '')
			 			         THEN ', ' ELSE ' ' + office.Addr_Line_1 + ', ' END)
			 	   ,isnull((office.Addr_City), '') 
			 	   ,', ' 
			 	   ,isnull((office.Addr_State), '') 
			 	   ,' ' 
			 	   ,isnull(CONVERT(VARCHAR, office.Addr_Zip), '') 
			 	   ,' '
			 	   ,(CASE WHEN (isnull(office.Addr_Country, 'US') = 'US') 
			 	          THEN '' ELSE office.Addr_Country END))) AS caddress,
             isnull((ee_mast.last_name), '') AS clname,
             isnull((ee_mast.first_name), '') AS cfname,
             CASE
               WHEN LEN(isnull((ee_mast.SSN), '')) > 8 THEN
                 STUFF((STUFF(ee_mast.SSN, 4, 0, '-')), 7, 0, '-')
               ELSE
                 ee_mast.SSN
             END AS cssn,
             vac_or_cop,
             MIN(pcGross.work_start_date) AS dworkstart,
             MAX(pcGross.work_end_date) AS dworkend,
             COUNT(DISTINCT(CASE
                              WHEN pt.is_fringeable = 1 THEN
                                pcGross.work_start_date
                              ELSE
                                NULL
                            END)) AS ndays,
             isnull((hgScheduleOcc.occ_code), '') AS cperfcode,
             SUM(isnull(pcGross.g_gross, 0)) AS npaid,
             Max(isnull(billing.fringe_rate, 0)) AS hp_rate,
             SUM(isnull(fringe_amount, 0)) AS nF010amt,
             Max(isnull(lu.value_number, 0)) AS is_basic_agreement,
             Max(CASE
               WHEN isnull(lu.value_number, 0) = 1 THEN
                 'Basic Agreement/Freelance Live & Tape Television Agreement'
               ELSE
                 @SWGV_reportTitle
             END) AS reportTitle,
             Max(CASE
               WHEN isnull(lu.value_number, 0) = 1 THEN
                 'Directors Guild of America–Producer Pension and Health Plans Contributions Report: Vacation and Completion of Assignment Pay'
               ELSE
                 @SWGV_DGAname
             END) AS DGAname,
             @SWGV_DGAaddress AS DGAaddress
      FROM   [CapsPay].tc_fringe billing
             INNER JOIN [CapsPay].fr_fringe_line frLine ON billing.Fr_fringe_line_id = frLine.Fr_fringe_line_id
             INNER JOIN [CapsPay].fr_fringe_type frType ON frLine.Fr_Fringe_type_id = frType.Fr_Fringe_type_id
             INNER JOIN [CapsPay].tc_timecard_day tcDay ON billing.Timecard_header_id = tcDay.Timecard_header_id
                                                 AND billing.Timecard_day_id = tcDay.Timecard_day_id
                                                 AND tcDay.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_timecard_header tcHeader ON tcDay.Timecard_header_id = tcHeader.Timecard_header_id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN [CapsPay].pa_batch batch ON tcHeader.Batch_Id = batch.Batch_Id
                                          AND batch.Is_Deleted = 0
             INNER JOIN [CapsPay].pr_invoice inv ON batch.Invoice_Id = inv.Invoice_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN [CapsPay].pr_invoice_group inv_grp ON inv.Invoice_group_Id = inv_grp.Invoice_group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN [CapsPay].ax_office office ON batch.Office_Id = office.Office_Id
             INNER JOIN [CapsPay].cl_project proj ON batch.Project_Id = proj.Project_Id
             INNER JOIN [CapsPay].cl_client cli ON inv_grp.Client_Id = cli.Client_Id
             LEFT JOIN [CapsPay].cl_client_billing_contact clAddr ON cli.Client_Id = clAddr.Client_Id
                                                           AND clAddr.Is_Deleted = 0
                                                           AND clAddr.addr_type = 'P'
             INNER JOIN [CapsPay].tc_timecard_gross pcGross ON tcHeader.Timecard_header_Id = pcGross.Timecard_header_Id
                                                     AND tcDay.Timecard_day_Id = pcGross.Timecard_day_Id
                                                     AND pcGross.Is_Deleted = 0
             INNER JOIN [CapsPay].eo_eor_employee eor_emp ON tcHeader.eor_employee_id = eor_emp.eor_employee_id
			 INNER JOIN [CapsPay].eo_eor_employee_master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
             INNER JOIN [CapsPay].hg_schedule_occupation hgScheduleOcc ON COALESCE(pcGross.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
             INNER JOIN [CapsPay].hg_schedule hgSchedule ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
             INNER JOIN [CapsPay].hg_union_contract unCont ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
             INNER JOIN [CapsPay].ax_union_local unLocal ON unCont.Union_local_Id = unLocal.Union_Local_Id
             INNER JOIN [CapsPay].hg_contract cont ON unCont.Contract_Id = cont.Contract_Id
			 INNER JOIN [CapsPay].hg_contract_type ct on cont.Contract_Type_Id = ct.Contract_Type_Id
             INNER JOIN #payTypeIDs payType ON pcGross.Pay_type_Id = payType.Pay_type_Id
             LEFT JOIN [CapsPay].su_lookup lu ON lu.lookup_name = 'CONTRACT-TYPE'
                                       AND lu.value = ct.contract_type
			 INNER JOIN [CapsPay].pr_pay_type pt on payType.pay_type_id = pt.pay_type_id
      WHERE  inv_grp.eor_id = @peor
             AND inv_grp.is_sent_to_accounting = 1
             AND (@pInvoice_from IS NULL
                   OR (inv.invoice_num >= @pInvoice_from
                       AND inv.invoice_num <= @pInvoice_to))
             AND (@pBatch_from IS NULL
                   OR (batch.Batch_Id >= @pBatch_from
                       AND batch.Batch_Id <= @pBatch_to))
             AND (@pInvoiceDate_from IS NULL
                   OR (inv_grp.pay_date >= @pInvoiceDate_from
                       AND inv_grp.pay_date <= @pInvoiceDate_to))
             AND (@pCheckDate_from IS NULL
                   OR (inv_grp.pay_date >= @pCheckDate_from
                       AND inv_grp.pay_date <= @pCheckDate_to))
             AND (@pUnion_from IS NULL
                   OR (unLocal.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id))
			)
             AND (@pContract_from IS NULL
                   OR (cont.contract_id IN (SELECT contract_id
                                                          FROM   #tmp_contract_id))
				)
             AND office.Process_Center_Name = isnull(@pOffice, office.Process_Center_Name)
             AND (@pClient_from IS NULL
                   OR (cli.client_id IN (SELECT client_id
                                                          FROM   #tmp_client_id))

				   )
             AND (@pProject_from IS NULL
                   OR (proj.project_id IN (SELECT project_id
                                                          FROM   #tmp_project_id))
				   )
             AND (frLine.is_incl_holiday = 0
                  AND frLine.is_incl_gross = 0
                  AND frLine.is_incl_vacation = 1)
             --	AND frType.fringe_sub_type = 'H-P'
             AND billing.Is_Deleted = 0
      GROUP  BY
        inv.invoice_num,
        isnull((ee_mast.last_name), ''),
        isnull((ee_mast.first_name), ''),
        CASE
          WHEN LEN(isnull((ee_mast.SSN), '')) > 8 THEN
            STUFF((STUFF(ee_mast.SSN, 4, 0, '-')), 7, 0, '-')
          ELSE
            ee_mast.SSN
        END,
        isnull((hgScheduleOcc.occ_code), ''),
        vac_or_cop,
        inv.invoice_num,
        -- payCard.idTimecard_header,
		tcHeader.timecard_header_id,
        cli.client_name,
        clAddr.phone1,
        proj.proj_name --,@SWGV_DGAaddress

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      SELECT cinvno,
             Min(idTimecard_header) As idTimecard_header,
             ccompany,
             cphone1,
             cjobname,
             cdescript,
             caddress,
             clname,
             cfname,
             cssn,
             vac_or_cop,
             Min(dworkstart) As dworkstart,
             Max(dworkend) As dworkend,
             Sum(ndays) As ndays,
             cperfcode,
             Sum(npaid) As npaid,
             MIN(CONVERT(DECIMAL(18,2),hp_rate * 100)) AS hp_rate,
             Sum(nF010amt) As nF010amt,
             is_basic_agreement,
             reportTitle,
             DGAname,
             DGAaddress
      FROM   #treport
	  Group By cinvno,
             ccompany,
             cphone1,
             cjobname,
             cdescript,
             caddress,
             clname,
             cfname,
             cssn,
             vac_or_cop,
             cperfcode,
			 --hp_rate,
             is_basic_agreement,
             reportTitle,
             DGAname,
             DGAaddress
      ORDER  BY
        cinvno,
        clname,
        cfname,
        cssn,
        dworkstart,
        vac_or_cop

	  If Object_id('tempdb..#treport') is not null
	     Drop Table #treport

	  If Object_id('tempdb..#payTypeIDs') is not null
	     Drop Table #payTypeIDs

      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
--        DROP TABLE #generic_union_keys

      IF OBJECT_ID('tempdb..#generic_keys') IS NOT NULL
        DROP TABLE #generic_keys

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data

      --	local tables
      IF OBJECT_ID('tempdb..#tmpAddr') IS NOT NULL
        DROP TABLE #tmpaddr

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

  END 

GO
GRANT EXECUTE ON  [CapsPay].[rp_dga_vacation] TO [db_executor]
GO
