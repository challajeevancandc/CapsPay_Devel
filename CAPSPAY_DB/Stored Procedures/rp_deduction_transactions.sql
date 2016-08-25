SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE Procedure [CapsPay].[rp_deduction_transactions] @P_Office                  VARCHAR(50),
                                                  @P_Client_Id				 VARCHAR(MAX),
                                                  @P_Project_Id				 VARCHAR(MAX),
                                                  @P_Invoice_Group_Id_From       VARCHAR(50),
                                                  @P_Invoice_Group_Id_To         VARCHAR(50),
                                                  @P_Invoice_From            VARCHAR(50),
                                                  @P_Invoice_To              VARCHAR(50),
                                                  @P_Batch_From              VARCHAR(50),
                                                  @P_Batch_To                VARCHAR(50),
                                                  @P_DeductionCodeRange_From VARCHAR(50),
                                                  @P_DeductionCodeRange_To   VARCHAR(50),
                                                  @P_SSN_From                VARCHAR(50),
                                                  @P_SSN_To                  VARCHAR(50),
                                                  @P_InvoiceDate_From        VARCHAR(50),
                                                  @P_InvoiceDate_To          VARCHAR(50),
                                                  @P_CheckDate_From          VARCHAR(50),
                                                  @P_CheckDate_To            VARCHAR(50),
                                                  @P_SortBy                  VARCHAR(50),
                                                  @P_PrintParams             VARCHAR(1),
                                                  @P_EOR                     VARCHAR(50),
                                                  @P_UserID                  VARCHAR(50),
                                                  @P_RadioButton             VARCHAR(50)
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
/*  
  
  EXEC [CapsPay].[rp_deduction_transactions] @P_Office = NULL, -- VARCHAR(50),
  	@P_Client_From  = 'SUPP01', -- VARCHAR(50),
  	@P_Client_To  = 'SUPP01', -- VARCHAR(50),
      @P_Project_From  = NULL, -- VARCHAR(50),
      @P_Project_To  = NULL, -- VARCHAR(50),
      @P_Invoice_Group_Id_From  = NULL, -- VARCHAR(50),
      @P_Invoice_Group_Id_To  = NULL, -- VARCHAR(50),
      @P_Invoice_From  = NULL, -- VARCHAR(50),
      @P_Invoice_To  = NULL, -- VARCHAR(50),    
      @P_Batch_From  = NULL, -- VARCHAR(50),
      @P_Batch_To  = NULL, -- VARCHAR(50),
      @P_DeductionCodeRange_From  = NULL, -- VARCHAR(50),
      @P_DeductionCodeRange_To  = NULL, -- VARCHAR(50),
      @P_SSN_From  = NULL, -- VARCHAR(50),
      @P_SSN_To  = NULL, -- VARCHAR(50),
      @P_InvoiceDate_From  = NULL, -- VARCHAR(50),
      @P_InvoiceDate_To  = NULL , -- VARCHAR(50),
      @P_CheckDate_From  = NULL, -- VARCHAR(50),
      @P_CheckDate_To  = NULL, -- VARCHAR(50),
      @P_SortBy  = NULL, -- VARCHAR(50),
      @P_PrintParams  = NULL, -- VARCHAR(1),    
      @P_EOR  = '1', -- VARCHAR(50),
      @P_UserID  = '707', -- VARCHAR(50),
      @P_RadioButton  = NULL -- VARCHAR(50) 
	*/
  	;
  
  

      -- --------------------------------------------------------------------------------
      DECLARE @ParamStr VARCHAR(8000) 
      DECLARE @Username VARCHAR(8000) 
	  DECLARE @Sql		NVARCHAR(MAX)
	  DECLARE @Sqlproj	NVARCHAR(MAX)
     IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL 
		DROP TABLE #tWorking;
     IF OBJECT_ID('tempdb..#tPayment') IS NOT NULL 
		DROP TABLE #tPayment;
     IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL 
		DROP TABLE #tFinal;
	 IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL 
		DROP TABLE #stt_deductions;
     IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL 
		DROP TABLE #stt_garnishments;
	 IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL 
		DROP TABLE #tmp_client_id;
	 IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL 
		DROP TABLE #tmp_project_id;

      SET @ParamStr = ''

      IF @P_Office IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Office: ', @P_Office, ';    ')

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

	 CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )
	  IF @P_Project_Id IS NOT NULL
      
	  BEGIN

	  SET @Sqlproj='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sqlproj
		END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Number: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_DeductionCodeRange_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Deduction Code: ', @P_DeductionCodeRange_From)

            IF @P_DeductionCodeRange_To IS NOT NULL
               AND @P_DeductionCodeRange_To != @P_DeductionCodeRange_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_DeductionCodeRange_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_SSN_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'SSN: ', @P_SSN_From)

            IF @P_SSN_To IS NOT NULL
               AND @P_SSN_To != @P_SSN_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_SSN_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

            IF @P_InvoiceDate_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CONVERT(DATE, @P_InvoiceDate_From), 'MM/dd/yyyy'))

            
            IF @P_InvoiceDate_To IS NOT NULL
               AND @P_InvoiceDate_To != @P_InvoiceDate_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_InvoiceDate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_CheckDate_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Check Date: ', format(CONVERT(DATE, @P_CheckDate_From), 'MM/dd/yyyy'))

            IF @P_CheckDate_To IS NOT NULL
               AND @P_CheckDate_To != @P_CheckDate_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_CheckDate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_SortBy IS NOT NULL
        SET @ParamStr =concat(@ParamStr, 'Sort By: ', @P_SortBy, ';    ')

      IF @P_RadioButton IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Type: ', @P_RadioButton, ';    ')

      SET @Username = (SELECT concat(isnull((first_Name), ''), ' ', isnull((last_name), ''))
                            FROM   CapsPay.Sys_Security_User
                            WHERE  Is_Deleted = 0
                                   AND Security_User_Id = @P_UserID)

      CREATE TABLE #tWorking
        (
           record_type           VARCHAR(50),
           idpay_sheet           BIGINT,
           bank_number           VARCHAR(50),
           check_number          VARCHAR(100),
           check_date            DATE,
           employee_number       VARCHAR(50),
           last_name             VARCHAR(50),
           first_name            VARCHAR(50),
           deduction_code        VARCHAR(50),
           deduction_amount      DECIMAL(18, 2),
           deduction_description VARCHAR(50),
           vendor_number         VARCHAR(20),
           vendor_name           VARCHAR(100),
           vendor_number2        VARCHAR(20),
           vendor_name2          VARCHAR(100),
           case_identifier       VARCHAR(60),
           order_identifier      VARCHAR(60),
           identifier            VARCHAR(60),
           eor_corp_name         VARCHAR(50),
           xsortby               VARCHAR(50),
           sort1                 VARCHAR(100),
           sort2                 VARCHAR(100),
           sort3                 VARCHAR(100),
           sort4                 VARCHAR(100)
        )

      CREATE TABLE #tFinal
        (
           xsortby          VARCHAR(50),
           cbankno          VARCHAR(50),
           cchkno           VARCHAR(100),
           dcheck           DATE,
           cempno           VARCHAR(50),
           clname           VARCHAR(50),
           cfname           VARCHAR(50),
           cdedcode         VARCHAR(50),
           ndedamt          DECIMAL(18, 2),
           cdescript        VARCHAR(50),
           vendor_number    VARCHAR(20),
           vendor_name      VARCHAR(100),
           vendor_number2   VARCHAR(20),
           vendor_name2     VARCHAR(100),
           case_identifier  VARCHAR(60),
           order_identifier VARCHAR(60),
           identifier       VARCHAR(60),
           sort1            VARCHAR(50),
           sort2            VARCHAR(50),
           sort3            VARCHAR(50),
           sort4            VARCHAR(50),
           user_name        VARCHAR(50),
           eor_corp_name    VARCHAR(50),
           parameters       VARCHAR(500)
        )

      CREATE TABLE #tPayment
        (
           idpay_sheet  BIGINT,
           bank_no      VARCHAR(1000),
           check_number VARCHAR(1000)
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
           Batch_Type                  VARCHAR(20),
           invoice_num                 VARCHAR(10),
           iddeduction_type            BIGINT,
           is_dga_ee_pension           SMALLINT,
           deduction_date              DATE,
           pay_sheet_pay_date          DATE,
           deduction_type              VARCHAR(50),
           deduction_description       VARCHAR(50),
           deduction_short_description VARCHAR(50),
           deduction_class             VARCHAR(50),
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
           eor_corp_code               VARCHAR(15),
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


      IF @P_EOR IS NULL
        BEGIN
            SELECT xsortby,
                   cbankno,
                   cchkno,
                   dcheck,
                   cempno,
                   clname,
                   cfname,
                   cdedcode,
                   ndedamt,
                   cdescript,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   sort1,
                   sort2,
                   sort3,
                   sort4,
                   user_name,
                   eor_corp_name,
                   parameters
            FROM   #tFinal

            RETURN
        END


      EXECUTE CapsPay.rp_stt_deductions_v2
        @P_EOR,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        @P_Office,
        @P_Office,
        NULL,
        NULL,
		NULL,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_InvoiceDate_From,
        @P_InvoiceDate_To,
        @P_CheckDate_From,
        @P_CheckDate_To

      EXECUTE CapsPay.rp_stt_garnishments
        @P_EOR,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Office,
        NULL,
        NULL
        

      INSERT INTO #tPayment
                  (idpay_sheet,
                   bank_no,
                   check_number)
      SELECT #stt_deductions.idpay_sheet,
             STUFF((SELECT DISTINCT
                           concat(';', bank_no)
                    FROM   CapsPay.Aa_Bank a1
                    WHERE  a1.Bank_Id = COALESCE(MAX(psp.Bank_Id), MAX(prgroup.Bank_Id), MAX(prgroup.Bank_Dd_Id))
                           AND a1.Is_Deleted = 0
                    FOR XML PATH ('')), 1, 1, '') AS bank_no,
             STUFF((SELECT DISTINCT
                           concat(';', check_number)
                    FROM   CapsPay.Ps_Payment p1
                    WHERE  p1.Pay_Sheet_Id = #stt_deductions.idpay_sheet
                           AND p1.Is_Deleted = 0
                    FOR XML PATH ('')), 1, 1, '') AS check_number
      FROM   #stt_deductions
             LEFT JOIN CapsPay.Pr_Invoice_Group prgroup ON prgroup.Invoice_Group_Id = #stt_deductions.idinvoice_group
                                           AND prgroup.Is_Deleted = 0
             LEFT JOIN CapsPay.Ps_Payment psp ON psp.Pay_Sheet_Id = #stt_deductions.idpay_sheet
                                     AND psp.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Bank bank ON bank.Bank_Id = COALESCE(psp.Bank_Id, prgroup.Bank_Id, prgroup.Bank_Dd_Id)
                                  AND bank.Is_Deleted = 0
      GROUP  BY
        #stt_deductions.idpay_sheet

      INSERT INTO #tWorking
                  (record_type,
                   idpay_sheet,
                   bank_number,
                   check_number,
                   check_date,
                   employee_number,
                   last_name,
                   first_name,
                   deduction_code,
                   deduction_amount,
                   deduction_description,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   eor_corp_name,
                   xsortby,
                   sort1,
                   sort2,
                   sort3,
                   sort4)
      SELECT 'DEDUCTION' AS record_type,
             #stt_deductions.idpay_sheet,
             MAX(#tPayment.bank_no) AS bank_number,
             MAX(#tPayment.check_number) AS check_number,
             CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50)) AS check_date,
             #stt_deductions.eor_employee_ssn AS employee_number,
             #stt_deductions.eor_employee_last_name AS last_name,
             #stt_deductions.eor_employee_first_name AS first_name,
             #stt_deductions.deduction_type AS deduction_code,
             SUM(#stt_deductions.deduction_amount) AS deduction_amount,
             #stt_deductions.deduction_description AS deduction_description,
             NULL AS vendor_number,
             NULL AS vendor_name,
             NULL AS vendor_number2,
             NULL AS vendor_name2,
             NULL AS case_identifier,
             NULL AS order_identifier,
             NULL AS identifier,
             aa_eor.corp_name AS eor_corp_name,
             (CASE
                WHEN @P_SortBy = '2' THEN
                  #stt_deductions.deduction_type
                WHEN @P_SortBy = '1' THEN
                  #stt_deductions.deduction_type
                WHEN @P_SortBy = '4' THEN
                  #stt_deductions.eor_employee_ssn
                WHEN @P_SortBy = '3' THEN
                  #stt_deductions.eor_employee_ssn
                ELSE
                  #stt_deductions.deduction_type
              END) AS xsortby,
             (CASE
                WHEN @P_SortBy = '2' THEN
                  #stt_deductions.deduction_description
                WHEN @P_SortBy = '1' THEN
                  #stt_deductions.deduction_type
                WHEN @P_SortBy = '4' THEN
                  #stt_deductions.eor_employee_ssn
                WHEN @P_SortBy = '3' THEN
                  #stt_deductions.eor_employee_ssn
                ELSE
                  #stt_deductions.deduction_description
              END) AS sort1,
             (CASE
                WHEN @P_SortBy = '2' THEN
                  CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
                WHEN @P_SortBy = '1' THEN
                  #stt_deductions.eor_employee_ssn
                WHEN @P_SortBy = '4' THEN
                  CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
                WHEN @P_SortBy = '3' THEN
                  #stt_deductions.deduction_type
                ELSE
                  CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
              END) AS sort2,
             (CASE
                WHEN @P_SortBy = '2' THEN
                  #stt_deductions.eor_employee_ssn
                WHEN @P_SortBy = '1' THEN
                  CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
                WHEN @P_SortBy = '4' THEN
                  #stt_deductions.deduction_type
                WHEN @P_SortBy = '3' THEN
                  CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
              END) AS sort3,
             (CASE
                WHEN @P_SortBy = '2' THEN
                  #stt_deductions.deduction_type
                WHEN @P_SortBy = '1' THEN
                  #stt_deductions.deduction_type
                WHEN @P_SortBy = '4' THEN
                  NULL
                WHEN @P_SortBy = '3' THEN
                  NULL
                ELSE
                  #stt_deductions.eor_employee_ssn
              END) AS sort4
      FROM   #stt_deductions
             LEFT JOIN #tPayment ON #tPayment.idpay_sheet = #stt_deductions.idpay_sheet
             LEFT JOIN CapsPay.Pr_Invoice_Group prgroup ON prgroup.Invoice_Group_Id = #stt_deductions.idinvoice_group
                                           AND prgroup.Is_Deleted = 0
             LEFT JOIN CapsPay.aa_eor aa_eor ON aa_eor.Eor_Id = #stt_deductions.ideor
                                 AND aa_eor.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client client ON client.Client_Id = #stt_deductions.idClient
      WHERE  (isnull(@P_Office, '') = ''
               OR @P_Office = #stt_deductions.process_center_name)
             AND (@P_Client_Id IS NULL
                                  OR (client.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (#stt_deductions.idproject IN (SELECT *
                                                          FROM   #tmp_project_id)))
             AND (isnull(@P_Invoice_Group_Id_From, '') = ''
                   OR @P_Invoice_Group_Id_From <= #stt_deductions.idinvoice_group)
             AND (isnull(@P_Invoice_Group_Id_To, '') = ''
                   OR @P_Invoice_Group_Id_To >= #stt_deductions.idinvoice_group)
             AND (isnull(@P_Invoice_From, '') = ''
                   OR @P_Invoice_From <= #stt_deductions.invoice_num)
             AND (isnull(@P_Invoice_To, '') = ''
                   OR @P_Invoice_To >= #stt_deductions.invoice_num)
             AND (isnull(@P_Batch_From, '') = ''
                   OR @P_Batch_From <= #stt_deductions.idBatch)
             AND (isnull(@P_Batch_To, '') = ''
                   OR @P_Batch_To >= #stt_deductions.idBatch)
             AND (isnull(@P_DeductionCodeRange_From, '') = ''
                   OR @P_DeductionCodeRange_From <= #stt_deductions.deduction_type)
             AND (isnull(@P_DeductionCodeRange_To, '') = ''
                   OR @P_DeductionCodeRange_To >= #stt_deductions.deduction_type)
             AND (isnull(@P_SSN_From, '') = ''
                   OR @P_SSN_From <= #stt_deductions.eor_employee_ssn)
             AND (isnull(@P_SSN_To, '') = ''
                   OR @P_SSN_To >= #stt_deductions.eor_employee_ssn)
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_InvoiceDate_From)), '') = ''
                   OR CAST(CONVERT(DATE, @P_InvoiceDate_From) AS VARCHAR(50)) <= CAST(prgroup.pay_date AS VARCHAR(50)))
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_InvoiceDate_To)), '') = ''
                   OR CAST(CONVERT(DATE, @P_InvoiceDate_To) AS VARCHAR(50)) >= CAST(prgroup.pay_date AS VARCHAR(50)))
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_CheckDate_From)), '') = ''
                   OR CAST(CONVERT(DATE, @P_CheckDate_From) AS VARCHAR(50)) <= CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50)))
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_CheckDate_To)), '') = ''
                   OR CAST(CONVERT(DATE, @P_CheckDate_To) AS VARCHAR(50)) >= CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50)))
             AND (isnull(CONVERT(VARCHAR, @P_EOR), '') = ''
                   OR @P_EOR = #stt_deductions.ideor)
             AND prgroup.is_sent_to_accounting = 1
             AND #stt_deductions.is_checks_printed = 1
      GROUP  BY
        #stt_deductions.idpay_sheet,
        CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50)),
        #stt_deductions.eor_employee_ssn,
        #stt_deductions.eor_employee_last_name,
        #stt_deductions.eor_employee_first_name,
        #stt_deductions.deduction_type,
        --	#stt_deductions.deduction_amount,
        #stt_deductions.deduction_description,
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_deductions.deduction_type
           WHEN @P_SortBy = '1' THEN
             #stt_deductions.deduction_type
           WHEN @P_SortBy = '4' THEN
             #stt_deductions.eor_employee_ssn
           WHEN @P_SortBy = '3' THEN
             #stt_deductions.eor_employee_ssn
           ELSE
             #stt_deductions.deduction_type
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_deductions.deduction_description
           WHEN @P_SortBy = '1' THEN
             #stt_deductions.deduction_type
           WHEN @P_SortBy = '4' THEN
             #stt_deductions.eor_employee_ssn
           WHEN @P_SortBy = '3' THEN
             #stt_deductions.eor_employee_ssn
           ELSE
             #stt_deductions.deduction_description
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_SortBy = '1' THEN
             #stt_deductions.eor_employee_ssn
           WHEN @P_SortBy = '4' THEN
             CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_SortBy = '3' THEN
             #stt_deductions.deduction_type
           ELSE
             CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_deductions.eor_employee_ssn
           WHEN @P_SortBy = '1' THEN
             CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_SortBy = '4' THEN
             #stt_deductions.deduction_type
           WHEN @P_SortBy = '3' THEN
             CAST(#stt_deductions.pay_sheet_pay_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_deductions.deduction_type
           WHEN @P_SortBy = '1' THEN
             #stt_deductions.deduction_type
           WHEN @P_SortBy = '4' THEN
             NULL
           WHEN @P_SortBy = '3' THEN
             NULL
           ELSE
             #stt_deductions.deduction_type
         END),
		 aa_eor.corp_name

      INSERT INTO #tWorking
                  (record_type,
                   idpay_sheet,
                   bank_number,
                   check_number,
                   check_date,
                   employee_number,
                   last_name,
                   first_name,
                   deduction_code,
                   deduction_amount,
                   deduction_description,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   eor_corp_name,
                   xsortby,
                   sort1,
                   sort2,
                   sort3,
                   sort4)
      SELECT(CASE
               WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
                 'GARNISHMENT'
               WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                 'TRUST'
               ELSE
                 'GARNISHMENT'
             END) AS record_type,
            #stt_garnishments.idpay_sheet,
            STUFF((SELECT DISTINCT
                          concat(',', bank_no)
                   FROM   CapsPay.Aa_Bank a2
                   WHERE  a2.Bank_Id = COALESCE(MAX(psp.Bank_Id), MAX(prgroup.Bank_Id), MAX(prgroup.Bank_Dd_Id))
                          AND a2.Is_Deleted = 0
                   FOR XML PATH ('')), 1, 1, '') AS bank_number,
            MIN(psp.check_number) AS check_number,
            CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50)) AS check_date,
            #stt_garnishments.eor_employee_ssn AS employee_number,
            #stt_garnishments.eor_employee_last_name AS last_name,
            #stt_garnishments.eor_employee_first_name AS first_name,
            #stt_garnishments.garnishment_type AS deduction_code,
            SUM(#stt_garnishments.deduction_amount) AS deduction_amount,
            --	#stt_garnishments.deduction_description AS deduction_description,
            (CASE
               WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
                 'GARNISHMENT'
               WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                 'MINOR TRUST FUND'
               ELSE
                 'GARNISHMENT'
             END) AS deduction_description,
            (CASE
               WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
                 garnish_vendor.am_vendor_no
               WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                 vendor.am_vendor_no
               ELSE
                 NULL
             END) AS vendor_number,
            (CASE
               WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
                 garnish_vendor.vendor_name
               WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                 vendor.vendor_name
               ELSE
                 NULL
             END) AS vendor_name,
            vendor2.am_vendor_no AS vendor_number2,
            vendor2.vendor_name AS vendor_name2,
            eog.case_identifier AS case_identifier,
            eog.order_identifier AS order_identifier,
            eog.identifier AS identifier,
            aa_eor.corp_name AS eor_corp_name,
            (CASE
               WHEN @P_SortBy = '2' THEN
                 #stt_garnishments.garnishment_type
               WHEN @P_SortBy = '1' THEN
                 #stt_garnishments.garnishment_type
               WHEN @P_SortBy = '4' THEN
                 #stt_garnishments.eor_employee_ssn
               WHEN @P_SortBy = '3' THEN
                 #stt_garnishments.eor_employee_ssn
               ELSE
                 #stt_garnishments.garnishment_type
             END) AS xsortby,
            (CASE
               WHEN @P_SortBy = '2' THEN
                 #stt_garnishments.deduction_description
               WHEN @P_SortBy = '1' THEN
                 #stt_garnishments.garnishment_type
               WHEN @P_SortBy = '4' THEN
                 #stt_garnishments.eor_employee_ssn
               WHEN @P_SortBy = '3' THEN
                 #stt_garnishments.eor_employee_ssn
               ELSE
                 #stt_garnishments.deduction_description
             END) AS sort1,
            (CASE
               WHEN @P_SortBy = '2' THEN
                 CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
               WHEN @P_SortBy = '1' THEN
                 #stt_garnishments.eor_employee_ssn
               WHEN @P_SortBy = '4' THEN
                 CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
               WHEN @P_SortBy = '3' THEN
                 #stt_garnishments.garnishment_type
               ELSE
                 CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
             END) AS sort2,
            (CASE
               WHEN @P_SortBy = '2' THEN
                 #stt_garnishments.eor_employee_ssn
               WHEN @P_SortBy = '1' THEN
                 CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
               WHEN @P_SortBy = '4' THEN
                 #stt_garnishments.garnishment_type
               WHEN @P_SortBy = '3' THEN
                 CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
               ELSE
                 #stt_garnishments.eor_employee_ssn
             END) AS sort3,
            (CASE
               WHEN @P_SortBy = '2' THEN
                 #stt_garnishments.garnishment_type
               WHEN @P_SortBy = '1' THEN
                 #stt_garnishments.garnishment_type
               WHEN @P_SortBy = '4' THEN
                 NULL
               WHEN @P_SortBy = '3' THEN
                 NULL
               ELSE
                 #stt_garnishments.garnishment_type
             END) AS sort4
      FROM   #stt_garnishments
             LEFT JOIN CapsPay.Eo_Eor_Employee_Garnishment eog ON eog.Eor_Employee_Garnishment_Id = #stt_garnishments.ideor_employee_garnishment
                                                      AND eog.Is_Deleted = 0
             LEFT JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund fund ON fund.Eor_Employee_Minor_Trust_Fund_Id = #stt_garnishments.ideor_employee_minor_trust_fund
                                                           AND fund.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Vendor vendor ON fund.Pr_Vendor_Id = vendor.Pr_Vendor_Id
                                           AND vendor.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Vendor vendor2 ON fund.Pr_Vendor2_Id = vendor2.Pr_Vendor_Id
                                            AND vendor2.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Vendor garnish_vendor ON garnish_vendor.Pr_Vendor_Id = eog.Pr_Vendor_Id
                                                   AND garnish_vendor.Is_Deleted = 0
             LEFT JOIN CapsPay.Ps_Payment psp ON psp.Pay_Sheet_Id = #stt_garnishments.idpay_sheet
                                     AND psp.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group prgroup ON prgroup.Invoice_Group_Id = #stt_garnishments.idinvoice_group
                                           AND prgroup.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Bank aa_bank ON aa_bank.Bank_Id = COALESCE(psp.Bank_Id, prgroup.Bank_Id, prgroup.Bank_Dd_Id)
                                  AND aa_bank.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Eor aa_eor ON aa_eor.Eor_Id = #stt_garnishments.ideor
             LEFT JOIN CapsPay.Cl_Client client ON client.Client_Id = #stt_garnishments.idClient
      WHERE  (isnull(CONVERT(VARCHAR, @P_Office), '') = ''
               OR @P_Office = #stt_garnishments.process_center_name)
             AND (@P_Client_Id IS NULL
                                  OR (client.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (#stt_garnishments.idproject IN (SELECT *
                                                          FROM   #tmp_project_id)))
             AND (isnull(CONVERT(VARCHAR, @P_Invoice_Group_Id_From), '') = ''
                   OR @P_Invoice_Group_Id_From <= #stt_garnishments.idinvoice_group)
             AND (isnull(CONVERT(VARCHAR, @P_Invoice_Group_Id_To), '') = ''
                   OR @P_Invoice_Group_Id_To >= #stt_garnishments.idinvoice_group)
             AND (isnull(CONVERT(VARCHAR, @P_DeductionCodeRange_From), '') = ''
                   OR @P_DeductionCodeRange_From <= #stt_garnishments.garnishment_type)
             AND (isnull(CONVERT(VARCHAR, @P_DeductionCodeRange_To), '') = ''
                   OR @P_DeductionCodeRange_To >= #stt_garnishments.garnishment_type)
             AND (isnull(CONVERT(VARCHAR, @P_SSN_From), '') = ''
                   OR @P_SSN_From <= #stt_garnishments.eor_employee_ssn)
             AND (isnull(CONVERT(VARCHAR, @P_SSN_To), '') = ''
                   OR @P_SSN_To >= #stt_garnishments.eor_employee_ssn)
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_InvoiceDate_From)), '') = ''
                   OR CONVERT(DATE, @P_InvoiceDate_From) <= prgroup.pay_date)
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_InvoiceDate_To)), '') = ''
                   OR CONVERT(DATE, @P_InvoiceDate_To) >= prgroup.pay_date)
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_CheckDate_From)), '') = ''
                   OR CAST(CONVERT(DATE, @P_CheckDate_From) AS VARCHAR(50)) <= CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50)))
             AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_CheckDate_To)), '') = ''
                   OR CAST(CONVERT(DATE, @P_CheckDate_To) AS VARCHAR(50)) >= CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50)))
             AND (isnull(CONVERT(VARCHAR, @P_EOR), '') = ''
                   OR @P_EOR = #stt_garnishments.ideor)
             AND prgroup.is_sent_to_accounting = 1
             AND #stt_garnishments.is_checks_printed = 1
             AND EXISTS(SELECT 1
                        FROM   CapsPay.Pr_Invoice_Group prgroup
                               INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                                        AND inv.Is_Deleted = 0
                                                        AND prgroup.Is_Deleted = 0
                               INNER JOIN CapsPay.Pa_Batch batch ON batch.Invoice_Id = inv.Invoice_Id
                                                      AND batch.Is_Deleted = 0
                        WHERE  prgroup.Invoice_Group_Id = #stt_garnishments.idinvoice_group
                               AND (isnull(CONVERT(VARCHAR, @P_Invoice_From), '') = ''
                                     OR @P_Invoice_From <= inv.invoice_num)
                               AND (isnull(CONVERT(VARCHAR, @P_Invoice_To), '') = ''
                                     OR @P_Invoice_To >= inv.invoice_num)
                               AND (isnull(CONVERT(VARCHAR, @P_Batch_From), '') = ''
                                     OR @P_Batch_From <= batch.Batch_Id)
                               AND (isnull(CONVERT(VARCHAR, @P_Batch_To), '') = ''
                                     OR @P_Batch_To >= batch.Batch_Id))
      GROUP  BY
        #stt_garnishments.idpay_sheet,
        CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50)),
        #stt_garnishments.eor_employee_ssn,
        #stt_garnishments.eor_employee_last_name,
        #stt_garnishments.eor_employee_first_name,
        #stt_garnishments.garnishment_type,
        --	#stt_garnishments.deduction_amount,
        #stt_garnishments.deduction_description,
        (CASE
           WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
             'GARNISHMENT'
           WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             'TRUST'
           ELSE
             'GARNISHMENT'
         END),
        (CASE
           WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
             'GARNISHMENT'
           WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             'MINOR TRUST FUND'
           ELSE
             'GARNISHMENT'
         END),
        (CASE
           WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
             garnish_vendor.am_vendor_no
           WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             vendor.am_vendor_no
           ELSE
             NULL
         END),
        (CASE
           WHEN #stt_garnishments.ideor_employee_garnishment IS NOT NULL THEN
             garnish_vendor.vendor_name
           WHEN #stt_garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             vendor.vendor_name
           ELSE
             NULL
         END),
        vendor2.am_vendor_no,
        vendor2.vendor_name,
        eog.case_identifier,
        eog.order_identifier,
        eog.identifier,
        aa_eor.corp_name,
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_garnishments.garnishment_type
           WHEN @P_SortBy = '1' THEN
             #stt_garnishments.garnishment_type
           WHEN @P_SortBy = '4' THEN
             #stt_garnishments.eor_employee_ssn
           WHEN @P_SortBy = '3' THEN
             #stt_garnishments.eor_employee_ssn
           ELSE
             #stt_garnishments.garnishment_type
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_garnishments.deduction_description
           WHEN @P_SortBy = '1' THEN
             #stt_garnishments.garnishment_type
           WHEN @P_SortBy = '4' THEN
             #stt_garnishments.eor_employee_ssn
           WHEN @P_SortBy = '3' THEN
             #stt_garnishments.eor_employee_ssn
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_SortBy = '1' THEN
             #stt_garnishments.eor_employee_ssn
           WHEN @P_SortBy = '4' THEN
             CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_SortBy = '3' THEN
             #stt_garnishments.garnishment_type
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_garnishments.eor_employee_ssn
           WHEN @P_SortBy = '1' THEN
             CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_SortBy = '4' THEN
             #stt_garnishments.garnishment_type
           WHEN @P_SortBy = '3' THEN
             CAST(#stt_garnishments.pay_sheet_pay_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_SortBy = '2' THEN
             #stt_garnishments.garnishment_type
           WHEN @P_SortBy = '1' THEN
             #stt_garnishments.garnishment_type
           WHEN @P_SortBy = '4' THEN
             NULL
           WHEN @P_SortBy = '3' THEN
             NULL
         END)

      INSERT INTO #tFinal
                  (xsortby,
                   cbankno,
                   cchkno,
                   dcheck,
                   cempno,
                   clname,
                   cfname,
                   cdedcode,
                   ndedamt,
                   cdescript,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   sort1,
                   sort2,
                   sort3,
                   sort4,
                   user_name,
                   eor_corp_name,
                   parameters)
      SELECT xsortby,
             bank_number,
             check_number,
             check_date,
             employee_number,
             -- 	(CASE WHEN LENGTH(employee_number)=9
             -- 		THEN CONCAT(LEFT(employee_number,3),'-',SUBSTRING(employee_number,4,2),'-',RIGHT(employee_number,4))
             -- 		ELSE employee_number END) AS employee_number,	
             last_name,
             first_name,
             deduction_code,
             SUM(deduction_amount) AS deduction_amount,
             deduction_description,
             vendor_number,
             vendor_name,
             vendor_number2,
             vendor_name2,
             case_identifier,
             order_identifier,
             identifier,
             sort1,
             sort2,
             sort3,
             sort4,
             @Username,
             eor_corp_name,
             @ParamStr AS parameters
      FROM   #tWorking
      WHERE  ((isnull(CONVERT(VARCHAR, @P_RadioButton), '') = '')
               OR (isnull(CONVERT(VARCHAR, @P_RadioButton), '') = 'All')
               OR (isnull(CONVERT(VARCHAR, @P_RadioButton), '') = 'Deductions'
                   AND #tWorking.record_type = 'DEDUCTION')
               OR (isnull(CONVERT(VARCHAR, @P_RadioButton), '') = 'Garnishments'
                   AND #tWorking.record_type = 'GARNISHMENT')
               OR (isnull(CONVERT(VARCHAR, @P_RadioButton), '') = 'Trusts'
                   AND #tWorking.record_type = 'TRUST'))
      GROUP  BY
        xsortby,
        bank_number,
        check_number,
        check_date,
        employee_number,
        last_name,
        first_name,
        deduction_code,
        deduction_description,
        vendor_number,
        vendor_name,
        vendor_number2,
        vendor_name2,
        case_identifier,
        order_identifier,
        identifier,
        sort1,
        sort2,
        sort3,
        sort4,
        -- @Username,
        eor_corp_name

      --,@ParamStr
      SELECT xsortby,
             cbankno,
             cchkno,
             dcheck,
             cempno,
             clname,
             cfname,
             cdedcode,
             ndedamt,
             cdescript,
             vendor_number,
             vendor_name,
             vendor_number2,
             vendor_name2,
             case_identifier,
             order_identifier,
             identifier,
             sort1,
             sort2,
             sort3,
             sort4,
             user_name,
             eor_corp_name,
             parameters
      FROM   #tFinal
      ORDER  BY
        sort1,
        sort2,
        sort3,
        sort4
     
	 IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL 
		DROP TABLE #tWorking;
     IF OBJECT_ID('tempdb..#tPayment') IS NOT NULL 
		DROP TABLE #tPayment;
     IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL 
		DROP TABLE #tFinal;
	 IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL 
		DROP TABLE #stt_deductions;
     IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL 
		DROP TABLE #stt_garnishments;
	 IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL 
		DROP TABLE #tmp_client_id;
     IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL 
		DROP TABLE #tmp_project_Id;
  END 








