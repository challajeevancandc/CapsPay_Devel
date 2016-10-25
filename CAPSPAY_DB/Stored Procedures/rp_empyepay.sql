SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_empyepay] @pStateCode_from  VARCHAR(50),
                                         @pStateCode_to    VARCHAR(50),
                                         @pWCType_from     VARCHAR(50),
                                         @pWCType_to       VARCHAR(50),-- dummy
                                         @pSSN_from        VARCHAR(50),
                                         @pSSN_to          VARCHAR(50),
                                         @pLastName_from   VARCHAR(50),
                                         @pLastName_to     VARCHAR(50),
                                         @pPayPeriod_from  VARCHAR(50),
                                         @pPayPeriod_to    VARCHAR(50),
                                         @pWorkPeriod_from VARCHAR(50),
                                         @pWorkPeriod_to   VARCHAR(50),
                                         @pStatus          VARCHAR(2),
                                         @pRadioButton     VARCHAR(3),
                                         @pSortBy          VARCHAR(50),
                                         @peor             BIGINT,
                                         @pUserId          BIGINT,
                                         @pPrintParams     SMALLINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

/*Continua build Test*/

      IF @pStateCode_from = ''
        SET @pStateCode_from = NULL;

      IF @pStateCode_from = ''
        SET @pStateCode_from = NULL;

      IF @pStateCode_to = ''
        SET @pStateCode_to = NULL;

      IF @pWCType_from = ''
        SET @pWCType_from = NULL;

      IF @pSSN_from = ''
        SET @pSSN_from = NULL;

      IF @pSSN_to = ''
        SET @pSSN_to = NULL;

      IF @pLastName_from = ''
        SET @pLastName_from = NULL;

      IF @pLastName_to = ''
        SET @pLastName_to = NULL;

      IF @pPayPeriod_from = ''
        SET @pPayPeriod_from = NULL;

      IF @pPayPeriod_to = ''
        SET @pPayPeriod_to = NULL;

      IF @pWorkPeriod_from = ''
        SET @pWorkPeriod_from = NULL;

      IF @pWorkPeriod_to = ''
        SET @pWorkPeriod_to = NULL;

      IF @pStatus = ''
        SET @pStatus = NULL;

      IF @pRadioButton = ''
        SET @pRadioButton = NULL;

      IF @pSSN_to = NULL
        SET @pSSN_to = @pSSN_from

      IF @pLastName_to = NULL
        SET @pLastName_to = @pLastName_from

      IF @pPayPeriod_to = NULL
        SET @pPayPeriod_to = @pPayPeriod_from

      IF @pWorkPeriod_to = NULL
        SET @pWorkPeriod_to = @pWorkPeriod_from

      DECLARE @SWGV_paramStr VARCHAR(MAX)
      DECLARE @Sql NVARCHAR(MAX)

      IF ISNULL(CONVERT(VARCHAR, @peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @pStateCode_from = 'CA'
            SET @pStateCode_to = 'CA'
            SET @pWCType_from = 'CREW'
            SET @pSSN_from = NULL
            SET @pSSN_to = NULL
            SET @pLastName_from = NULL
            SET @pLastName_to = NULL
            SET @pPayPeriod_from = '2011-10-01'
            SET @pPayPeriod_to = '2011-12-31'
            SET @pRadioButton = 'No'
            SET @pStatus = 'A'
            SET @pSortBy = 'Last Name'
            SET @peor = 1
            SET @pUserId = 8
        END

      CREATE TABLE #tmp_wc_type_code
        (
           wc_type_code VARCHAR(50)
        );

      SET @Sql = 'INSERT INTO #tmp_wc_type_code Select '
                 + REPLACE(@pWCType_from, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @SWGV_paramStr = ''

      IF @peor IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Corp: ', (SELECT corp_name
                                                               FROM   CapsPay.Aa_Eor
                                                               WHERE  eor_id = @peor), ';    ')

      IF @pStateCode_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'State: ', @pStateCode_from, ';    ')
        END

      IF @pWCType_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'WComp #: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.work_comp_type)
                                                                                    FROM   Capspay.Ax_Work_Comp_Def icl
                                                                                    JOIN   #tmp_wc_type_code tc ON tc.wc_type_id = icl.ax_work_comp_def_id
                                                                                    ORDER  BY
                                                                                     CONCAT(';', icl.work_comp_type)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Work_Comp_Type), ';    ')
        END

      IF @pSSN_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'SSN #: ', @pSSN_from)

            IF @pSSN_to IS NOT NULL
               AND @pSSN_to != @pSSN_from
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @pSSN_to, ';    ')
            ELSE
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')
        END

      IF @pLastName_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Last Name: ', @pLastName_from)

            IF @pLastName_to IS NOT NULL
               AND @pLastName_to != @pLastName_from
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @pLastName_to, ';    ')
            ELSE
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')
        END

      IF @pPayPeriod_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Pay Period: ', @pPayPeriod_from)

            IF @pPayPeriod_to IS NOT NULL
               AND @pPayPeriod_to != @pPayPeriod_from
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @pPayPeriod_to, ';    ')
            ELSE
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')
        END

      IF @pWorkPeriod_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Work Period: ', @pWorkPeriod_from)

            IF @pWorkPeriod_to IS NOT NULL
               AND @pWorkPeriod_to != @pWorkPeriod_from
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @pPayPeriod_to, ';    ')
            ELSE
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')
        END

      IF @pRadioButton IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Supress Zero Earnings: ', @pRadioButton)
      ELSE
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')

      IF @pStatus IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Status: ', @pStatus)
      ELSE
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')

      IF @pSortBy IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Sort By: ', @pSortBy)
      ELSE
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')

      IF OBJECT_ID('tempdb..#tmp_bank_acnts') IS NOT NULL
        DROP TABLE #tmp_bank_acnts

      IF OBJECT_ID('tempdb..#tmp_report') IS NOT NULL
        DROP TABLE #tmp_report

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      CREATE TABLE #tmp_bank_acnts
        (
           cempid     BIGINT,
           cbankname1 VARCHAR(50),
           cbnkroute1 VARCHAR(50),
           cbankacct1 VARCHAR(50),
           caccttype1 VARCHAR(50),
           cbankname2 VARCHAR(50),
           cbnkroute2 VARCHAR(50),
           cbankacct2 VARCHAR(50),
           caccttype2 VARCHAR(50),
           cbankname3 VARCHAR(50),
           cbnkroute3 VARCHAR(50),
           cbankacct3 VARCHAR(50),
           caccttype3 VARCHAR(50),
           cprenote   VARCHAR(50),
           dprenote   DATE,
           neamt1     DECIMAL(16, 2),
           neamt2     DECIMAL(16, 2),
           neamt3     DECIMAL(16, 2)
        )

      SELECT pay_amount,
             timecard_header_id,
		   pay_type_id
      INTO   #tmp_gross_lines
      FROM   (SELECT     DISTINCT
                         g_gross AS pay_amount,
                         tcg.timecard_header_id AS timecard_header_id,
                         tcg.pay_type_id AS Pay_Type_Id
              FROM       CapsPay.Tc_Timecard_Gross tcg
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tcg.is_deleted = 0
              INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = emp.eor_employee_id
                                                                     AND emp_addr.is_deleted = 0
              INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                  AND cp.is_deleted = 0
              INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                       AND cl_emp.is_deleted = 0
              WHERE      (@pSSN_from IS NULL
                           OR emp_master.ssn BETWEEN @pSSN_from AND @pSSN_to)
                         AND (@pLastName_from IS NULL
                               OR emp_master.last_name IN (@pLastName_from, @pLastName_to))
                         AND (@pPayPeriod_from IS NULL
                               OR CAST(ps.pay_period_w AS VARCHAR(50)) BETWEEN @pPayPeriod_from AND @pPayPeriod_to)
                         AND (@pWorkPeriod_from IS NULL
                               OR CAST(tch.work_period_w AS VARCHAR(50)) BETWEEN @pWorkPeriod_from AND @pWorkPeriod_to)
                         AND (@pStateCode_from IS NULL
                               OR emp_addr.state BETWEEN @pStateCode_from AND @pStateCode_to)
                         AND (@pWCType_from IS NULL
                               OR cl_emp.wcomp_type_code IN (SELECT *
                                                             FROM   #tmp_wc_type_code))
              UNION ALL
              SELECT     DISTINCT
                         other_pay_total_gross AS pay_amount,
                         tco.timecard_header_id AS timecard_header_id,
                         tco.pay_type_id AS Pay_Type_Id
              FROM       CapsPay.Tc_Other_Pay tco
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tco.is_deleted = 0
              INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = emp.eor_employee_id
                                                                     AND emp_addr.is_deleted = 0
              INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                  AND cp.is_deleted = 0
              INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                       AND cl_emp.is_deleted = 0
              WHERE      (@pSSN_from IS NULL
                           OR emp_master.ssn BETWEEN @pSSN_from AND @pSSN_to)
                         AND (@pLastName_from IS NULL
                               OR emp_master.last_name IN (@pLastName_from, @pLastName_to))
                         AND (@pPayPeriod_from IS NULL
                               OR CAST(ps.pay_period_w AS VARCHAR(50)) BETWEEN @pPayPeriod_from AND @pPayPeriod_to)
                         AND (@pWorkPeriod_from IS NULL
                               OR CAST(tch.work_period_w AS VARCHAR(50)) BETWEEN @pWorkPeriod_from AND @pWorkPeriod_to)
                         AND (@pStateCode_from IS NULL
                               OR emp_addr.state BETWEEN @pStateCode_from AND @pStateCode_to)
                         AND (@pWCType_from IS NULL
                               OR cl_emp.wcomp_type_code IN (SELECT *
                                                             FROM   #tmp_wc_type_code))
              UNION ALL
              SELECT     DISTINCT
                         expense_amount AS pay_amount,
                         tce.timecard_header_id AS timecard_header_id,
                         tce.pay_type_id AS Pay_Type_Id
              FROM       CapsPay.Tc_Expense tce
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tce.is_deleted = 0
              INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = emp.eor_employee_id
                                                                     AND emp_addr.is_deleted = 0
              INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                  AND cp.is_deleted = 0
              INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                       AND cl_emp.is_deleted = 0
              WHERE      (@pSSN_from IS NULL
                           OR emp_master.ssn BETWEEN @pSSN_from AND @pSSN_to)
                         AND (@pLastName_from IS NULL
                               OR emp_master.last_name IN (@pLastName_from, @pLastName_to))
                         AND (@pPayPeriod_from IS NULL
                               OR CAST(ps.pay_period_w AS VARCHAR(50)) BETWEEN @pPayPeriod_from AND @pPayPeriod_to)
                         AND (@pWorkPeriod_from IS NULL
                               OR CAST(tch.work_period_w AS VARCHAR(50)) BETWEEN @pWorkPeriod_from AND @pWorkPeriod_to)
                         AND (@pStateCode_from IS NULL
                               OR emp_addr.state BETWEEN @pStateCode_from AND @pStateCode_to)
                         AND (@pWCType_from IS NULL
                               OR cl_emp.wcomp_type_code IN (SELECT *
                                                             FROM   #tmp_wc_type_code))) AS gross_lines

      INSERT INTO #tmp_bank_acnts
                  (cempid,
                   cbankname1,
                   cbnkroute1,
                   cbankacct1,
                   caccttype1,
                   cbankname2,
                   cbnkroute2,
                   cbankacct2,
                   caccttype2,
                   cbankname3,
                   cbnkroute3,
                   cbankacct3,
                   caccttype3,
                   cprenote,
                   dprenote,
                   neamt1,
                   neamt2,
                   neamt3)
      SELECT    inner1.eor_employee_id,
                inner1.bank_name1,
                inner1.bank_route1,
                inner1.bank_acct1,
                inner1.acct_type1,
                inner2.bank_name2,
                inner2.bank_route2,
                inner2.bank_acct2,
                inner2.acct_type2,
                inner3.bank_name3,
                inner3.bank_route3,
                inner3.bank_acct3,
                inner3.acct_type3,
                inner1.prenote_status,
                inner1.prenote_status_date,
                inner1.neamt1,
                inner2.neamt2,
                inner3.neamt3
      FROM      (SELECT in1.eor_employee_id,
                        bank_name1,
                        bank_route1,
                        bank_acct1,
                        acct_type1,
                        in1.prenote_status,
                        in1.prenote_status_date,
                        in1.neamt1
                 FROM   (SELECT eorpay1.eor_employee_id,
                                CASE sequence
                                  WHEN 1 THEN
                                    eorpay1.bank_name
                                END AS bank_name1,
                                CASE sequence
                                  WHEN 1 THEN
                                    eorpay1.bank_route
                                END AS bank_route1,
                                CASE sequence
                                  WHEN 1 THEN
                                    eorpay1.bank_acct
                                END AS bank_acct1,
                                CASE sequence
                                  WHEN 1 THEN
                                    eorpay1.acct_type
                                END AS acct_type1,
                                eorpay1.prenote_status,
                                eorpay1.prenote_status_date,
                                limit_amount AS neamt1
                         FROM   CapsPay.Eo_Eor_Employee_Payment eorpay1) in1
                 WHERE  bank_name1 IS NOT NULL) inner1
      LEFT JOIN(SELECT in2.eor_employee_id,
                       in2.bank_name2,
                       in2.bank_route2,
                       in2.bank_acct2,
                       in2.acct_type2,
                       in2.neamt2
                FROM   (SELECT eorpay1.eor_employee_id,
                               CASE sequence
                                 WHEN 2 THEN
                                   eorpay1.bank_name
                               END AS bank_name2,
                               CASE sequence
                                 WHEN 2 THEN
                                   eorpay1.bank_route
                               END AS bank_route2,
                               CASE sequence
                                 WHEN 2 THEN
                                   eorpay1.bank_acct
                               END AS bank_acct2,
                               CASE sequence
                                 WHEN 2 THEN
                                   eorpay1.acct_type
                               END AS acct_type2,
                               limit_amount AS neamt2
                        FROM   CapsPay.Eo_Eor_Employee_Payment eorpay1) in2
                WHERE  bank_name2 IS NOT NULL) inner2 ON inner1.eor_employee_id = inner2.eor_employee_id
      LEFT JOIN(SELECT in3.eor_employee_id,
                       in3.bank_name3,
                       in3.bank_route3,
                       in3.bank_acct3,
                       in3.acct_type3,
                       in3.neamt3
                FROM   (SELECT eorpay1.eor_employee_id,
                               CASE sequence
                                 WHEN 3 THEN
                                   eorpay1.bank_name
                               END AS bank_name3,
                               CASE sequence
                                 WHEN 3 THEN
                                   eorpay1.bank_route
                               END AS bank_route3,
                               CASE sequence
                                 WHEN 3 THEN
                                   eorpay1.bank_acct
                               END AS bank_acct3,
                               CASE sequence
                                 WHEN 3 THEN
                                   eorpay1.acct_type
                               END AS acct_type3,
                               limit_amount AS neamt3
                        FROM   CapsPay.Eo_Eor_Employee_Payment eorpay1) in3
                WHERE  bank_name3 IS NOT NULL) inner3 ON inner2.eor_employee_id = inner3.eor_employee_id

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      CREATE TABLE #tmp_report
        (
           cempno         VARCHAR(50),
           clname         VARCHAR(50),
           cfname         VARCHAR(50),
           cdeptno        VARCHAR(50),
           cdeptname      VARCHAR(50),
           cprenote       VARCHAR(50),
           cbankname1     VARCHAR(50),
           cbankname2     VARCHAR(50),
           cbankname3     VARCHAR(50),
           cbankacct1     VARCHAR(50),
           cbankacct2     VARCHAR(50),
           cbankacct3     VARCHAR(50),
           caccttype1     VARCHAR(50),
           caccttype2     VARCHAR(50),
           caccttype3     VARCHAR(50),
           cbnkroute1     VARCHAR(50),
           cbnkroute2     VARCHAR(50),
           cbnkroute3     VARCHAR(50),
           dprenote       DATE,
           nechkamt       FLOAT,
           neamt1         FLOAT,
           neamt2         FLOAT,
           neamt3         FLOAT,
           -- additional columns for AM variables    
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(50),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      INSERT INTO #tmp_report
                  (cempno,
                   clname,
                   cfname,
                   cdeptno,
                   cdeptname,
                   cprenote,
                   cbankname1,
                   cbankname2,
                   cbankname3,
                   cbankacct1,
                   cbankacct2,
                   cbankacct3,
                   caccttype1,
                   caccttype2,
                   caccttype3,
                   cbnkroute1,
                   cbnkroute2,
                   cbnkroute3,
                   dprenote,
                   nechkamt,
                   neamt1,
                   neamt2,
                   neamt3,
                   -- additional columns for AM variables
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT     DISTINCT
                 cl_emp.am_employee_num AS cempno,
                 emp_master.last_name AS clname,
                 emp_master.first_name AS cfname,
                 NULL AS cdeptno,
                 cl_emp.wcomp_type_code AS cdeptname,
                 tba.cprenote,
                 tba.cbankname1,
                 tba.cbankname2,
                 tba.cbankname3,
                 tba.cbankacct1,
                 tba.cbankacct2,
                 tba.cbankacct3,
                 tba.caccttype1,
                 tba.caccttype2,
                 tba.caccttype3,
                 tba.cbnkroute1,
                 tba.cbnkroute2,
                 tba.cbnkroute3,
                 tba.dprenote,
                 0 AS nechkamt,-- Undefined in dev yet as 4/3/2012
                 tba.neamt1 AS neamt1,
                 tba.neamt2 AS neamt2,
                 tba.neamt3 AS neamt3,
                 -- additional columns for AM variables    
                 CONCAT(ISNULL(CONVERT(VARCHAR, [user].first_name), ''), ' ', ISNULL(CONVERT(VARCHAR, [user].last_name), '')) AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 'Employee Electronic Payment Setup Listing Report' AS AM_cTitle,
                 CASE @pPrintParams
                   WHEN 1 THEN
                     @SWGV_paramStr
                   ELSE
                     ''
                 END AS paramStr
      FROM       CapsPay.Eo_Eor_Employee emp
      INNER JOIN CapsPay.Eo_Eor_Employee_Payment eor_pay ON emp.eor_employee_id = eor_pay.eor_employee_id
                                                            AND emp.is_deleted = 0
                                                            AND eor_pay.is_deleted = 0
      INNER JOIN CapsPay.Eo_Eor_Employee_Address eor_addr ON emp.eor_employee_id = eor_addr.eor_employee_id
                                                             AND eor_addr.is_deleted = 0
      INNER JOIN CapsPay.Em_Employee cl_emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                               AND cl_emp.is_deleted = 0
      LEFT JOIN  #tmp_bank_acnts tba ON emp.eor_employee_id = tba.cempid
      LEFT JOIN  CapsPay.Cl_Client cl ON cl.client_id = cl_emp.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON cl.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
                                       AND eor.eor_id = @peor
      LEFT JOIN  CapsPay.Ps_Pay_Sheet ps ON emp.eor_employee_id = ps.eor_employee_id
                                            AND ps.is_deleted = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  CapsPay.Sys_Security_User [user] ON [user].security_user_id = @pUserId
                                                     AND [user].is_deleted = 0
      LEFT JOIN  (SELECT     DISTINCT
                             eor_emp.eor_employee_id,
                             tch.pay_sheet_id,
                             SUM(tcg.pay_amount) AS pay_amount
                  FROM       #tmp_gross_lines tcg
                  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.pay_amount > 0
                  INNER JOIN CapsPay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
                                                             AND pay_type.is_deleted = 0
                                                             AND pay_type.is_regular_pay = 1
                  INNER JOIN CapsPay.Ps_Pay_Sheet pps ON tch.pay_sheet_id = pps.pay_sheet_id
                                                         AND pps.is_deleted = 0
                  INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON pps.eor_employee_id = eor_emp.eor_employee_id
                  GROUP      BY
                    eor_emp.eor_employee_id,
                    tch.pay_sheet_id
                  UNION ALL
                  SELECT     DISTINCT
                             eor_emp.eor_employee_id,
                             tch.pay_sheet_id,
                             SUM(tcg.pay_amount) AS pay_amount
                  FROM       #tmp_gross_lines tcg
                  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.pay_amount = 0
                  INNER JOIN CapsPay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
                                                             AND pay_type.is_deleted = 0
                                                             AND pay_type.is_regular_pay = 1
                  INNER JOIN CapsPay.Ps_Pay_Sheet pps ON pps.pay_sheet_id = tch.pay_sheet_id
                                                         AND pps.is_deleted = 0
                  INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = pps.eor_employee_id
                  WHERE      1 = CASE @pRadioButton
                                   WHEN 'Yes' THEN
                                     0
                                   ELSE
                                     1
                                 END
                  GROUP      BY
                    eor_emp.eor_employee_id,
                    tch.pay_sheet_id) earnings ON ps.pay_sheet_id = earnings.pay_sheet_id
                                                  AND emp.eor_employee_id = earnings.eor_employee_id
      INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      WHERE      (@pSSN_from IS NULL
                   OR emp_master.ssn BETWEEN @pSSN_from AND @pSSN_to)
                 AND (@pStateCode_from IS NULL
                       OR eor_addr.state BETWEEN @pStateCode_from AND @pStateCode_to)
                 AND (@pLastName_from IS NULL
                       OR emp_master.last_name BETWEEN @pLastName_from AND @pLastName_to)
                 AND (@pPayPeriod_from IS NULL
                       OR CAST(ps.pay_period_w AS VARCHAR(50)) BETWEEN @pPayPeriod_from AND @pPayPeriod_to)
                 AND (@pWorkPeriod_from IS NULL
                       OR CAST(tch.work_period_w AS VARCHAR(50)) BETWEEN @pWorkPeriod_from AND @pWorkPeriod_to)
                 AND (@pWCType_from IS NULL
                       OR cl_emp.wcomp_type_code IN (SELECT *
                                                     FROM   #tmp_wc_type_code))
                 AND emp.status = CASE @pStatus
                                    WHEN 'A' THEN
                                      'A'
                                    WHEN 'I' THEN
                                      'I'
                                    WHEN 'T' THEN
                                      'T'
                                    ELSE
                                      emp.status
                                  END

      SELECT cempno,
             clname,
             cfname,
             cdeptno,
             cdeptname,
             cprenote,
             cbankname1,
             cbankname2,
             cbankname3,
             cbankacct1,
             cbankacct2,
             cbankacct3,
             caccttype1,
             caccttype2,
             caccttype3,
             cbnkroute1,
             cbnkroute2,
             cbnkroute3,
             dprenote,
             CAST(nechkamt AS DECIMAL(16, 2)) AS nechkamt,
             neamt1,
             neamt2,
             neamt3,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmp_report
      ORDER  BY
        CASE @pSortBy
          WHEN 'Last Name' THEN
            clname
          WHEN 'Employee #' THEN
            cempno
          WHEN 'Dept # + Employee #' THEN
            cdeptno
          WHEN 'Dept # + Last Name' THEN
            cdeptno
          ELSE
            cdeptno
        END ASC,
        CASE @pSortBy
          WHEN 'Last Name' THEN
            clname
          WHEN 'Employee #' THEN
            cempno
          WHEN 'Dept # + Employee #' THEN
            cempno
          WHEN 'Dept # + Last Name' THEN
            clname
          ELSE
            cempno
        END ASC

      IF OBJECT_ID('tempdb..#tmp_bank_acnts') IS NOT NULL
        DROP TABLE #tmp_bank_acnts

      IF OBJECT_ID('tempdb..#tmp_report') IS NOT NULL
        DROP TABLE #tmp_report

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines
  END

GO 
/*CapsPay.rp_empyepay
    NULL, -- pStateCode_from = '', -- varchar(50)
    NULL, -- pStateCode_to = '', -- varchar(50)
    NULL, -- pWCType_from = '', -- varchar(50)
    NULL, -- pWCType_to = '', -- varchar(50)
    '017720479', -- pSSN_from = '', -- varchar(50)
    '017720479', -- pSSN_to = '', -- varchar(50)
    NULL, -- pLastName_from = '', -- varchar(50)
    NULL, -- pLastName_to = '', -- varchar(50)
    NULL, -- pPayPeriod_from = '', -- varchar(50)
    NULL, -- pPayPeriod_to = '', -- varchar(50)
    NULL, -- pWorkPeriod_from = '', -- varchar(50)
    NULL, -- pWorkPeriod_to = '', -- varchar(50)
    NULL, -- pStatus = '', -- varchar(2)
    'Yes', -- pRadioButton = '', -- varchar(3)
    'Employee #', -- pSortBy = '', -- varchar(50)
    1, -- peor = 0, -- bigint
    6737, -- pUserId = 0, -- bigint
    1 -- pPrintParams = 0 -- smallint*/