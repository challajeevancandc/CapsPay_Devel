CREATE PROCEDURE [CapsPay].[rp_deduction_transactions_export] @pOffice                  VARCHAR(50),
                                                         @pProject_from            VARCHAR(50),
                                                         @pProject_to              VARCHAR(50),
                                                         @pInvoiceGroup_from       VARCHAR(50),
                                                         @pInvoiceGroup_to         VARCHAR(50),
                                                         @pInvoice_from            VARCHAR(50),
                                                         @pInvoice_to              VARCHAR(50),
                                                         @pBatch_from              VARCHAR(50),
                                                         @pBatch_to                VARCHAR(50),
                                                         @pDeductionCodeRange_from VARCHAR(50),
                                                         @pDeductionCodeRange_to   VARCHAR(50),
                                                         @pSSN_from                VARCHAR(50),
                                                         @pSSN_to                  VARCHAR(50),
                                                         @pInvoiceDate_from        VARCHAR(50),
                                                         @pInvoiceDate_to          VARCHAR(50),
                                                         @pCheckDate_from          VARCHAR(50),
                                                         @pCheckDate_to            VARCHAR(50),
                                                         @pSortBy                  VARCHAR(50),
                                                         @pPrintParams             VARCHAR(1),
                                                         @peor                     VARCHAR(50),
                                                         @pUserId                  VARCHAR(50),
                                                         @pRadioButton             VARCHAR(50)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @ParamStr VARCHAR(8000)
      DECLARE @Username VARCHAR(8000)
      DECLARE @User_Name VARCHAR(8000)
	 DECLARE @Sql NVARCHAR(Max);

	   --Handling empty string and zeoroes
        IF @pOffice = ''
            SET @pOffice = NULL;
        IF @pProject_from = ''
            SET @pProject_from = NULL;
        IF @pProject_to = ''
            SET @pProject_to = NULL;
        IF @pInvoiceGroup_from = ''
            SET @pInvoiceGroup_from = NULL;
        IF @pInvoiceGroup_to = ''
            SET @pInvoiceGroup_to = NULL;
        IF @pInvoice_from = ''
            SET @pInvoice_from = NULL;
        IF @pInvoice_to = ''
            SET @pInvoice_to = NULL;
        IF @pBatch_from = ''
            SET @pBatch_from = NULL;
        IF @pBatch_to = ''
            SET @pBatch_to = NULL;
        IF @pDeductionCodeRange_from = ''
            SET @pDeductionCodeRange_from = NULL;
        IF @pDeductionCodeRange_to = ''
            SET @pDeductionCodeRange_to = NULL;
        IF @pSSN_from = ''
            SET @pSSN_from = NULL;
        IF @pSSN_to = ''
            SET @pSSN_to = NULL;
        IF @pInvoiceDate_from = ''
            SET @pInvoiceDate_from = NULL;
        IF @pInvoiceDate_to = ''
            SET @pInvoiceDate_to = NULL;
        IF @pCheckDate_from = ''
            SET @pCheckDate_from = NULL;
        IF @pCheckDate_to = ''
            SET @pCheckDate_to = NULL;

	   --Handling empty to parameter
	   IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to=@pInvoiceGroup_from
	   IF @pInvoice_to IS NULL SET @pInvoice_to=@pInvoice_from
	   IF @pBatch_to IS NULL SET @pBatch_to=@pBatch_from
	   IF @pSSN_to IS NULL SET @pSSN_to=@pSSN_from

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

            CREATE TABLE #tmp_project_id
              (
                 project_id INT
              )

            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql

      SET @ParamStr = ''

      IF @pOffice IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Office: ',(SELECT Process_Center_Name FROM CapsPay.Ax_Office WHERE Office_Id=@pOffice), ';    ')

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Project: ',(SELECT Proj_Name FROM CapsPay.Cl_Project WHERE Project_Id = @pProject_from),';    ')
        END

      IF @pInvoiceGroup_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Group: ',@pInvoiceGroup_from)

            IF @pInvoiceGroup_to IS NOT NULL
               AND @pInvoiceGroup_to != @pInvoiceGroup_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@pInvoiceGroup_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Number: ',@pInvoice_from)

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@pInvoice_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Batch: ',@pBatch_from)

            IF @pBatch_to IS NOT NULL
               AND @pBatch_to != @pBatch_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@pBatch_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @pDeductionCodeRange_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Deduction Code: ',@pDeductionCodeRange_from)

            IF @pDeductionCodeRange_to IS NOT NULL
               AND @pDeductionCodeRange_to != @pDeductionCodeRange_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@pDeductionCodeRange_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @pSSN_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'SSN: ',@pSSN_from)

            IF @pSSN_to IS NOT NULL
               AND @pSSN_to != @pSSN_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@pSSN_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Date: ',FORMAT(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',FORMAT(CONVERT(DATE, @pInvoiceDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Check Date: ',FORMAT(CONVERT(DATE, @pCheckDate_from), 'MM/dd/yyyy'))

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',FORMAT(CONVERT(DATE, @pCheckDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @pSortBy IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Sort By: ',@pSortBy, ';    ')

      IF @pRadioButton IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Type: ',@pRadioButton, ';    ')


      SET @Username = (SELECT CONCAT(isnull((first_Name), '')
                                        , ' ' , isnull((last_name), ''))
                                 FROM   CapsPay.Sys_Security_User
                                 WHERE  Is_Deleted = 0
                                        AND Security_User_Id = @pUserId)

      SET @User_Name = (SELECT CONCAT(isnull((first_Name), '')
                                         , ' ' , isnull((last_name), ''))
                                  FROM   CapsPay.Sys_Security_User
                                  WHERE  Is_Deleted = 0
                                         AND Security_User_Id = @pUserId)

      CREATE TABLE #tWorking
        (
           record_type           VARCHAR(50),
           idpay_sheet           BIGINT,
           deduction_code        VARCHAR(50),
           ssn                   VARCHAR(50),
           last_name             VARCHAR(50),
           first_name            VARCHAR(50),
           check_date            DATE,
           bank_number           VARCHAR(50),
           check_number          VARCHAR(50),
           deduction_amount      DECIMAL(18, 2),
           deduction_description VARCHAR(50),
           invoice_number        VARCHAR(10),
           eor_corp_name         VARCHAR(50)
        )

      CREATE TABLE #tFinal
        (
           record_type           VARCHAR(50),
           deduction_code        VARCHAR(50),
           SSN                   VARCHAR(50),
           employee_name         VARCHAR(100),
           check_date            DATE,
           bank_number           VARCHAR(50),
           check_number          VARCHAR(50),
           deduction_amount      DECIMAL(18, 2),
           deduction_description VARCHAR(50),
           invoice_number        VARCHAR(10),
           user_name             VARCHAR(50),
           eor_corp_name         VARCHAR(50),
           parameters            VARCHAR(500)
        )

      
      CREATE TABLE #stt_deductions
        (
           idtimecard_deduction        BIGINT,
           idTimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idPay_Card                  BIGINT,
           idBatch                     BIGINT,
           idInvoice                   BIGINT,
           Batch_Type                  VARCHAR(15),
           invoice_num                 VARCHAR(10),
           iddeduction_type            BIGINT,
           is_dga_ee_pension           SMALLINT,
           deduction_date              DATE,
           pay_sheet_pay_date          DATE,
           deduction_type              VARCHAR(50),
           deduction_description       VARCHAR(50),
           deduction_short_description VARCHAR(50),
		   deduction_class   VARCHAR(50),
           deduction_amount            DECIMAL(18, 2),
           deduction_calculated_on     DECIMAL(18, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           Proj_Name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT
        )

      CREATE TABLE #stt_garnishments
        (
           idps_deduction                  BIGINT,
           idpay_sheet                     BIGINT,
           idinvoice_group                 BIGINT,
           ideor_employee_garnishment      BIGINT,
           ideor_employee_minor_trust_fund BIGINT,
           garnishment_type                VARCHAR(30),
           minor_trust_fund_state          VARCHAR(2),
           deduction_date                  DATE,
           deduction_description           VARCHAR(100),
           garnishment_identifier          VARCHAR(200),
           deduction_amount                DECIMAL(18, 2),
           pay_sheet_pay_date              DATE,
           pay_year                        INT,
           pay_year_month                  INT,
           pay_period_d                    INT,
           pay_period_w                    INT,
           pay_period_bw                   INT,
           pay_period_sm                   INT,
           pay_period_q                    INT,
           pay_period_sa                   INT,
           idproject_employee              BIGINT,
           ideor_employee                  BIGINT,
           eor_employee_last_name          VARCHAR(45),
           eor_employee_first_name         VARCHAR(45),
           eor_employee_middle_initial     VARCHAR(2),
           eor_employee_ssn                VARCHAR(10),
           am_employee_num                 VARCHAR(15),
           ideor                           BIGINT,
           eor_corp_code                   VARCHAR(8),
           eor_corp_name                   VARCHAR(45),
           idoffice                        BIGINT,
           process_center_name             VARCHAR(45),
           idclient                        BIGINT,
           client_name                     VARCHAR(100),
           idproject                       BIGINT,
           Proj_Name                       VARCHAR(45),
           job_number                      VARCHAR(20),
           is_checks_printed               SMALLINT,
           is_sent_to_accounting           SMALLINT
        )

      EXECUTE CapsPay.rp_stt_deductions_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL, --@P_Invoice_Id_From
        NULL, --@P_Invoice_Id_From
        @pInvoice_from, --@Invoice_Number_From
        @pInvoice_to, --@Invoice_Number_From
        @pBatch_from,
        @pBatch_to,
        @pOffice,
        @pOffice,
        NULL, --@P_Process_Center_Name_From
        NULL, --@P_Process_Center_Name_To
        NULL,--@P_Client_Id
        @pProject_from,--@pProject_from
        NULL,--@P_Union_Local_Id_From
        NULL,--@P_Union_Local_Id_To
        NULL,--@P_Union_Id_From
        NULL,--@P_Union_Id_To
        NULL,--@P_Contract_Id_From
        NULL,--@P_Contract_Id_To
        NULL,--@P_Contract_Name_From
        NULL,--@P_Contract_Name_To
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pCheckDate_from,
        @pCheckDate_to

      EXECUTE CapsPay.rp_stt_garnishments
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        @pOffice,
		NULL,
        NULL

      INSERT INTO #tWorking
                  (record_type,
                   idpay_sheet,
                   deduction_code,
                   ssn,
                   last_name,
                   first_name,
                   check_date,
                   bank_number,
                   check_number,
                   deduction_amount,
                   deduction_description,
                   invoice_number,
                   eor_corp_name)
      SELECT 'DEDUCTION' AS record_type,
             #stt_deductions.idpay_sheet AS idpay_sheet,
             #stt_deductions.deduction_type AS deduction_code,
             #stt_deductions.eor_employee_ssn AS ssn,
             #stt_deductions.eor_employee_last_name AS last_name,
             #stt_deductions.eor_employee_first_name AS first_name,
             #stt_deductions.pay_sheet_pay_date AS check_date,
             STUFF((SELECT DISTINCT
                           concat(';', bank_no)
                    FROM   CapsPay.Aa_Bank aa_bank1
                    WHERE  aa_bank1.Bank_Id = COALESCE(MAX(prgroup.Bank_Id), MAX(prgroup.Bank_Dd_Id))
                           AND aa_bank1.Is_Deleted = 0
                    FOR XML PATH ('')), 1, 1, '')AS bank_number,
             sheet.check_number AS check_number,
             SUM(#stt_deductions.deduction_amount) AS deduction_amount,
             #stt_deductions.deduction_description AS deduction_description,
             #stt_deductions.invoice_num AS invoice_number,
             aa_eor.corp_name AS eor_corp_name
      FROM   #stt_deductions
             LEFT JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = #stt_deductions.idpay_sheet
                                             AND sheet.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group prgroup ON prgroup.Invoice_Group_Id = #stt_deductions.idinvoice_group
                                           AND prgroup.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Bank ON aa_bank.Bank_Id = COALESCE(prgroup.Bank_Id, prgroup.Bank_Dd_Id)
                                  AND aa_bank.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Eor ON aa_eor.Eor_Id = #stt_deductions.ideor
                                 AND aa_eor.Is_Deleted = 0
      WHERE  (isnull((@pOffice), '') = ''
               OR @pOffice = #stt_deductions.idoffice)
             AND (isnull((@pProject_from), '') = ''
                   OR (#stt_deductions.idproject IN (SELECT project_id FROM #tmp_project_id)))
             AND (isnull((@pInvoiceGroup_from), '') = ''
                   OR @pInvoiceGroup_from <= #stt_deductions.idinvoice_group)
             AND (isnull((@pInvoiceGroup_to), '') = ''
                   OR @pInvoiceGroup_to >= #stt_deductions.idinvoice_group)
             AND (isnull((@pInvoice_from), '') = ''
                   OR @pInvoice_from <= #stt_deductions.invoice_num)
             AND (isnull((@pInvoice_to), '') = ''
                   OR @pInvoice_to >= #stt_deductions.invoice_num)
             AND (isnull((@pBatch_from), '') = ''
                   OR @pBatch_from <= #stt_deductions.idBatch)
             AND (isnull((@pBatch_to), '') = ''
                   OR @pBatch_to >= #stt_deductions.idBatch)
             AND (isnull((@pDeductionCodeRange_from), '') = ''
                   OR @pDeductionCodeRange_from = #stt_deductions.deduction_type)
             AND (isnull((@pDeductionCodeRange_to), '') = ''
                   OR @pDeductionCodeRange_to = #stt_deductions.deduction_type)
             AND (isnull((@pSSN_from), '') = ''
                   OR @pSSN_from <= #stt_deductions.eor_employee_ssn)
             AND (isnull((@pSSN_to), '') = ''
                   OR @pSSN_to >= #stt_deductions.eor_employee_ssn)
             AND (isnull((@pInvoiceDate_from), '') = ''
                   OR @pInvoiceDate_from <= prgroup.pay_date)
             AND (isnull((@pInvoiceDate_to), '') = ''
                   OR @pInvoiceDate_to >= prgroup.pay_date)
             AND (isnull((@pCheckDate_from), '') = ''
                   OR @pCheckDate_from <= #stt_deductions.pay_sheet_pay_date)
             AND (isnull((@pCheckDate_to), '') = ''
                   OR @pCheckDate_to >= #stt_deductions.pay_sheet_pay_date)
             AND (isnull((@peor), '') = ''
                   OR @peor = #stt_deductions.ideor)
             AND prgroup.is_sent_to_accounting = 1
             AND #stt_deductions.is_checks_printed = 1
      GROUP  BY
        #stt_deductions.idpay_sheet,
        #stt_deductions.deduction_type,
        #stt_deductions.eor_employee_ssn,
        #stt_deductions.eor_employee_last_name,
        #stt_deductions.eor_employee_first_name,
        #stt_deductions.pay_sheet_pay_date,
        #stt_deductions.deduction_description,
        #stt_deductions.invoice_num,
        aa_eor.corp_name,
        sheet.check_number

      INSERT INTO #tWorking
                  (record_type,
                   idpay_sheet,
                   deduction_code,
                   ssn,
                   last_name,
                   first_name,
                   check_date,
                   bank_number,
                   check_number,
                   deduction_amount,
                   deduction_description,
                   invoice_number,
                   eor_corp_name)
      SELECT(CASE
               WHEN MAX(#stt_garnishments.ideor_employee_garnishment) IS NOT NULL THEN
                 'GARNISHMENT'
               WHEN MAX(#stt_garnishments.ideor_employee_minor_trust_fund) IS NOT NULL THEN
                 'TRUST'
               ELSE
                 'GARNISHMENT'
             END) AS record_type,
            #stt_garnishments.idpay_sheet idpay_sheet,
            (CASE
               WHEN MAX(#stt_garnishments.ideor_employee_minor_trust_fund) IS NOT NULL THEN
                 'MINOR TRUST FUND'
               ELSE
                 #stt_garnishments.garnishment_type
             END) AS deduction_code,
            #stt_garnishments.eor_employee_ssn AS ssn,
            #stt_garnishments.eor_employee_last_name AS last_name,
            #stt_garnishments.eor_employee_first_name AS first_name,
            #stt_garnishments.pay_sheet_pay_date AS check_date,
            STUFF((SELECT DISTINCT
                          concat(';', bank_no)
                   FROM   Capspay.Aa_Bank aa_bank1
                   WHERE  aa_bank1.Bank_Id = COALESCE(MAX(prgroup.Bank_Id), MAX(prgroup.Bank_Dd_Id))
                          AND aa_bank1.Is_Deleted = 0
                   FOR XML PATH ('')), 1, 1, '')AS bank_number,
            sheet.check_number AS check_number,
            SUM((#stt_garnishments.deduction_amount)) AS deduction_amount,
            #stt_garnishments.deduction_description AS deduction_description,
            inv.invoice_num AS invoice_number,
            aa_eor.corp_name AS eor_corp_name
      FROM   #stt_garnishments
             LEFT JOIN CapsPay.Eo_Eor_Employee_Garnishment eog ON eog.Eor_Employee_Garnishment_Id = #stt_garnishments.ideor_employee_garnishment
             LEFT JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund mf ON mf.Eor_Employee_Minor_Trust_Fund_Id = #stt_garnishments.ideor_employee_minor_trust_fund
             LEFT JOIN CapsPay.Pr_Vendor vendor ON mf.Pr_Vendor_Id = vendor.Pr_Vendor_Id
             LEFT JOIN CapsPay.Pr_Vendor vendor2 ON mf.Pr_Vendor2_Id = vendor2.Pr_Vendor_Id
             LEFT JOIN CapsPay.Pr_Vendor garnish_vendor ON garnish_vendor.Pr_Vendor_Id = eog.Pr_Vendor_Id
             LEFT JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = #stt_garnishments.idpay_sheet
                                             AND sheet.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group prgroup ON prgroup.Invoice_Group_Id = #stt_garnishments.idinvoice_group
                                           AND prgroup.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                         AND inv.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Bank ON aa_bank.Bank_Id = COALESCE(prgroup.Bank_Id, prgroup.Bank_Id)
                                  AND aa_bank.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Eor ON aa_eor.Eor_Id = #stt_garnishments.ideor
                                 AND aa_eor.Is_deleted = 0
      WHERE  (isnull((@pOffice), '') = ''
               OR @pOffice = #stt_garnishments.idoffice)
             AND (isnull((@pProject_from), '') = ''
                   OR (#stt_garnishments.idproject IN (SELECT project_id FROM #tmp_project_id)))
             AND (isnull((@pInvoiceGroup_from), '') = ''
                   OR @pInvoiceGroup_from <= #stt_garnishments.idinvoice_group)
             AND (isnull((@pInvoiceGroup_to), '') = ''
                   OR @pInvoiceGroup_to >= #stt_garnishments.idinvoice_group)
             AND (isnull((@pDeductionCodeRange_from), '') = ''
                   OR @pDeductionCodeRange_from = #stt_garnishments.garnishment_type)
             AND (isnull((@pDeductionCodeRange_to), '') = ''
                   OR @pDeductionCodeRange_to = #stt_garnishments.garnishment_type)
             AND (isnull((@pSSN_from), '') = ''
                   OR @pSSN_from <= #stt_garnishments.eor_employee_ssn)
             AND (isnull((@pSSN_to), '') = ''
                   OR @pSSN_to >= #stt_garnishments.eor_employee_ssn)
             AND (isnull((@pInvoiceDate_from), '') = ''
                   OR @pInvoiceDate_from <= prgroup.pay_date)
             AND (isnull((@pInvoiceDate_to), '') = ''
                   OR @pInvoiceDate_to >= prgroup.pay_date)
             AND (isnull((@pCheckDate_from), '') = ''
                   OR @pCheckDate_from <= #stt_garnishments.pay_sheet_pay_date)
             AND (isnull((@pCheckDate_to), '') = ''
                   OR @pCheckDate_to >= #stt_garnishments.pay_sheet_pay_date)
             AND (isnull((@peor), '') = ''
                   OR @peor = #stt_garnishments.ideor)
             AND prgroup.is_sent_to_accounting = 1
             AND #stt_garnishments.is_checks_printed = 1
             AND EXISTS(SELECT 1
                        FROM   CapsPay.Pr_Invoice_Group inv_grp
                               INNER JOIN CapsPay.Pr_Invoice pri ON pri.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                        AND pri.Is_Deleted = 0
                                                        AND inv_grp.Is_Deleted = 0
                               INNER JOIN CapsPay.Pa_Batch batch ON batch.Invoice_Id = pri.Invoice_Id
                                                      AND batch.Is_Deleted = 0
                        WHERE  inv_grp.Invoice_Group_Id = #stt_garnishments.idinvoice_group
                               AND (isnull((@pInvoice_from), '') = ''
                                     OR @pInvoice_from <= pri.invoice_num)
                               AND (isnull((@pInvoice_to), '') = ''
                                     OR @pInvoice_to >= pri.invoice_num)
                               AND (isnull((@pBatch_from), '') = ''
                                     OR @pBatch_from <= batch.Batch_Id)
                               AND (isnull((@pBatch_to), '') = ''
                                     OR @pBatch_to >= batch.Batch_Id))
      GROUP  BY
        #stt_garnishments.idpay_sheet,
        #stt_garnishments.garnishment_type,
        #stt_garnishments.eor_employee_ssn,
        #stt_garnishments.eor_employee_last_name,
        #stt_garnishments.eor_employee_first_name,
        #stt_garnishments.pay_sheet_pay_date,
        #stt_garnishments.deduction_description,
        inv.invoice_num,
        aa_eor.corp_name,
        sheet.check_number

      INSERT INTO #tFinal
                  (record_type,
                   deduction_code,
                   SSN,
                   employee_name,
                   check_date,
                   bank_number,
                   check_number,
                   deduction_amount,
                   deduction_description,
                   invoice_number,
                   user_name,
                   eor_corp_name,
                   parameters)
      SELECT record_type,
             deduction_code,
             ssn,
             CONCAT(last_name , ', ' , first_name) AS employee_name,
             check_date,
             bank_number,
             check_number,
             deduction_amount,
             deduction_description,
             invoice_number,
             @Username,
             eor_corp_name,
             @ParamStr AS parameters
      FROM   #tWorking
      WHERE  ((isnull((@pRadioButton), '') = '')
               OR (isnull((@pRadioButton), '') = 'All')
               OR (isnull((@pRadioButton), '') = 'Deductions'
                   AND #tWorking.record_type = 'DEDUCTION')
               OR (isnull((@pRadioButton), '') = 'Garnishments'
                   AND #tWorking.record_type = 'GARNISHMENT')
               OR (isnull((@pRadioButton), '') = 'Trusts'
                   AND #tWorking.record_type = 'TRUST'))

      SELECT record_type,
             deduction_code,
             SSN,
             employee_name,
             FORMAT(check_date,'M/d/yy') AS check_date,
             bank_number,
             check_number,
             deduction_amount,
             deduction_description,
             invoice_number AS invoice_num,
             user_name,
             eor_corp_name,
             parameters
      FROM   #tFinal
      ORDER  BY
        (CASE
           WHEN @pSortBy = 'Employee Name' THEN
             employee_name
           WHEN @pSortBy = 'Deduction Code' THEN
             deduction_code
           WHEN @pSortBy = 'SS#' THEN
             SSN
           ELSE
             deduction_code
         END),
        (CASE
           WHEN @pSortBy = 'Employee Name' THEN
             deduction_code
           WHEN @pSortBy = 'Deduction Code' THEN
             SSN
           WHEN @pSortBy = 'SS#' THEN
             deduction_code
           ELSE
             SSN
         END),
        check_date

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments
  END 
















GO
