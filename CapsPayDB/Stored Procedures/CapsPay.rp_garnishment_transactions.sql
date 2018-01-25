SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_garnishment_transactions] @P_Office_Id                 TINYINT,
                                                         @P_Client_Id                 VARCHAR(MAX),
                                                         @P_Project_Id                VARCHAR(MAX),
                                                         @P_Invoice_Group_Id_From     BIGINT,
                                                         @P_Invoice_Group_Id_To       BIGINT,
                                                         @P_Invoice_Id_From           BIGINT,
                                                         @P_Invoice_Id_To             BIGINT,
                                                         @P_Batch_Id_From             BIGINT,
                                                         @P_Batch_Id_To               BIGINT,
                                                         @P_Deduction_Code_Range_From VARCHAR(MAX),
                                                         @P_Ssn_From                  VARCHAR(10),
                                                         @P_Ssn_To                    VARCHAR(10),
                                                         @P_Invoice_Date_From         DATE,
                                                         @P_Invoice_Date_To           DATE,
                                                         @P_Check_Date_From           DATE,
                                                         @P_Check_Date_To             DATE,
                                                         @P_Order_By                  VARCHAR(100),
                                                         @P_Print_Params              TINYINT,
                                                         @P_Eor_Id                    TINYINT,
                                                         @P_User_Id                   INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Username VARCHAR(255);
      DECLARE @Sql NVARCHAR(MAX);
      DECLARE @V_Officename VARCHAR(100);
      DECLARE @V_Print_Params VARCHAR(MAX)

      IF OBJECT_ID('tempdb..#tmp_working') IS NOT NULL
        DROP TABLE #tmp_working;

      IF OBJECT_ID('tempdb..#tmp_final') IS NOT NULL
        DROP TABLE #tmp_final;

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments;

      SET @V_Username = (SELECT CONCAT(ISNULL(Usr.first_name, ''), ' ', ISNULL(Usr.last_name, ''))
                         FROM   Capspay.Sys_Security_User usr
                         WHERE  Usr.security_user_id = @P_User_Id);
      SET @V_Officename = (SELECT office_abrev
                           FROM   Capspay.Ax_Office
                           WHERE  office_id = @P_Office_Id
                                  AND is_deleted = 0);
      SET @P_Deduction_Code_Range_From = ''''
                                         + REPLACE(@P_Deduction_Code_Range_From, ',', ''',''')
                                         + ''''

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_deduction_code
        (
           deduction_code VARCHAR(20)
        );

      SET @Sql = 'INSERT INTO #tmp_deduction_code Select '
                 + REPLACE(@P_Deduction_Code_Range_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF @P_Office_Id IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Office: ', @V_Officename, ';    ');

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                             CONCAT(';', icl.am_customer_num)
                                                                                      FROM   Capspay.Cl_Client icl
                                                                                      JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                      ORDER  BY
                                                                                       CONCAT(';', icl.am_customer_num)
                                                                                      FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Project : ', (SELECT DISTINCT
                                                                                STUFF((SELECT DISTINCT
                                                                                              CONCAT(';', icl.proj_name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                       ORDER  BY
                                                                                        CONCAT(';', icl.proj_name)
                                                                                       FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice Group: ', @P_Invoice_Group_Id_From);

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', @P_Invoice_Group_Id_To, ';    ');
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
        END;

      IF @P_Invoice_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice Number: ', @P_Invoice_Id_From);

            IF @P_Invoice_Id_To IS NOT NULL
               AND @P_Invoice_Id_To != @P_Invoice_Id_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', @P_Invoice_Id_To, ';    ');
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
        END;

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Batch: ', @P_Batch_Id_From);

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', @P_Batch_Id_To, ';    ');
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
        END;

      IF @P_Deduction_Code_Range_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Deduction Code: ', @P_Deduction_Code_Range_From, ';    ');
        END;

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'SSN: ', @P_Ssn_From);

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', @P_Ssn_To, ';    ');
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice Date: ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
        END;

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Check Date: ', FORMAT(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'));

            IF @P_Check_Date_To IS NOT NULL
               AND CAST(@P_Check_Date_To AS VARCHAR(50)) != CAST(@P_Check_Date_From AS VARCHAR(50))
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
        END;

      IF @P_Order_By IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Sort By: ', @P_Order_By, ';    ');

      CREATE TABLE #tmp_working
        (
           record_type                 VARCHAR(50),
           last_name                   VARCHAR(50),
           first_name                  VARCHAR(50),
           ssn                         VARCHAR(15),
           eor_employee_garnishment_id BIGINT,
           deduction_code              VARCHAR(50),
           case_identifier             VARCHAR(200),
           vendor_number               VARCHAR(50),
           deduction_amount            DECIMAL(18, 2),
           check_date                  DATE,
           check_number                VARCHAR(50),
           eor_corp_name               VARCHAR(50),
           ps_deduction_id             BIGINT
        );

      CREATE TABLE #tmp_final
        (
           last_name        VARCHAR(50),
           first_name       VARCHAR(50),
           ssn              VARCHAR(15),
           deduction_code   VARCHAR(50),
           case_identifier  VARCHAR(200),
           vendor_number    VARCHAR(50),
           deduction_amount DECIMAL(18, 2),
           check_date       DATE,
           check_number     VARCHAR(50),
           user_name        VARCHAR(50),
           eor_corp_name    VARCHAR(50),
           parameters       VARCHAR(500)
        );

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
           proj_name                       VARCHAR(45),
           job_number                      VARCHAR(20),
           is_checks_printed               SMALLINT,
           is_sent_to_accounting           SMALLINT
        );

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT last_name,
                   first_name,
                   ssn,
                   deduction_code,
                   case_identifier,
                   vendor_number,
                   deduction_amount,
                   check_date,
                   check_number,
                   user_name,
                   eor_corp_name,
                   parameters
            FROM   #tmp_final;

            RETURN;
        END;

      EXECUTE Capspay.rp_stt_garnishments
        @P_Eor_Id,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Office_Id,
        NULL,
        NULL;

      INSERT INTO #tmp_working
                  (record_type,
                   last_name,
                   first_name,
                   ssn,
                   eor_employee_garnishment_id,
                   deduction_code,
                   case_identifier,
                   vendor_number,
                   deduction_amount,
                   check_date,
                   check_number,
                   eor_corp_name,
                   ps_deduction_id)
      SELECT     DISTINCT
                 (CASE
                    WHEN garn.ideor_employee_garnishment IS NOT NULL THEN
                      'GARNISHMENT'
                    WHEN garn.ideor_employee_minor_trust_fund IS NOT NULL THEN
                      'TRUST'
                    ELSE
                      'GARNISHMENT'
                  END) AS record_type,
                 garn.eor_employee_last_name AS last_name,
                 garn.eor_employee_first_name AS first_name,
                 (CASE
                    WHEN LEN(garn.eor_employee_ssn) = 9 THEN
                      CONCAT(LEFT(garn.eor_employee_ssn, 3), '-', SUBSTRING(garn.eor_employee_ssn, 4, 2), '-', RIGHT(garn.eor_employee_ssn, 4))
                    ELSE
                      garn.eor_employee_ssn
                  END) AS ssn,
                 garn.ideor_employee_garnishment AS Eor_Employee_Garnishment_Id,
                 garn.garnishment_type AS deduction_code,
                 garn.garnishment_identifier AS case_identifier,
                 (CASE
                    WHEN garn.ideor_employee_garnishment IS NOT NULL THEN
                      garnish_vendor.am_vendor_no
                    WHEN garn.ideor_employee_minor_trust_fund IS NOT NULL THEN
                      CONCAT(ISNULL(CONVERT(VARCHAR, vendor.am_vendor_no), ''), (CASE
                                                                                   WHEN ISNULL(CONVERT(VARCHAR, vendor2.am_vendor_no), '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     CONCAT(' / ', vendor2.am_vendor_no)
                                                                                 END))
                    ELSE
                      NULL
                  END) AS vendor_number,
                 garn.deduction_amount AS deduction_amount,
                 CAST(garn.pay_sheet_pay_date AS VARCHAR(50)) AS check_date,
                 COALESCE(pps.check_number, pvoid.check_number) AS check_number,
                 eor.corp_name AS eor_corp_name,
                 garn.idps_deduction
      FROM       #stt_garnishments garn
      LEFT JOIN  Capspay.Eo_Eor_Employee_Garnishment emp_garn ON emp_garn.eor_employee_garnishment_id = garn.ideor_employee_garnishment
      LEFT JOIN  Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_mtf ON emp_mtf.eor_employee_minor_trust_fund_id = garn.ideor_employee_minor_trust_fund
      LEFT JOIN  Capspay.Pr_Vendor vendor ON emp_mtf.pr_vendor_id = vendor.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor vendor2 ON emp_mtf.pr_vendor2_id = vendor2.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor garnish_vendor ON garnish_vendor.pr_vendor_id = emp_garn.pr_vendor_id
      LEFT JOIN  Capspay.Ps_Pay_Sheet pps ON pps.pay_sheet_id = garn.idpay_sheet
                                             AND pps.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pm ON pm.pay_sheet_id = pps.pay_sheet_id
                                          AND pm.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Payment pvoid ON pvoid.ps_payment_id = pm.ps_payment_void_from_id
                                             AND pvoid.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = garn.idinvoice_group
                                                  AND invg.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Eor eor ON eor.eor_id = garn.ideor
                                       AND eor.is_deleted = 0
      WHERE      (@P_Office_Id IS NULL
                   OR @P_Office_Id = garn.idoffice)
                 AND (@P_Project_Id IS NULL
                       OR (garn.idproject IN (SELECT *
                                              FROM   #tmp_project_id)))
                 AND (@P_Client_Id IS NULL
                       OR (garn.idclient IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (@P_Invoice_Group_Id_From <= garn.idinvoice_group
                           AND @P_Invoice_Group_Id_To >= garn.idinvoice_group))
                 AND (@P_Deduction_Code_Range_From IS NULL
                       OR (garn.garnishment_type IN (SELECT deduction_code
                                                     FROM   #tmp_deduction_code)))
                 AND (@P_Ssn_From IS NULL
                       OR (@P_Ssn_From <= garn.eor_employee_ssn
                           AND @P_Ssn_To >= garn.eor_employee_ssn))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (@P_Invoice_Date_From <= invg.pay_date
                           AND @P_Invoice_Date_To >= invg.pay_date))
                 AND (@P_Check_Date_From IS NULL
                       OR (@P_Check_Date_From <= garn.pay_sheet_pay_date
                           AND @P_Check_Date_To >= garn.pay_sheet_pay_date))
                 AND (@P_Eor_Id IS NULL
                       OR @P_Eor_Id = garn.ideor)
                 AND EXISTS (SELECT     1
                             FROM       Capspay.Pr_Invoice_Group invgrp
                             INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invgrp.invoice_group_id
                                                                  AND inv.is_deleted = 0
                                                                  AND invgrp.is_deleted = 0
                             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                               AND pb.is_deleted = 0
                             WHERE      invgrp.invoice_group_id = garn.idinvoice_group
                                        AND (@P_Invoice_Id_From IS NULL
                                              OR (@P_Invoice_Id_From <= inv.invoice_num
                                                  AND @P_Invoice_Id_To >= inv.invoice_num))
                                        AND (@P_Batch_Id_From IS NULL
                                              OR (@P_Batch_Id_From <= pb.batch_id
                                                  AND @P_Batch_Id_To >= pb.batch_id)))
                 AND RTRIM(LTRIM(garn.ideor_employee_garnishment)) IS NOT NULL
                 AND invg.is_sent_to_accounting = 1;

      INSERT INTO #tmp_final
                  (last_name,
                   first_name,
                   ssn,
                   deduction_code,
                   case_identifier,
                   vendor_number,
                   deduction_amount,
                   check_date,
                   check_number,
                   user_name,
                   eor_corp_name,
                   parameters)
      SELECT last_name,
             first_name,
             ssn,
             deduction_code,
             case_identifier,
             vendor_number,
             SUM(deduction_amount) AS deduction_amount,
             CAST(check_date AS VARCHAR(50)) AS check_date,
             check_number,
             @V_Username,
             eor_corp_name,
             @V_Print_Params
      FROM   #tmp_working
      GROUP  BY
        last_name,
        first_name,
        ssn,
        eor_employee_garnishment_id,
        deduction_code,
        case_identifier,
        vendor_number,
        check_date,
        check_number,
        eor_corp_name;

      SELECT last_name,
             first_name,
             ssn,
             deduction_code,
             case_identifier,
             vendor_number,
             deduction_amount,
             CAST(check_date AS VARCHAR(50)) AS check_date,
             check_number,
             user_name,
             eor_corp_name,
             parameters
      FROM   #tmp_final
      ORDER  BY
        (CASE
           WHEN @P_Order_By = 'Deduction Code' THEN
             deduction_code
           WHEN @P_Order_By = 'Last Name + First Name' THEN
             last_name
           WHEN @P_Order_By = 'SS#' THEN
             ssn
           ELSE
             deduction_code
         END),
        (CASE
           WHEN @P_Order_By = 'Deduction Code' THEN
             ssn
           WHEN @P_Order_By = 'Last Name + First Name' THEN
             first_name
           WHEN @P_Order_By = 'SS#' THEN
             deduction_code
           ELSE
             CAST(check_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_Order_By = 'Deduction Code' THEN
             CAST(check_date AS VARCHAR(50))
           WHEN @P_Order_By = 'Last Name + First Name' THEN
             deduction_code
           WHEN @P_Order_By = 'SS#' THEN
             CAST(check_date AS VARCHAR(50))
           ELSE
             ssn
         END);

      IF OBJECT_ID('tempdb..#tmp_working') IS NOT NULL
        DROP TABLE #tmp_working;

      IF OBJECT_ID('tempdb..#tmp_final') IS NOT NULL
        DROP TABLE #tmp_final;

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;
  END;

GO
