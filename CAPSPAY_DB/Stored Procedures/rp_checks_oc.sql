SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO



CREATE PROCEDURE CapsPay.[rp_checks_oc] @pCombo          VARCHAR(50),-- Report Status: cancelled, outstanding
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
										@pCheckType      VARCHAR(50),-- Check Type: Computer, All, or Direct Deposit
										@pSortBy         VARCHAR(50),-- Sort by
										@peor            BIGINT,-- peor
										@pUserId         BIGINT,-- User running report
										@pPrintParams    SMALLINT -- Report parameters
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @SWGV_paramStr VARCHAR(8000)

      IF isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @pCombo = 'Cancelled'
            SET @pSSN_from = NULL
            SET @pSSN_to = NULL
            SET @pWComp_from = 'CREW'
            SET @pWComp_to = 'CREW'
            SET @pBank_from = NULL
            SET @pBank_to = NULL
            SET @pCheck_from = NULL
            SET @pCheck_to = NULL
            SET @pCheckDate_from = '2015-10-01'
            SET @pCheckDate_to = '2015-12-31'
            SET @pCheckType = 'C'
            SET @pSortBy = 'Last Name'
            SET @peor = 1
            SET @pUserId = 8
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @SWGV_paramStr = ''

      IF @peor IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Corp: ', (SELECT corp_name
                                                               FROM   CapsPay.Aa_eor
                                                               WHERE  Eor_Id = @peor), ';    ')

      IF @pCombo IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Check Status: ', @pCombo)
      ELSE
        SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')

      IF @pSSN_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'SSN #: ', @pSSN_from)

            IF @pSSN_to IS NOT NULL
               AND @pSSN_to != @pSSN_from
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pSSN_to, ';    ')
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')
        END

      IF @pBank_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Bank #: ', @pBank_from)

            IF @pBank_to IS NOT NULL
               AND @pBank_to != @pBank_from
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pBank_to, ';    ')
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')
        END

      IF @pWComp_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'WComp #: ', @pWComp_from)

            IF @pWComp_to IS NOT NULL
               AND @pWComp_to != @pWComp_from
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pWComp_to, ';    ')
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')
        END

      IF @pCheck_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Check #: ', @pCheck_from)

            IF @pCheck_to IS NOT NULL
               AND @pCheck_to != @pCheck_from
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pCheck_to, ';    ')
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr + 'Check Date: ', format(CAST(@pCheckDate_from AS DATE), 'MM/dd/yyyy'))

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', format(CAST(@pCheckDate_to AS DATE), 'MM/dd/yyyy')
                                                                  + ';    ')
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')
        END

      IF @pCheckType IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'CheckType: ', @pCheckType)
      ELSE
        SET @SWGV_paramStr =concat(@SWGV_paramStr, ';    ')

      IF @pSortBy IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Sort By: ', @pSortBy)
      ELSE
        SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      CREATE TABLE #treport
        (
           xsortby        VARCHAR(30),
           cbankno        VARCHAR(20),
           cchkno         VARCHAR(20),
           cempno         VARCHAR(20),
           clname         VARCHAR(50),
           cfname         VARCHAR(50),
           cdeptno        VARCHAR(15),
           cchktype       VARCHAR(1),
           dcheckclear    DATETIME,
           dcheck         DATETIME,
           nchkamt        DECIMAL(28,2),
           cdeptname      VARCHAR(30),
           cbankname      VARCHAR(35),
           cbankacc       VARCHAR(20),
           cdescript      VARCHAR(35),
           cdeptype       VARCHAR(10),
           -- additional columns for AM variables
           AM_cReportUser VARCHAR(100),
           AM_cCompany    VARCHAR(100),
           AM_cTitle      VARCHAR(100),
           paramStr       VARCHAR(255),
           am_ndetail     SMALLINT,
           am_sortno      SMALLINT
        )

      INSERT INTO #treport
                  (xsortby,
                   cbankno,
                   cchkno,
                   cempno,
                   clname,
                   cfname,
                   cdeptno,
                   cchktype,
                   dcheckclear,
                   dcheck,
                   nchkamt,
                   cdeptname,
                   cbankname,
                   cbankacc,
                   cdescript,
                   cdeptype,
                   AM_cReportUser,
                   AM_cCompany,
                   AM_cTitle,
                   paramStr,
                   am_ndetail,
                   am_sortno)
      SELECT DISTINCT
             @pSortBy,
             bank.bank_no,
             pspa.check_number,
             em.am_employee_num,
             mast.last_name,
             mast.first_name,
             clc.wcomp_type_code cdeptno,
             pspa.payment_type,
             pspa.cleared_datetime,
             psps.pay_date,
             pspa.amount,
             NULL AS cdeptname,
             bank.bank_name,
             bank.bank_account,
             NULL AS cdescript,
             NULL AS cdepttype,
             isnull(CONVERT(VARCHAR, [user].first_Name), '')
             + ' '
             + isnull(CONVERT(VARCHAR, [user].last_name), '') AS AM_cReportUser,
             eor.corp_name AS AM_cCompany,
             CASE @pCombo
               WHEN 'Cancelled' THEN
                 'Cancelled Checks Report'
               WHEN 'Outstanding' THEN
                 'Outstanding Checks Report'
               ELSE
                 'Cancelled Checks Reports'
             END AS AM_cTitle,
             CASE
               WHEN isnull(@pPrintParams, 1) = 1 THEN
                 @SWGV_paramStr
               ELSE
                 ''
             END AS paramStr,
             1,
             1
      FROM   CapsPay.Ps_Payment pspa
             INNER JOIN CapsPay.Ps_Pay_Sheet psps ON psps.Pay_Sheet_Id = pspa.Pay_Sheet_Id
                                             AND psps.Is_Deleted = 0
                                             AND pspa.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee eorem ON eorem.Eor_Employee_Id = psps.Eor_Employee_Id
                                                 AND eorem.Is_Deleted = 0
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast		on eorem.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Em_Employee em ON eorem.Eor_Employee_Id = em.Eor_Employee_Id
                                          AND em.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group prig ON prig.Invoice_Group_Id = psps.Invoice_Group_Id
             INNER JOIN CapsPay.Cl_Project clp ON prig.Project_Id = clp.Project_Id
                                          AND clp.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client clc ON clp.Client_Id = clc.Client_Id
                                         AND clc.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = prig.Eor_Id
             LEFT JOIN CapsPay.Aa_Bank bank	ON prig.Bank_Id = bank.Bank_Id
             LEFT JOIN CapsPay.Sys_Security_User [user] ON [user].Security_User_Id = @pUserId
                                                   AND [user].Is_Deleted = 0
      WHERE  prig.Eor_Id = @peor
             AND pspa.payment_status = CASE isnull(@pCombo, 'Cancelled')
                                         WHEN 'Cancelled' THEN
                                           'C'
                                         WHEN 'Outstanding' THEN
                                           ''
                                         ELSE
                                           NULL
                                       END
             AND psps.pay_date BETWEEN isnull(@pCheckDate_from, psps.pay_date) AND isnull(@pCheckDate_to, psps.pay_date)
             AND bank.bank_no BETWEEN isnull(@pBank_from, bank.bank_no) AND isnull(@pBank_to, bank.bank_no)
             AND mast.SSN BETWEEN isnull(@pSSN_from, mast.SSN) AND isnull(@pSSN_to, mast.SSN)
             AND pspa.payment_type = CASE isnull(@pCheckType, 'C')
                                       WHEN 'C' THEN
                                         'C'
                                       WHEN 'D' THEN
                                         'D'
                                       ELSE
                                         pspa.payment_type
                                     END

      SELECT *
      FROM   #treport
      ORDER  BY
        CASE @pSortBy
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
        CASE @pSortBy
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














