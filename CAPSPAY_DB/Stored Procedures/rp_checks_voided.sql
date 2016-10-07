SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_checks_voided] @pSummaryLevel   SMALLINT,-- Report Detail level: Detail, Subtotal, Grandtotal
                                              @pSSN_from       VARCHAR(50),-- Employee Number from
                                              @pSSN_to         VARCHAR(50),-- Employee Number to
                                              @pBank_from      VARCHAR(50),-- Bank number from
                                              @pBank_to        VARCHAR(50),-- Bank number from
                                              @pWComp_from     VARCHAR(50),-- Worker Comp from
                                              @pWComp_to       VARCHAR(50),-- Worker Comp to
                                              @pCheck_from     VARCHAR(50),-- Check number from
                                              @pCheck_to       VARCHAR(50),-- Check number to
                                              @pCheckDate_from VARCHAR(50),-- Date check issued from
                                              @pCheckDate_to   VARCHAR(50),-- Date check issued from
                                              @pDateRange_from VARCHAR(50),-- Date check voided from
                                              @pDateRange_to   VARCHAR(50),-- Date check voided to
                                              @pCheckType      VARCHAR(1),-- Check Type: Computer, All, or handwritten
                                              @pSortBy         VARCHAR(50),-- Sort by
                                              @peor            BIGINT,-- peor
                                              @pUserId         BIGINT,-- User running report
                                              @pPrintParams    SMALLINT -- Report parameters
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	 --Handling empty string and zeoroes
      IF @pSSN_from = ''
        SET @pSSN_from = NULL;  
      IF @pSSN_to = ''
        SET @pSSN_to = NULL;  
      IF @pBank_from = ''
        SET @pBank_from = NULL;  
      IF @pBank_to = ''
        SET @pBank_to = NULL;  
      IF @pWComp_from = ''
        SET @pWComp_from = NULL;  
      IF @pWComp_to = ''
        SET @pWComp_to = NULL;  
      IF @pCheck_from = ''
        SET @pCheck_from = NULL;  
      IF @pCheck_to = ''
        SET @pCheck_to = NULL;  
      IF @pCheckDate_from = ''
        SET @pCheckDate_from = NULL;  
      IF @pCheckDate_to = ''
        SET @pCheckDate_to = NULL;  
      IF @pDateRange_from = ''
        SET @pDateRange_from = NULL;  
      IF @pDateRange_to = ''
        SET @pDateRange_to = NULL;  
      IF @pCheckType = ''
        SET @pCheckType = NULL;  
 

      DECLARE @V_Param_String VARCHAR(MAX)

      IF ISNULL(CONVERT(VARCHAR, @Peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @Psummarylevel = 1
            SET @Pssn_From = NULL
            SET @Pssn_To = NULL
            SET @Pbank_From = 'Bank of America'
            SET @Pbank_To = 'Bank of America'
            SET @Pwcomp_From = 'CREW'
            SET @Pwcomp_To = 'CREW'
            SET @Pcheck_From = NULL
            SET @Pcheck_To = NULL
            SET @Pcheckdate_From = '2011-08-01'
            SET @Pcheckdate_To = '2011-08-31'
            SET @Pdaterange_From = '2011-08-01'
            SET @Pdaterange_To = '2011-08-31'
            SET @Pchecktype = 'C'
            SET @Psortby = 'Last Name'
            SET @Peor = '1'
            SET @Puserid = '8'
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_String = ''

      IF @Peor IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Corp: ', (SELECT corp_name
                                                                 FROM   CapsPay.Aa_Eor
                                                                 WHERE  eor_id = @Peor), ';    ')

      IF @Pssn_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'SSN #: ', @Pssn_From)

            IF @Pssn_To IS NOT NULL
               AND @Pssn_To != @Pssn_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @Pssn_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @Pbank_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Bank #: ', @Pbank_From)

            IF @Pbank_To IS NOT NULL
               AND @Pbank_To != @Pbank_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @Pbank_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @Pwcomp_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'WComp #: ', @Pwcomp_From)

            IF @Pwcomp_To IS NOT NULL
               AND @Pwcomp_To != @Pwcomp_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @Pwcomp_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @Pcheck_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Check #: ', @Pcheck_From)

            IF @Pcheck_To IS NOT NULL
               AND @Pcheck_To != @Pcheck_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @Pcheck_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @Pcheckdate_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Check Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @Pcheckdate_From), 100))

            IF @Pcheckdate_To IS NOT NULL
               AND @Pcheckdate_To != @Pcheckdate_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @Pcheckdate_To), 100), ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @Pdaterange_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Check Void Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @Pdaterange_From), 100))

            IF @Pdaterange_To IS NOT NULL
               AND @Pdaterange_To != @Pcheckdate_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @Pdaterange_To), 100), ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @Pchecktype IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'CheckType: ', @Pchecktype)
      ELSE
        SET @V_Param_String = CONCAT(@V_Param_String, ';    ')

      IF @Psortby IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Sort By: ', @Psortby)
      ELSE
        SET @V_Param_String = CONCAT(@V_Param_String, ';    ')

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      CREATE TABLE #treport
        (
           xsortby        VARCHAR(MAX),
           ctrsno         VARCHAR(MAX),
           cempno         VARCHAR(MAX),
           clname         VARCHAR(MAX),
           cfname         VARCHAR(MAX),
           cdeptno        VARCHAR(MAX),
           cdeptname      VARCHAR(MAX),
           cchkno         VARCHAR(MAX),
           cchktype       VARCHAR(MAX),
           ctaxstate      VARCHAR(MAX),
           cbankno        VARCHAR(MAX),
           cbankname      VARCHAR(MAX),
           dstart         VARCHAR(MAX),
           dend           VARCHAR(MAX),
           dvoid          DATETIME,
           dcheck         VARCHAR(MAX),
           nramt          FLOAT,
           noamt          FLOAT,
           nhamt          FLOAT,
           nvamt          FLOAT,
           npamt          FLOAT,
           nsamt          FLOAT,
           nothtax        FLOAT,
           nothntax       FLOAT,
           ntips          FLOAT,
           ntotearn       FLOAT,
           nfica          NUMERIC(16, 2),
           nmedi          FLOAT,
           nfedwh         FLOAT,
           nstatewh       FLOAT,
           nlocalwh       FLOAT,
           nsdi           FLOAT,
           neic           FLOAT,
           nstax1ee       FLOAT,
           nstax2ee       FLOAT,
           nstax3ee       FLOAT,
           ntoteewh       FLOAT,
           nfuta          FLOAT,
           nsuta          NUMERIC(16, 2),
           nstax1er       FLOAT,
           nstax2er       FLOAT,
           nstax3er       FLOAT,
           ntoterctb      FLOAT,
           nprepaid       FLOAT,
           nchkamt        FLOAT,
           ntotded        FLOAT,
           cdedcode       VARCHAR(MAX),
           cdescript      VARCHAR(MAX),
           cdedtype       VARCHAR(MAX),
           ndedamt        FLOAT,
           cglacc         VARCHAR(MAX),
           cgldesc        VARCHAR(MAX),
           cdedcode1      VARCHAR(MAX),
           cdescript1     VARCHAR(MAX),
           cdedamt1       VARCHAR(MAX),
           cdedcode2      VARCHAR(MAX),
           cdescript2     VARCHAR(MAX),
           cdedamt2       VARCHAR(MAX),
           -- additional columns for AM variables
           [AM_cReportUser] VARCHAR(MAX),
           [AM_cCompany]    VARCHAR(MAX),
           [AM_cTitle]      VARCHAR(MAX),
           [paramStr]       VARCHAR(MAX),
           am_ndetail     SMALLINT,
           am_sortno      SMALLINT
        )

      INSERT INTO #treport
                  (xsortby,
                   ctrsno,
                   cempno,
                   clname,
                   cfname,
                   cdeptno,
                   cdeptname,
                   cchkno,
                   cchktype,
                   ctaxstate,
                   cbankno,
                   cbankname,
                   dstart,
                   dend,
                   dvoid,
                   dcheck,
                   nramt,
                   noamt,
                   nhamt,
                   nvamt,
                   npamt,
                   nsamt,
                   nothtax,
                   nothntax,
                   ntips,
                   ntotearn,
                   nfica,
                   nmedi,
                   nfedwh,
                   nstatewh,
                   nlocalwh,
                   nsdi,
                   neic,
                   nstax1ee,
                   nstax2ee,
                   nstax3ee,
                   ntoteewh,
                   nfuta,
                   nsuta,
                   nstax1er,
                   nstax2er,
                   nstax3er,
                   ntoterctb,
                   nprepaid,
                   nchkamt,
                   ntotded,
                   cdedcode,
                   cdescript,
                   cdedtype,
                   ndedamt,
                   cglacc,
                   cgldesc,
                   cdedcode1,
                   cdescript1,
                   cdedamt1,
                   cdedcode2,
                   cdescript2,
                   cdedamt2,
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr,
                   am_ndetail,
                   am_sortno)
      SELECT xsrotby,
             NULL AS ctrsno,
             cempno,
             clname,
             cfname,
             cdeptno,
             NULL AS cdeptname,
             cchkno,
             cchktype,
             NULL AS ctaxstate,
             cbankno,
             cbankname,
             FORMAT(dstart, 'MM-dd-yyyy'),--CONVERT(VARCHAR,CONVERT(date,dstart),100),
             FORMAT(dend, 'MM-dd-yyyy'),--CONVERT(VARCHAR,CONVERT(date,dend),100),
             NULL dvoid,
             FORMAT(dcheck, 'MM-dd-yyyy'),--CONVERT(VARCHAR,CONVERT(date,dcheck),100),
             nramt,
             NULL AS noamt,
             NULL AS nhamt,
             NULL AS nvamt,
             NULL AS npamt,
             NULL AS nsamt,
             NULL AS nothtax,
             NULL AS nothntax,
             NULL AS ntips,
             NULL AS ntotearn,
             NULL AS nfica,
             NULL AS nmedi,
             NULL AS nfedwh,
             NULL AS nstatewh,
             NULL AS nlocalwh,
             NULL AS nsdi,
             NULL AS neic,
             NULL AS nstax1ee,
             NULL AS nstax2ee,
             NULL AS nstax3ee,
             NULL AS ntoteewh,
             NULL AS nfuta,
             NULL AS nsuta,
             NULL AS nstax1er,
             NULL AS nstax2er,
             NULL AS nstax3er,
             NULL AS ntoterctb,
             NULL AS nprepaid,
             nchkamt,
             NULL AS ntotded,
             NULL AS cdedcode,
             NULL AS cdescript,
             NULL AS cdedtype,
             NULL AS ndedamt,
             NULL AS cglacc,
             NULL AS cgldesc,
             NULL AS cdedcode1,
             NULL AS cdescript1,
             NULL AS cdedamt1,
             NULL AS cdedcode2,
             NULL AS cdescript2,
             NULL AS cdedamt2,
             -- additional columns for AM variables
             am_creportuser,
             am_ccompany,
             'Voided Checks Report' AS AM_cTitle,
             CASE
               WHEN @Pprintparams = 1 THEN
                 @V_Param_String
               ELSE
                 ''
             END AS paramStr,
             1,-- Should work with pSummaryLevel
             5 -- Sort number field   
      FROM   (SELECT    @Psortby AS xsrotby,
                        cempno,
                        clname,
                        cfname,
                        cdeptno,
                        cchkno,
                        cchktype,
                        cbankno,
                        cbankname,
                        dcheck,
                        earnings.pay_amount AS nramt,
                        earnings.pay_period_range,
                        nchkamt,
                        earnings.dstart,
                        earnings.dend,
                        am_creportuser,
                        am_ccompany
              FROM      (SELECT     DISTINCT
                                    ps.pay_sheet_id,
                                    eorem.eor_employee_id,
                                    emp_m.ssn AS cempno,
                                    emp_m.last_name AS clname,
                                    emp_m.first_name AS cfname,
                                    cl.wcomp_type_code AS cdeptno,
                                    pp.amount AS nchkamt,
                                    pp.check_number AS cchkno,
                                    pp.payment_type AS cchktype,
                                    bank.bank_no AS cbankno,
                                    bank.bank_name AS cbankname,
                                    CONVERT(DATE, ps.pay_date) AS dcheck,
                                    ISNULL(CONVERT(VARCHAR, [user].first_name), '')
                                    + ' '
                                    + ISNULL(CONVERT(VARCHAR, [user].last_name), '') AS AM_cReportUser,
                                    eor.corp_name AS AM_cCompany
                         FROM       Capspay.Pr_Invoice_Group ig
                         INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                              AND inv.is_deleted = 0
                                                              AND ig.is_deleted = 0
                         LEFT JOIN  Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                          AND eor.is_deleted = 0
                                                          AND eor.eor_id = @Peor
                         LEFT JOIN  Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id -- This is the new join 7/24/2012
                                                            AND bank.is_deleted = 0
                         INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                              AND batch.is_deleted = 0
                         INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                            AND cl.is_deleted = 0
                         INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
                                                               AND proj.is_deleted = 0
                         INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                               AND ps.is_deleted = 0
                         LEFT JOIN  Capspay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
                                                             AND pp.is_deleted = 0
                         INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                                AND office.is_deleted = 0
                         INNER JOIN Capspay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
                                                                            AND proj_emp.is_deleted = 0
                         INNER JOIN Capspay.Em_Employee emp ON proj_emp.employee_id = emp.employee_id
                                                               AND emp.is_deleted = 0
                         INNER JOIN Capspay.Eo_Eor_Employee eorem ON ps.eor_employee_id = eorem.eor_employee_id
                                                                     AND eorem.is_deleted = 0
                         INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = eorem.Eor_Employee_Master_Id AND emp_m.Is_Deleted=0
					INNER JOIN Capspay.Aa_Employee_Type emp_type ON eorem.employee_type_id = emp_type.employee_type_id
                                                                         AND emp_type.is_deleted = 0
                         LEFT JOIN  Capspay.Sys_Security_User [user] ON [user].security_user_id = @Puserid
                                                                        AND [user].is_deleted = 0
                         WHERE      ig.eor_id = @Peor
                                    AND ps.pay_date BETWEEN ISNULL(@Pcheckdate_From, ps.pay_date) AND ISNULL(@Pcheckdate_To, ps.pay_date)
                                    AND bank.bank_name BETWEEN ISNULL(@Pbank_From, bank.bank_name) AND ISNULL(@Pbank_To, bank.bank_name)
                                    AND emp_m.ssn BETWEEN ISNULL(@Pssn_From, emp_m.ssn) AND ISNULL(@Pssn_To, emp_m.ssn)
                                    AND pp.payment_status = 'V' -- Change this to 'V' when there is valid data in ps_payment
                                    AND pp.payment_type = CASE ISNULL(@Pchecktype, 'C')
                                                            WHEN 'C' THEN
                                                              'C'
                                                            WHEN 'D' THEN
                                                              'D'
                                                            ELSE
                                                              pp.payment_type
                                                          END) mykeys
              LEFT JOIN(SELECT eor_employee_id,
                               pay_sheet_id,
                               SUM(pay_amount) AS pay_amount,
                               MIN(dstart) AS dstart,
                               MAX(tcg.dend) AS dend,
                               NULL AS pay_period_range
                        FROM   (SELECT     eorem.eor_employee_id,
                                           ps.pay_sheet_id,
                                           tcg.g_gross AS pay_amount,
                                           tcg.work_start_date AS dstart,
                                           tcg.work_end_date AS dend,
                                           NULL AS pay_period_range
                                FROM       Capspay.Ps_Pay_Sheet ps
                                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                             AND tch.is_deleted = 0
                                INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                            AND tcg.is_deleted = 0
                                INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                                                     AND pt.is_deleted = 0
                                                                     AND pt.description = 'STRAIGHT-TIME'
                                INNER JOIN Capspay.Eo_Eor_Employee eorem ON ps.eor_employee_id = eorem.eor_employee_id
                                WHERE      ps.is_deleted = 0
                                           AND ps.pay_date BETWEEN ISNULL(@Pcheckdate_From, ps.pay_date) AND ISNULL(@Pcheckdate_To, ps.pay_date)
                                UNION ALL
                                SELECT     eorem.eor_employee_id,
                                           ps.pay_sheet_id,
                                           tcg.Expense_Amount AS pay_amount,
                                           tcg.expense_date AS dstart,
                                           tcg.expense_date AS dend,
                                           NULL AS pay_period_range
                                FROM       Capspay.Ps_Pay_Sheet ps
                                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                             AND tch.is_deleted = 0
                                INNER JOIN Capspay.Tc_Expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.is_deleted = 0
                                INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                                                     AND pt.is_deleted = 0
                                                                     AND pt.description = 'STRAIGHT-TIME'
                                INNER JOIN Capspay.Eo_Eor_Employee eorem ON ps.eor_employee_id = eorem.eor_employee_id
                                WHERE      ps.is_deleted = 0
                                           AND ps.pay_date BETWEEN ISNULL(@Pcheckdate_From, ps.pay_date) AND ISNULL(@Pcheckdate_To, ps.pay_date)
                                UNION ALL
                                SELECT     DISTINCT
                                           eorem.eor_employee_id,
                                           ps.pay_sheet_id,
                                           tcg.other_pay_total_gross AS pay_amount,
                                           tcg.other_pay_date AS dstart,
                                           tcg.other_pay_date AS dend,
                                           NULL AS pay_period_range
                                FROM       Capspay.Ps_Pay_Sheet ps
                                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                             AND tch.is_deleted = 0
                                INNER JOIN Capspay.Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                       AND tcg.is_deleted = 0
                                INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                                                     AND pt.is_deleted = 0
                                                                     AND pt.description = 'STRAIGHT-TIME'
                                INNER JOIN Capspay.Eo_Eor_Employee eorem ON ps.eor_employee_id = eorem.eor_employee_id
                                WHERE      ps.is_deleted = 0
                                           AND ps.pay_date BETWEEN ISNULL(@Pcheckdate_From, ps.pay_date) AND ISNULL(@Pcheckdate_To, ps.pay_date)) AS tcg
                        GROUP  BY
                         eor_employee_id,
                         pay_sheet_id) earnings ON mykeys.pay_sheet_id = earnings.pay_sheet_id
                                                   AND mykeys.eor_employee_id = earnings.eor_employee_id) tot

      SELECT *
      FROM   #treport
      ORDER  BY
        CASE @Psortby
          WHEN 'Last Name' THEN
            clname
          WHEN 'Employee #' THEN
            cempno
          WHEN 'Bank # + Check #' THEN
            cbankno
          WHEN 'Bank # + Employee #' THEN
            cbankno
          WHEN 'Bank # + Last Name' THEN
            cbankno
          WHEN 'Dept # + Employee #' THEN
            cdeptno
          WHEN 'Dept # + Last Name' THEN
            cdeptno
          ELSE
            cbankno
        END ASC,
        CASE @Psortby
          WHEN 'Last Name' THEN
            clname
          WHEN 'Employee #' THEN
            cempno
          WHEN 'Bank # + Check #' THEN
            cchkno
          WHEN 'Bank # + Employee #' THEN
            cempno
          WHEN 'Bank # + Last Name' THEN
            clname
          WHEN 'Dept # + Employee #' THEN
            cempno
          WHEN 'Dept # + Last Name' THEN
            clname
          ELSE
            cchkno
        END ASC

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
  END 
