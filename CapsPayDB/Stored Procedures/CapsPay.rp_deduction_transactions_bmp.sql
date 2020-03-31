CREATE PROCEDURE [CapsPay].[rp_deduction_transactions_bmp] @P_Office_Id                 TINYINT,
                                                          @P_Client_Id                 VARCHAR(Max),
                                                          @P_Project_Id                VARCHAR(Max),
                                                          @P_Invoice_Group_Id_From     BIGINT,
                                                          @P_Invoice_Group_Id_To       BIGINT,
                                                          @P_Invoice_From              BIGINT,
                                                          @P_Invoice_To                BIGINT,
                                                          @P_Batch_From                BIGINT,
                                                          @P_Batch_To                  BIGINT,
                                                          @P_Deduction_Code_Range_From VARCHAR(50),
                                                          @P_Deduction_Code_Range_To   VARCHAR(50),
                                                          @P_Ssn_From                  VARCHAR(10),
                                                          @P_Ssn_To                    VARCHAR(10),
                                                          @P_Invoice_Date_From         DATE,
                                                          @P_Invoice_Date_To           DATE,
                                                          @P_Check_Date_From           DATE,
                                                          @P_Check_Date_To             DATE,
                                                          @P_Sort_By                   VARCHAR(50),
                                                          @P_Eor_Id                    TINYINT,
                                                          @P_User_Id                   BIGINT,
                                                          @P_Radio_Button              VARCHAR(50)
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Param_String VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @V_User_Name VARCHAR(100) -- VARBINARY(8000)
      DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tPayment') IS NOT NULL
        DROP TABLE #tpayment

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments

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

      SET @V_Param_String = ''

      IF @P_Office_Id IS NOT NULL
                SET @V_Param_String = @V_Param_String +  'Office: ' +  ( SELECT Process_Center_Name FROM CapsPay.Ax_Office WHERE Office_Id = @P_Office_Id)
                             + ';    ';

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                             concat(';', client_name)
                                                                                      FROM   Capspay.Cl_Client icl
                                                                                      JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                      ORDER  BY
                                                                                       concat(';', client_name)
                                                                                      FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Project : ', (SELECT DISTINCT
                                                                                STUFF((SELECT DISTINCT
                                                                                              concat(';', icl.proj_name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                       ORDER  BY
                                                                                        concat(';', icl.proj_name)
                                                                                       FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Number: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String + 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_String = concat(@V_Param_String + ' to ', @P_Batch_To)
                                    + ';    '
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Deduction_Code_Range_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Deduction Code: ', @P_Deduction_Code_Range_From)

            IF @P_Deduction_Code_Range_To IS NOT NULL
               AND @P_Deduction_Code_Range_To != @P_Deduction_Code_Range_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Deduction_Code_Range_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            --FORMAT(@P_Invoice_Date_From,'M/d/y')),100)
            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_String =concat(@V_Param_String, 'Sort By: ', @P_Sort_By, ';    ')

      IF @P_Radio_Button IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Type: ', @P_Radio_Button, ';    ')

      SET @V_User_Name = (SELECT concat(isnull(CONVERT(VARCHAR, first_name), ''), ' ', isnull(CONVERT(VARCHAR, last_name), ''))
                          FROM   Capspay.Sys_Security_User
                          WHERE  is_deleted = 0
                                 AND security_user_id = @P_User_Id)

      CREATE TABLE #tworking
        (
           record_type                 VARCHAR(50),
           idpay_sheet                 BIGINT,
           bank_number                 VARCHAR(50),
           check_number                VARCHAR(50),
           check_date                  DATE,
           employee_number             VARCHAR(50),
		   employee_number_masked      VARCHAR(55),
           last_name                   VARCHAR(50),
           first_name                  VARCHAR(50),
           deduction_code              VARCHAR(50),
           deduction_amount            DECIMAL(18, 2),
           deduction_description       VARCHAR(50),
           deduction_class             VARCHAR(50),
           deduction_short_description VARCHAR(50),
           vendor_number               VARCHAR(20),
           vendor_name                 VARCHAR(100),
           vendor_number2              VARCHAR(20),
           vendor_name2                VARCHAR(100),
           case_identifier             VARCHAR(60),
           order_identifier            VARCHAR(60),
           identifier                  VARCHAR(60),
           eor_corp_name               VARCHAR(50),
           xsortby                     VARCHAR(50),
           sort1                       VARCHAR(100),
           sort2                       VARCHAR(100),
           sort3                       VARCHAR(100),
           sort4                       VARCHAR(100)
        )

      CREATE TABLE #tfinal
        (
           xsortby          VARCHAR(50),
           cbankno          VARCHAR(50),
           cchkno           VARCHAR(50),
           dcheck           DATE,
           cempno           VARCHAR(50),
		   cempnomasked     VARCHAR(55),
           clname           VARCHAR(50),
           cfname           VARCHAR(50),
           cdedcode         VARCHAR(50),
           ndedamt          DECIMAL(18, 2),
           cdescript        VARCHAR(50),
           cdedclass        VARCHAR(50),
           cdedshortdesc    VARCHAR(50),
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

      CREATE TABLE #tpayment
        (
           idpay_sheet  BIGINT,
           bank_no      VARCHAR(1000),
           check_number VARCHAR(1000)
        )

      CREATE TABLE #stt_deductions
        (
           idtimecard_deduction        BIGINT,
           idtimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           batch_type                  VARCHAR(20),
           invoice_num                 VARCHAR(10),
           iddeduction_type            BIGINT,
           is_dga_ee_pension           SMALLINT,
           deduction_date              DATE,
           pay_sheet_pay_date          DATE,
           deduction_type              VARCHAR(50),
           deduction_description       VARCHAR(50),
           deduction_short_description VARCHAR(50),
           deduction_class             VARCHAR(100),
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
           eor_corp_code               VARCHAR(15),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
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
           proj_name                       VARCHAR(45),
           job_number                      VARCHAR(20),
           is_checks_printed               SMALLINT,
           is_sent_to_accounting           SMALLINT
        )

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT xsortby,
                   cbankno,
                   cchkno,
                   dcheck,
                   cempno,
				   cempnomasked,
                   clname,
                   cfname,
                   cdedcode,
                   cdedclass,
                   cdedshortdesc,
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
            FROM   #tfinal

            RETURN
        END

      EXECUTE Capspay.rp_stt_deductions_class
        @P_Eor_Id,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        @P_Office_Id,
        NULL,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To

      EXECUTE Capspay.rp_stt_garnishments
        @P_Eor_Id,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Office_Id,
        NULL,
        NULL

      INSERT INTO #tpayment
                  (idpay_sheet,
                   bank_no,
                   check_number)
      SELECT    #stt_Deductions.idpay_sheet,
                STUFF((SELECT    DISTINCT
                                 concat(',', bank_no)
                       FROM      Capspay.Aa_Bank a1
                       LEFT JOIN #stt_deductions s1 ON s1.idpay_sheet = #stt_Deductions.idpay_sheet
                       LEFT JOIN Capspay.Pr_Invoice_Group pig ON pig.invoice_group_id = s1.idinvoice_group
                                                                 AND pig.is_deleted = 0
                       LEFT JOIN Capspay.Ps_Payment p1 ON p1.pay_sheet_id = s1.idpay_sheet
                                                          AND p1.is_deleted = 0
                       WHERE     a1.bank_id = COALESCE(p1.bank_id, pig.bank_id, pig.bank_dd_id)
                       FOR Xml Path ('')), 1, 1, '') AS bank_no,
                STUFF((SELECT DISTINCT
                              concat(',', check_number)
                       FROM   Capspay.Ps_Payment P1
                       WHERE  P1.pay_sheet_id = #stt_Deductions.idpay_sheet
                              AND p1.is_deleted = 0
                       FOR Xml Path ('')), 1, 1, '') AS check_number
      FROM      #stt_deductions
      LEFT JOIN Capspay.Pr_Invoice_Group ON Pr_Invoice_Group.invoice_group_id = #stt_Deductions.idinvoice_group
                                            AND Pr_Invoice_Group.is_deleted = 0
      LEFT JOIN Capspay.Ps_Payment ON Ps_Payment.pay_sheet_id = #stt_Deductions.idpay_sheet
                                      AND Ps_Payment.is_deleted = 0
      LEFT JOIN Capspay.Aa_Bank ON Aa_Bank.bank_id = COALESCE(Ps_Payment.bank_id, Pr_Invoice_Group.bank_id, Pr_Invoice_Group.bank_dd_id)
                                   AND Aa_Bank.is_deleted = 0
      GROUP     BY
        #stt_Deductions.idpay_sheet

      INSERT INTO #tworking
                  (record_type,
                   idpay_sheet,
                   bank_number,
                   check_number,
                   check_date,
                   employee_number,
				   employee_number_masked,
                   last_name,
                   first_name,
                   deduction_code,
                   deduction_amount,
                   deduction_description,
                   deduction_class,
                   deduction_short_description,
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
      SELECT    'DEDUCTION' AS record_type,
                #stt_Deductions.idpay_sheet,
                MAX(#tpayment.bank_no) AS bank_number,
                MAX(#tpayment.check_number) AS check_number,
                CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50)) AS check_date,
                #stt_Deductions.eor_employee_ssn AS employee_number,
				#stt_Deductions.eor_employee_ssn_masked AS employee_number_masked,
                #stt_Deductions.eor_employee_last_name AS last_name,
                #stt_Deductions.eor_employee_first_name AS first_name,
                MAX(#stt_Deductions.deduction_type) AS deduction_code,
                SUM(#stt_Deductions.deduction_amount) AS deduction_amount,
                MAX(#stt_Deductions.deduction_description) AS deduction_description,
                #stt_Deductions.deduction_class AS deduction_class,
                #stt_Deductions.deduction_short_description AS deduction_short_description,
                NULL AS vendor_number,
                NULL AS vendor_name,
                NULL AS vendor_number2,
                NULL AS vendor_name2,
                NULL AS case_identifier,
                NULL AS order_identifier,
                NULL AS identifier,
                MAX(Aa_Eor.corp_name) AS eor_corp_name,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '1' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '4' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sort_By = '3' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Deductions.eor_employee_last_name
                   ELSE
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                 END) AS xsortby,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '1' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '4' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sort_By = '3' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Deductions.eor_employee_last_name
                   ELSE
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                 END) AS sort1,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '1' THEN
                     #stt_Deductions.eor_employee_last_name
                     + #stt_Deductions.eor_employee_first_name
                   WHEN @P_Sort_By = '4' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '3' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Deductions.eor_employee_last_name
                   ELSE
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                 END) AS sort2,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sort_By = '1' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '4' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '3' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Deductions.eor_employee_last_name
                 END) AS sort3,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '1' THEN
                     concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
                   WHEN @P_Sort_By = '4' THEN
                     NULL
                   WHEN @P_Sort_By = '3' THEN
                     NULL
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Deductions.eor_employee_last_name
                   ELSE
                     #stt_Deductions.eor_employee_ssn
                 END) AS sort4
      FROM      #stt_deductions
      LEFT JOIN #tpayment ON #tpayment.idpay_sheet = #stt_Deductions.idpay_sheet
      LEFT JOIN Capspay.Pr_Invoice_Group ON Pr_Invoice_Group.invoice_group_id = #stt_Deductions.idinvoice_group
                                            AND Pr_Invoice_Group.is_deleted = 0
      LEFT JOIN Capspay.Aa_Eor ON Aa_Eor.eor_id = #stt_Deductions.ideor
                                  AND Aa_Eor.is_deleted = 0
      LEFT JOIN Capspay.Cl_Client client ON client.client_id = #stt_Deductions.idclient
      WHERE     (@P_Office_Id IS NULL
                  OR @P_Office_Id = #stt_Deductions.idoffice)
                AND (@P_Client_Id IS NULL
                 OR (client.client_id IN (SELECT *
                                          FROM   #tmp_client_id)))
                    AND (@P_Project_Id IS NULL
                          OR (#stt_Deductions.idproject IN (SELECT *
                                                            FROM   #tmp_project_id)))
                    AND (@P_Invoice_Group_Id_From IS NULL
                          OR (#stt_Deductions.idinvoice_group BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                    AND (@P_Invoice_From IS NULL
                          OR #stt_Deductions.invoice_num BETWEEN @P_Invoice_From AND @P_Invoice_To)
                    AND (@P_Batch_From IS NULL
                          OR #stt_Deductions.idbatch BETWEEN @P_Batch_From AND @P_Batch_To)
                    AND (@P_Deduction_Code_Range_From IS NULL
                          OR @P_Deduction_Code_Range_From <= #stt_Deductions.iddeduction_type)
                    AND (@P_Deduction_Code_Range_To IS NULL
                          OR @P_Deduction_Code_Range_To >= #stt_Deductions.iddeduction_type)
                    AND (@P_Ssn_From IS NULL
                          OR @P_Ssn_From = #stt_Deductions.eor_employee_ssn)
                    AND (@P_Ssn_To IS NULL
                          OR @P_Ssn_To = #stt_Deductions.eor_employee_ssn)
                    AND (@P_Invoice_Date_From IS NULL
                          OR Pr_Invoice_Group.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                    AND (@P_Check_Date_From IS NULL
                          OR #stt_Deductions.pay_sheet_pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                    AND (@P_Eor_Id IS NULL
                          OR @P_Eor_Id = #stt_Deductions.ideor)
                    AND Pr_Invoice_Group.is_sent_to_accounting = 1
                    AND #stt_Deductions.is_checks_printed = 1
      GROUP     BY
        #stt_Deductions.idpay_sheet,
        CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50)),
        #stt_Deductions.eor_employee_ssn,
		#stt_Deductions.eor_employee_ssn_masked,
        #stt_Deductions.eor_employee_last_name,
        #stt_Deductions.eor_employee_first_name,
        #stt_Deductions.deduction_class,
        #stt_Deductions.deduction_short_description,
        (CASE
           WHEN @P_Sort_By = '2' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '1' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '4' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sort_By = '3' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sort_By = '5' THEN
             #stt_Deductions.eor_employee_last_name
           ELSE
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '1' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '4' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sort_By = '3' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sort_By = '5' THEN
             #stt_Deductions.eor_employee_last_name
           ELSE
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '1' THEN
             #stt_Deductions.eor_employee_last_name
             + #stt_Deductions.eor_employee_first_name
           WHEN @P_Sort_By = '4' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '3' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '5' THEN
             #stt_Deductions.eor_employee_last_name
           ELSE
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sort_By = '1' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '4' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '3' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '5' THEN
             #stt_Deductions.eor_employee_last_name
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '1' THEN
             concat(#stt_Deductions.deduction_class, #stt_Deductions.deduction_short_description)
           WHEN @P_Sort_By = '4' THEN
             NULL
           WHEN @P_Sort_By = '3' THEN
             NULL
           WHEN @P_Sort_By = '5' THEN
             #stt_Deductions.eor_employee_last_name
           ELSE
             #stt_Deductions.eor_employee_ssn
         END)

      INSERT INTO #tworking
                  (record_type,
                   idpay_sheet,
                   bank_number,
                   check_number,
                   check_date,
                   employee_number,
				   employee_number_masked,
                   last_name,
                   first_name,
                   deduction_code,
                   deduction_amount,
                   deduction_description,
                   deduction_class,
                   deduction_short_description,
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
      SELECT    (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     'GARNISHMENT'
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     'TRUST'
                   ELSE
                     'GARNISHMENT'
                 END) AS record_type,
                #stt_Garnishments.idpay_sheet,
                STUFF((SELECT DISTINCT
                              concat(',', bank_no)
                       FROM   Capspay.Aa_Bank a2
                       WHERE  a2.bank_id = ISNULL(MAX(Pr_Invoice_Group.bank_id), MAX(Pr_Invoice_Group.bank_dd_id))
                       FOR Xml Path ('')), 1, 1, '') AS bank_number,
                MIN(ps.check_number) AS check_number,
                CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50)) AS check_date,
                #stt_Garnishments.eor_employee_ssn AS employee_number,
				#stt_Garnishments.eor_employee_ssn_masked AS employee_number_masked,
                #stt_Garnishments.eor_employee_last_name AS last_name,
                #stt_Garnishments.eor_employee_first_name AS first_name,
                #stt_Garnishments.garnishment_type AS deduction_code,
                SUM(#stt_Garnishments.deduction_amount) AS deduction_amount,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     'GARNISHMENT'
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     'MINOR TRUST FUND'
                   ELSE
                     'GARNISHMENT'
                 END) AS deduction_description,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     'GARNISHMENT'
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     'MINOR TRUST FUND'
                   ELSE
                     'GARNISHMENT'
                 END) AS deduction_class,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     'GARNISHMENT'
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     'MINOR TRUST FUND'
                   ELSE
                     'GARNISHMENT'
                 END) AS deduction_short_description,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     garnish_vendor.am_vendor_no
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     vendor.am_vendor_no
                   ELSE
                     NULL
                 END) AS vendor_number,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     garnish_vendor.vendor_name
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     vendor.vendor_name
                   ELSE
                     NULL
                 END) AS vendor_name,
                vendor2.am_vendor_no AS vendor_number2,
                vendor2.vendor_name AS vendor_name2,
                Eo_Eor_Employee_Garnishment.case_identifier AS case_identifier,
                LTRIM(RTRIM(Eo_Eor_Employee_Garnishment.order_identifier)) AS order_identifier,
                Eo_Eor_Employee_Garnishment.identifier AS identifier,
                Aa_Eor.corp_name AS eor_corp_name,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sort_By = '1' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sort_By = '4' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sort_By = '3' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Garnishments.eor_employee_last_name
                   ELSE
                     #stt_Garnishments.garnishment_type
                 END) AS xsortby,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     #stt_Garnishments.deduction_description
                   WHEN @P_Sort_By = '1' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sort_By = '4' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sort_By = '3' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Garnishments.eor_employee_last_name
                   ELSE
                     #stt_Garnishments.deduction_description
                 END) AS sort1,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '1' THEN
                     #stt_Garnishments.eor_employee_last_name
                     + #stt_Garnishments.eor_employee_first_name
                   WHEN @P_Sort_By = '4' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '3' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Garnishments.eor_employee_last_name
                   ELSE
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                 END) AS sort2,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sort_By = '1' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '4' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sort_By = '3' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Garnishments.eor_employee_last_name
                   ELSE
                     #stt_Garnishments.eor_employee_ssn
                 END) AS sort3,
                (CASE
                   WHEN @P_Sort_By = '2' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sort_By = '1' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sort_By = '4' THEN
                     NULL
                   WHEN @P_Sort_By = '3' THEN
                     NULL
                   WHEN @P_Sort_By = '5' THEN
                     #stt_Garnishments.eor_employee_last_name
                   ELSE
                     #stt_Garnishments.garnishment_type
                 END) AS sort4
      FROM      #stt_garnishments
      LEFT JOIN Capspay.Eo_Eor_Employee_Garnishment ON Eo_Eor_Employee_Garnishment.eor_employee_garnishment_id = #stt_Garnishments.ideor_employee_garnishment
                                                       AND Eo_Eor_Employee_Garnishment.is_deleted = 0
      LEFT JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund ON Eo_Eor_Employee_Minor_Trust_Fund.eor_employee_minor_trust_fund_id = #stt_Garnishments.ideor_employee_minor_trust_fund
                                                            AND Eo_Eor_Employee_Minor_Trust_Fund.is_deleted = 0
      LEFT JOIN Capspay.Pr_Vendor vendor ON Eo_Eor_Employee_Minor_Trust_Fund.pr_vendor_id = vendor.pr_vendor_id
                                            AND vendor.is_deleted = 0
      LEFT JOIN Capspay.Pr_Vendor vendor2 ON Eo_Eor_Employee_Minor_Trust_Fund.pr_vendor2_id = vendor2.pr_vendor_id
                                             AND vendor2.is_deleted = 0
      LEFT JOIN Capspay.Pr_Vendor garnish_vendor ON garnish_vendor.pr_vendor_id = Eo_Eor_Employee_Garnishment.pr_vendor_id
                                                    AND garnish_vendor.is_deleted = 0
      LEFT JOIN Capspay.Ps_pay_sheet ps ON ps.Pay_sheet_id=#stt_garnishments.Idpay_sheet AND ps.Is_deleted = 0

      LEFT JOIN Capspay.Pr_Invoice_Group ON Pr_Invoice_Group.invoice_group_id = #stt_Garnishments.idinvoice_group
                                            AND Pr_Invoice_Group.is_deleted = 0
      LEFT JOIN Capspay.Aa_Bank ON Aa_Bank.bank_id = ISNULL( Pr_Invoice_Group.bank_id, Pr_Invoice_Group.bank_dd_id)
                                   AND Aa_Bank.is_deleted = 0
      LEFT JOIN Capspay.Aa_Eor ON Aa_Eor.eor_id = #stt_Garnishments.ideor
                                  AND Aa_Eor.is_deleted = 0
      LEFT JOIN Capspay.Cl_Client client ON client.client_id = #stt_Garnishments.idclient
      WHERE     (@P_Office_Id IS NULL
                  OR @P_Office_Id = #stt_Garnishments.idoffice)
                AND (@P_Client_Id IS NULL
                 OR (client.client_id IN (SELECT *
                                          FROM   #tmp_client_id)))
                    AND (@P_Project_Id IS NULL
                          OR (#stt_Garnishments.idproject IN (SELECT *
                                                              FROM   #tmp_project_id)))
                    AND (@P_Invoice_Group_Id_From IS NULL
                          OR #stt_Garnishments.idinvoice_group BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
                    AND (@P_Deduction_Code_Range_From IS NULL
                          OR @P_Deduction_Code_Range_From <= #stt_Garnishments.garnishment_type)
                    AND (@P_Deduction_Code_Range_To IS NULL
                          OR @P_Deduction_Code_Range_To >= #stt_Garnishments.garnishment_type)
                    AND (@P_Ssn_From IS NULL
                          OR @P_Ssn_From = #stt_Garnishments.eor_employee_ssn)
                    AND (@P_Ssn_To IS NULL
                          OR @P_Ssn_To = #stt_Garnishments.eor_employee_ssn)
                    AND (@P_Invoice_Date_From IS NULL
                          OR Pr_Invoice_Group.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                    AND (@P_Check_Date_From IS NULL
                          OR #stt_Garnishments.pay_sheet_pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                    AND (@P_Eor_Id IS NULL
                          OR @P_Eor_Id = #stt_Garnishments.ideor)
                    AND Pr_Invoice_Group.is_sent_to_accounting = 1
                    AND #stt_Garnishments.is_checks_printed = 1
                    AND EXISTS(SELECT     1
                               FROM       Capspay.Pr_Invoice_Group
                               INNER JOIN Capspay.Pr_Invoice ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                                                AND Pr_Invoice.is_deleted = 0
                                                                AND Pr_Invoice_Group.is_deleted = 0
                               INNER JOIN Capspay.Pa_Batch ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                                                              AND Pa_Batch.is_deleted = 0
                               WHERE      Pr_Invoice_Group.invoice_group_id = #stt_Garnishments.idinvoice_group
                                          AND (@P_Invoice_From IS NULL
                                                OR Pr_Invoice.invoice_num BETWEEN @P_Invoice_From AND @P_Invoice_To)
                                          AND (@P_Batch_From IS NULL
                                                OR Pa_Batch.batch_id BETWEEN @P_Batch_From AND @P_Batch_To))
      GROUP     BY
        #stt_Garnishments.idpay_sheet,
        CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50)),
        #stt_Garnishments.eor_employee_ssn,
		#stt_Garnishments.eor_employee_ssn_masked,
        #stt_Garnishments.eor_employee_last_name,
        #stt_Garnishments.eor_employee_first_name,
        #stt_Garnishments.garnishment_type,
        #stt_Garnishments.deduction_description,
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             'GARNISHMENT'
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             'TRUST'
           ELSE
             'GARNISHMENT'
         END),
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             'GARNISHMENT'
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             'MINOR TRUST FUND'
           ELSE
             'GARNISHMENT'
         END),
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             garnish_vendor.am_vendor_no
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             vendor.am_vendor_no
           ELSE
             NULL
         END),
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             garnish_vendor.vendor_name
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             vendor.vendor_name
           ELSE
             NULL
         END),
        vendor2.am_vendor_no,
        vendor2.vendor_name,
        Eo_Eor_Employee_Garnishment.case_identifier,
        Eo_Eor_Employee_Garnishment.order_identifier,
        Eo_Eor_Employee_Garnishment.identifier,
        Aa_Eor.corp_name,
        (CASE
           WHEN @P_Sort_By = '2' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sort_By = '1' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sort_By = '4' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sort_By = '3' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sort_By = '5' THEN
             #stt_Garnishments.eor_employee_last_name
           ELSE
             #stt_Garnishments.garnishment_type
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             #stt_Garnishments.deduction_description
           WHEN @P_Sort_By = '1' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sort_By = '4' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sort_By = '3' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sort_By = '5' THEN
             #stt_Garnishments.eor_employee_last_name
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '1' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sort_By = '4' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '3' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sort_By = '5' THEN
             #stt_Garnishments.eor_employee_last_name
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sort_By = '1' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '4' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sort_By = '3' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sort_By = '5' THEN
             #stt_Garnishments.eor_employee_last_name
         END),
        (CASE
           WHEN @P_Sort_By = '2' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sort_By = '1' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sort_By = '4' THEN
             NULL
           WHEN @P_Sort_By = '3' THEN
             NULL
           WHEN @P_Sort_By = '5' THEN
             #stt_Garnishments.eor_employee_last_name
         END)

      INSERT INTO #tfinal
                  (xsortby,
                   cbankno,
                   cchkno,
                   dcheck,
                   cempno,
				   cempnomasked,
                   clname,
                   cfname,
                   cdedcode,
                   ndedamt,
                   cdescript,
                   cdedclass,
                   cdedshortdesc,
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
			 employee_number_masked,
             last_name,
             first_name,
             deduction_code,
             SUM(deduction_amount) AS deduction_amount,
             deduction_description,
             deduction_class,
             deduction_short_description,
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
             @V_User_Name,
             eor_corp_name,
             @V_Param_String AS parameters
      FROM   #tworking
      WHERE  ((isnull(CONVERT(VARCHAR, @P_Radio_Button), '') = '')
               OR (isnull(CONVERT(VARCHAR, @P_Radio_Button), '') = 'All')
               OR (isnull(CONVERT(VARCHAR, @P_Radio_Button), '') = 'Deductions'
                   AND #tworking.record_type = 'DEDUCTION')
               OR (isnull(CONVERT(VARCHAR, @P_Radio_Button), '') = 'Garnishments'
                   AND #tworking.record_type = 'GARNISHMENT')
               OR (isnull(CONVERT(VARCHAR, @P_Radio_Button), '') = 'Trusts'
                   AND #tworking.record_type = 'TRUST'))
      GROUP  BY
        xsortby,
        bank_number,
        check_number,
        check_date,
        employee_number,
		employee_number_masked,
        last_name,
        first_name,
        deduction_code,
        deduction_description,
        deduction_class,
        deduction_short_description,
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
        -- @V_User_Name,
        eor_corp_name

      -- ,@V_Param_String
      SELECT xsortby,
             cbankno,
             cchkno,
             dcheck,
             cempno,
			 cempnomasked,
             clname,
             cfname,
             cdedcode,
             ndedamt,
             cdescript,
             cdedclass,
             cdedshortdesc,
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
      FROM   #tfinal
      ORDER  BY
        sort1,
        sort2,
        sort3,
        sort4

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tPayment') IS NOT NULL
        DROP TABLE #tpayment

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments
  END

Go 
