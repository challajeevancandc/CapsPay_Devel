SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_fringe_labor] @P_Office                VARCHAR(Max),
                                                       @P_Client_Id             VARCHAR(Max),
                                                       @P_Project_Id            VARCHAR(Max),
                                                       @P_Invoice_Group_Id_From BIGINT,
                                                       @P_Invoice_Group_Id_To   BIGINT,
                                                       @P_Invoice_Id_From       BIGINT,
                                                       @P_Invoice_Id_To         BIGINT,
                                                       @P_Batch_Id_From         BIGINT,
                                                       @P_Batch_Id_To           BIGINT,
                                                       @P_Work_State            VARCHAR(50),
                                                       @P_Res_State             VARCHAR(50),
                                                       @P_Invoice_Date_From     DATE,
                                                       @P_Invoice_Date_To       DATE,
                                                       @P_Work_Date_From        DATE,
                                                       @P_Work_Date_To          DATE,
                                                       @P_Aggregate_By          VARCHAR(50),
                                                       @P_Print_Params          BIT,
                                                       @P_Eor_Id                TINYINT,
                                                       @P_User_Id               INT,
                                                       @P_Report_Type           TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(8000)
      DECLARE @V_Logo_Path VARCHAR(8000)
      DECLARE @V_Eor_Name VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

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

      SET @V_Param_Str = ''

      IF @P_Office IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Office: ', @P_Office, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Id)
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project: ', @P_Project_Id)
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Number: ', @P_Invoice_Id_From)

            IF @P_Invoice_Id_To IS NOT NULL
               AND @P_Invoice_Id_To != @P_Invoice_Id_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_Id_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Work_State IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Work State: ', @P_Work_State, ';    ')

      IF @P_Res_State IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Resident State: ', @P_Res_State, ';    ')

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

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      SET @V_User_Name = ((SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                           FROM   Capspay.Sys_Security_User
                           WHERE  is_deleted = 0
                                  AND security_user_id = @P_User_Id))
      SET @V_Logo_Path = (SELECT logo_path
                          FROM   Capspay.Aa_Eor
                          WHERE  is_deleted = 0
                                 AND eor_id = @P_Eor_Id)
      SET @V_Eor_Name = (SELECT isnull(corp_name, '')
                         FROM   Capspay.Aa_Eor
                         WHERE  is_deleted = 0
                                AND eor_id = @P_Eor_Id)

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      CREATE TABLE #tresult
        (
           caggregate            VARCHAR(100),
           batch_number          VARCHAR(255),
           invoice_number        VARCHAR(255),
           client_name           VARCHAR(100),
           tk1_name              VARCHAR(20),
           tk2_name              VARCHAR(20),
           tk3_name              VARCHAR(20),
           tk4_name              VARCHAR(20),
           tk5_name              VARCHAR(20),
           tk6_name              VARCHAR(20),
           tk7_name              VARCHAR(20),
           tk8_name              VARCHAR(20),
           tk9_name              VARCHAR(20),
           tk10_name             VARCHAR(20),
           project_name          VARCHAR(45),
           job_number            VARCHAR(255),
           invoice_date          DATE,
           --	work_date DATE,
           min_invoice_work_date DATE,
           max_invoice_work_date DATE,
           work_date_first       DATE,
           work_date_last        DATE,
           cost_code             VARCHAR(100),
           tk1_val               VARCHAR(20),
           tk2_val               VARCHAR(20),
           tk3_val               VARCHAR(20),
           tk4_val               VARCHAR(20),
           tk5_val               VARCHAR(20),
           tk6_val               VARCHAR(20),
           tk7_val               VARCHAR(20),
           tk8_val               VARCHAR(20),
           tk9_val               VARCHAR(20),
           tk10_val              VARCHAR(20),
           occupation            VARCHAR(250),
           union_name            VARCHAR(50),
           is_corp               SMALLINT,
           eor_employee_id        BIGINT,
           employee_name         VARCHAR(100),
           social_security       VARCHAR(15),
           regular_unit          DECIMAL(18, 2) DEFAULT 0,
           regular_amount        DECIMAL(18, 2) DEFAULT 0,
           overtime_unit         DECIMAL(18, 2) DEFAULT 0,
           overtime_amount       DECIMAL(18, 2) DEFAULT 0,
           other_unit            DECIMAL(18, 2) DEFAULT 0,
           other_amount          DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit     DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount   DECIMAL(18, 2) DEFAULT 0,
           fica                  DECIMAL(18, 2) DEFAULT 0,
           medicare              DECIMAL(18, 2) DEFAULT 0,
           fui                   DECIMAL(18, 2) DEFAULT 0,
           sui                   DECIMAL(18, 2) DEFAULT 0,
           wc                    DECIMAL(18, 2) DEFAULT 0,
           other                 DECIMAL(18, 2) DEFAULT 0,
           phw                   DECIMAL(18, 2) DEFAULT 0,
           vacation              DECIMAL(18, 2) DEFAULT 0,
           vacation_paid         DECIMAL(18, 2) DEFAULT 0,
           holiday               DECIMAL(18, 2) DEFAULT 0,
           holiday_paid          DECIMAL(18, 2) DEFAULT 0,
           is_holiday_accrued    SMALLINT DEFAULT 0,
           other2                DECIMAL(18, 2) DEFAULT 0,
           handling_fee          DECIMAL(18, 2) DEFAULT 0,
           totalwageshours       DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars     DECIMAL(18, 2) DEFAULT 0,
           totalwageshours2      DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars2    DECIMAL(18, 2) DEFAULT 0,
           fringetotal           DECIMAL(18, 2) DEFAULT 0,
           fringetotal2          DECIMAL(18, 2) DEFAULT 0,
           linetotal             DECIMAL(18, 2) DEFAULT 0,
           eff_rate_numerator    FLOAT DEFAULT 0,
           eff_rate_denominator  FLOAT DEFAULT 0,
           lbilldedu             SMALLINT,
           ccattype              VARCHAR(10),
           ccatdesc              VARCHAR(40),
           cpono                 VARCHAR(20),
           ccustprdno            VARCHAR(20),
           cprddesc              VARCHAR(40),
           ccostdesc             VARCHAR(250),
           cempyco               VARCHAR(40),
           cfedid                VARCHAR(11),
           logo_path             VARCHAR(200),
           eor_name              VARCHAR(45),
           user_name             VARCHAR(50),
           process_center_name   VARCHAR(50),
           pc_addr_line_1        VARCHAR(50),
           pc_addr_line_2        VARCHAR(50),
           pc_addr_city          VARCHAR(50),
           pc_addr_state         VARCHAR(50),
           pc_addr_zip           VARCHAR(50),
           pc_country            VARCHAR(50),
           pc_phone              VARCHAR(50),
		   is_tax_relief         BIT NULL,
           parameters            VARCHAR(500)
        )

      --	execute Cost Code SP (as resultset) 
      EXECUTE Capspay.rp_cost_code1
        @P_Office,
        @P_Client_Id,
        @P_Project_Id,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
        NULL,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Work_State,
        @P_Res_State,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Aggregate_By,
        @P_Print_Params,
        @P_Eor_Id,
        @P_User_Id,
        @P_Report_Type

      -- pCPJob_from ,
      -- pCPJob_to ,
      UPDATE #tresult
      SET    fringetotal = (isnull(fica, 0) + isnull(medicare, 0)
                            + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                            + isnull(other, 0) + isnull(phw, 0)
                            + isnull(vacation_paid, 0)
                            + isnull(vacation, 0) + isnull(holiday_paid, 0)
                            + isnull(holiday, 0) + isnull(other2, 0)),
             linetotal = (isnull(fica, 0) + isnull(medicare, 0)
                          + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                          + isnull(other, 0) + isnull(phw, 0)
                          + isnull(vacation_paid, 0)
                          + isnull(vacation, 0) + isnull(holiday_paid, 0)
                          + isnull(holiday, 0) + isnull(other2, 0)
                          + isnull(handling_fee, 0))

      DELETE FROM #tresult
      WHERE  linetotal = 0

      SELECT CASE
               WHEN @P_Aggregate_By = 'Employee' THEN
                 client_name
               ELSE
                 caggregate
             END AS caggregate,
             CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                 batch_number
               ELSE
                 NULL
             END AS batch_number,
             CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                 invoice_number
               ELSE
                 NULL
             END invoice_number,
             client_name,
             tk1_name,
             tk2_name,
             tk3_name,
             tk4_name,
             tk5_name,
             tk6_name,
             tk7_name,
             tk8_name,
             tk9_name,
             tk10_name,
             project_name,
             MAX(job_number) AS job_number,
             CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                 invoice_date
               ELSE
                 NULL
             END AS invoice_date,
             min_invoice_work_date,
             max_invoice_work_date,
             work_date_first,
             work_date_last,
             cost_code,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val,
             cost_code AS tk1_val_fringe,
             occupation,
             union_name,
             MAX(is_corp) is_corp,
             employee_name,
             social_security,
             SUM(isnull(regular_unit, 0)) AS regular_unit,
             SUM(isnull(regular_amount, 0)) AS regular_amount,
             SUM(isnull(overtime_unit, 0)) AS overtime_unit,
             SUM(isnull(overtime_amount, 0)) AS overtime_amount,
             SUM(isnull(other_unit, 0)) AS other_unit,
             SUM(isnull(other_amount, 0)) AS other_amount,
             SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
             SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
             SUM(isnull(fica, 0)) AS fica,
             SUM(isnull(medicare, 0)) AS medicare,
             SUM(isnull(fui, 0)) AS fui,
             SUM(isnull(sui, 0)) AS sui,
             SUM(isnull(wc, 0)) AS wc,
             SUM(isnull(other, 0)) AS other,
             SUM(isnull(phw, 0)) AS phw,
             SUM(isnull(vacation, 0)) AS vacation,
             SUM(isnull(vacation_paid, 0)) AS vacation_paid,
             SUM(isnull(holiday, 0)) AS holiday,
             SUM(isnull(holiday_paid, 0)) AS holiday_paid,
             MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
             SUM(isnull(other2, 0)) AS other2,
             SUM(isnull(handling_fee, 0)) AS handling_fee,
             SUM(isnull(totalwageshours, 0)) AS TotalWagesHours,
             SUM(isnull(totalwagesdollars, 0)) AS TotalWagesDollars,
             SUM(isnull(totalwageshours2, 0)) AS TotalWagesHours2,
             SUM(isnull(totalwagesdollars2, 0)) AS TotalWagesDollars2,
             SUM(isnull(fringetotal, 0)) AS FringeTotal,
             SUM(isnull(fringetotal2, 0)) AS FringeTotal2,
             SUM(isnull(linetotal, 0)) AS LineTotal,
             SUM(isnull(eff_rate_numerator, 0)) AS eff_rate_numerator,
             SUM(isnull(eff_rate_denominator, 0)) AS eff_rate_denominator,
             MAX(lbilldedu) AS lbilldedu,
             ccattype,
             ccatdesc,
             cpono,
             ccustprdno,
             cprddesc,
             ccostdesc,
             cempyco,
             cfedid,
             MAX(logo_path) AS logo_path,
             MAX(eor_name) AS eor_name,
             MAX(user_name) AS user_name,
             MAX(process_center_name) AS process_center_name,
             MAX(pc_addr_line_1) AS pc_addr_line_1,
             MAX(pc_addr_line_2) AS pc_addr_line_2,
             MAX(pc_addr_city) AS pc_addr_city,
             MAX(pc_addr_state) AS pc_addr_state,
             MAX(pc_addr_zip) AS pc_addr_zip,
             MAX(pc_country) AS pc_country,
             MAX(pc_phone) AS pc_phone,
			 is_tax_relief,
             MAX(parameters) AS parameters
      FROM   #tresult
      GROUP  BY
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            client_name
          ELSE
            caggregate
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            batch_number
          ELSE
            NULL
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            invoice_number
          ELSE
            NULL
        END,
        client_name,
        tk1_name,
        tk2_name,
        tk3_name,
        tk4_name,
        tk5_name,
        tk6_name,
        tk7_name,
        tk8_name,
        tk9_name,
        tk10_name,
        project_name,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            invoice_date
          ELSE
            NULL
        END,
        min_invoice_work_date,
        max_invoice_work_date,
        work_date_first,
        work_date_last,
        cost_code,
        tk1_val,
        tk2_val,
        tk3_val,
        tk4_val,
        tk5_val,
        tk6_val,
        tk7_val,
        tk8_val,
        tk9_val,
        tk10_val,
        occupation,
        union_name,
        eor_employee_id,
        employee_name,
        social_security,
        ccattype,
        ccatdesc,
        cpono,
        ccustprdno,
        cprddesc,
        ccostdesc,
        cempyco,
        cfedid,
		is_tax_relief
      ORDER  BY
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            client_name
          ELSE
            caggregate
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            MAX(invoice_number)
          WHEN @P_Aggregate_By = 'Job' THEN
            project_name
          --		WHEN pAggregateBy = 'Employee' THEN social_security
          ELSE
            NULL
        END,
        ccattype,
        cost_code,
        employee_name;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult
  END 
