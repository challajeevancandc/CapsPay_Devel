CREATE PROCEDURE [CapsPay].[rp_deduction_transactions_export] @P_Office_Id                  VARCHAR(50),
                                                         @P_Project_Id            VARCHAR(50),
                                                         @P_Invoice_Group_Id_From       VARCHAR(50),
                                                         @P_Invoice_Group_Id_To         VARCHAR(50),
                                                         @P_Invoice_Num_From            VARCHAR(50),
                                                         @P_Invoice_Num_To              VARCHAR(50),
                                                         @P_Batch_Id_From              VARCHAR(50),
                                                         @P_Batch_Id_To                VARCHAR(50),
                                                         @P_Deduction_CodeRange_Date_From VARCHAR(50),
                                                         @P_Deduction_CodeRange_Date_To   VARCHAR(50),
                                                         @P_Ssn_From                VARCHAR(50),
                                                         @P_Ssn_To                  VARCHAR(50),
                                                         @P_Invoice_Date_From        VARCHAR(50),
                                                         @P_Invoice_Date_To          VARCHAR(50),
                                                         @P_Check_Date_From          VARCHAR(50),
                                                         @P_Check_Date_To            VARCHAR(50),
                                                         @P_Sort_By                  VARCHAR(50),
                                                         @P_Print_Params             VARCHAR(1),
                                                         @P_Eor_Id                     VARCHAR(50),
                                                         @P_User_Id                  VARCHAR(50),
                                                         @P_RadioButton             VARCHAR(50)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @ParamStr VARCHAR(8000)
      DECLARE @Username VARCHAR(8000)
      DECLARE @User_Name VARCHAR(8000)
	 DECLARE @Sql NVARCHAR(Max);

	   --Handling empty string and zeoroes
        IF @P_Office_Id = ''
            SET @P_Office_Id = NULL;
        IF @P_Project_Id = ''
            SET @P_Project_Id = NULL;
        IF @P_Invoice_Group_Id_From = ''
            SET @P_Invoice_Group_Id_From = NULL;
        IF @P_Invoice_Group_Id_To = ''
            SET @P_Invoice_Group_Id_To = NULL;
        IF @P_Invoice_Num_From = ''
            SET @P_Invoice_Num_From = NULL;
        IF @P_Invoice_Num_To = ''
            SET @P_Invoice_Num_To = NULL;
        IF @P_Batch_Id_From = ''
            SET @P_Batch_Id_From = NULL;
        IF @P_Batch_Id_To = ''
            SET @P_Batch_Id_To = NULL;
        IF @P_Deduction_CodeRange_Date_From = ''
            SET @P_Deduction_CodeRange_Date_From = NULL;
        IF @P_Deduction_CodeRange_Date_To = ''
            SET @P_Deduction_CodeRange_Date_To = NULL;
        IF @P_Ssn_From = ''
            SET @P_Ssn_From = NULL;
        IF @P_Ssn_To = ''
            SET @P_Ssn_To = NULL;
        IF @P_Invoice_Date_From = ''
            SET @P_Invoice_Date_From = NULL;
        IF @P_Invoice_Date_To = ''
            SET @P_Invoice_Date_To = NULL;
        IF @P_Check_Date_From = ''
            SET @P_Check_Date_From = NULL;
        IF @P_Check_Date_To = ''
            SET @P_Check_Date_To = NULL;

	   --Handling empty to parameter
	   IF @P_Invoice_Group_Id_To IS NULL SET @P_Invoice_Group_Id_To=@P_Invoice_Group_Id_From
	   IF @P_Invoice_Num_To IS NULL SET @P_Invoice_Num_To=@P_Invoice_Num_From
	   IF @P_Batch_Id_To IS NULL SET @P_Batch_Id_To=@P_Batch_Id_From
	   IF @P_Ssn_To IS NULL SET @P_Ssn_To=@P_Ssn_From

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
                     + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql

      SET @ParamStr = ''

      IF @P_Office_Id IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Office: ',(SELECT Process_Center_Name FROM CapsPay.Ax_Office WHERE Office_Id=@P_Office_Id), ';    ')

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Project: ',(SELECT Proj_Name FROM CapsPay.Cl_Project WHERE Project_Id = @P_Project_Id),';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Group: ',@P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Number: ',@P_Invoice_Num_From)

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@P_Invoice_Num_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Batch: ',@P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@P_Batch_Id_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @P_Deduction_CodeRange_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Deduction Code: ',@P_Deduction_CodeRange_Date_From)

            IF @P_Deduction_CodeRange_Date_To IS NOT NULL
               AND @P_Deduction_CodeRange_Date_To != @P_Deduction_CodeRange_Date_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@P_Deduction_CodeRange_Date_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'SSN: ',@P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',@P_Ssn_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Date: ',FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Check Date: ',FORMAT(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',FORMAT(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   , ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Sort By: ',@P_Sort_By, ';    ')

      IF @P_RadioButton IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Type: ',@P_RadioButton, ';    ')


      SET @Username = (SELECT CONCAT(isnull((first_Name), '')
                                        , ' ' , isnull((last_name), ''))
                                 FROM   CapsPay.Sys_Security_User
                                 WHERE  Is_Deleted = 0
                                        AND Security_User_Id = @P_User_Id)

      SET @User_Name = (SELECT CONCAT(isnull((first_Name), '')
                                         , ' ' , isnull((last_name), ''))
                                  FROM   CapsPay.Sys_Security_User
                                  WHERE  Is_Deleted = 0
                                         AND Security_User_Id = @P_User_Id)

      CREATE TABLE #tWorking
        (
           record_type           VARCHAR(50),
           idpay_sheet           BIGINT,
           deduction_code        VARCHAR(50),
           ssn                   VARCHAR(50),
		   ssn_masked            VARCHAR(60),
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
		   ssn_masked            VARCHAR(60),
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
		   eor_employee_ssn_masked     VARCHAR(11),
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
		   eor_employee_ssn_masked         VARCHAR(11),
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
        @P_Eor_Id,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        NULL, --@P_Invoice_Id_From
        NULL, --@P_Invoice_Id_From
        @P_Invoice_Num_From, --@Invoice_Number_From
        @P_Invoice_Num_To, --@Invoice_Number_From
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office_Id,
        @P_Office_Id,
        NULL, --@P_Process_Center_Name_From
        NULL, --@P_Process_Center_Name_To
        NULL,--@P_Client_Id
        @P_Project_Id,--@P_Project_Id
        NULL,--@P_Union_Local_Id_From
        NULL,--@P_Union_Local_Id_To
        NULL,--@P_Union_Id_From
        NULL,--@P_Union_Id_To
        NULL,--@P_Contract_Id_From
        NULL,--@P_Contract_Id_To
        NULL,--@P_Contract_Name_From
        NULL,--@P_Contract_Name_To
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To

      EXECUTE CapsPay.rp_stt_garnishments
        @P_Eor_Id,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Office_Id,
		NULL,
        NULL

      INSERT INTO #tWorking
                  (record_type,
                   idpay_sheet,
                   deduction_code,
                   ssn,
				   ssn_masked,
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
			 #stt_deductions.eor_employee_ssn_masked AS ssn_masked,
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
      WHERE  (isnull((@P_Office_Id), '') = ''
               OR @P_Office_Id = #stt_deductions.idoffice)
             AND (isnull((@P_Project_Id), '') = ''
                   OR (#stt_deductions.idproject IN (SELECT project_id FROM #tmp_project_id)))
             AND (isnull((@P_Invoice_Group_Id_From), '') = ''
                   OR @P_Invoice_Group_Id_From <= #stt_deductions.idinvoice_group)
             AND (isnull((@P_Invoice_Group_Id_To), '') = ''
                   OR @P_Invoice_Group_Id_To >= #stt_deductions.idinvoice_group)
             AND (isnull((@P_Invoice_Num_From), '') = ''
                   OR @P_Invoice_Num_From <= #stt_deductions.invoice_num)
             AND (isnull((@P_Invoice_Num_To), '') = ''
                   OR @P_Invoice_Num_To >= #stt_deductions.invoice_num)
             AND (isnull((@P_Batch_Id_From), '') = ''
                   OR @P_Batch_Id_From <= #stt_deductions.idBatch)
             AND (isnull((@P_Batch_Id_To), '') = ''
                   OR @P_Batch_Id_To >= #stt_deductions.idBatch)
             AND (isnull((@P_Deduction_CodeRange_Date_From), '') = ''
                   OR @P_Deduction_CodeRange_Date_From = #stt_deductions.deduction_type)
             AND (isnull((@P_Deduction_CodeRange_Date_To), '') = ''
                   OR @P_Deduction_CodeRange_Date_To = #stt_deductions.deduction_type)
             AND (isnull((@P_Ssn_From), '') = ''
                   OR @P_Ssn_From <= #stt_deductions.eor_employee_ssn)
             AND (isnull((@P_Ssn_To), '') = ''
                   OR @P_Ssn_To >= #stt_deductions.eor_employee_ssn)
             AND (isnull((@P_Invoice_Date_From), '') = ''
                   OR @P_Invoice_Date_From <= prgroup.pay_date)
             AND (isnull((@P_Invoice_Date_To), '') = ''
                   OR @P_Invoice_Date_To >= prgroup.pay_date)
             AND (isnull((@P_Check_Date_From), '') = ''
                   OR @P_Check_Date_From <= #stt_deductions.pay_sheet_pay_date)
             AND (isnull((@P_Check_Date_To), '') = ''
                   OR @P_Check_Date_To >= #stt_deductions.pay_sheet_pay_date)
             AND (isnull((@P_Eor_Id), '') = ''
                   OR @P_Eor_Id = #stt_deductions.ideor)
             AND prgroup.is_sent_to_accounting = 1
             AND #stt_deductions.is_checks_printed = 1
      GROUP  BY
        #stt_deductions.idpay_sheet,
        #stt_deductions.deduction_type,
        #stt_deductions.eor_employee_ssn,
		#stt_deductions.eor_employee_ssn_masked,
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
				   ssn_masked,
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
			#stt_garnishments.eor_employee_ssn_masked AS ssn_masked,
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
      WHERE  (isnull((@P_Office_Id), '') = ''
               OR @P_Office_Id = #stt_garnishments.idoffice)
             AND (isnull((@P_Project_Id), '') = ''
                   OR (#stt_garnishments.idproject IN (SELECT project_id FROM #tmp_project_id)))
             AND (isnull((@P_Invoice_Group_Id_From), '') = ''
                   OR @P_Invoice_Group_Id_From <= #stt_garnishments.idinvoice_group)
             AND (isnull((@P_Invoice_Group_Id_To), '') = ''
                   OR @P_Invoice_Group_Id_To >= #stt_garnishments.idinvoice_group)
             AND (isnull((@P_Deduction_CodeRange_Date_From), '') = ''
                   OR @P_Deduction_CodeRange_Date_From = #stt_garnishments.garnishment_type)
             AND (isnull((@P_Deduction_CodeRange_Date_To), '') = ''
                   OR @P_Deduction_CodeRange_Date_To = #stt_garnishments.garnishment_type)
             AND (isnull((@P_Ssn_From), '') = ''
                   OR @P_Ssn_From <= #stt_garnishments.eor_employee_ssn)
             AND (isnull((@P_Ssn_To), '') = ''
                   OR @P_Ssn_To >= #stt_garnishments.eor_employee_ssn)
             AND (isnull((@P_Invoice_Date_From), '') = ''
                   OR @P_Invoice_Date_From <= prgroup.pay_date)
             AND (isnull((@P_Invoice_Date_To), '') = ''
                   OR @P_Invoice_Date_To >= prgroup.pay_date)
             AND (isnull((@P_Check_Date_From), '') = ''
                   OR @P_Check_Date_From <= #stt_garnishments.pay_sheet_pay_date)
             AND (isnull((@P_Check_Date_To), '') = ''
                   OR @P_Check_Date_To >= #stt_garnishments.pay_sheet_pay_date)
             AND (isnull((@P_Eor_Id), '') = ''
                   OR @P_Eor_Id = #stt_garnishments.ideor)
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
                               AND (isnull((@P_Invoice_Num_From), '') = ''
                                     OR @P_Invoice_Num_From <= pri.invoice_num)
                               AND (isnull((@P_Invoice_Num_To), '') = ''
                                     OR @P_Invoice_Num_To >= pri.invoice_num)
                               AND (isnull((@P_Batch_Id_From), '') = ''
                                     OR @P_Batch_Id_From <= batch.Batch_Id)
                               AND (isnull((@P_Batch_Id_To), '') = ''
                                     OR @P_Batch_Id_To >= batch.Batch_Id))
      GROUP  BY
        #stt_garnishments.idpay_sheet,
        #stt_garnishments.garnishment_type,
        #stt_garnishments.eor_employee_ssn,
		#stt_garnishments.eor_employee_ssn_masked,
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
				   ssn_masked,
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
			 ssn_masked,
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
      WHERE  ((isnull((@P_RadioButton), '') = '')
               OR (isnull((@P_RadioButton), '') = 'All')
               OR (isnull((@P_RadioButton), '') = 'Deductions'
                   AND #tWorking.record_type = 'DEDUCTION')
               OR (isnull((@P_RadioButton), '') = 'Garnishments'
                   AND #tWorking.record_type = 'GARNISHMENT')
               OR (isnull((@P_RadioButton), '') = 'Trusts'
                   AND #tWorking.record_type = 'TRUST'))

      SELECT record_type,
             deduction_code,
             SSN,
			 ssn_masked,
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
           WHEN @P_Sort_By = 'Employee Name' THEN
             employee_name
           WHEN @P_Sort_By = 'Deduction Code' THEN
             deduction_code
           WHEN @P_Sort_By = 'SS#' THEN
             SSN
           ELSE
             deduction_code
         END),
        (CASE
           WHEN @P_Sort_By = 'Employee Name' THEN
             deduction_code
           WHEN @P_Sort_By = 'Deduction Code' THEN
             SSN
           WHEN @P_Sort_By = 'SS#' THEN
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
