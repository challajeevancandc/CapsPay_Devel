SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[rp_production_tax_credit_state] @P_Res_State          VARCHAR(50),
                                                            @P_Work_State         VARCHAR(50),
                                                            @P_Office             VARCHAR(50),
                                                            @P_Client_Ids         VARCHAR(50),
                                                            @P_Project_Ids        VARCHAR(50),
                                                            @P_Job_Numbers        VARCHAR(50),
                                                            @P_Invoice_Group_From VARCHAR(50),
                                                            @P_Invoice_Group_To   VARCHAR(50),
                                                            @P_Invoice_From       VARCHAR(50),
                                                            @P_Invoice_To         VARCHAR(50),
                                                            @P_Batch_From         VARCHAR(20),
                                                            @P_Batch_To           VARCHAR(20),
                                                            @P_Invoice_Date_From  VARCHAR(50),
                                                            @P_Invoice_Date_To    VARCHAR(50),
                                                            @P_Check_Date_From    VARCHAR(50),
                                                            @P_Check_Date_To      VARCHAR(50),
                                                            @P_Work_Date_From     VARCHAR(50),
                                                            @P_Work_Date_To       VARCHAR(50),

                                                            --    pPrintParams TINYINT,
                                                            @P_Eor                BIGINT,
                                                            @P_User_Id            BIGINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns employer fringe data for a range of parameters
      --
      -- Params:      see above
      --
      -- Test:       
  /*
  [CapsPay].[rp_production_tax_credit_state] 
  NULL, -- @P_Res_State         
  NULL, -- @P_Work_State        
  NULL, -- @P_Office           
  '11283', -- @P_Client_Ids      
  '45076', -- @P_Project_Ids     
  NULL, -- @P_Job_Numbers     
  NULL, -- @P_Invoice_Group_From
  NULL, -- @P_Invoice_Group_To  
  NULL, -- @P_Invoice_From     
  NULL, -- @P_Invoice_To       
  NULL, -- @P_Batch_From       
  NULL, -- @P_Batch_To         
  '2016-06-01', -- @P_Invoice_Date_From 
  '2016-06-30', -- @P_Invoice_Date_To   
  NULL, -- @P_Check_Date_From   
  NULL, -- @P_Check_Date_To     
  NULL, -- @P_Work_Date_From    
  NULL, -- @P_Work_Date_To      
  1, -- @P_Eor              
  7003 -- @P_User_Id      
  
  */
      -- History:     11/29/2011 - Manus Dennison
      --                  Created SP
      --              12/09/2011 - Manus
      --                  Changed all Invoice references to Invoice Group
      --                  Add in billing
      --              2/07/2012 - Manus
      --                  Changed all billing ref to TC billing; added loan-out details
      --              04/19/2012 - Manus
      --                  Employee Number/SSN change
      --                  Client/User fix
      --                  Remove Due Date
      --                  Optimizations
      --              5/21/2012 - Manus
      --                  change vac/hol to fringe fee_vac (remove from gross)
      --              5/29/2012 - Manus
      --                  effective dating on W4 data; filter loan-out based on emp type
      --              6/5/2012 - Manus    
      --                  Total Gross should exclude fringes
      --              7/5/2012 - Manus    
      --                  Overhaul for consolidated batches and recent schema de-norm
      --              10/5/2012 - Manus 
      --                  add CPJ; optimizations; remove Job No
      --              3/20/2013 - Manus
      --                  taxable/non-taxable/Corp wages s/b same as Invoice;
      --                  Invoice state filtering
      --                  cross-project consolidation
      --                  sync params with definition
      --				9/18/2013 - Manus
      --					add billable deductions/advances as a separate col
      --				10/15/2013 - Manus
      --					--2023 - Processing vs Invoicing office
      --				11/10/2013 - Manus
      --					 - CPJN processing
      --				11/26/2013 - Manus
      --					--2175: break on Union
      --				12/17/2013 - Manus
      --					fixed a bad join causing a cartesian when multiple SchedOccs on a TC
      --				12/19/2013 - Manus
      --					fix: COALESCE sched-occ for billable advances
      --				1/3/2014 - Manus
      --					add aggregation table
      --				1/9/2014 - Manus
      --					fix for billable deductions when billing idScheduleOccupation is NULL
      --					create a TC default table
      --				1/16/2014 - Manus
      --					fix duplication of batch fees for consolidated batches
      --				1/24/2014 - Manus
      --					fix aggregation
      --				1/29/2014 - Manus
      --					updates for aggregation by Employee	
      --				2/21/2014 - Manus
      --					--2503 - WA II tax s/b treated as WC, not 'Other'				
      --				2/24/2014 - Manus
      --					do not include work dates on negative pay cards
      --				2/26/2013 - Manus
      --					accommodate fee-only batches
      --				2/27/2014 - Manus
      --					--2518 - implement use of Overhead Type for Taxes and Fees
      --				3/21/2014 - Manus
      --					for fee-only batches, update fields showing as NULL in report
      --				3/26/2014 - Manus
      --					updates for excel/CR output: change params to varchars; create output table
      --				3/28/2014 - Manus
      --					when run by WorkState look at 'tk_work_state' in TC billing
      --				3/31/2014 - Manus
      --					fix Casting Comm doubling
      --				5/22/2014 - Manus
      --					--2806: work dates showing the same for all emps in inv
      --				6/3/2014 - Manus
      --					--2829: 	workaround for missing idSchedOcc on billing rows
      --							ignore fee-only batches when filtering by SSN, Work or Res State
      -- --------------------------------------------------------------------------------
      -- Development
      DECLARE @Swgv_Idoffice VARCHAR(8000)
      DECLARE @V_Timecard_Header_Id AS Capspay.UTP_TBL_ID
      DECLARE @V_Gross_Lines AS Capspay.UTP_TBL_GROSS_LINES
      DECLARE @V_Sql NVARCHAR(Max);

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_job_numbers
        (
           job_number INT
        )

      SET @V_Sql='INSERT INTO #tmp_job_numbers Select '
                 + REPLACE(@P_Job_Numbers, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Ids = NULL
            SET @P_Project_Ids = NULL
            SET @P_Job_Numbers = NULL
            SET @P_Invoice_Group_From = NULL
            SET @P_Invoice_Group_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = 80515
            SET @P_Batch_To = 80515
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Eor = '1'
            SET @P_User_Id = 1799
        END

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      --
      --  Variables 
      --
      SET @Swgv_Idoffice = (SELECT office_id
                            FROM   Capspay.Ax_Office
                            WHERE  process_center_name = @P_Office
                                   AND is_deleted = 0)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg

      IF OBJECT_ID('tempdb..#FRAgg2') IS NOT NULL
        DROP TABLE #fragg2

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross

      IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch

      IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpWorkedStates') IS NOT NULL
        DROP TABLE #tmpworkedstates

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpkeys
        (
           idinvoice             BIGINT,
           idbatch               BIGINT,
           idclient_prod_job_num BIGINT,
           idunionlocal          BIGINT,
           idscheduleoccupation  BIGINT,
           job_desc              VARCHAR(255),
           idtimecard_header     BIGINT,
           idproject_employee    BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           payee                 VARCHAR(255),
           address_1             VARCHAR(50),
           address_2             VARCHAR(50),
           city                  VARCHAR(50),
           state                 VARCHAR(2),
           zip                   VARCHAR(10),
           country               VARCHAR(2),
           ideor_loan_out_corp   BIGINT
        )

      CREATE TABLE #tmptcdef
        (
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           idscheduleoccupation  BIGINT
        )

      CREATE TABLE #tmpbilling
        (
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           idunionlocal          BIGINT,
           idscheduleoccupation  BIGINT,
           billing_state         VARCHAR(1000),
           tax_fica              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_medi              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_fui               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_sui               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_other             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_wcomp             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_phw               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_vac               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_handling          DECIMAL(18, 2) DEFAULT '0.00' NOT NULL
        )

      CREATE TABLE #fragg
        (
           idclient           BIGINT,
           client_name        VARCHAR(100),
           am_customer_num    VARCHAR(50),
           aggregate_by       VARCHAR(50),
           aggregate_by_value VARCHAR(100),
           proj_name          VARCHAR(8000),
           job_number         VARCHAR(8000)
        )

      --  ---------------------------
      --  Grab the keys
      --  ---------------------------
      INSERT @V_Timecard_Header_Id
      SELECT     DISTINCT
                 Tch.timecard_header_id
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                  AND Tcg.is_deleted = 0
                                                  AND Tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON Batch.batch_id = Tch.batch_id
                                           AND Batch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                            AND Ps.is_deleted = 0
                                            AND Tch.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON Inv_grp.invoice_group_id = Ps.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Batch.invoice_id
                                           AND Inv.invoice_group_id = Inv_grp.invoice_group_id
      INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Batch.project_id
      INNER JOIN Capspay.Cl_Client cli ON Cli.client_id = Proj.client_id
      WHERE      (Inv_grp.eor_id = @P_Eor
                  AND (@P_Invoice_Group_From IS NULL
                        OR (Inv_grp.invoice_group_id >= @P_Invoice_Group_From
                            AND Inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Invoice_From IS NULL
                        OR (Inv.invoice_num >= @P_Invoice_From
                            AND Inv.invoice_num <= @P_Invoice_To))
                  AND (@Swgv_Idoffice IS NULL
                        OR (Batch.office_id = @Swgv_Idoffice))
                  AND (@P_Client_Ids IS NULL
                        OR (Cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Ids IS NULL
                        OR (Proj.project_id IN (SELECT project_id
                                                FROM   #tmp_project_id)))
                  AND (@P_Job_Numbers IS NULL
                        OR (Proj.job_number IN (SELECT job_number
                                                FROM   #tmp_job_numbers)))
                  AND (@P_Batch_From IS NULL
                        OR (Batch.batch_id >= @P_Batch_From
                            AND Batch.batch_id <= @P_Batch_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (Inv_grp.pay_date >= @P_Invoice_Date_From
                            AND Inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (@P_Check_Date_From IS NULL
                        OR (Inv_grp.pay_date >= @P_Check_Date_From
                            AND Inv_grp.pay_date <= @P_Check_Date_To))
                  AND (@P_Res_State IS NULL
                        OR (Emp_addr.state = @P_Res_State))
                  AND (Inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_From IS NOT NULL
                             AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                             OR (@P_Invoice_From IS NOT NULL
                                 AND @P_Invoice_From = @P_Invoice_To)
                             OR (@P_Batch_From IS NOT NULL
                                 AND @P_Batch_From = @P_Batch_To)))
                  AND Inv_grp.is_deleted = 0)

      INSERT INTO @V_Gross_Lines
      EXEC Capspay.[rp_gross_lines]
        @V_Timecard_Header_Id;

      INSERT #tmpkeys
      SELECT     Inv.invoice_id AS Idinvoice,
                 Gross.batch_id AS Idbatch,
                 isnull(Cliprod.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                 isnull(Gross.union_local_id, 0) AS Idunionlocal,
                 isnull(Gross.schedule_occupation_id, 0) AS Idscheduleoccupation,
                 isnull(Gross.occ_desc, 0) AS Job_desc,
                 Gross.timecard_header_id AS Idtimecard_header,
                 MAX(Gross.project_employee_id) AS Idproject_employee,
                 Gross.eor_employee_id AS Ideor_employee,
                 Sheet.ssn AS Ssn,
                 (isnull(CONVERT(VARCHAR, Sheet.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, Sheet.first_name), '') + (isnull(CONVERT(VARCHAR, ' ' + Sheet.middle_initial), '')) AS Payee,
                 Emp_addr.addr_line_1 AS Address_1,
                 Emp_addr.addr_line_2 AS Address_2,
                 Emp_addr.city AS City,
                 Emp_addr.state AS State,
                 Emp_addr.zip AS Zip,
                 Emp_addr.country AS Country,
                 Sheet.eor_loan_out_corp_id AS Ideor_loan_out_corp
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON Inv_grp.invoice_group_id = Inv.invoice_group_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON Inv.invoice_id = Batch.invoice_id
                                           AND Batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Batch.batch_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON Inv_grp.client_id = Cli.client_id
      INNER JOIN @V_Gross_Lines gross ON Gross.timecard_header_id = Tch.timecard_header_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Gross.pay_sheet_id = Sheet.pay_sheet_id
                                               AND Sheet.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON Sheet.eor_employee_address_res_id = Emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(Gross.client_prod_job_num_id, Batch.client_prod_job_num_id, Proj.client_prod_job_num_id, 0) = Cliprod.client_prod_job_num_id
      WHERE      (Inv_grp.eor_id = @P_Eor
                  AND (@P_Invoice_Group_From IS NULL
                        OR (Inv_grp.invoice_group_id >= @P_Invoice_Group_From
                            AND Inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Invoice_From IS NULL
                        OR (Inv.invoice_num >= @P_Invoice_From
                            AND Inv.invoice_num <= @P_Invoice_To))
                  AND (@Swgv_Idoffice IS NULL
                        OR (Batch.office_id = @Swgv_Idoffice))
                  AND (@P_Client_Ids IS NULL
                        OR (Cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Ids IS NULL
                        OR (Proj.project_id IN (SELECT project_id
                                                FROM   #tmp_project_id)))
                  AND (@P_Job_Numbers IS NULL
                        OR (Proj.job_number IN (SELECT job_number
                                                FROM   #tmp_job_numbers)))
                  AND (@P_Batch_From IS NULL
                        OR (Batch.batch_id >= @P_Batch_From
                            AND Batch.batch_id <= @P_Batch_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (Inv_grp.pay_date >= @P_Invoice_Date_From
                            AND Inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (@P_Check_Date_From IS NULL
                        OR (Inv_grp.pay_date >= @P_Check_Date_From
                            AND Inv_grp.pay_date <= @P_Check_Date_To))
                  AND (@P_Work_Date_From IS NULL
                        OR (Gross.work_start_date >= @P_Work_Date_From
                            AND Gross.work_start_date <= @P_Work_Date_To))
                  AND (@P_Work_State IS NULL
                        OR (Gross.work_state = @P_Work_State))
                  AND (@P_Res_State IS NULL
                        OR (Emp_addr.state = @P_Res_State))
                  AND (Inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_From IS NOT NULL
                             AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                             OR (@P_Invoice_From IS NOT NULL
                                 AND @P_Invoice_From = @P_Invoice_To)
                             OR (@P_Batch_From IS NOT NULL
                                 AND @P_Batch_From = @P_Batch_To)))
                  AND Inv_grp.is_deleted = 0)
      GROUP      BY
        Gross.timecard_header_id,
        isnull(Cliprod.client_prod_job_num_id, 0),
        isnull(Gross.union_local_id, 0),
        isnull(Gross.schedule_occupation_id, 0),
        Inv.invoice_id,
        Gross.batch_id,
        isnull(Gross.occ_desc, 0),
        -- gross.project_employee_id, -- because even for same timecard header and same union and contract project employee id is differing if it is fringes from hourcard.
        Gross.eor_employee_id,
        Sheet.ssn,
        (isnull(CONVERT(VARCHAR, Sheet.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, Sheet.first_name), '') + (isnull(CONVERT(VARCHAR, ' ' + Sheet.middle_initial), '')),
        Emp_addr.addr_line_1,
        Emp_addr.addr_line_2,
        Emp_addr.city,
        Emp_addr.state,
        Emp_addr.zip,
        Emp_addr.country,
        Sheet.eor_loan_out_corp_id

      --	TC defaults
      INSERT #tmptcdef
      SELECT idtimecard_header,
             MAX(idclient_prod_job_num) AS Idclient_prod_job_num,
             MAX(idscheduleoccupation) AS Idscheduleoccupation
      FROM   #tmpkeys
      GROUP  BY
        idtimecard_header

      --  ----------------------------
      --  gross earnings
      --  ----------------------------
      SELECT     #tmpkeys.idinvoice AS Idinvoice,
                 #tmpkeys.idtimecard_header,
                 COALESCE(Gross.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 isnull(Gross.union_local_id, 0) AS Idunionlocal,
                 isnull(Gross.schedule_occupation_id, 0) AS Idscheduleoccupation,
                 SUM(CASE
                       WHEN Emp_type.employee_type != 'CORP'
                            AND isnull(Gross.is_taxable, 1) = 1
                            AND NOT(isnull(Pay_type.is_holiday, 0) = 1
                                     OR isnull(Pay_type.is_vacation, 0) = 1) THEN
                         isnull(Gross.pay_amount, 0)
                       ELSE
                         0
                     END) AS Taxable_gross,
                 SUM(CASE
                       WHEN isnull(Pay_type.is_holiday, 0) = 1
                             OR isnull(Pay_type.is_vacation, 0) = 1 THEN
                         isnull(Gross.pay_amount, 0)
                       ELSE
                         0
                     END) AS Vac_gross,
                 SUM(CASE
                       WHEN NOT(isnull(Pay_type.is_holiday, 0) = 1
                                 OR isnull(Pay_type.is_vacation, 0) = 1) THEN
                         isnull(Gross.pay_amount, 0)
                       ELSE
                         0
                     END) AS Total_gross,
                 NULL AS Work_state,
                 MIN(Gross.work_start_date) AS Work_start_date,
                 MAX(Gross.work_end_date) AS Work_end_date,
                 SUM(isnull(Gross.pay_units, 0)) AS Pay_units
      INTO       #tmpgross
      FROM       #tmpkeys
      INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = #tmpkeys.ideor_employee
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
      LEFT JOIN  @V_Gross_Lines gross ON Gross.timecard_header_id = #tmpkeys.idtimecard_header
                                         AND #tmpkeys.idscheduleoccupation = isnull(Gross.schedule_occupation_id, 0)
                                         AND #tmpkeys.idclient_prod_job_num = isnull(Gross.client_prod_job_num_id, 0)
      LEFT JOIN  Capspay.Pr_Pay_Type pay_type ON Gross.pay_type_id = Pay_type.pay_type_id
      WHERE      (@P_Work_State IS NULL
                   OR (Gross.work_state = @P_Work_State))
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Gross.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        isnull(Gross.union_local_id, 0),
        isnull(Gross.schedule_occupation_id, 0),
        #tmpkeys.idinvoice

      SELECT     STUFF((SELECT     DISTINCT
                                   concat(', ', Gross1.work_state)
                        FROM       #tmpkeys tk
                        INNER JOIN Capspay.Pa_Batch batch1 ON Tk.idbatch = Batch1.batch_id
                                                              AND Batch1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj1 ON Batch1.project_id = Proj1.project_id
                        INNER JOIN @V_Gross_Lines gross1 ON Tk.idtimecard_header = Gross1.timecard_header_id
                                                            AND Tk.idscheduleoccupation = isnull(Gross1.schedule_occupation_id, 0)
                                                            AND Tk.idclient_prod_job_num = isnull(Gross1.client_prod_job_num_id, 0)
                        WHERE      Proj.project_id = Proj1.project_id
                                   AND (@P_Work_State IS NULL
                                         OR (Gross1.work_state = @P_Work_State))
                                   AND LTRIM(RTRIM(Gross1.work_state)) != ''
                        ORDER      BY
                         concat(', ', Gross1.work_state)
                        FOR Xml Path ('')), 1, 2, '') AS Work_state,
                 Proj.proj_name AS Proj_name
      INTO       #tmpworkedstates
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = Batch.batch_id
                                           AND Batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      GROUP      BY
        Proj.project_id,
        Proj.proj_name

      --  ----------------------------
      --  billed taxes
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              tax_fica,
              tax_medi,
              tax_fui,
              tax_sui,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_handling)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal AS Idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation) AS Idscheduleoccupation,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                     Billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                          Billing.work_state
                        ELSE
                          Billing.state
                      END)
                 END AS Billing_state,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'FICA' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fica,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'MED' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_medi,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'FUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fui,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'SUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_sui,
                 SUM(CASE
                       WHEN NOT(isnull(Taxtype.overhead_type, 'OTHER') IN('FICA', 'MED', 'FUI', 'SUI', 'WC')) THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_other,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'WC' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_wcomp,
                 0 AS Fee_phw,
                 0 AS Fee_vac,
                 0 AS Fee_handling
      FROM       #tmpkeys
      INNER JOIN #tmptcdef ON #tmpkeys.idtimecard_header = #tmptcdef.idtimecard_header
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                            AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                            AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation,
                                                                                                #tmpkeys.idscheduleoccupation, 0)
                                                            AND Billing.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Tax_Type taxType ON Billing.tax_type_id = Taxtype.tax_type_id
                                                AND Taxtype.is_employer = 1
      WHERE      @P_Work_State IS NULL
                  OR (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                          Billing.tk_work_state
                        ELSE
                          (CASE
                             WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                               Billing.work_state
                             ELSE
                               Billing.state
                           END)
                      END = @P_Work_State)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  ----------------------------
      --  billed WC
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              fee_wcomp)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0) AS Idscheduleoccupation,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                     Billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                          Billing.work_state
                        ELSE
                          Billing.state
                      END)
                 END AS Billing_state,
                 SUM(isnull(Billing.amount, 0)) AS Fee_wcomp
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                                     AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                                     AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation)
                                                                     AND Billing.is_deleted = 0
      WHERE      @P_Work_State IS NULL
                  OR (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                          Billing.tk_work_state
                        ELSE
                          (CASE
                             WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                               Billing.work_state
                             ELSE
                               Billing.state
                           END)
                      END = @P_Work_State)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  ----------------------------
      --  billable deductions
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal AS Idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation) AS Idscheduleoccupation,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                     Billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                          Billing.work_state
                        ELSE
                          Billing.state
                      END)
                 END AS Billing_state
      FROM       #tmpkeys
      INNER JOIN #tmptcdef ON #tmpkeys.idtimecard_header = #tmptcdef.idtimecard_header
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                                  AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                                  AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation,
                                                                                                      #tmpkeys.idscheduleoccupation,
                                                                                                      0)
                                                                  AND Billing.is_deleted = 0
      WHERE      @P_Work_State IS NULL
                  OR (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                          Billing.tk_work_state
                        ELSE
                          (CASE
                             WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                               Billing.work_state
                             ELSE
                               Billing.state
                           END)
                      END = @P_Work_State)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  ----------------------------
      --  fees
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              tax_fica,
              tax_medi,
              tax_fui,
              tax_sui,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_handling)
      SELECT    #tmpkeys.idtimecard_header,
                COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                #tmpkeys.idunionlocal AS Idunionlocal,
                COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0) AS Idscheduleoccupation,
                CASE
                  WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                    Billing.tk_work_state
                  ELSE
                    (CASE
                       WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                         Billing.work_state
                       ELSE
                         Billing.state
                     END)
                END AS Billing_state,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FICA' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_fica,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'MED' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_medi,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FUI' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_fui,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'SUI' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_sui,
                0 AS Tax_other,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'WC' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_wcomp,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'PW' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_phw,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'VAC' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_vac,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'HAND' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_handling
      FROM      #tmpkeys
      LEFT JOIN Capspay.Tc_Timecard_Billing_Fee billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                           AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                           AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation)
                                                           AND Billing.is_deleted = 0
      LEFT JOIN Capspay.Cf_Fee_Type feeType ON Billing.fee_type_id = Feetype.fee_type_id
      LEFT JOIN Capspay.Cc_Overhead_Type OHType ON Feetype.overhead_type_id = Ohtype.overhead_type_id
      WHERE     @P_Work_State IS NULL
                 OR (CASE
                       WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                         Billing.tk_work_state
                       ELSE
                         (CASE
                            WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                              Billing.work_state
                            ELSE
                              Billing.state
                          END)
                     END = @P_Work_State)
      GROUP     BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  
      --  union fringes (hol/vac and ph&w)
      --  
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              fee_phw,
              fee_vac)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal AS Idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0) AS Idscheduleoccupation,
                 Loc.loc_state AS Loc_state,
                 SUM(CASE
                       WHEN (Frtype.is_vacation = 0
                             AND Frtype.is_holiday = 0) THEN
                         isnull(Billing.fringe_amount, 0)
                       ELSE
                         0
                     END) AS Fee_phw,
                 0
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON #tmpkeys.idtimecard_header = Tcday.timecard_header_id
                                                  AND Tcday.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON Tcday.timecard_day_id = Billing.timecard_day_id
                                              AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                              AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation)
                                              AND Tcday.timecard_header_id = Billing.timecard_header_id -- Added by Peter Sperling 3/5/13 - prevents bad rows being counted
                                              AND Billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON Billing.fr_fringe_line_id = Frline.fr_fringe_line_id
                                                  AND Frline.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON Frline.fr_fringe_type_id = Frtype.fr_fringe_type_id
      INNER JOIN Capspay.Su_Location loc ON Tcday.location_id = Loc.location_id
                                            AND Loc.is_deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR (Loc.loc_state = @P_Work_State))
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0),
        Loc.loc_state

      -- 
      --  Batch Fees (rolled up to invoice)
      -- 
      SELECT DISTINCT
             idbatch,
             idclient_prod_job_num
      INTO   #tmpkeysbatch
      FROM   #tmpkeys

      SELECT     Inv_grp.client_id AS Idclient,
                 Batch.invoice_id AS Idinvoice,
                 'Project' AS Aggregate_by,
                 MAX(Proj.proj_name) AS Aggregate_by_value,
                 isnull(Cliprod.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                 Feetype.fee_type AS Fee_type,
                 Feetype.description AS Fee_description,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FICA' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fica,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'MED' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_medi,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fui,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'SUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_sui,
                 0 AS Tax_other,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'WC' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_wcomp,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'PW' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_phw,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'VAC' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_vac,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'HAND' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_handling
      INTO       #tmpbatchfees
      FROM       #tmpkeysbatch
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeysbatch.idbatch = Batch.batch_id
                                           AND Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Batch.invoice_id = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      INNER JOIN Capspay.Pa_Batch_Billing billing ON Batch.batch_id = Billing.batch_id
                                                     AND Billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON Billing.fee_type_id = Feetype.fee_type_id
      LEFT JOIN  Capspay.Cc_Overhead_Type OHType ON Feetype.overhead_type_id = Ohtype.overhead_type_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(#tmpkeysbatch.idclient_prod_job_num, Batch.client_prod_job_num_id, Proj.client_prod_job_num_id, 0) =
                                                           Cliprod.client_prod_job_num_id
                                                           AND Cliprod.is_deleted = 0
      GROUP      BY
        Batch.invoice_id,
        isnull(Cliprod.client_prod_job_num_id, 0),
        Feetype.description,
        Inv_grp.client_id,
        Feetype.fee_type

      SELECT TOP 0 *
      INTO   #tmpkeys2
      FROM   #tmpkeys

      INSERT #tmpkeys2
      SELECT *
      FROM   #tmpkeys

      SELECT idinvoice
      INTO   #tmpinvoice
      FROM   #tmpgross
      GROUP  BY
        idinvoice

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------
      --  final resultset
      --  -----------------------
      --
      --	aggregates
      --	
      INSERT #fragg
      SELECT     Inv_cli.client_id AS Idclient,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Claddr.production_company), '') != '' THEN
                     Claddr.production_company
                   ELSE
                     Cli.client_name
                 END AS Client_name,
                 COALESCE(Inv_cli.am_customer_num, Cli.am_customer_num) AS Am_customer_num,
                 'Project' AS Aggregate_by,
                 Proj.proj_name AS Aggregate_by_value,
                 Proj.proj_name AS Project_name,
                 STUFF((SELECT DISTINCT
                               concat(',', Proj2.job_number)
                        FROM   Capspay.Cl_Project proj2
                        WHERE  Proj.project_id = Proj2.project_id
                               AND Proj2.is_deleted = 0
                        ORDER  BY
                         concat(',', Proj2.job_number)
                        FOR Xml Path ('')), 1, 1, '') AS Job_number
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = Batch.batch_id
                                           AND Batch.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice inv ON Batch.invoice_id = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client inv_cli ON Inv_grp.client_id = Inv_cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON Proj.client_id = Cli.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON Cli.client_id = Claddr.client_id
                                                             AND Claddr.addr_type = 'P'
                                                             AND Claddr.is_deleted = 0
      GROUP      BY
        Inv_cli.client_id,
        Proj.proj_name,
        CASE
          WHEN isnull(CONVERT(VARCHAR, Claddr.production_company), '') != '' THEN
            Claddr.production_company
          ELSE
            Cli.client_name
        END,
        COALESCE(Inv_cli.am_customer_num, Cli.am_customer_num),
        Proj.project_id
      ORDER      BY
        aggregate_by_value

      SELECT TOP 0 *
      INTO   #fragg2
      FROM   #fragg

      INSERT #fragg2
      SELECT *
      FROM   #fragg

      --  ------------------
      --  output table
      --  ------------------
      CREATE TABLE #tresult
        (
           aggregate_by       VARCHAR(50),
           aggregate_by_value VARCHAR(100),
           addr_line_1        VARCHAR(50),
           addr_line_2        VARCHAR(50),
           addr_city          VARCHAR(50),
           addr_state         VARCHAR(50),
           addr_zip           VARCHAR(50),
           addr_country       VARCHAR(50),
           addr_verified      BIT,
           am_customer_num    VARCHAR(50),
           client_name        VARCHAR(100),
           proj_name          VARCHAR(3000),
           job_number         VARCHAR(3000),
           ideor_employee     BIGINT,
           payee              VARCHAR(150),
           ssn                VARCHAR(20),
           job_desc           VARCHAR(255),
           corp_name          VARCHAR(150),
           corp_number        VARCHAR(20),
           pay_units          DECIMAL(18, 2),
           --nontaxable_gross   DECIMAL(18, 2), Removed as part of #4850
           total_gross        DECIMAL(18, 2),
           --corp_gross         DECIMAL(18, 2), Removed as part of #4850
           tax_fica           DECIMAL(18, 2),
           tax_medi           DECIMAL(18, 2),
           tax_fui            DECIMAL(18, 2),
           tax_sui            DECIMAL(18, 2),
           fee_wcomp          DECIMAL(18, 2),
           fee_phw            DECIMAL(18, 2),
           fee_vac            DECIMAL(18, 2),
           othertaxes         DECIMAL(18, 2),-- Added as part of #4850
           fee_handling       DECIMAL(18, 2),
           taxable_gross      DECIMAL(18, 2),
           work_state         VARCHAR(200),
           work_start_date    DATE,
           work_end_date      DATE,
           logo_path          VARCHAR(100),
           order_by_1         VARCHAR(150),
           order_by_2         VARCHAR(150)
        )

      INSERT #tresult
      SELECT     'Project' AS Aggregate_by,
                 #fragg.aggregate_by_value,
                 isnull(#tmpkeys.address_1, '') AS Addr_line_1,
                 isnull(#tmpkeys.address_2, '') AS Addr_line_2,
                 isnull(#tmpkeys.city, '') AS Addr_city,
                 isnull(#tmpkeys.state, '') AS Addr_state,
                 isnull(#tmpkeys.zip, '') AS Addr_zip,
                 isnull(#tmpkeys.country, '') AS Addr_country,
                 1 AS Addr_verified,
                 #fragg.am_customer_num AS Am_customer_num,
                 #fragg.client_name AS Client_name,
                 #fragg.proj_name AS Proj_name,
                 #fragg.job_number AS Job_number,
                 #tmpkeys.ideor_employee AS Ideor_employee,
                 #tmpkeys.payee AS Payee,
                 #tmpkeys.ssn,
                 #tmpkeys.job_desc AS Job_desc,
                 Loan_out.corp_name AS Corp_name,
                 Loan_out.fed_id AS Corp_number,
                 SUM(isnull(Pcgross.pay_units, 0)) AS Pay_units,
                 SUM(isnull(Pcgross.total_gross, 0)) AS Total_gross,
                 SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                 SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                 SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                 SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                 SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                 SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                 SUM(isnull(Pcgross.vac_gross, 0))
                 + SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                 SUM(isnull(Billing.othertaxes, 0)) AS Othertaxes,
                 SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling,
                 SUM(isnull(Pcgross.taxable_gross, 0)) AS Taxable_gross,
                 NULL AS Work_state,
                 MIN(Pcgross.work_start_date) AS Work_start_date,
                 MAX(Pcgross.work_end_date) AS Work_end_date,
                 isnull(CONVERT(VARCHAR, Eor.logo_path), '') AS Logo_path,
                 #fragg.aggregate_by_value AS Order_by_1,
                 #tmpkeys.payee AS Order_by_2
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpkeys.idtimecard_header = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON Tch.batch_id = Batch.batch_id
                                           AND Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Batch.invoice_id = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON Inv_grp.client_id = Cli.client_id
      INNER JOIN Capspay.Ax_Office office ON COALESCE(Inv_grp.invoice_office_id, Batch.invoice_office_id) = Office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON Inv_grp.eor_id = Eor.eor_id
      LEFT JOIN  (SELECT Billing.idtimecard_header,
                         Billing.idclient_prod_job_num,
                         Billing.idunionlocal,
                         Billing.idscheduleoccupation,
                         STUFF((SELECT DISTINCT
                                       concat(', ', Billing1.billing_state)
                                FROM   #tmpbilling billing1
                                WHERE  Billing.idtimecard_header = Billing1.idtimecard_header
                                       AND Billing.idclient_prod_job_num = Billing1.idclient_prod_job_num
                                       AND Billing.idunionlocal = Billing1.idunionlocal
                                       AND Billing.idscheduleoccupation = Billing1.idscheduleoccupation
                                ORDER  BY
                                 concat(', ', Billing1.billing_state)
                                FOR Xml Path ('')), 1, 2, '') AS Billing_state,
                         SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                         SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                         SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                         SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                         SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                         SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                         SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                         SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling,
                         SUM(isnull(Billing.tax_other, 0)) AS Othertaxes
                  FROM   #tmpbilling billing
                  GROUP  BY
                   Billing.idtimecard_header,
                   Billing.idclient_prod_job_num,
                   Billing.idunionlocal,
                   Billing.idscheduleoccupation) billing ON #tmpkeys.idtimecard_header = Billing.idtimecard_header
                                                            AND #tmpkeys.idclient_prod_job_num = Billing.idclient_prod_job_num
                                                            AND #tmpkeys.idunionlocal = Billing.idunionlocal
                                                            AND #tmpkeys.idscheduleoccupation = Billing.idscheduleoccupation
      LEFT JOIN  (SELECT Pcgross.idtimecard_header,
                         Pcgross.idclient_prod_job_num,
                         Pcgross.idunionlocal,
                         Pcgross.idscheduleoccupation,
                         SUM(isnull(Pcgross.taxable_gross, 0)) AS Taxable_gross,
                         SUM(isnull(Pcgross.vac_gross, 0)) AS Vac_gross,
                         SUM(isnull(Pcgross.total_gross, 0)) AS Total_gross,
                         MIN(Pcgross.work_start_date) AS Work_start_date,
                         MAX(Pcgross.work_end_date) AS Work_end_date,
                         SUM(isnull(Pcgross.pay_units, 0)) AS Pay_units
                  FROM   #tmpgross pcGross
                  GROUP  BY
                   Pcgross.idtimecard_header,
                   Pcgross.idclient_prod_job_num,
                   Pcgross.idunionlocal,
                   Pcgross.idscheduleoccupation) pcGross ON #tmpkeys.idtimecard_header = Pcgross.idtimecard_header
                                                            AND #tmpkeys.idclient_prod_job_num = Pcgross.idclient_prod_job_num
                                                            AND #tmpkeys.idunionlocal = Pcgross.idunionlocal
                                                            AND #tmpkeys.idscheduleoccupation = Pcgross.idscheduleoccupation
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = Loan_out.eor_loan_out_corp_id
      INNER JOIN #tmpinvoice ON Inv.invoice_id = #tmpinvoice.idinvoice
      LEFT JOIN  #fragg ON Inv_grp.client_id = #fragg.idclient
                           AND Proj.proj_name = #fragg.aggregate_by_value
      GROUP      BY
        Cli.client_id,
        #fragg.aggregate_by_value,
        #tmpkeys.ssn,
        #tmpkeys.job_desc,
        isnull(#tmpkeys.address_1, ''),
        isnull(#tmpkeys.address_2, ''),
        isnull(#tmpkeys.city, ''),
        isnull(#tmpkeys.state, ''),
        isnull(#tmpkeys.zip, ''),
        isnull(#tmpkeys.country, ''),
        #fragg.am_customer_num,
        #fragg.client_name,
        #fragg.proj_name,
        #fragg.job_number,
        #tmpkeys.ideor_employee,
        #tmpkeys.payee,
        #tmpkeys.ssn,
        #tmpkeys.job_desc,
        Loan_out.corp_name,
        Loan_out.fed_id,
        isnull(CONVERT(VARCHAR, Eor.logo_path), '')
      UNION
      SELECT     Billing.aggregate_by AS Aggregate_by,
                 Billing.aggregate_by_value,
                 NULL AS Addr_line_1,
                 NULL AS Addr_line_2,
                 NULL AS Addr_city,
                 NULL AS Addr_state,
                 NULL AS Addr_zip,
                 NULL AS Addr_country,
                 1 AS Addr_verified,
                 #fragg2.am_customer_num AS Am_customer_num,
                 #fragg2.client_name AS Client_name,
                 #fragg2.proj_name AS Proj_name,
                 #fragg2.job_number AS Job_number,
                 0 AS Ideor_employee,
                 Billing.fee_description,
                 NULL,
                 NULL AS Job_desc,
                 NULL AS Corp_name,
                 NULL AS Corp_number,
                 NULL,
                 0 AS Total_gross,
                 SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                 SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                 SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                 SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                 SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                 SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                 SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                 0,
                 SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling,
                 0 AS Taxable_gross,
                 NULL,
                 NULL,
                 NULL,
                 isnull(CONVERT(VARCHAR, Eor.logo_path), '') AS Logo_path,
                 Billing.aggregate_by_value AS Order_by_1,
                 'ZZZZ' AS Order_by_2
      FROM       (SELECT Billing.idinvoice,
                         Billing.idclient_prod_job_num,
                         Billing.aggregate_by AS Aggregate_by,
                         Billing.aggregate_by_value,
                         Billing.fee_description,
                         SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                         SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                         SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                         SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                         SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                         SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                         SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                         SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling
                  FROM   #tmpbatchfees billing
                  GROUP  BY
                   Billing.idinvoice,
                   Billing.idclient_prod_job_num,
                   Billing.aggregate_by_value,
                   Billing.fee_description,
                   Billing.aggregate_by) billing
      INNER JOIN Capspay.Pr_Invoice inv ON Billing.idinvoice = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON Inv_grp.invoice_office_id = Office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON Inv_grp.eor_id = Eor.eor_id
      INNER JOIN #fragg2 ON Inv_grp.client_id = #fragg2.idclient
                            AND Billing.aggregate_by_value = #fragg2.aggregate_by_value
      GROUP      BY
        Inv_grp.client_id,
        Billing.aggregate_by_value,
        Billing.fee_description,
        Billing.aggregate_by,
        #fragg2.am_customer_num,
        #fragg2.client_name,
        #fragg2.proj_name,
        #fragg2.job_number,
        isnull(CONVERT(VARCHAR, Eor.logo_path), '')

      UPDATE #tresult
      SET    work_state = Ws.work_state
      FROM   #tresult
             INNER JOIN #tmpworkedstates ws ON #tresult.proj_name = Ws.proj_name

      --
      --
      --    
      SELECT *
      FROM   #tresult
      ORDER  BY
        am_customer_num,
        order_by_1,
        order_by_2

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg

      IF OBJECT_ID('tempdb..#FRAgg2') IS NOT NULL
        DROP TABLE #fragg2

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross

      IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch

      IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpWorkedStates') IS NOT NULL
        DROP TABLE #tmpworkedstates
  ----------------------------------------------------------------------------------------------------
  END

Go 
