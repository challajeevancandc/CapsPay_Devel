SET Ansi_nulls ON

Go

SET Quoted_identifier OFF

Go

CREATE PROCEDURE [Capspay].[rp_401kloan_payment_aeg] @P_Office_From       VARCHAR(50),-- office 
                                                    @P_Office_To         VARCHAR(50),-- office 
                                                    @P_Client_Id         VARCHAR(Max),-- Customer or Client Number

                                                    --@P_Client_To        VARCHAR(50),-- Customer or Client Number
                                                    @P_Invoice_From      VARCHAR(50),-- Invoice number
                                                    @P_Invoice_To        VARCHAR(50),-- Invoice number
                                                    @P_Job_From          VARCHAR(50),-- Job number
                                                    @P_Job_To            VARCHAR(50),-- Job number
                                                    @P_Batch_From        VARCHAR(50),-- Transaction or Batch number
                                                    @P_Batch_To          VARCHAR(50),-- Transaction or Batch number
                                                    @P_Invoice_Date_From VARCHAR(50),-- invoice date
                                                    @P_Invoice_Date_To   VARCHAR(50),-- invoice date
                                                    @P_Due_Date_From     VARCHAR(50),-- Due Date
                                                    @P_Due_Date_To       VARCHAR(50),-- Due Date
                                                    @P_Check_Date_From   VARCHAR(50),-- Deposit Check date
                                                    @P_Check_Date_To     VARCHAR(50),-- Deposit Check date    

                                                    -- Regular parameters
                                                    @P_Sort_By           VARCHAR(50),-- Sort by
                                                    @P_Eor               BIGINT,-- peor
                                                    @P_User_Id           BIGINT,-- User running report
                                                    @P_Print_Params      SMALLINT -- Report parameters
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- This procedure was converted on Wed Feb 18 14:34:34 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns 401K Loan Payments Report (AEG)
      --
      -- Params:      see above.
      --
      -- Test: 
      -- call rp_401kloan_payment_aeg( null, null, 'ANONYMOUS CONTENT - ANON01', 'ANONYMOUS CONTENT - ANON01', null, null, '90062', '90062', null, null, null, null, null, null, null, null,'Invoice --', 1 ,8, 1);
      -- call rp_401kloan_payment_aeg();
      --
      -- History:     06/04/2012 - Elian Hasrouni
      --              Created SP
      --
      --              07/05/2012 - Elian Hasrouni
      --              Change SSN to SSN_last_4
      --
      --              07/25/2012 - Elian Hasrouni
      --              Add columns home_venue for cHomevenue and prod_job_num for cpono
      --
      -- --------------------------------------------------------------------------------
      -- SET @P_Eor = 1;
      -- Development
      DECLARE @V_Param_Str VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Sql NVARCHAR(Max);

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office_From = NULL
            SET @P_Office_To = NULL
            SET @P_Client_Id = '5991'
            --SET @P_Client_To = 'ANONYMOUS CONTENT - ANON01'
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Job_From = '90062'
            SET @P_Job_To = '90062'
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Due_Date_From = NULL
            SET @P_Due_Date_To = NULL
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Sort_By = 'Invoice #'
            SET @P_Eor = '1'
            SET @P_User_Id = '8'
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_Str = ''

      IF @P_Eor IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Corp: ', (SELECT corp_name
                                                           FROM   Capspay.Aa_Eor
                                                           WHERE  eor_id = @P_Eor), ';    ')

      IF @P_Office_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Office: ', @P_Office_From)

            IF @P_Office_To IS NOT NULL
               AND @P_Office_To != @P_Office_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Office_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Id)
            --IF @P_Client_To IS NOT NULL
            --   AND @P_Client_To != @P_Client_From
            --  SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Client_To, ';    ')
            --ELSE
            SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice #: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Job_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Job #: ', @P_Job_From)

            IF @P_Job_To IS NOT NULL
               AND @P_Job_To != @P_Job_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Job_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch #: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            --SET @V_Param_Str = CONCAT(@V_Param_Str, 'Invoice Date: ',CONVERT(VARCHAR, CONVERT(DATE,@P_Invoice_Date_From),100))  
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/d/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/d/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Due_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Due Date: ', format(CONVERT(DATE, @P_Due_Date_From), 'MM/d/yyyy'))

            IF @P_Due_Date_To IS NOT NULL
               AND @P_Due_Date_To != @P_Due_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Due_Date_To), 'MM/d/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/d/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/d/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @V_Param_Str = concat(@V_Param_Str, ';    ')

      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tAmountsProj') IS NOT NULL
        DROP TABLE #tamountsproj

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      -- Create table tWorking
      CREATE TABLE #tworking
        (
           cjobno         VARCHAR(50),
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(50),
           cempname       VARCHAR(50),
           cssn           VARCHAR(15),
           cpono          VARCHAR(50),
           chomevenue     VARCHAR(50),
           cfedid         VARCHAR(20),
           cempno         VARCHAR(20),
           cempyco        VARCHAR(50),
           idpay_sheet    BIGINT,
           ideor_employee BIGINT,
           ideor          BIGINT,
           idproject      BIGINT,
           idclient       BIGINT,
           address_1      VARCHAR(50),
           address_2      VARCHAR(50),
           city           VARCHAR(25),
           state          VARCHAR(5),
           zip            VARCHAR(15),
           invoice_num    VARCHAR(15),
           -- additional columns for AM variables    
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      -- Create working table
      INSERT INTO #tworking
                  (cjobno,
                   ccompany,
                   cjobname,
                   cempname,
                   cssn,
                   chomevenue,
                   cpono,
                   cfedid,
                   cempno,
                   cempyco,
                   idpay_sheet,
                   ideor_employee,
                   ideor,
                   idproject,
                   idclient,
                   address_1,
                   address_2,
                   city,
                   state,
                   zip,
                   invoice_num,
                   -- additional columns for AM variables
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT          DISTINCT
                      clp.job_number AS cjobno,
                      clc.client_name AS company,
                      clp.proj_name AS cjobname,
                      concat(eorempmaster.last_name, ', ', eorempmaster.first_name, ', ', eorempmaster.middle_initial) AS cempname,
                      concat('xxx', '-', 'xx', '-', isnull(RIGHT(eorempmaster.ssn, 4), 'xxxx')) AS cssn,
                      clcpjn.prod_job_num AS cpono,
                      eorempmaster.home_venue AS cHomevenue,
                      NULL AS cfedid,
                      NULL AS cempno,
                      NULL AS cempyco,
                      pps.pay_sheet_id,
                      eorem.eor_employee_id,
                      prig.eor_id,
                      clp.project_id,
                      clc.client_id,
                      eorea.addr_line_1,
                      eorea.addr_line_2,
                      eorea.city,
                      eorea.state,
                      eorea.zip,
                      pri.invoice_num,
                      -- additional columns for AM variables
                      concat(isnull(ss_user.first_name, ''), ' ', isnull(ss_user.last_name, '')) AS AM_cReportUser,
                      eor.corp_name AS AM_cCompany,
                      '401K Loan Payment (AEG)' AS AM_cTitle,
                      CASE
                        WHEN @P_Print_Params = 1 THEN
                          @V_Param_Str
                        ELSE
                          ''
                      END AS paramStr
      FROM            Capspay.Pr_Invoice_Group prig
      INNER JOIN      Capspay.Pr_Invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                AND pri.is_deleted = 0
                                                AND prig.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pab ON pri.invoice_id = pab.invoice_id
                                              AND pab.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client clc ON prig.client_id = clc.client_id
                                               AND clc.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project clp ON prig.project_id = clp.project_id
                                                AND clp.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Client_Prod_Job_Num clcpjn ON clp.client_prod_job_num_id = clcpjn.client_prod_job_num_id
                                                               AND clcpjn.is_deleted = 0
      INNER JOIN      Capspay.Ps_Pay_Sheet pps ON prig.invoice_group_id = pps.invoice_group_id
                                                  AND pps.is_deleted = 0
      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON pps.project_employee_id = proj_emp.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      Capspay.Em_Employee em ON proj_emp.employee_id = em.employee_id
                                                AND em.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee eorem ON pps.eor_employee_id = eorem.eor_employee_id
                                                       AND eorem.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee_Master eorempmaster ON eorempmaster.eor_employee_master_id = eorem.eor_employee_master_id
                                                                     AND eorempmaster.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee_Address eorea ON eorem.eor_employee_id = eorea.eor_employee_id
                                                               AND pps.eor_employee_address_res_id = eorea.eor_employee_address_id
                                                               AND eorea.is_deleted = 0
      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON eorem.employee_type_id = emp_type.employee_type_id
                                                           AND emp_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eorloc ON eorem.eor_loan_out_corp_id = eorloc.eor_loan_out_corp_id
                                                             AND eorloc.is_deleted = 0
      LEFT JOIN       Capspay.Aa_Eor eor ON prig.eor_id = eor.eor_id
                                            AND eor.is_deleted = 0
      LEFT JOIN       Capspay.Ax_Office axo ON pab.office_id = axo.office_id
                                               AND axo.is_deleted = 0
      LEFT JOIN       Capspay.Sys_Security_User ss_user ON ss_user.security_user_id = @P_User_Id
                                                           AND ss_user.is_deleted = 0
      WHERE           prig.eor_id = @P_Eor
                      AND axo.process_center_name BETWEEN isnull(@P_Office_To, axo.process_center_name) AND isnull(@P_Office_To, axo.process_center_name)
                      AND (@P_Client_Id IS NULL
                            OR (Clc.client_id IN (SELECT *
                                                  FROM   #tmp_client_id)))
                      AND pri.invoice_num BETWEEN isnull(@P_Invoice_From, pri.invoice_num) AND isnull(@P_Invoice_To, pri.invoice_num)
                      AND clp.job_number BETWEEN isnull(@P_Job_From, clp.job_number) AND isnull(@P_Job_To, clp.job_number)
                      AND pab.batch_id BETWEEN isnull(@P_Batch_From, pab.batch_id) AND isnull(@P_Batch_To, pab.batch_id)
                      AND prig.pay_date BETWEEN isnull(@P_Invoice_Date_From, prig.pay_date) AND isnull(@P_Invoice_Date_To, prig.pay_date)
                      AND prig.due_date BETWEEN isnull(@P_Due_Date_From, prig.due_date) AND isnull(@P_Due_Date_To, prig.due_date)
                      AND pps.pay_date BETWEEN isnull(@P_Check_Date_From, pps.pay_date) AND isnull(@P_Check_Date_To, pps.pay_date)

      SELECT client_id,
             project_id,
             MAX(work_end_date) AS Work_End_Date,
             eor_employee_id
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT     proj.client_id,
                        proj.project_id,
                        isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                        tch.eor_employee_id
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tworking t ON t.ideor_employee = tch.eor_employee_id
             INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                       AND tcd.is_deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.timecard_day_id = tcd.timecard_day_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
             INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
             WHERE      tch.is_deleted = 0
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT     proj.client_id,
                        proj.project_id,
                        tcg.work_end_date AS Work_End_Date,
                        tch.eor_employee_id
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tworking t ON t.ideor_employee = tch.eor_employee_id
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
             INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
             WHERE      tch.is_deleted = 0
                        AND tcg.timecard_day_id IS NULL
             --Expenses
             UNION ALL
             SELECT     proj.client_id,
                        proj.project_id,
                        tce.expense_date AS Work_End_Date,
                        tch.eor_employee_id
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tworking t ON t.ideor_employee = tch.eor_employee_id
             INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                  AND tce.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
             INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
             WHERE      tch.is_deleted = 0
              --Other Pay
              UNION ALL
              SELECT     proj.client_id,
                         proj.project_id,
                         tco.other_pay_date AS Work_End_Date,
                         tch.eor_employee_id
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tworking t ON t.ideor_employee = tch.eor_employee_id
              INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                     AND tco.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              WHERE      tch.is_deleted = 0) AS a
      GROUP  BY
        client_id,
        project_id,
        eor_employee_id

      -- amounts per project.
      CREATE TABLE #tamountsproj
        (
           idpay_sheet    BIGINT,
           ideor_employee BIGINT,
           idproject      BIGINT,
           job_number     VARCHAR(50),
           deduction_type VARCHAR(50),
           cd005lab       VARCHAR(25),
           nd005          DECIMAL(16, 2),
           check_date     DATE
        )

      INSERT INTO #tamountsproj
                  (idpay_sheet,
                   ideor_employee,
                   idproject,
                   job_number,
                   deduction_type,
                   cd005lab,
                   nd005,
                   check_date)
      SELECT     DISTINCT
                 pps.pay_sheet_id,
                 eorem.eor_employee_id,
                 prig.project_id,
                 clp.job_number,
                 pdt.deduction_type,
                 '401K Loan' AS cd005lab,
                 SUM(CASE pdt.description
                       WHEN '401K LOAN REPAYMENT' THEN
                         isnull(amount, 0)
                       ELSE
                         0
                     END) AS nd005,
                 pps.pay_date AS check_date
      FROM       Capspay.Tc_Timecard_Deduction ttd
      INNER JOIN Capspay.Pr_Deduction_Type pdt ON ttd.deduction_type_id = pdt.deduction_type_id
                                                  AND ttd.is_deleted = 0
                                                  AND ttd.is_not_taken = 0
                                                  AND pdt.is_deleted = 0
                                                  AND deduction_type LIKE '401K%'
      INNER JOIN Capspay.Tc_Timecard_Header tth ON ttd.timecard_header_id = tth.timecard_header_id
                                                   AND tth.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet pps ON tth.pay_sheet_id = pps.pay_sheet_id
                                             AND pps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eorem ON pps.eor_employee_id = eorem.eor_employee_id
                                                  AND eorem.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group prig ON pps.invoice_group_id = prig.invoice_group_id
                                                  AND prig.is_deleted = 0
      INNER JOIN Capspay.Cl_Project clp ON prig.project_id = clp.project_id
                                           AND clp.is_deleted = 0
      INNER JOIN Capspay.Em_Employee em ON eorem.eor_employee_id = em.eor_employee_id
                                           AND em.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee empe ON clp.project_id = empe.project_id
                                                     AND empe.employee_id = em.employee_id
                                                     AND empe.is_deleted = 0
      INNER JOIN (SELECT DISTINCT
                         idpay_sheet
                  FROM   #tworking) work ON pps.pay_sheet_id = work.idpay_sheet
      GROUP      BY
        pps.pay_sheet_id,
        eorem.eor_employee_id,
        prig.project_id,
        clp.job_number,
        pdt.deduction_type,
        pps.pay_date

      -- Create final report table
      CREATE TABLE #tfinal
        (
           cjobno         VARCHAR(50),
           cinvno         VARCHAR(20),
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(50),
           cpono          VARCHAR(50),-- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl
           cempno         VARCHAR(20),-- Null, not used in original rpt
           lastworkdate   DATE,
           checkdate      DATE,
           ssn            VARCHAR(15),
           cempname       VARCHAR(50),
           chomevenue     VARCHAR(50),-- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl
           n401kloanamt   DECIMAL(16, 2),
           addition       DECIMAL(16, 2),-- Null, not used in original Stored Procedure in SQL Server
           ntotal         DECIMAL(16, 0),-- Zero, not used in original Stored Procedure in SQL Server
           loanid         VARCHAR(50),-- Null, not used in original Stored Procedure in SQL Server
           caddr1         VARCHAR(50),
           caddr2         VARCHAR(50),
           ccity          VARCHAR(30),
           cstate         VARCHAR(2),
           czip           VARCHAR(10),
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      INSERT INTO #tfinal
                  (cjobno,
                   cinvno,
                   ccompany,
                   cjobname,
                   cpono,-- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl
                   cempno,-- Null, not used in original rpt
                   lastworkdate,
                   checkdate,
                   ssn,
                   cempname,
                   chomevenue,-- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl    
                   n401kloanamt,
                   addition,-- Set to Null in original Stored Procedure in SQL Server
                   ntotal,-- Set to Zero in original Stored Procedure in SQL Server
                   loanid,-- Set to Null in original Stored Procedure in SQL Server
                   caddr1,
                   caddr2,
                   ccity,
                   cstate,
                   czip,
                   -- additional columns for AM variables
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT     tw.cjobno,
                 tw.invoice_num AS cinvno,
                 tw.ccompany,
                 tw.cjobname,
                 tw.cpono,-- Added on 7/25/2012
                 NULL AS cempno,
                 tMaxWork.most_recent AS lastWorkDate,
                 tap.check_date AS CheckDate,
                 tw.cssn,
                 tw.cempname,
                 tw.chomevenue,-- Added on 7/25/2012   
                 isnull(tap.nd005, 0) AS n401KLoanAmt,
                 NULL AS Addition,
                 0 AS nTotal,
                 NULL AS loanID,
                 tw.address_1 AS caddr1,
                 tw.address_2 AS caddr2,
                 tw.city AS ccity,
                 tw.state AS cstate,
                 tw.zip AS czip,
                 tw.am_creportuser,
                 tw.am_ccompany,
                 tw.am_ctitle,
                 tw.paramstr
      FROM       #tworking tw
      INNER JOIN #tamountsproj tap ON tw.idpay_sheet = tap.idpay_sheet
                                      AND tw.ideor_employee = tap.ideor_employee
      INNER JOIN(SELECT eor_employee_id,
                        client_id,
                        project_id,
                        MAX(work_end_date) AS most_recent
                 FROM   #tmp_gross_lines
                 WHERE  eor_employee_id IS NOT NULL
                 GROUP  BY
                  eor_employee_id,
                  client_id,
                  project_id) tMaxWork ON tw.ideor_employee = tMaxWork.eor_employee_id
                                          AND tw.idclient = tMaxWork.client_id
                                          AND tw.idproject = tMaxWork.project_id

      ------------------------------------------------------------------------------------------------------------------------------------------------------
      --SELECT pc_pay_card_gross.ideor_employee, pc_pay_card_gross.idclient, pc_pay_card_gross.idproject, MAX(pc_pay_card_gross.work_end_date) AS most_recent
      --   FROM pc_pay_card_gross 
      --INNER JOIN #tWorking tw
      --ON tw.idEor_employee = pc_pay_card_gross.ideor_employee
      --AND tw.idClient = pc_pay_card_gross.idClient
      --   AND tw.idProject = pc_pay_card_gross.idProject
      --   WHERE pc_pay_card_gross.deleted = 0
      --   AND pc_pay_card_gross.ideor_employee IS NOT NULL
      --   GROUP BY pc_pay_card_gross.ideor_employee,pc_pay_card_gross.idclient,pc_pay_card_gross.idproject
      --------------------------------------------------------------------------------------------------------------------------------------------------------
      SELECT *
      FROM   #tfinal
      ORDER  BY
        cjobno,
        cinvno,
        chomevenue,
        cempname

      IF OBJECT_ID('tempdb..#tAmountsProj') IS NOT NULL
        DROP TABLE #tamountsproj

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal
  END

Go 
