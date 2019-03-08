SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [CapsPay].[rp_payroll_register_aeg] @P_Office             VARCHAR(50),
                                                     @P_Client_Ids         VARCHAR(Max),
                                                     @P_Project_Ids        VARCHAR(Max),
                                                     @P_Invoice_Group_From VARCHAR(50),
                                                     @P_Invoice_Group_To   VARCHAR(50),
                                                     @P_Invoice_From       VARCHAR(50),
                                                     @P_Invoice_To         VARCHAR(50),
                                                     @P_Batch_From         VARCHAR(50),
                                                     @P_Batch_To           VARCHAR(50),
                                                     @P_Ssn_From           VARCHAR(50),
                                                     @P_Ssn_To             VARCHAR(50),
                                                     @P_Invoice_Date_From  VARCHAR(50),
                                                     @P_Invoice_Date_To    VARCHAR(50),
                                                     @P_Work_Date_From     VARCHAR(50),
                                                     @P_Work_Date_To       VARCHAR(50),
                                                     @P_Check_Date_From    DATE,
                                                     @P_Check_Date_To      DATE,
                                                     @P_Sort_By            VARCHAR(50),
                                                     @P_Aggregate_By       VARCHAR(50),
                                                     @P_Print_Params       VARCHAR(1),
                                                     @P_Eor                VARCHAR(50),
                                                     @P_User_Id            VARCHAR(50)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns Payroll Register (AEG)
      --
      -- Params:     
      --
      -- Test:        CALL rp_payroll_register_aeg (NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      -- 				CALL rp_payroll_register_aeg (NULL, NULL, NULL, NULL, NULL, NULL, NULL,  NULL, NULL, '12191', '12191',NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      --
  /*
  						exec capspay.rp_payroll_register_aeg    
  						NULL,  --  pOffice VARCHAR(50),
  						NULL,  -- '11283',  --  pClient_from VARCHAR(50),
  						--NULL,  --  pClient_to VARCHAR(50),
  						NULL,  --  pProject_from VARCHAR(50),
  						--NULL,  --  pProject_to VARCHAR(50),
  						NULL, -- '10732',  --  pInvoiceGroup_from VARCHAR(50),
  						NULL, -- '10732',  --  pInvoiceGroup_to VARCHAR(50),
  						NULL,  --  pInvoice_from VARCHAR(50),
  						NULL,  --  pInvoice_to VARCHAR(50),
  						'244533',  --  pBatch_from VARCHAR(50),
  						'244533',  --  pBatch_to VARCHAR(50),
  						NULL, -- '355805165',  --  pSSN_from VARCHAR(50),
  						NULL, -- '355805165',  --  pSSN_to VARCHAR(50),	
  						NULL,  --  pInvoiceDate_from VARCHAR(50),
  						NULL,  --  pInvoiceDate_to VARCHAR(50),
  						NULL,  --  pWorkDate_from VARCHAR(50),
  						NULL,  --  pWorkDate_to VARCHAR(50),
  						NULL,  --'2016-07-01',  --  pCheckDate_from VARCHAR(50),
  						NULL,  --'2016-07-31',  --  pCheckDate_to VARCHAR(50),
  						'Invoice',  --  pSortBy VARCHAR(50),
  						'Invoice',  --  pAggregateBy VARCHAR(50),
  						1,  --  pPrintParams VARCHAR(1),	
  						'1',  --  peor VARCHAR(50),
  						7003  --  pUserId VARCHAR(50) 
  */
      -- History:     1/30/2012 - Jack Gaw
      --				1/22/13 - Jack Gaw - Fix missing field values
      --                  Created SP
      --				9/16/13 - Jack Gaw - Add tc_timecard_deduction.is_not_taken = 0
      --
      -- --------------------------------------------------------------------------------
      -- set pBatch_from = '12191';
      -- set pBatch_to = '12191';
      DECLARE @V_Param_Str VARCHAR(8000)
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

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tRegister') IS NOT NULL
        DROP TABLE #tregister

      IF OBJECT_ID('tempdb..#tNetPay') IS NOT NULL
        DROP TABLE #tnetpay

      ----------------------------------------------------------------------------------------------------
      SET @V_Param_Str = ''

      IF @P_Office IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Office: ', @P_Office, ';    ')

      IF @P_Client_Ids IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Ids, ';    ')
        END

      IF @P_Project_Ids IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project: ', @P_Project_Ids, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Number: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Sort By: ', @P_Sort_By, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF OBJECT_ID('tempdb..#temp_Sym') IS NOT NULL
		DROP TABLE #temp_Sym;

	  CREATE TABLE #temp_Sym
        (
           stateabbrev        VARCHAR(10),
           stateno            CHAR(2),
           description        VARCHAR(128),
           internalparmname   VARCHAR(128),
           internaluseonly    SMALLINT,
           taxEffectiveDate  DATE,
           taxterminationdate DATE,
		   defaultvalue		  VARCHAR(30)
        );
      
      INSERT INTO #temp_Sym
                  (stateabbrev,
                   stateno,
                   description,
                   internalparmname,
                   internaluseonly,
                   taxEffectiveDate,
                   taxterminationdate,
				   defaultvalue)
      SELECT sym.stateabbrev,
             sym.stateno,
             sym.description,
             sym.internalparmname,
             sym.internaluseonly,
             sym.taxeffectivedate,
             sym.taxterminationdate,
			 sym.defaultvalue
      FROM   SymmetryTaxes.dbo.State_Parms sym
      UNION
      SELECT ste.stateabbrev,
             ste.stateno,
             ste.description,
             ste.internalparmname,
             ste.internaluseonly,
             ste.taxactivationdate,
             ste.taxterminationdate,
			 ste.defaultvalue
      FROM   dbo.Symmetry_Taxes_State_Parms ste
      WHERE  NOT EXISTS(SELECT 1
                        FROM   SymmetryTaxes.dbo.State_Parms st
                        WHERE  ste.stateabbrev = st.stateabbrev
                               AND ste.internalparmname = st.internalparmname);

	  CREATE TABLE #tregister
        (
           aggregateby          VARCHAR(100),-- BIGINT,
           idbatch              BIGINT,
           idinvoice            BIGINT,
           idinvoice_group      BIGINT,
           idpay_sheet          BIGINT,
           idps_payment         BIGINT,
           ideor_employee       BIGINT,
           job                  VARCHAR(50),
           job_name             VARCHAR(50),
           job_prod             VARCHAR(50),
           job_number           VARCHAR(50),
           division             VARCHAR(60),
           subdivision          VARCHAR(60),
           custprdno            VARCHAR(20),
           prddesc              VARCHAR(50),
           work_start_date      DATE,
           work_end_date        DATE,
           work_dates           VARCHAR(50),
           company              VARCHAR(100),
           invoice_number       BIGINT,
           invoice_date         DATE,
           employee_name        VARCHAR(100),
           employee_number      VARCHAR(20),
           ssn                  VARCHAR(50),
           fedid                VARCHAR(50),
           empyco               VARCHAR(50),
           home_venue_code      VARCHAR(50),
           home_dept            VARCHAR(50),
           emppaytype           VARCHAR(5),
           title                VARCHAR(70),
           union_number         VARCHAR(20),
           union_description    VARCHAR(70),
           work_state           VARCHAR(50),
           address1             VARCHAR(50),
           address2             VARCHAR(50),
           city                 VARCHAR(50),
           state                VARCHAR(50),
           zip                  VARCHAR(50),
           employee_address     VARCHAR(150),
           marital_status       VARCHAR(30),
           marital_status_state VARCHAR(20),
           exemptions           VARCHAR(50),
           state_allowance      INT,
           pay_freq             VARCHAR(50),
           hire_date            DATE,
           lpayagent            INT,
           cagentno             VARCHAR(10),
           agent_name           VARCHAR(40),
           agent_caddr1         VARCHAR(40),
           agent_caddr2         VARCHAR(40),
           agent_ccity          VARCHAR(30),
           agent_cstate         VARCHAR(30),
           agent_czip           VARCHAR(10),
           agent_address        VARCHAR(150),
           agent_chomevenue     VARCHAR(10),
           pay_type             VARCHAR(50),
           check_number         VARCHAR(50),
           check_date           DATE,
           net_pay              NUMERIC(16, 2),
           check_amount         DECIMAL(18, 2),
           deposit              DECIMAL(18, 2),
           check_type           VARCHAR(20),
           bank_number          VARCHAR(10),
           logo_path            VARCHAR(200),
           user_name            VARCHAR(50),
           process_center_name  VARCHAR(50),
           pc_addr_line_1       VARCHAR(100),
           pc_addr_line_2       VARCHAR(100),
           pc_addr_city         VARCHAR(50),
           pc_addr_state        VARCHAR(50),
           pc_addr_zip          VARCHAR(50),
           pc_country           VARCHAR(50),
           pc_phone             VARCHAR(50)
        );

      CREATE TABLE #tworking
        (
           idinvoice_group     BIGINT,
           idinvoice           BIGINT,
           idbatch             BIGINT,
           idps_payment        BIGINT,
           ideor_employee      BIGINT,
           caggregate          BIGINT,
           recgroup            VARCHAR(50),
           crectype            VARCHAR(10),
           cjobno              VARCHAR(10),
           invoice_number      VARCHAR(10),
           dinvoice            DATE,
           dinvworkstart       DATE,
           dinvworkend         DATE,
           ccompany            VARCHAR(100),
           cjobname            VARCHAR(50),
           cpono               VARCHAR(20),
           cjobprod            VARCHAR(30),
           cdivision           VARCHAR(60),
           csubdiv             VARCHAR(60),
           cssn                VARCHAR(50),
           cempno              VARCHAR(12),
           cempname            VARCHAR(50),
           cfedid              VARCHAR(50),
           cempyco             VARCHAR(50),
           cunionno            VARCHAR(10),
           cunionname          VARCHAR(100),
           dworkstart          DATE,
           dworkend            DATE,
           ccustprdno          VARCHAR(20),
           cprddesc            VARCHAR(50),
           caddr1              VARCHAR(70),
           caddr2              VARCHAR(70),
           ccity               VARCHAR(50),
           cstate              VARCHAR(50),
           czip                VARCHAR(10),
           employee_address    VARCHAR(150),
           chomevenue          VARCHAR(100),
           chomedept           VARCHAR(100),
           cemppaytype         VARCHAR(10),
           dhiredate           DATE,
           cmarry              VARCHAR(30),
           cmarryst            VARCHAR(20),
           nfallow             SMALLINT,
           nsallow             SMALLINT,
           cperfdesc           VARCHAR(100),
           cpayperiod          VARCHAR(2),
           cworkstate          VARCHAR(100),
           cchkno              VARCHAR(10),
           ctrsno              VARCHAR(10),
           cbankno             VARCHAR(10),
           dcheck              DATE,
           nnetamt             NUMERIC(16, 2),
           nchkamt             NUMERIC(16, 2),
           nepamt              NUMERIC(16, 2),
           cdatestr            VARCHAR(500),
           lpayagent           INT,
           cagentno            VARCHAR(10),
           agent_name          VARCHAR(40),
           agent_caddr1        VARCHAR(40),
           agent_caddr2        VARCHAR(40),
           agent_ccity         VARCHAR(20),
           agent_cstate        VARCHAR(15),
           agent_czip          VARCHAR(10),
           agent_address       VARCHAR(150),
           agent_chomevenue    VARCHAR(10),
           ccheck_type         VARCHAR(20),
           logo_path           VARCHAR(200),
           user_name           VARCHAR(50),
           process_center_name VARCHAR(50),
           pc_addr_line_1      VARCHAR(100),
           pc_addr_line_2      VARCHAR(100),
           pc_addr_city        VARCHAR(50),
           pc_addr_state       VARCHAR(50),
           pc_addr_zip         VARCHAR(50),
           pc_country          VARCHAR(50),
           pc_phone            VARCHAR(50),
           parameters          VARCHAR(500)
        )

      IF isnull(@P_Eor, '') = '' -- running from dev IDE, not Application
        BEGIN
            SELECT *
            FROM   #tworking

            RETURN
        END

      SELECT     DISTINCT
                 tch.timecard_header_id,
                 batch.batch_id,
                 inv.invoice_id,
                 inv_grp.invoice_group_id,
                 proj.project_id,
                 client.client_id,
                 office.office_id,
                 ps.pay_sheet_id,
                 eor.eor_id
      INTO       #tmpkeys
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Pa_Batch batch ON batch.batch_id = tch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = batch.project_id
      INNER JOIN Capspay.Cl_Client client ON client.client_id = proj.client_id
      INNER JOIN Capspay.Ax_Office office ON office.office_id = batch.office_id
                                             AND office.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.invoice_group_id = inv_grp.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
      INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = client.eor_id
      WHERE      (isnull(@P_Office, '') = ''
                   OR @P_Office = office.process_center_name)
                 AND (isnull(@P_Client_Ids, '') = ''
                       OR client.client_id IN (SELECT client_id
                                               FROM   #tmp_client_id))
                 AND (isnull(@P_Invoice_From, '') = ''
                       OR @P_Invoice_From <= inv.invoice_num)
                 AND (isnull(@P_Invoice_To, '') = ''
                       OR @P_Invoice_To >= inv.invoice_num)
                 AND (isnull(@P_Project_Ids, '') = ''
                       OR proj.project_id IN (SELECT project_id
                                              FROM   #tmp_project_id))
                 AND (isnull(@P_Batch_From, '') = ''
                       OR @P_Batch_From <= batch.batch_id)
                 AND (isnull(@P_Batch_To, '') = ''
                       OR @P_Batch_To >= batch.batch_id)
                 AND (isnull(@P_Ssn_From, '') = ''
                       OR @P_Ssn_From <= emp_master.ssn)
                 AND (isnull(@P_Ssn_To, '') = ''
                       OR @P_Ssn_To > = emp_master.ssn)
                 AND (isnull(@P_Invoice_Date_From, '') = ''
                       OR @P_Invoice_Date_From <= inv_grp.pay_date)
                 AND (isnull(@P_Invoice_Date_To, '') = ''
                       OR @P_Invoice_Date_To >= inv_grp.pay_date)
                 AND (isnull(@P_Check_Date_From, '') = ''
                       OR @P_Check_Date_From <= ps.pay_date)
                 AND (isnull(@P_Check_Date_To, '') = ''
                       OR @P_Check_Date_To >= ps.pay_date)
                 AND (isnull(@P_Invoice_Group_From, '') = ''
                       OR @P_Invoice_Group_From <= inv_grp.invoice_group_id)
                 AND (isnull(@P_Invoice_Group_To, '') = ''
                       OR @P_Invoice_Group_To >= inv_grp.invoice_group_id)
                 AND (isnull(@P_Eor, '') = ''
                       OR @P_Eor = eor.eor_id)

      INSERT INTO @V_Timecard_Header_Id
      SELECT DISTINCT
             timecard_header_id
      FROM   #tmpkeys
      WHERE  timecard_header_id > 0

      INSERT INTO @V_Gross_Lines
      EXEC Capspay.[rp_gross_lines]
        @V_Timecard_Header_Id;

      WITH Tnetpay(idpay_sheet, ideor_employee, transaction_type, amount)
           AS (SELECT     gross.pay_sheet_id,
                          gross.eor_employee_id,
                          (CASE
                             WHEN MAX(CONVERT(INT, pay_type.is_taxable)) = 1 THEN
                               'E-T'
                             ELSE
                               'E-NT'
                           END),
                          SUM(gross.pay_amount) AS amount
               FROM       @V_Gross_Lines gross
               INNER JOIN Capspay.Pr_Pay_Type pay_type ON pay_type.pay_type_id = gross.pay_type_id
                                                          AND pay_type.is_deleted = 0
               GROUP      BY
                 gross.pay_sheet_id,
                 gross.eor_employee_id
               UNION ALL
               SELECT     pay_sheet.pay_sheet_id,
                          pay_sheet.eor_employee_id,
                          'T',
                          SUM(tax.amount * -1) AS amount
               FROM       @V_Timecard_Header_Id
               INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = [@v_Timecard_Header_Id].id
                                                            AND tch.is_deleted = 0
               INNER JOIN Capspay.Ps_Eor_Tax tax ON tax.timecard_header_id = tch.timecard_header_id
                                                    AND tax.is_deleted = 0
               INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = tch.pay_sheet_id
                                                            AND pay_sheet.is_deleted = 0
               WHERE      tax.is_employee_tax = 1
               GROUP      BY
                 pay_sheet.pay_sheet_id,
                 pay_sheet.eor_employee_id
               UNION ALL
               SELECT     pay_sheet.pay_sheet_id,
                          pay_sheet.eor_employee_id,
                          'D',
                          SUM(deduction.amount * -1) AS amount
               FROM       @V_Timecard_Header_Id
               INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = [@v_Timecard_Header_Id].id
                                                            AND tch.is_deleted = 0
               INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON tch.timecard_header_id = deduction.timecard_header_id
                                                                     AND deduction.is_not_taken = 0
                                                                     AND deduction.is_deleted = 0
               INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = tch.pay_sheet_id
                                                            AND pay_sheet.is_deleted = 0
               GROUP      BY
                 pay_sheet.pay_sheet_id,
                 pay_sheet.eor_employee_id
               UNION ALL
               SELECT     pay_sheet.pay_sheet_id,
                          pay_sheet.eor_employee_id,
                          'G',
                          SUM(deduction.amount * -1) AS amount
               FROM       (SELECT DISTINCT
                                  pay_sheet_id
                           FROM   #tmpkeys
                           WHERE  pay_sheet_id > 0) pay_sheet_ids
               INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = pay_sheet_ids.pay_sheet_id
                                                            AND pay_sheet.is_deleted = 0
               INNER JOIN Capspay.Ps_Deduction deduction ON deduction.pay_sheet_id = pay_sheet.pay_sheet_id
                                                            AND deduction.is_deleted = 0
               GROUP      BY
                 pay_sheet.pay_sheet_id,
                 pay_sheet.eor_employee_id)
      --
      INSERT INTO #tregister
                  (aggregateby,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   idpay_sheet,
                   idps_payment,
                   ideor_employee,
                   job,
                   job_name,
                   job_prod,
                   job_number,
                   division,
                   subdivision,
                   custprdno,
                   prddesc,
                   work_start_date,
                   work_end_date,
                   company,
                   invoice_number,
                   invoice_date,
                   employee_name,
                   employee_number,
                   ssn,
                   fedid,
                   empyco,
                   home_venue_code,
                   home_dept,
                   emppaytype,
                   title,
                   union_number,
                   union_description,
                   work_state,
                   address1,
                   address2,
                   city,
                   state,
                   zip,
                   employee_address,
                   marital_status,
                   marital_status_state,
                   exemptions,
                   state_allowance,
                   pay_freq,
                   hire_date,
                   lpayagent,
                   cagentno,
                   agent_name,
                   agent_caddr1,
                   agent_caddr2,
                   agent_ccity,
                   agent_cstate,
                   agent_czip,
                   agent_address,
                   agent_chomevenue,
                   pay_type,
                   check_number,
                   check_date,
                   net_pay,
                   check_amount,
                   deposit,
                   check_type,
                   bank_number,
                   logo_path,
                   user_name,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT     (CASE
                    WHEN @P_Aggregate_By = 'Invoice' THEN
                      CAST(inv.invoice_num AS VARCHAR)
                    WHEN @P_Aggregate_By = 'Job' THEN
                      CAST(proj.project_id AS VARCHAR)
                    ELSE
                      CAST(inv.invoice_num AS VARCHAR)
                  END) AS aggregateby,
                 batch.batch_id,
                 inv.invoice_id,
                 inv_grp.invoice_group_id,
                 pay_sheet.pay_sheet_id,
                 pay.ps_payment_id,
                 emp.eor_employee_id,
                 proj.project_id AS job,
                 proj.proj_name AS job_name,
                 cont_type.contract_type AS job_prod,
                 proj.job_number AS job_number,
                 master_emp.home_division AS division,
                 master_emp.home_department AS subdivision,
                 proj.job_number AS custprdno,
                 proj.proj_name AS prddesc,
                 gross.work_start_date AS work_start_date,
                 gross.work_end_date AS work_end_date,
                 client.client_name AS company,
                 inv.invoice_num AS invoice_number,
                 inv_grp.pay_date AS invoice_date,
                 concat(master_emp.last_name, ', ', master_emp.first_name, ' ', master_emp.middle_initial) AS employee_name,
                 cl_emp.am_employee_num AS employee_number,
                 (CASE
                    WHEN LEN(master_emp.ssn) = 9 THEN
                      concat(LEFT(master_emp.ssn, 3), '-', SUBSTRING(master_emp.ssn, 4, 2), '-', RIGHT(master_emp.ssn, 4))
                    ELSE
                      master_emp.ssn
                  END) AS ssn,
                 corp.fed_id AS fedid,
                 corp.corp_name AS empyco,
                 master_emp.home_venue AS home_venue_code,
                 gross.occ_code AS home_dept,
                 emp_type.employee_type AS emppaytype,
                 gross.occ_desc AS title,
                 union_local.union_id AS union_number,
                 union_local.description AS union_description,
                 gross.work_state AS work_state,
                 emp_addr.addr_line_1 AS address1,
                 emp_addr.addr_line_2 AS address2,
                 emp_addr.city AS city,
                 emp_addr.state AS state,
                 emp_addr.zip AS zip,
                 concat(isnull(emp_addr.addr_line_1, ''), ' ', isnull(emp_addr.addr_line_2, ''), ' ', isnull(emp_addr.city, ''), (CASE
                                                                                                                                    WHEN isnull(emp_addr.state, '') = '' THEN
                                                                                                                                      ''
                                                                                                                                    ELSE
                                                                                                                                      ', '
                                                                                                                                  END), isnull(emp_addr.state, ''), ' ', isnull(emp_addr.zip, '')) AS
                 employee_address,
                 w4_lu.description AS marital_status,
                 COALESCE(su_lookup_filing_status.description, state_filing_status.state_tax_item) AS marital_status_state,
                 w4_fed.num_allowances AS exemptions,
                 NULL AS state_allowance,
                 emp.pay_frequency AS pay_freq,
                 emp.eor_hire_date AS hire_date,
                 emp.is_pay_to_agent AS lpayagent,
                 agent.agent_num AS cagentno,
                 agent.agent_name,
                 agent.addr_line_1 AS agent_caddr1,
                 agent.addr_line_2 AS agent_caddr2,
                 agent.city AS agent_ccity,
                 agent.state AS agent_cstate,
                 agent.zip AS agent_czip,
                 concat(isnull(agent.addr_line_1, ''), ' ', isnull(agent.addr_line_2, ''), ' ', isnull(agent.city, ''), (CASE
                                                                                                                           WHEN isnull(agent.state, '') = '' THEN
                                                                                                                             ''
                                                                                                                           ELSE
                                                                                                                             ', '
                                                                                                                         END), isnull(agent.state, ''), ' ', isnull(agent.zip, '')) AS agent_address,
                 '?' AS agent_chomevenue,
                 pay.payment_type AS pay_type,
                 isnull(CAST(pay.check_number AS VARCHAR(50)), 'N/A') AS check_number,
                 pay_sheet.pay_date AS check_date,
                 net_pay.net_pay AS net_pay,
                 (CASE
                    WHEN pay.payment_type = 'C' THEN
                      pay.amount
                    ELSE
                      0
                  END) AS check_amount,
                 (CASE
                    WHEN pay.payment_type = 'D' THEN
                      pay.amount
                    ELSE
                      0
                  END) AS deposit,
                 (CASE
                    WHEN pay.payment_type = 'D' THEN
                      'Deposit'
                    WHEN pay.payment_type = 'C' THEN
                      'Regular'
                    ELSE
                      'Regular/Deposit'
                  END) AS check_type,
                 pay.bank_id AS bank_number,
                 eor.logo_path,
                 concat(isnull(sys_user.first_name, ''), ' ', isnull(sys_user.last_name, '')) AS user_name,
                 office.process_center_name AS process_center_name,
                 office.addr_line_1 AS pc_addr_line_1,
                 office.addr_line_2 AS pc_addr_line_2,
                 office.addr_city AS pc_addr_city,
                 office.addr_state AS pc_addr_state,
                 office.addr_zip AS pc_addr_zip,
                 office.addr_country AS pc_country,
                 office.phone AS pc_phone
      FROM       @V_Gross_Lines gross
      INNER JOIN #tmpkeys keys ON keys.timecard_header_id = gross.timecard_header_id
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = gross.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON batch.batch_id = tch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = gross.pay_sheet_id
                                                   AND pay_sheet.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pay ON pay.pay_sheet_id = pay_sheet.pay_sheet_id
                                           AND pay.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Eor eor ON eor.eor_id = inv_grp.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Office office ON office.office_id = batch.office_id
                                             AND office.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project proj ON proj.project_id = inv_grp.project_id
                                            AND proj.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
      LEFT JOIN  Capspay.Cl_Client client ON client.client_id = inv_grp.client_id
                                             AND client.is_deleted = 0
      LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = gross.project_employee_id
                                                         AND proj_emp.is_deleted = 0
      LEFT JOIN  Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                               AND cl_emp.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = gross.eor_employee_id
                                                AND emp.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master master_emp ON master_emp.eor_employee_master_id = emp.eor_employee_master_id
      LEFT JOIN  Capspay.Ax_Union_Local union_local ON union_local.union_local_id = gross.union_local_id
                                                       AND union_local.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp corp ON corp.eor_loan_out_corp_id = emp.eor_loan_out_corp_id
                                                      AND corp.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Agent agent ON agent.agent_id = emp.agent_id
                                           AND agent.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                      AND emp_type.is_deleted = 0
      LEFT JOIN  (SELECT     ps.pay_sheet_id,
                             MAX(w4_fed_max.eor_employee_id) AS ideor_employee,
                             MAX(w4_fed_max.effective_date) AS max_effective_date
                  FROM       Capspay.Ps_Pay_Sheet ps
                  INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4_fed_max ON ps.eor_employee_id = w4_fed_max.eor_employee_id
                  WHERE      w4_fed_max.is_deleted = 0
                             AND w4_fed_max.effective_date <= ps.pay_date
                  GROUP      BY
                   ps.pay_sheet_id) w4_effective ON pay_sheet.pay_sheet_id = w4_effective.pay_sheet_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON w4_effective.ideor_employee = w4_fed.eor_employee_id
                                                          AND w4_effective.max_effective_date = w4_fed.effective_date
      LEFT JOIN  Capspay.Su_Lookup w4_lu ON w4_lu.lookup_name = 'FED_FILING_STATUS'
                                            AND w4_lu.value = w4_fed.filing_status
      LEFT JOIN  (SELECT     ps.pay_sheet_id,
                             MAX(w4_state_max.eor_employee_id) AS ideor_employee,
                             MAX(w4_state_max.effective_date) AS max_effective_date
                  FROM       Capspay.Ps_Pay_Sheet ps
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ig.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state_max ON ps.eor_employee_id = w4_state_max.eor_employee_id
                  WHERE      w4_state_max.is_deleted = 0
                             AND CONVERT(DATE, w4_state_max.effective_date) <= ps.pay_date
                  GROUP      BY
                   ps.pay_sheet_id) w4_state_effective ON pay_sheet.pay_sheet_id = w4_state_effective.pay_sheet_id
      LEFT JOIN  (SELECT    eor_emp.eor_employee_id,
                            w4_state.state,
                            w4_state.effective_date,
                            sym.description,
                            isnull(w4_state.value, 0) AS state_tax_item
                  FROM      Capspay.Eo_Eor_Employee eor_emp
                  LEFT JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                         AND w4_state.is_deleted = 0
                                                                         AND eor_emp.is_deleted = 0
                  LEFT JOIN #temp_Sym sym ON w4_state.state = sym.stateabbrev
                                                                 AND w4_state.internal_param_name = sym.internalparmname
                  WHERE     sym.description = 'Regular allowances') state_tax ON state_tax.eor_employee_id = w4_state_effective.ideor_employee
                                                                                 AND state_tax.state = w4_fed.res_state
                                                                                 AND state_tax.effective_date = w4_state_effective.max_effective_date
      LEFT JOIN  (SELECT    eor_emp.eor_employee_id,
                            w4_state.state,
                            w4_state.effective_date,
                            sym.description,
                            isnull(w4_state.value, 0) AS state_tax_item
                  FROM      Capspay.Eo_Eor_Employee eor_emp
                  LEFT JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                         AND w4_state.is_deleted = 0
                                                                         AND eor_emp.is_deleted = 0
                  LEFT JOIN #temp_Sym sym ON w4_state.state = sym.stateabbrev
                                                                 AND w4_state.internal_param_name = sym.internalparmname
                  WHERE     sym.description = 'Filing Status') state_filing_status ON state_filing_status.eor_employee_id = w4_state_effective.ideor_employee
                                                                                      AND state_filing_status.state = w4_fed.res_state
                                                                                      AND state_filing_status.effective_date = w4_state_effective.max_effective_date
      LEFT JOIN  Capspay.Su_Lookup su_lookup_filing_status ON su_lookup_filing_status.lookup_name = 'STATE_FILING_STATUS'
                                                              AND su_lookup_filing_status.value = state_filing_status.state_tax_item
      LEFT JOIN  (SELECT     ps.pay_sheet_id,
                             MAX(eor_emp_addr_max.eor_employee_id) AS ideor_employee,
                             MAX(eor_emp_addr_max.effective_date) AS max_effective_date
                  FROM       Capspay.Ps_Pay_Sheet ps
                  INNER JOIN Capspay.Eo_Eor_Employee_Address eor_emp_addr_max ON ps.eor_employee_id = eor_emp_addr_max.eor_employee_id
                  WHERE      eor_emp_addr_max.is_deleted = 0
                             AND eor_emp_addr_max.effective_date <= ps.pay_date
                  GROUP      BY
                   ps.pay_sheet_id) eor_emp_addr_effective ON pay_sheet.pay_sheet_id = eor_emp_addr_effective.pay_sheet_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON pay_sheet.pay_sheet_id = eor_emp_addr_effective.pay_sheet_id
                                                             AND eor_emp_addr_effective.ideor_employee = emp_addr.eor_employee_id
                                                             AND eor_emp_addr_effective.max_effective_date = emp_addr.effective_date
                                                             AND emp_addr.is_deleted = 0
      LEFT JOIN  (SELECT Tnetpay.idpay_sheet,
                         MAX(Tnetpay.ideor_employee) AS ideor_employee,
                         SUM(Tnetpay.amount) AS net_pay
                  FROM   Tnetpay
                  GROUP  BY
                   Tnetpay.idpay_sheet) net_pay ON net_pay.idpay_sheet = pay.pay_sheet_id
                                                   AND net_pay.ideor_employee = emp.eor_employee_id
      LEFT JOIN  Capspay.Sys_Security_User sys_user ON sys_user.security_user_id = @P_User_Id
      WHERE      (isnull(@P_Work_Date_From, '') = ''
                   OR @P_Work_Date_From <= gross.work_start_date)
                 AND (isnull(@P_Work_Date_To, '') = ''
                       OR @P_Work_Date_To >= gross.work_start_date)

      -- select * from tRegister;
      --	home_dept,
      --	title,
      --	work_state,
      INSERT INTO #tworking
                  (idinvoice_group,
                   idinvoice,
                   idbatch,
                   idps_payment,
                   ideor_employee,
                   caggregate,
                   recgroup,
                   crectype,
                   cjobno,
                   invoice_number,
                   dinvoice,
                   dinvworkstart,
                   dinvworkend,
                   ccompany,
                   cjobname,
                   cpono,
                   cjobprod,
                   cdivision,
                   csubdiv,
                   cssn,
                   cempno,
                   cempname,
                   cfedid,
                   cempyco,
                   cunionno,
                   cunionname,
                   dworkstart,
                   dworkend,
                   ccustprdno,
                   cprddesc,
                   caddr1,
                   caddr2,
                   ccity,
                   cstate,
                   czip,
                   employee_address,
                   chomevenue,
                   chomedept,
                   cemppaytype,
                   dhiredate,
                   cmarry,
                   cmarryst,
                   nfallow,
                   nsallow,
                   cperfdesc,
                   cpayperiod,
                   cworkstate,
                   cchkno,
                   ctrsno,
                   cbankno,
                   dcheck,
                   nnetamt,
                   nchkamt,
                   nepamt,
                   cdatestr,
                   lpayagent,
                   cagentno,
                   agent_name,
                   agent_caddr1,
                   agent_caddr2,
                   agent_ccity,
                   agent_cstate,
                   agent_czip,
                   agent_address,
                   agent_chomevenue,
                   ccheck_type,
                   logo_path,
                   user_name,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   parameters)
      SELECT idinvoice_group,
             idinvoice,
             idbatch,
             idps_payment,
             ideor_employee,
             aggregateby AS caggregate,
             '?' AS recgroup,
             '01-empdtl' AS crectype,
             job AS cjobno,
             invoice_number,
             invoice_date AS dinvoice,
             MIN(work_start_date) AS dinvworkstart,
             MAX(work_start_date) AS dinvworkend,
             company AS ccompany,
             job_name AS cjobname,
             job_number AS cpono,
             job_prod AS cjobprod,
             division AS cdivision,
             subdivision AS csubdiv,
             ssn AS cssn,
             employee_number AS cempno,
             employee_name AS cempname,
             fedid AS cfedid,
             empyco AS cempyco,
             union_number AS cunionno,
             union_description AS cunionname,
             MIN(work_start_date) AS dworkstart,
             MAX(work_start_date) AS dworkend,
             custprdno AS ccustprdno,
             prddesc AS cprddesc,
             address1 AS caddr1,
             address2 AS caddr2,
             city AS ccity,
             state AS cstate,
             zip AS czip,
             employee_address,
             home_venue_code AS chomevenue,
             MAX(home_dept) AS chomedept,
             emppaytype AS cemppaytype,
             hire_date AS dHireDate,
             marital_status AS cmarry,
             marital_status_state AS cmarryst,
             exemptions AS nfallow,
             state_allowance AS nsallow,
             MAX(title) AS cperfdesc,
             pay_freq AS cpayperiod,
             work_state AS cworkstate,
             check_number AS cchkno,
             idps_payment AS ctrsno,
             bank_number AS cbankno,
             check_date AS dcheck,
             net_pay,
             check_amount AS nchkamt,
             deposit AS nepamt,
             concat(format(MIN(work_start_date), 'MM/dd/yyyy'), ' - ', format(MAX(work_start_date), 'MM/dd/yyyy')) AS cdatestr,
             lpayagent,
             cagentno,
             agent_name,
             agent_caddr1,
             agent_caddr2,
             agent_ccity,
             agent_cstate,
             agent_czip,
             agent_address,
             agent_chomevenue,
             check_type AS ccheck_type,
             logo_path,
             user_name,
             process_center_name,
             pc_addr_line_1,
             pc_addr_line_2,
             pc_addr_city,
             pc_addr_state,
             pc_addr_zip,
             pc_country,
             pc_phone,
             @V_Param_Str AS parameters
      FROM   #tregister
      GROUP  BY
        idinvoice_group,
        idinvoice,
        idbatch,
        idps_payment,
        ideor_employee,
        aggregateby,
        job,
        invoice_number,
        invoice_date,
        company,
        job_name,
        job_number,
        job_prod,
        division,
        subdivision,
        ssn,
        employee_number,
        employee_name,
        fedid,
        empyco,
        union_number,
        union_description,
        custprdno,
        prddesc,
        address1,
        address2,
        city,
        state,
        zip,
        employee_address,
        home_venue_code,
        emppaytype,
        hire_date,
        marital_status,
        marital_status_state,
        exemptions,
        state_allowance,
        pay_freq,
        check_number,
        idps_payment,
        bank_number,
        check_date,
        net_pay,
        check_amount,
        deposit,
        lpayagent,
        cagentno,
        agent_name,
        agent_caddr1,
        agent_caddr2,
        agent_ccity,
        agent_cstate,
        agent_czip,
        agent_address,
        agent_chomevenue,
        check_type,
        logo_path,
        user_name,
        process_center_name,
        pc_addr_line_1,
        pc_addr_line_2,
        pc_addr_city,
        pc_addr_state,
        pc_addr_zip,
        pc_country,
        pc_phone,
        work_state

      SELECT idinvoice_group,
             idinvoice,
             idbatch,
             idps_payment,
             ideor_employee,
             caggregate,
             recgroup,
             crectype,
             cjobno,
             invoice_number,
             format(dinvoice, 'MM/dd/yyyy') AS dinvoice,
             dinvworkstart,
             dinvworkend,
             ccompany,
             cjobname,
             cpono,
             cjobprod,
             cdivision,
             csubdiv,
             cssn,
             cempno,
             cempname,
             cfedid,
             cempyco,
             cunionno,
             cunionname,
             dworkstart,
             dworkend,
             ccustprdno,
             cprddesc,
             caddr1,
             caddr2,
             ccity,
             cstate,
             czip,
             employee_address,
             chomevenue,
             chomedept,
             cemppaytype,
             format(dhiredate, 'MM/dd/yyyy') AS dHireDate,
             cmarry,
             cmarryst,
             nfallow,
             nsallow,
             cperfdesc,
             cpayperiod,
             cworkstate,
             cchkno,
             ctrsno,
             cbankno,
             format(dcheck, 'MM/dd/yyyy') AS dcheck,
             nnetamt,
             nchkamt,
             nepamt,
             cdatestr,
             lpayagent,
             cagentno,
             agent_name,
             agent_caddr1,
             agent_caddr2,
             agent_ccity,
             agent_cstate,
             agent_czip,
             agent_address,
             agent_chomevenue,
             ccheck_type,
             logo_path,
             user_name,
             process_center_name,
             pc_addr_line_1,
             pc_addr_line_2,
             pc_addr_city,
             pc_addr_state,
             pc_addr_zip,
             pc_country,
             pc_phone,
             parameters
      FROM   #tworking
      ORDER  BY
        caggregate,
        cdivision,
        csubdiv,
        cempname,
        cchkno,
        crectype,
        cunionno,
        ccustprdno

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tRegister') IS NOT NULL
        DROP TABLE #tregister

      IF OBJECT_ID('tempdb..#tNetPay') IS NOT NULL
        DROP TABLE #tnetpay
  ----------------------------------------------------------------------------------------------------
  END

GO

