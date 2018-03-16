SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_local_21_contribution] @P_Office_Id             VARCHAR(MAX),
                                                     @P_Client_Ids            VARCHAR(MAX),
                                                     @P_Project_Ids           VARCHAR(MAX),
                                                     @P_Invoice_Group_Id_From BIGINT,
                                                     @P_Invoice_Group_Id_To   BIGINT,
                                                     @P_Invoice_Number_From   BIGINT,
                                                     @P_Invoice_Number_To     BIGINT,
                                                     @P_Batch_Id_From         BIGINT,
                                                     @P_Batch_Id_To           BIGINT,
                                                     @P_Union_Ids             VARCHAR(MAX),
                                                     @P_Contract_Ids          VARCHAR(MAX),
                                                     @P_Invoice_Date_From     DATE,
                                                     @P_Invoice_Date_To       DATE,
                                                     @P_Check_Date_From       DATE,
                                                     @P_Check_Date_To         DATE,
                                                     @P_Work_Date_From        DATE,
                                                     @P_Work_Date_To          DATE,
                                                     @P_Is_Show_Adjustment    SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                                     @P_Sort_By               VARCHAR(50),
                                                     @P_Aggregate_By          VARCHAR(50),
                                                     @P_Print_Params          BIT,
                                                     @P_Eor_Id                SMALLINT,
                                                     @P_User_Id               INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- Development
      DECLARE @SWGV_paramStr VARCHAR(MAX);
      DECLARE @pOffice_from VARCHAR(8000);
      DECLARE @pOffice_to VARCHAR(8000);
      DECLARE @SWGV_username VARCHAR(8000);
      DECLARE @SWGV_logo_path VARCHAR(8000);
      DECLARE @SWGV_corp_name VARCHAR(8000);
      DECLARE @SWGV_reportTitle VARCHAR(8000);
      DECLARE @sql NVARCHAR(MAX);

      IF COALESCE(@P_Eor_Id, '') = '57' -- running from CR, not Application
        BEGIN
            SET @P_Eor_Id = '1'; -- set to '57' when finished Dev (to speed up DB Verify)
            SET @P_Office_Id = NULL;
            SET @P_Client_Ids = NULL;
            SET @P_Union_Ids = NULL;
            SET @P_Contract_Ids = NULL;
            SET @P_Invoice_Number_From = NULL;
            SET @P_Invoice_Number_To = NULL;
            SET @P_Batch_Id_From = '117215';
            SET @P_Batch_Id_To = '117215';
            SET @P_Invoice_Date_From = NULL;
            SET @P_Invoice_Date_To = NULL;
            SET @P_Check_Date_From = NULL;
            SET @P_Check_Date_To = NULL;
            SET @P_Work_Date_From = NULL;
            SET @P_Work_Date_To = NULL;
            SET @P_Sort_By = 'Invoice';
            SET @P_User_Id = (SELECT security_user_id
                              FROM   CapsPay.Sys_Security_User
                              WHERE  user_id = 'manusd'
                                     AND is_deleted = 0);
        END;

      CREATE TABLE #tmp_rate_group_id
        (
           rate_group_id INT
        );

      CREATE TABLE #tmp_work_state_id --
        (
           work_state_id INT
        );

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_union_local_id Select '
                 + REPLACE(@P_Union_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + REPLACE(@P_Contract_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'SSN';

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice';

      IF @P_Is_Show_Adjustment IS NULL
        SET @P_Is_Show_Adjustment = 0; -- include
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @SWGV_paramStr = '';

      IF @P_Office_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Office: ', @pOffice_from);

            IF @pOffice_to IS NOT NULL
               AND @pOffice_to != @pOffice_from
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pOffice_to, ';    ');
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
        END;

      IF @P_Client_Ids IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                          concat(';', icl.am_customer_num)
                                                                                   FROM   Capspay.Cl_Client icl
                                                                                   JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                   ORDER  BY
                                                                                    concat(';', icl.am_customer_num)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ');
        END;

      IF @P_Union_Ids IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Union: ', (SELECT STUFF((SELECT DISTINCT
                                                                                         concat(';', icl.union_id)
                                                                                  FROM   Capspay.Ax_Union_Local icl
                                                                                  JOIN   #tmp_union_local_id tc ON tc.union_local_id = icl.union_local_id
                                                                                  ORDER  BY
                                                                                   concat(';', icl.union_id)
                                                                                  FOR XML PATH ('')), 1, 1, '') AS Union_Id), ';    ');
        END;

      IF @P_Contract_Ids IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Contract: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            concat(';', icl.contract_name)
                                                                                     FROM   Capspay.Hg_Contract icl
                                                                                     JOIN   #tmp_contract_id tc ON tc.contract_id = icl.contract_id
                                                                                     ORDER  BY
                                                                                      concat(';', icl.contract_name)
                                                                                     FOR XML PATH ('')), 1, 1, '') AS Contract_Name), ';    ');
        END;

      IF @P_Invoice_Number_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Invoice #: ', @P_Invoice_Number_From);

            IF @P_Invoice_Number_To IS NOT NULL
               AND @P_Invoice_Number_To != @P_Invoice_Number_From
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @P_Invoice_Number_To, ';    ');
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
        END;

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Batch #: ', @P_Batch_Id_From);

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @P_Batch_Id_To, ';    ');
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
        END;

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'));

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
        END;

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'));

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
        END;

      IF @P_Is_Show_Adjustment IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Adjustments: ', (CASE @P_Is_Show_Adjustment
                                                                        WHEN 0 THEN
                                                                          'Exclude'
                                                                        WHEN 1 THEN
                                                                          'Include'
                                                                        WHEN 2 THEN
                                                                          'Adjustments only'
                                                                      END), ';    ');

      IF @P_Sort_By IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Sort By: ', @P_Sort_By);
      ELSE
        SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');

      IF @P_Aggregate_By IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Aggregate By: ', @P_Aggregate_By, ';    ');

      --	---------------------------
      -- 	Temporary tables/globals
      --	---------------------------
      SET @SWGV_username = (SELECT concat(usr.first_name, ' ', usr.last_name)
                            FROM   CapsPay.Sys_Security_User usr
                            WHERE  usr.security_user_id = @P_User_Id);
      SET @SWGV_logo_path = (SELECT logo_path
                             FROM   CapsPay.Aa_Eor
                             WHERE  eor_id = @P_Eor_Id
                                    AND is_deleted = 0);
      SET @SWGV_corp_name = (SELECT corp_name
                             FROM   CapsPay.Aa_Eor
                             WHERE  eor_id = @P_Eor_Id
                                    AND is_deleted = 0);
      SET @SWGV_reportTitle = 'Local 21 Contribution Report';

      --	tables created in called SP
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
        DROP TABLE #generic_union_keys;

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data;

      IF OBJECT_ID('tempdb..#tmp_Addr') IS NOT NULL
        DROP TABLE #tmp_Addr;

      IF OBJECT_ID('tempdb..#tmp_Result') IS NOT NULL
        DROP TABLE #tmp_Result;

      IF OBJECT_ID('tempdb..#tmp_Batches') IS NOT NULL
        DROP TABLE #tmp_Batches;

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #generic_keys
        (
           aggregate_by         VARCHAR(50),
           idinvoice            BIGINT,
           ideor_employee       BIGINT,
           ssn                  VARCHAR(20),
           ideor_loan_out_corp  BIGINT,
           idpay_sheet          BIGINT NOT NULL DEFAULT '0',
           idclient             BIGINT NOT NULL DEFAULT '0',
           idtimecard_header    BIGINT NOT NULL DEFAULT '0',
           idtimecard_day       BIGINT NOT NULL DEFAULT '0',
           is_date_range        TINYINT,
           payroll_end_date     VARCHAR(10) DEFAULT NULL,
           idunionlocal         BIGINT DEFAULT NULL,
           idcontract           BIGINT DEFAULT NULL,
           idscheduleoccupation BIGINT DEFAULT NULL
        );

      CREATE INDEX ix_aggregate_by
        ON #generic_keys( aggregate_by );

      CREATE INDEX ix_ssn
        ON #generic_keys( ssn );

      CREATE INDEX ix_idInvoice
        ON #generic_keys( idinvoice );

      CREATE INDEX ix_ideor_employee
        ON #generic_keys( ideor_employee );

      CREATE INDEX ix_idTimecard_header
        ON #generic_keys( idtimecard_header );

      CREATE INDEX ix_idClient
        ON #generic_keys( idclient );

      CREATE TABLE #generic_union_keys
        (
           id                    INT IDENTITY PRIMARY KEY,
           aggregate_by          VARCHAR(50),
           idinvoice             BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           process_center_name   VARCHAR(45) NOT NULL,
           idpay_sheet           BIGINT NOT NULL DEFAULT '0',
           payee                 VARCHAR(200) DEFAULT NULL,
           idtimecard_header     BIGINT NOT NULL DEFAULT '0',
           idtimecard_day        BIGINT NOT NULL DEFAULT '0',
           is_fringeable_day     TINYINT NOT NULL DEFAULT '0',
           is_negative           TINYINT NOT NULL DEFAULT '0',
           fringe_effective_date DATE,
           idclient              BIGINT NOT NULL DEFAULT '0',
           idproject             BIGINT NOT NULL DEFAULT '0',
           idproject_employee    BIGINT NOT NULL DEFAULT '0',
           payroll_end_date      VARCHAR(10) DEFAULT NULL,
           idscheduleoccupation  BIGINT DEFAULT NULL,
           idcontract            BIGINT DEFAULT NULL,
           contract_type         VARCHAR(20) NOT NULL,
           contract_name         VARCHAR(128) NOT NULL,
           idunionlocal          BIGINT DEFAULT NULL,
           rate_group            VARCHAR(20) NOT NULL DEFAULT '',
           union_id              VARCHAR(20) NOT NULL DEFAULT '',
           union_name            VARCHAR(255) NOT NULL,
           parent_union          VARCHAR(20) NOT NULL DEFAULT '',
           non_union             TINYINT NOT NULL DEFAULT '0',
           occ_code              VARCHAR(20) NOT NULL DEFAULT '',
           occ_description       VARCHAR(255) NOT NULL DEFAULT '',
           scale_rate            DECIMAL(20, 6) NOT NULL DEFAULT '0.000000',
           work_start_date       DATE,
           work_end_date         DATE,
           is_date_range         TINYINT,
           work_dates            VARCHAR(4000),
           work_days             INT DEFAULT NULL,
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           is_dga_vacation       TINYINT,
           pension_days          INT DEFAULT NULL,
           pension_hours         DECIMAL(18, 2) DEFAULT NULL,
           pension_gross         DECIMAL(18, 2) DEFAULT NULL,
           total_gross           DECIMAL(18, 2) DEFAULT NULL,
           scale_gross           DECIMAL(18, 2) DEFAULT NULL
        );

      CREATE INDEX ix_aggregate_by
        ON #generic_union_keys( aggregate_by );

      CREATE INDEX ix_ssn
        ON #generic_union_keys( ssn );

      CREATE INDEX ix_idInvoice
        ON #generic_union_keys( idinvoice );

      CREATE INDEX ix_ideor_employee
        ON #generic_union_keys( ideor_employee );

      CREATE INDEX ix_idTimecard_header
        ON #generic_union_keys( idtimecard_header );

      CREATE INDEX ix_iidTimecard_day
        ON #generic_union_keys( idtimecard_day );

      CREATE INDEX ix_idUnionLocal
        ON #generic_union_keys( idunionlocal );

      CREATE INDEX ix_idContract
        ON #generic_union_keys( idcontract );

      CREATE INDEX ix_idScheduleOccupation
        ON #generic_union_keys( idscheduleoccupation );

      CREATE INDEX ix_idClient
        ON #generic_union_keys( idclient );

      CREATE INDEX ix_occ_description
        ON #generic_union_keys( occ_description );

      --	create output table for Crystal
      CREATE TABLE #tmp_Result
        (
           cinvno        VARCHAR(50),
           cjobno        VARCHAR(50),
           cinvtrans     VARCHAR(1000),
           cjobname      VARCHAR(50),
           cjobprod      VARCHAR(50),
           cunionno      VARCHAR(50),
           cunionname    VARCHAR(50),
           csigno        VARCHAR(20),
           csigname      VARCHAR(50),
           coffice       VARCHAR(25),
           ccontno       VARCHAR(50),
           cconttype     VARCHAR(50),
           dcheck        DATE,
           cpono         VARCHAR(50),
           ccustno       VARCHAR(50),
           cempno        VARCHAR(50),
           cfname        VARCHAR(50),
           clname        VARCHAR(50),
           cssn          VARCHAR(11),
           caddr         VARCHAR(81),
           ccity         VARCHAR(50),
           cstate        VARCHAR(2),
           czip          VARCHAR(10),
           ccompany      VARCHAR(100),
           total_gross   DECIMAL(16, 2),
           pension_gross DECIMAL(16, 2),
           cf001col      VARCHAR(20),
           cf005col      VARCHAR(20),
           nf001amt      DECIMAL(16, 2),
           nf005amt      DECIMAL(16, 2),
           user_name     VARCHAR(50),
           eor_corp_name VARCHAR(150),
           report_title  VARCHAR(50),
           parameters    VARCHAR(MAX)
        );

      CREATE TABLE #generic_union_data
        (
           idtable                BIGINT IDENTITY,
           idproject              BIGINT,
           aggregate_by           VARCHAR(50),
           idinvoice              BIGINT,
           ideor_employee         BIGINT,
           ssn                    VARCHAR(20),
           ideor_loan_out_corp    BIGINT,
           idpay_sheet            BIGINT,
           idtimecard_header      BIGINT,
           is_negative            BIGINT,
           idunionlocal           BIGINT,
           idcontract             BIGINT,
           idscheduleoccupation   BIGINT,
           is_dga_vacation        SMALLINT,
           fringe_effective_date  DATE,
           rownumber              SMALLINT,
           union_id               VARCHAR(50),
           union_name             VARCHAR(150),
           contract_type          VARCHAR(50),
           contract_name          VARCHAR(150),
           rate_group             VARCHAR(50),
           benefit_union_code     VARCHAR(50),
           parent_union           VARCHAR(50),
           non_union              SMALLINT,
           txtype                 VARCHAR(10),
           occ_code               VARCHAR(100),
           occ_description        VARCHAR(150),
           payroll_end_date       DATE,
           work_dates             VARCHAR(8000),
           work_start_date        DATE,
           work_end_date          DATE,
           work_days              DECIMAL(18, 2),
           actual_work_hours      DECIMAL(18, 2),
           pay_units              DECIMAL(18, 2),
           emp_days               DECIMAL(18, 2),
           emp_hours              DECIMAL(18, 2),
           emp_gross              DECIMAL(18, 2),
           pension_days           DECIMAL(18, 2),
           pension_hours          DECIMAL(18, 2),
           pension_gross          DECIMAL(18, 2),
           total_gross            DECIMAL(18, 2),
           scale_gross            DECIMAL(18, 2),
           pay_rate               DECIMAL(20, 6),
           scale_rate             DECIMAL(20, 6),
           fringe_type            VARCHAR(50),
           fringe_sub_type        VARCHAR(50),
           fringe_description     VARCHAR(150),
           is_holiday             SMALLINT,
           is_vacation            SMALLINT,
           is_pension             SMALLINT,
           is_welfare             SMALLINT,
           is_annuity             SMALLINT,
           is_iap                 SMALLINT,
           is_401k                SMALLINT,
           is_dues                SMALLINT,
           benefit_group          VARCHAR(50),
           benefit_grp_id         VARCHAR(20),
           fringe_rate            DECIMAL(16, 4),
           display_rate           DECIMAL(16, 4),
           display_rate_type      VARCHAR(50),
           calc_by                VARCHAR(50),
           multiplier_code        VARCHAR(50),
           fringe_multiplier_desc VARCHAR(150),
           fringe_quantity        DECIMAL(18, 2),
           fringe_amount          DECIMAL(18, 2),
        --INDEX SWI_generic_union_data(idtable),
        --INDEX ix_aggregate_by (aggregate_by),
        --INDEX ix_ssn(ssn),
        --INDEX ix_idPay_sheet(idPay_sheet),
        --INDEX ix_idTimecard_header(idTimecard_header),
        --INDEX ix_idUnionLocal(idUnionLocal),
        --INDEX ix_idContract(idContract),
        --INDEX ix_idScheduleOccupation(idScheduleOccupation),
        --INDEX ix_occ_description(occ_description)
        );

      CREATE INDEX ix_generic_union_data_aggregate_by
        ON #generic_union_data( aggregate_by );

      CREATE INDEX ix_generic_union_data_idtable
        ON #generic_union_data( idtable );

      CREATE INDEX ix_generic_union_data_ssn
        ON #generic_union_data( ssn );

      CREATE INDEX ix_generic_union_data_idPay_sheet
        ON #generic_union_data( idpay_sheet );

      CREATE INDEX ix_generic_union_data_idTimecard_header
        ON #generic_union_data( idtimecard_header );

      CREATE INDEX ix_generic_union_data_idUnionLocal
        ON #generic_union_data( idunionlocal );

      CREATE INDEX ix_generic_union_data_idContract
        ON #generic_union_data( idcontract );

      CREATE INDEX ix_generic_union_data_idScheduleOccupation
        ON #generic_union_data( idscheduleoccupation );

      CREATE INDEX ix_generic_union_data_occ_description
        ON #generic_union_data( occ_description );

      IF @P_Eor_Id IS NULL -- Crystal Verify
        BEGIN
            SELECT *
            FROM   #tmp_Result;

            RETURN;
        END;

      --	call to get #generic_union_data
      EXECUTE CapsPay.rp_generic_union
        @P_Office_Id,
        @P_Client_Ids,
        @P_Project_Ids,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Number_From,
        @P_Invoice_Number_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Union_Ids,
        @P_Union_Ids,
        @P_Contract_Ids,
        @P_Contract_Ids,
        NULL,-- @P_Work_State_From		
        NULL,-- @P_Work_State_To			
        NULL,-- @P_Rate_Group_From		
        NULL,-- @P_Rate_Group_To			
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Sort_By,
        @P_Aggregate_By,
        @P_Is_Show_Adjustment,
        @P_Print_Params,
        @P_Eor_Id,
        @P_User_Id;

      --
      --	--------------------------
      --	process final resultset
      --	--------------------------
      --
      --	most recent permanent address
      --
      CREATE TABLE #tmp_Addr
        (
           ideor_employee     BIGINT,
           max_effective_date DATETIME
        );

      INSERT INTO #tmp_Addr
      SELECT     eor_addr.eor_employee_id,
                 MAX(eor_addr.effective_date) AS max_effective_date
      FROM       #generic_union_keys tmpKeys
      INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tmpKeys.idpay_sheet = sheet.pay_sheet_id
      INNER JOIN CapsPay.Eo_Eor_Employee_Address eor_addr ON sheet.eor_employee_id = eor_addr.eor_employee_id
      WHERE      eor_addr.addr_type = 'P'
                 AND eor_addr.is_deleted = 0
                 AND CONVERT(DATE, eor_addr.effective_date) <= sheet.pay_date
      GROUP      BY
        eor_addr.eor_employee_id;

      --
      --	aggregated batches
      --
      SELECT     DISTINCT
                 tmpWork.aggregate_by,
                 office.process_center_name,
                 inv.invoice_num,
                 inv_grp.pay_date,
                 STUFF((SELECT DISTINCT
                               concat(',', ibatch.batch_id)
                        FROM   CapsPay.Pa_Batch ibatch
                        WHERE  inv.invoice_id = ibatch.invoice_id
                               AND batch.is_deleted = 0
                        FOR XML PATH( '' )), 1, 1, '') AS batch
      INTO       #tmp_Batches
      FROM       #generic_union_data tmpWork
      INNER JOIN CapsPay.Pr_Invoice inv ON tmpWork.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
                                           AND @P_Aggregate_By = 'Invoice'
      INNER JOIN CapsPay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      LEFT JOIN  CapsPay.Ax_Office office ON inv_grp.office_id = office.office_id;

      INSERT INTO #tmp_Result
      SELECT     tmpWork.aggregate_by AS invoice_num,
                 NULL AS cjobno,-- no longer used
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(batch)
                   ELSE
                     ''
                 END AS batch,
                 MAX(proj.proj_name) AS proj_name,
                 MAX(PL.description) AS product_line,
                 tmpWork.union_id,
                 MAX(tmpWork.union_name) AS union_name,
                 MAX(tmpWork.benefit_grp_id) AS benefit_grp_id,
                 MAX(tmpWork.benefit_group) AS benefit_group,
                 MAX(process_center_name) AS Process_Center_Name,
                 tmpWork.contract_name,
                 tmpWork.contract_type,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(pay_date)
                   ELSE
                     NULL
                 END AS invoice_date,
                 MAX(proj.job_number) AS job_number,
                 MAX(cli.am_customer_num) AS am_customer_num,
                 NULL AS cempno,-- not used in CR
                 MAX(eor_master.first_name) AS first_name,
                 MAX(eor_master.last_name) AS last_name,
                 CASE
                   WHEN LEN(COALESCE(tmpWork.ssn, '')) > 8 THEN
                     STUFF((STUFF(tmpWork.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     tmpWork.ssn
                 END AS ssn,
                 --concat(COALESCE(MAX(eor_emp_addr.address_1), NULL), COALESCE(MAX(eor_emp_addr.address_2), '')) AS emp_address,
                 concat(COALESCE(MAX(eor_emp_addr.addr_line_1), NULL), COALESCE(MAX(eor_emp_addr.addr_line_2), '')) AS emp_address,
                 MAX(eor_emp_addr.city) AS city,
                 MAX(eor_emp_addr.state) AS state,
                 MAX(eor_emp_addr.zip) AS zip,
                 MAX(cli.client_name) AS client_name,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         COALESCE(tmpWork.total_gross, 0)
                       ELSE
                         0
                     END) AS total_gross,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         COALESCE(tmpWork.pension_gross, 0)
                       ELSE
                         0
                     END) AS pension_gross,
                 'Annuity' AS annuity_label,
                 'Welfare' AS welfare_label,
                 SUM(CASE
                       WHEN tmpWork.is_annuity = 1 THEN
                         tmpWork.fringe_amount
                       ELSE
                         0
                     END) AS annuity_amount,
                 SUM(CASE
                       WHEN tmpWork.is_welfare = 1 THEN
                         tmpWork.fringe_amount
                       ELSE
                         0
                     END) AS welfare_amount,
                 @SWGV_username AS username,
                 @SWGV_corp_name AS eor_name,
                 @SWGV_reportTitle AS report_title,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @SWGV_paramStr
                   ELSE
                     ''
                 END AS paramStr
      FROM       #generic_union_data tmpWork
      INNER JOIN CapsPay.Cl_Project proj ON tmpWork.idproject = proj.project_id
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      LEFT JOIN  CapsPay.Ax_Product_Line PL ON cli.product_line_id = PL.product_line_id
      LEFT JOIN  #tmp_Batches ON tmpWork.aggregate_by = #tmp_Batches.aggregate_by
      INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON tmpWork.ideor_employee = eor_emp.eor_employee_id
      INNER JOIN CapsPay.Eo_Eor_Employee_Master eor_master ON eor_master.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                              AND eor_master.is_deleted = 0
      LEFT JOIN  #tmp_Addr ON tmpWork.ideor_employee = #tmp_Addr.ideor_employee
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON #tmp_Addr.ideor_employee = eor_emp_addr.eor_employee_id
                                                                 AND max_effective_date = eor_emp_addr.effective_date
                                                                 AND eor_emp_addr.is_deleted = 0
      GROUP      BY
        tmpWork.aggregate_by,
        tmpWork.union_id,
        tmpWork.contract_type,
        tmpWork.contract_name,
        tmpWork.ssn
      ORDER      BY
        tmpWork.aggregate_by,
        MAX(tmpWork.union_name),
        tmpWork.contract_type,
        tmpWork.contract_name,
        tmpWork.ssn;

      --	final, sorted output
      SELECT cinvno,
             cjobno,
             cinvtrans,
             cjobname,
             cjobprod,
             cunionno,
             cunionname,
             csigno,
             csigname,
             coffice,
             ccontno,
             cconttype,
             dcheck,
		   COALESCE(cpono, '') AS cpono,
             ccustno,
             cempno,
             cfname,
             clname,
             cssn,
		   COALESCE(caddr, '') AS caddr,
             COALESCE(ccity, '') AS ccity,
		   COALESCE(cstate, '') AS cstate,
		   COALESCE(czip, '') AS czip,
             ccompany,
             total_gross,
             pension_gross,
             cf001col,
             cf005col,
             nf001amt,
             nf005amt,
             user_name,
             eor_corp_name,
             report_title,
             parameters
      FROM   #tmp_Result
      ORDER  BY
        ccompany,
        cjobname,
        cinvno,
        cjobno,
        cunionname,
        cunionno,
        cconttype,
        ccontno,
        cssn;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
        DROP TABLE #generic_union_keys;

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data;

      IF OBJECT_ID('tempdb..#tmp_Addr') IS NOT NULL
        DROP TABLE #tmp_Addr;

      IF OBJECT_ID('tempdb..#tmp_Result') IS NOT NULL
        DROP TABLE #tmp_Result;

      IF OBJECT_ID('tempdb..#tmp_Batches') IS NOT NULL
        DROP TABLE #tmp_Batches;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
        DROP TABLE #tmp_rate_group_id

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id
  ----------------------------------------------------------------------------------------------------
  END;

GO 
