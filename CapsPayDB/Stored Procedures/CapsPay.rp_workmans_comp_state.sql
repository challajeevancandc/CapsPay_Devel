SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_workmans_comp_state] @pWorkState      VARCHAR(50),
                                               @pRadioButton    VARCHAR(50),
                                               @pClient_from    VARCHAR(50),
                                               @pClient_to      VARCHAR(50),
                                               @pProject_from   VARCHAR(50),
                                               @pProject_to     VARCHAR(50),
                                               @pCheckDate_from VARCHAR(50),
                                               @pCheckDate_to   VARCHAR(50),
                                               @pPrintParams    VARCHAR(1),
                                               @peor            VARCHAR(50),
                                               @pUserId         VARCHAR(50)
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns cost codes
      --
      -- Params:     
      --
      --	Test
      /*
      rp_workmans_comp_state
      NULL, --  pWorkState VARCHAR(50),
      NULL, --  pRadioButton VARCHAR(50),
      NULL, --  pClient_from VARCHAR(50),
      NULL, --  pClient_to VARCHAR(50),
      NULL, --  pProject_from VARCHAR(50),
      NULL, --  pProject_to VARCHAR(50),
      '2014-01-01', --  pCheckDate_from VARCHAR(50),
      '2014-01-02', --  pCheckDate_to VARCHAR(50),
      1, --  pPrintParams VARCHAR(1),
      1, --  peor VARCHAR(50),
      6737 --  pUserId VARCHAR(50) 
      */
      DECLARE @SWGV_reportTitle VARCHAR(100)
      DECLARE @SWGV_pResState VARCHAR(50)
      DECLARE @SWGV_corp_name VARCHAR(100)
	  DECLARE @Sql NVARCHAR(MAX)

      IF isnull(@peor, '') = '57' -- running from CR (dev mode)
        BEGIN
            SET @pWorkState = 'WA'
            SET @pRadioButton = 'WorkState'
            SET @pClient_from = NULL
            SET @pProject_from = NULL
            SET @pCheckDate_from = '2014-06-01'
            SET @pCheckDate_to = '2014-06-30'
            SET @peor = 3
            SET @pUserId = 1779
        END

      --
      --	temp tables and variables
      --
      --IF OBJECT_ID('tempdb..#tmpRes') IS NOT NULL
      --  DROP TABLE #tmpRes

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      SET @SWGV_reportTitle = 'Workmans Compensation Report'

	  CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@pClient_from, ',', ' UNION ALL Select ');

	  CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@pProject_from, ',', ' UNION ALL Select ');


      -- migration 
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
           emp_no             VARCHAR(50),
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

      CREATE TABLE #tResult
        (
           cstate        VARCHAR(50),
           cstatename    VARCHAR(50),
           period_from   VARCHAR(50),
           period_to     VARCHAR(50),
           cempno        VARCHAR(50),
           cwccode       VARCHAR(50),
           cdescript     VARCHAR(50),
           cempname      VARCHAR(50),
           cfedid        VARCHAR(50),
           cempyco       VARCHAR(50),
           nunits        DECIMAL(18, 2),
           cP001col      VARCHAR(50),
           cP005col      VARCHAR(50),
           cP010col      VARCHAR(50),
           cP015col      VARCHAR(50),
           cP020col      VARCHAR(50),
           nP001paid     DECIMAL(18, 2),
           nP005paid     DECIMAL(18, 2),
           nP010paid     DECIMAL(18, 2),
           nP015paid     DECIMAL(18, 2),
           nP020paid     DECIMAL(18, 2),
           reportTitle   VARCHAR(50),
           parameters    VARCHAR(1000),
           eor_corp_name VARCHAR(50)
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @peor IS NULL
        BEGIN
            SELECT *
            FROM   #tResult

            RETURN
        END

      SET @SWGV_pResState = NULL

      -- pWCCode_from,
      -- pWCCode_to,
      -- ** inv date
      -- ** inv date
      IF @pRadioButton = 'ResidenceState'
        BEGIN
            SET @SWGV_pResState = @pWorkState
            SET @pWorkState = NULL
        END

      SET @SWGV_corp_name = (SELECT Corp_Name
                             FROM   CapsPay.Aa_Eor
                             WHERE  Eor_Id = @peor
                                    AND Is_Deleted = 0)

      --
      --  call common WC routine
      --
      EXECUTE CapsPay.rp_workmans_comp_common		
    @pWorkState,		
    @SWGV_pResState,	
    @pClient_from,			
    @pClient_to,			
    @pProject_from,			
    @pProject_to,	
    NULL,		--	@P_WCCode_From
    NULL,		--	@P_WCCode_To
    @pCheckDate_from,		--	@P_Invoice_Date_From 
    @pCheckDate_to,		--	@P_Invoice_Date_To
    @pPrintParams,	
    @peor,	
    @pUserId	

      INSERT INTO #tResult
                  (cstate,
                   cstatename,
                   period_from,
                   period_to,
                   cempno,
                   cwccode,
                   cdescript,
                   cempname,
                   cfedid,
                   cempyco,
                   nunits,
                   cP001col,
                   cP005col,
                   cP010col,
                   cP015col,
                   cP020col,
                   nP001paid,
                   nP005paid,
                   nP010paid,
                   nP015paid,
                   nP020paid,
                   reportTitle,
                   parameters,
                   eor_corp_name)
      SELECT #tmpRes.state,
             #tmpRes.state,
             format(CONVERT(DATE, @pCheckDate_from), 'MM/dd/yyyy'),
             format(CONVERT(DATE, @pCheckDate_to), 'MM/dd/yyyy'),
             #tmpRes.emp_no,
             #tmpRes.wc_code,
             MAX(#tmpRes.wc_code_descript) AS wc_code_descript,
             #tmpRes.emp_name,
             #tmpRes.fedid,
             MAX(#tmpRes.empyco) AS empyco,
             SUM(#tmpRes.nunits) AS nunits,
             'Reg Dol' AS col1_label,
             '1.5 Dol' AS col2_label,
             '2.0 Dol' AS col3_label,
             '3.0 Dol' AS col4_label,
             'Other Dol' AS col5_label,
             SUM(#tmpRes.reg_pay) AS reg_pay,
             SUM(#tmpRes.ot15_pay) AS ot15_pay,
             SUM(#tmpRes.ot20_pay) AS ot20_pay,
             SUM(#tmpRes.ot30_pay) AS ot30_pay,
             SUM(#tmpRes.other_pay) AS other_pay,
             @SWGV_reportTitle,
             MAX(#tmpRes.parameters) AS parameters,
             @SWGV_corp_name AS eor_corp_name
      FROM   #tmpRes
      GROUP  BY
        #tmpRes.state,
        #tmpRes.emp_no,
        #tmpRes.wc_code,
        #tmpRes.emp_name,
        #tmpRes.fedid
      ORDER  BY
        #tmpRes.emp_no

      SELECT *
      FROM   #tResult

      IF OBJECT_ID('tempdb..#tmpRes') IS NOT NULL
        DROP TABLE #tmpRes

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult
  END 
GO
