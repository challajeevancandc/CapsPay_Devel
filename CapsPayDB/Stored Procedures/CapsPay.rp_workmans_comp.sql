SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_workmans_comp] @pWorkState      VARCHAR(50),
                                         @pWCCode_from    VARCHAR(50),
                                         @pWCCode_to      VARCHAR(50),
                                         @pCheckDate_from VARCHAR(50),
                                         @pCheckDate_to   VARCHAR(50),
                                         @pPrintParams    VARCHAR(1),
                                         @peor            VARCHAR(50),
                                         @pUserId         VARCHAR(50)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Report_Title VARCHAR(8000)
	  /*

DECLARE @RC int
DECLARE @pWorkState varchar(50) = 'WA'
DECLARE @pWCCode_from varchar(50)
DECLARE @pWCCode_to varchar(50)
DECLARE @pCheckDate_from varchar(50) = '2016-07-01'
DECLARE @pCheckDate_to varchar(50) = '2016-09-30'
DECLARE @pPrintParams varchar(1) = '1'
DECLARE @peor varchar(50) = '1'
DECLARE @pUserId varchar(50) = '707'

EXECUTE @RC = [DBO].[rp_workmans_comp] 
   @pWorkState
  ,@pWCCode_from
  ,@pWCCode_to
  ,@pCheckDate_from
  ,@pCheckDate_to
  ,@pPrintParams
  ,@peor
  ,@pUserId
GO


	  */
      IF isnull(@peor, '') = '57' -- running from CR (dev mode)
        BEGIN
            SET @pWorkState = 'WA'
            SET @pWCCode_from = NULL
            SET @pWCCode_to = NULL
            SET @pCheckDate_from = '2014-06-01'
            SET @pCheckDate_to = '2014-06-30'
            SET @peor = 3
            SET @pUserId = 1779
        END

      --
      --	temp tables and variables
      --
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tmpRes') IS NOT NULL
        DROP TABLE #tmpRes

      SET @V_Report_Title = 'Workmans Compensation Report'

      CREATE TABLE #tResult
        (
           cwcgrp        VARCHAR(10),
           cgrpdesc      VARCHAR(40),
           lotpremium    SMALLINT,
           cexpacct      VARCHAR(30),
           cliaacct      VARCHAR(30),
           cwccode       VARCHAR(10),
           ccodedesc     VARCHAR(40),
           nrate         DECIMAL(16, 2),
           cstate        VARCHAR(2),
           cempno        VARCHAR(100),
           cempname      VARCHAR(50),
           nhrs          DECIMAL(16, 2),
           nwages        DECIMAL(16, 2),
           nexclot       DECIMAL(16, 2),
           nwchrs        DECIMAL(16, 2),
           nwcwages      DECIMAL(16, 2),
           namount       DECIMAL(16, 2),
           nexwages      DECIMAL(16, 2),
           reportTitle   VARCHAR(50),
           eor_corp_name VARCHAR(50),
           parameters    VARCHAR(1000),
           user_name     VARCHAR(100)
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      -- pResState,
      -- pClient_from,
      -- pClient_to,
      -- pProject_from,
      -- pProject_to,
      -- ** inv date
      -- ** inv date
      IF @peor IS NULL
        BEGIN
            SELECT cwcgrp,
                   cgrpdesc,
                   lotpremium,
                   cexpacct,
                   cliaacct,
                   cwccode,
                   ccodedesc,
                   nrate,
                   cstate,
                   cempno,
                   cempname,
                   nhrs,
                   nwages,
                   nexclot,
                   nwchrs,
                   nwcwages,
                   namount,
                   nexwages,
                   reportTitle,
                   eor_corp_name,
                   parameters,
                   user_name
            FROM   #tResult

            RETURN
        END

      CREATE TABLE #tmpRes
        (
           ideor_employee     VARCHAR(50),
           idPay_card         VARCHAR(50),
           wc_group           VARCHAR(50),
           wc_grp_descript    VARCHAR(50),
           isExcludeOtPremium VARCHAR(50),
           exp_acct           VARCHAR(50),
           liab_acct          VARCHAR(50),
           wc_code            VARCHAR(50),
           wc_code_descript   VARCHAR(50),
           wcRate             DECIMAL(10, 2),
           state              VARCHAR(50),
           emp_no             VARCHAR(100),
           emp_name           VARCHAR(50),
           total_hours        DECIMAL(9, 2),
           total_wages        DECIMAL(18, 2),
           excluded_ot        DECIMAL(18, 2),
           CompableHours      DECIMAL(9, 2),
           CompableAmount     DECIMAL(18, 2),
           wc_billed_on       DECIMAL(18, 2),
           wc_amount          DECIMAL(18, 2),
           fedid              VARCHAR(50),
           empyco             VARCHAR(50),
           nunits             DECIMAL(18, 2),
           col1_label         VARCHAR(50),
           col2_label         VARCHAR(50),
           col3_label         VARCHAR(50),
           col4_label         VARCHAR(50),
           col5_label         VARCHAR(50),
           reg_pay            DECIMAL(18, 2),
           ot15_pay           DECIMAL(18, 2),
           ot20_pay           DECIMAL(18, 2),
           ot30_pay           DECIMAL(18, 2),
           other_pay          DECIMAL(18, 2),
           eor_corp_name      VARCHAR(50),
           parameters         VARCHAR(1000),
           user_name          VARCHAR(50)
        )

      --
      --  call common WC routine
      --
      EXECUTE CapsPay.rp_workmans_comp_common
        @pWorkState,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        @pWCCode_from,
        @pWCCode_to,
        @pCheckDate_from,
        @pCheckDate_to,
        @pPrintParams,
        @peor,
        @pUserId

      INSERT INTO #tResult
                  (cwcgrp,
                   cgrpdesc,
                   lotpremium,
                   cexpacct,
                   cliaacct,
                   cwccode,
                   ccodedesc,
                   nrate,
                   cstate,
                   cempno,
                   cempname,
                   nhrs,
                   nwages,
                   nexclot,
                   nwchrs,
                   nwcwages,
                   namount,
                   nexwages,
                   reportTitle,
                   eor_corp_name,
                   parameters,
                   user_name)
      SELECT #tmpRes.wc_group,
             MAX(#tmpRes.wc_grp_descript) AS wc_grp_descript,
             MAX(#tmpRes.isExcludeOtPremium) AS is_ot_premium,
             #tmpRes.exp_acct,
             #tmpRes.liab_acct,
             #tmpRes.wc_code,
             MAX(#tmpRes.wc_code_descript) AS wc_code_descript,
             MIN(#tmpRes.wcrate) AS rate,
             #tmpRes.state AS state,
             #tmpRes.emp_no,
             #tmpRes.emp_name,
             SUM(#tmpRes.total_hours) AS total_hours,
             SUM(#tmpRes.total_wages) AS total_wages,
             SUM(#tmpRes.excluded_ot) AS excluded_ot,
             SUM(#tmpRes.CompableHours) AS wc_hours,
             SUM(#tmpRes.CompableAmount) AS wc_wages,
             SUM(#tmpRes.wc_amount) AS wc_amount,
             SUM(#tmpRes.total_wages) - SUM(#tmpRes.wc_billed_on) AS excluded_wages,
             @V_Report_Title,
             MAX(#tmpRes.eor_corp_name) AS eor_corp_name,
             MAX(#tmpRes.parameters) AS parameters,
             MAX(#tmpRes.user_name) AS user_name
      FROM   #tmpRes
      GROUP  BY
        #tmpRes.state,
        #tmpRes.wc_group,
        #tmpRes.wc_code,
        #tmpRes.exp_acct,
        #tmpRes.liab_acct,
        #tmpRes.emp_no,
        #tmpRes.emp_name

      SELECT cwcgrp,
             cgrpdesc,
             lotpremium,
             cexpacct,
             cliaacct,
             cwccode,
             ccodedesc,
             nrate,
             cstate,
             cempno,
             cempname,
             nhrs,
             nwages,
             nexclot,
             nwchrs,
             nwcwages,
             namount,
             nexwages,
             reportTitle,
             eor_corp_name,
             parameters,
             user_name
      FROM   #tResult
      ORDER  BY
        cstate,
        cwcgrp,
        cwccode,
        cexpacct,
        cliaacct,
        cempno,
        cempname

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tmpRes') IS NOT NULL
        DROP TABLE #tmpRes
  END 



