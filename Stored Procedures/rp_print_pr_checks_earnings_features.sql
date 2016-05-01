SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[rp_print_pr_checks_earnings_features] @pid_paysheet                 VARCHAR(50),
                                                              @pseparate_expense_check_flag INT,
                                                              @pvoid_status                 INT,
                                                              @preturn_rows                 BIGINT,
                                                              @pcheck_page                  BIGINT
AS
    SPROC:

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns earnings data for payroll checks - for features clients 
      --
      -- Params:     
      --
      -- Test:        
      --	CALL rp_print_pr_checks_earnings_features (703809, NULL, NULL, NULL, NULL);
      --		
      -- History:	
      --		7/22/2014 - Manus - Created SP
      --			--2404 - based on ...earnings routine, changed for Features; add emplr-paid benefits
      -- --------------------------------------------------------------------------------
      -- set pid_paysheet = 703810;
      DECLARE @SWGV_rownum VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_check_page VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_return_rows VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_offset VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_sql VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWV_BinStr VARCHAR(8000) --VARCHAR(4000)
      IF @pid_paysheet IS NULL
        SET @pid_paysheet = 0;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #tAccrual

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tNewWorking') IS NOT NULL
        DROP TABLE #tNewWorking

      IF OBJECT_ID('tempdb..#tNewWorking2') IS NOT NULL
        DROP TABLE #tNewWorking2

      IF OBJECT_ID('tempdb..#tOutput') IS NOT NULL
        DROP TABLE #tOutput

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tAccrual
        (
           idtable             INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           row_num             INT
        )

      CREATE TABLE #tWorking
        (
           idpay_sheet              BIGINT,
           idpay_card_gross         BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               BIGINT,
           earnings_description     VARCHAR(50),
           TK1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(50),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(18, 6),
           earnings_amount          DECIMAL(18, 2),
           client_check_stub_detail VARCHAR(15),
           ideor                    BIGINT,
           idCost_group             BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20)
        )

      CREATE TABLE #tNewWorking
        (
           idRow                BIGINT DEFAULT NULL,
           idpay_sheet          BIGINT DEFAULT NULL,
           tx_type              VARCHAR(1) NOT NULL DEFAULT '',
           rowNum               INT NOT NULL DEFAULT '0',
           union_id             VARCHAR(100) NOT NULL DEFAULT '',
           contract_name        VARCHAR(100) NOT NULL DEFAULT '',
           fringe               VARCHAR(100) NOT NULL DEFAULT '',
           display_rate         DECIMAL(18, 4) DEFAULT NULL,
           rate_type            VARCHAR NOT NULL DEFAULT '',
           earnings_description VARCHAR(100) DEFAULT NULL,
           rate                 DECIMAL(18, 6) DEFAULT NULL,
           work_dates           VARCHAR(100) DEFAULT NULL,
           units                DECIMAL(38, 2) DEFAULT NULL,
           earnings_amount      DECIMAL(38, 2) DEFAULT NULL,
        )

      CREATE INDEX IX_tNewWorking
        ON #tNewWorking (idpay_sheet, tx_type, rowNum)

      INSERT INTO #tWorking
                  (idpay_sheet,
                   idpay_card_gross,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   sort_order,
                   earnings_description,
                   TK1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   earnings_amount,
                   client_check_stub_detail,
                   ideor,
                   idCost_group,
                   pay_card_gross_tk1_val)
      SELECT     pc_pay_card_gross.idPay_sheet,
                 pc_pay_card_gross.idpay_card_gross,
                 pc_pay_card_gross.work_start_date,
                 pc_pay_card_gross.work_end_date,
                 union_id AS union_number,
                 location.loc_code as work_state,
                 pr_pay_type.sort_order,
                 concat(RTRIM(pc_pay_card_gross.occ_description), '-', pr_pay_type.description) AS earnings_description,
                 --	(CASE WHEN su_tracking_key_set.TK1_name IS NULL OR su_tracking_key_set.TK1_name='' THEN '' ELSE su_tracking_key_set.TK1_name END) AS TK1_name,
                 '' AS tk1_name,
                 --	cc_cost_group_detail.description as tk1_val,
                 '' AS tk1_val,
                 pc_pay_card_gross.pay_units AS units,
                 pc_pay_card_gross.pension_hours AS pen_units,
                 -- 	pc_pay_card_gross.calc_rate AS rate,
                 (CASE
                    WHEN pc_pay_card_gross.scale = 1 THEN
                      pc_pay_card_gross.calc_rate
                    ELSE
                      (pc_pay_card_gross.calc_rate * pc_pay_card_gross.scale)
                  END) AS rate,
                 pc_pay_card_gross.pay_amount AS earnings_amount,
                 cl_client.check_stub_detail AS client_check_stub_detail,
                 pr_invoice_group.ideor,
                 cl_client.idcost_group,
                 pc_pay_card_gross.tk1_val AS pay_card_gross_tk1_val
      FROM       pc_pay_card_gross
      INNER JOIN pc_pay_card ON pc_pay_card.idPay_card = pc_pay_card_gross.idPay_card
                                AND pc_pay_card.Deleted = 0
                                AND pc_pay_card_gross.deleted = 0
      INNER JOIN pa_batch ON pa_batch.idBatch = pc_pay_card.idBatch
                             AND pa_batch.Deleted = 0
      INNER JOIN pr_invoice ON pr_invoice.idInvoice = pa_batch.idInvoice
                               AND pr_invoice.deleted = 0
      INNER JOIN pr_invoice_group ON pr_invoice_group.idInvoice_group = pr_invoice.idInvoice_group
                                     AND pr_invoice_group.deleted = 0
      INNER JOIN cl_project proj ON pa_batch.idProject = proj.idProject
                                    AND proj.Deleted = 0
      INNER JOIN cl_client ON proj.idClient = cl_client.idClient
                              AND cl_client.Deleted = 0
      INNER JOIN pr_pay_type ON pc_pay_card_gross.idPay_type = pr_pay_type.idPay_type
                                AND pr_pay_type.deleted = 0
      LEFT JOIN  su_tracking_key_set ON su_tracking_key_set.idTracking_key_set = cl_client.idTracking_key_set
                                        AND su_tracking_key_set.Deleted = 0
	  LEFT JOIN su_location location ON pc_pay_card_gross.idLocation = location.idLocation
      WHERE      (@pid_paysheet = pc_pay_card_gross.idPay_sheet)
                 AND (@pvoid_status IS NULL
                       OR @pvoid_status = isnull(pc_pay_card.is_void_check, 0))
                 AND (@pseparate_expense_check_flag IS NULL
                       OR (@pseparate_expense_check_flag = 1
                           AND (pc_pay_card_gross.is_expense = 1
                                AND pc_pay_card_gross.is_taxable = 0))
                       OR (@pseparate_expense_check_flag = 0
                           AND NOT (pc_pay_card_gross.is_expense = 1
                                    AND pc_pay_card_gross.is_taxable = 0)))

      --	
      --	aggregate at occ, pay type, rate
      --	
      INSERT #tNewWorking
      SELECT(@SWGV_rownum) AS idRow,
            idpay_sheet,
            'P' AS tx_type,
            0 AS rowNum,
            '' AS union_id,
            '' AS contract_name,
            '' AS fringe,
            CAST(NULL AS DECIMAL(18, 4)) AS display_rate,
            '' AS rate_type,
            earnings_description,
            rate,
            concat(MONTH(MIN(work_start_date)), '/', DATEPART(DAY, MIN(work_start_date)), ' - ', MONTH(MAX(work_end_date)), '/', DATEPART(DAY, MAX(work_end_date))) AS work_dates,
            SUM(isnull(units, 0)) AS units,
            SUM(isnull(earnings_amount, 0)) AS earnings_amount
      FROM   #tWorking
      GROUP  BY
        idpay_sheet,
        earnings_description,
        rate
      ORDER  BY
        idpay_sheet,
        MAX(sort_order),
        earnings_description

      --	employer benefits
      INSERT #tNewWorking
             (idRow,
              idpay_sheet,
              tx_type,
              rowNum,
              union_id,
              contract_name,
              fringe,
              display_rate,
              rate_type,
              earnings_description,
              earnings_amount)
      SELECT    (@SWGV_rownum) AS idRow,
                tcHeader.idpay_sheet,
                'F' AS tx_type,
                0 AS rowNum,
                MAX(unLocal.union_id) AS union_id,
                RTRIM(LTRIM(MAX(cont.contract_name))) AS contract_name,
                MAX(frType.description) AS fringe,
                CASE
                  WHEN MAX(billing.calc_by) = '%' THEN
                    (MAX(billing.fringe_rate) * 100)
                  ELSE
                    MAX(billing.fringe_rate)
                END AS display_rate,
                CASE
                  WHEN MAX(billing.calc_by) = '%' THEN
                    '%'
                  ELSE
                    isnull(MAX(lu.description), MAX(billing.calc_by))
                END AS rate_type,
                concat('$', SUM(isnull(billing.fringe_amount, 0)), ' - ', frType.fringe_sub_type, ' - ', RTRIM(LTRIM(unLocal.description))) AS earnings_description,
                /*	CONCAT(
                		'$',
                		SUM(IFNULL(billing.fringe_amount,0)),
                		' - ',
                		TRIM(cont.contract_name),
                		' ',
                		IF(billing.calc_by = '%','','$'),
                		ROUND(IF(billing.calc_by = '%',(billing.fringe_rate * 100),billing.fringe_rate),4),
                		IF(billing.calc_by = '%','%',''),	
                		' ',
                		frType.description,
                		IF(billing.calc_by = '%','%',IFNULL(lu.description,billing.calc_by)),
                		' ',
                		unLocal.union_id
                		)
                		AS earnings_description,
                */ SUM(isnull(billing.fringe_amount, 0)) AS earnings_amount
      FROM       tc_timecard_header tcHeader
      INNER JOIN pc_pay_card payCard ON tcHeader.idTimecard_header = payCard.idTimecard_header
                                        AND payCard.Deleted = 0
      INNER JOIN tc_fringe billing ON tcHeader.idTimecard_header = billing.idTimecard_header
                                      AND billing.Deleted = 0
      INNER JOIN tc_timecard_day tcDay ON billing.idTimecard_header = tcDay.idTimecard_header
                                          AND billing.idTimecard_day = tcDay.idTimecard_day
                                          AND tcDay.Deleted = 0
      INNER JOIN ps_pay_sheet sheet ON tcHeader.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN fr_fringe_line frLine ON billing.idFr_fringe_line = frLine.idFr_fringe_line
      INNER JOIN fr_fringe_type frType ON frLine.idFr_Fringe_type = frType.idFr_Fringe_type
      INNER JOIN hg_schedule_occupation hgScheduleOcc ON COALESCE(billing.idScheduleOccupation, tcDay.idScheduleOccupation) = hgScheduleOcc.idScheduleOccupation
      INNER JOIN hg_schedule hgSchedule ON hgScheduleOcc.idSchedule = hgSchedule.idSchedule
      INNER JOIN hg_union_contract unCont ON hgSchedule.idUnionContract = unCont.idUnionContract
      INNER JOIN ax_union_local unLocal ON unCont.idUnionlocal = unLocal.idUnionLocal
      INNER JOIN hg_contract cont ON unCont.idContract = cont.idContract
      LEFT JOIN  su_lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                 AND lu.value = billing.calc_by,
                 (SELECT 0 AS SWA_ColAl) r
      WHERE      (@pid_paysheet IS NULL
                   OR @pid_paysheet = tcHeader.idpay_sheet)
                 AND (@pvoid_status IS NULL
                       OR @pvoid_status = isnull(payCard.is_void_check, 0))
                 AND frLine.pay_to_employee = 0
                 AND (is_holiday = 0
                      AND is_vacation = 0)
      GROUP      BY
        tcHeader.idpay_sheet,
        unLocal.description,
        frType.fringe_sub_type
      ORDER      BY
        tcHeader.idpay_sheet,
        earnings_description

      --
      --	cross tab
      --
      SELECT TOP 0 *
      INTO   #tNewWorking2
      FROM   #tNewWorking

      INSERT #tNewWorking2
      SELECT *
      FROM   #tNewWorking

      UPDATE #tNewWorking
      SET    rowNum = (SELECT COUNT(*)
                       FROM   #tNewWorking2 t2
                       WHERE  t2.idPay_sheet = idpay_sheet
                              AND t2.tx_type = tx_type
                              AND t2.idRow <= idRow)

      UPDATE #tNewWorking2
      SET    rowNum = (SELECT COUNT(*)
                       FROM   #tNewWorking t2
                       WHERE  t2.idpay_sheet = idPay_sheet
                              AND t2.tx_type = tx_type
                              AND t2.idRow <= idRow)

      --
      --	new output table with earnings and fringes combined
      --
      SELECT *
      FROM   #tNewWorking;

      SELECT    t1.idpay_sheet,
                COALESCE(t1.rowNum, t2.rowNum) AS rowNum,
                CAST(NULL AS CHAR(50)) AS earnings_description,
                t1.work_dates,
                CAST(NULL AS DECIMAL(18, 6)) AS rate,
                CAST(NULL AS DECIMAL(18, 2)) AS units,
                CAST(NULL AS DECIMAL(18, 2)) AS earnings_amount,
                CAST(NULL AS CHAR(50)) AS fringe_description,
                CAST(0 AS TINYINT) AS is_accrual,
                CAST(0 AS TINYINT) AS accrual_order,
                CAST(NULL AS DATE) AS pay_date,
                CAST(NULL AS VARCHAR(50)) AS work_state1,
                CAST(NULL AS VARCHAR(100)) AS city1,
                CAST(NULL AS DECIMAL(8, 2)) AS hours1,
                CAST(NULL AS VARCHAR(50)) AS work_state2,
                CAST(NULL AS VARCHAR(100)) AS city2,
                CAST(NULL AS DECIMAL(8, 2)) AS hours2,
                CAST(NULL AS VARCHAR(50)) AS work_state3,
                CAST(NULL AS VARCHAR(100)) AS city3,
                CAST(NULL AS DECIMAL(8, 2)) AS hours3
      INTO      #tOutput
      FROM      #tNewWorking t1
      LEFT JOIN #tNewWorking2 t2 ON t1.idpay_sheet = t2.idPay_sheet
                                    AND t1.rowNum = t2.rowNum
      GROUP     BY
        t1.idpay_sheet,
        COALESCE(t1.rowNum, t2.rowNum),
        t1.work_dates

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      UPDATE #tOutput
      SET    earnings_description = t1.earnings_description,
             work_dates = t1.work_dates,
             rate = t1.rate,
             units = t1.units,
             earnings_amount = t1.earnings_amount
      FROM   #tOutput tr,
             #tNewWorking t1
      WHERE  tr.idPay_sheet = t1.idpay_sheet
             AND tr.rowNum = t1.rowNum
             AND t1.tx_type = 'P'

      UPDATE #tOutput
      SET    fringe_description = t1.earnings_description
      FROM   #tOutput tr,
             #tNewWorking t1
      WHERE  tr.idPay_sheet = t1.idpay_sheet
             AND tr.rowNum = t1.rowNum
             AND t1.tx_type = 'F'

      INSERT INTO #tAccrual
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours)
      SELECT     stapd.processeed_history_id AS employee_accrual_id,
                 stapd.work_state,
                 stapd.city,
                 stapd.total_sick_time_availble - stapd.total_sick_time_taken AS hours
      FROM       sick_time_accrual_processed_history_data stapd
      INNER JOIN (SELECT     MAX(processeed_history_id) AS processeed_history_id
                  FROM       sick_time_accrual_processed_history_data stapd
                  INNER JOIN (SELECT     eor_employee_id,
                                         client_id,
                                         work_state,
                                         city,
                                         MAX(last_run_date) AS last_run_date
                              FROM       sick_time_accrual_processed_history_data stapd
                              INNER JOIN dbo.ps_pay_sheet sheet ON sheet.ideor_employee = stapd.eor_employee_id
                              INNER JOIN dbo.pr_invoice_group ig ON ig.idInvoice_group = sheet.idInvoice_group
                                                                    AND ig.idClient = stapd.client_id
                              WHERE      sheet.Deleted = 0
                                         AND ig.Deleted = 0
                                         AND sheet.idpay_sheet = @pid_paysheet
                                         AND stapd.is_eligible = 1
                                         AND stapd.last_run_date <= sheet.pay_date
                              GROUP      BY
                               eor_employee_id,
                               client_id,
                               work_state,
                               city) t1 ON t1.eor_employee_id = stapd.eor_employee_id
                                           AND t1.client_id = stapd.client_id
                                           AND t1.work_state = stapd.work_state
                                           AND t1.city = stapd.city
                                           AND t1.last_run_date = stapd.last_run_date
                  GROUP      BY
                   stapd.eor_employee_id,
                   stapd.client_id,
                   stapd.work_state,
                   stapd.city) t2 ON t2.processeed_history_id = stapd.processeed_history_id;

      UPDATE #tAccrual
      SET    row_num = iif((idTable % 3) != 0, idTable % 3, 3);

      IF EXISTS(SELECT 1
                FROM   #tAccrual)
        BEGIN
            INSERT INTO #tOutput
                        (is_accrual,
                         accrual_order,
                         work_dates)
            SELECT 1,
                   1,
                   ''
            UNION ALL
            SELECT 1,
                   2,
                   '';

            INSERT INTO #tOutput
                        (is_accrual,
                         pay_date,
                         accrual_order,
                         work_dates)
            SELECT 1,
                   pay_date,
                   3,
                   ''
            FROM   ps_pay_sheet
            WHERE  idpay_sheet = @pid_paysheet
        END

      INSERT INTO #tOutput
                  (is_accrual,
                   work_state1,
                   city1,
                   hours1,
                   work_state2,
                   city2,
                   hours2,
                   work_state3,
                   city3,
                   hours3,
                   accrual_order,
                   work_dates)
      SELECT          1,
                      a1.work_state,
                      a1.city,
                      a1.hours,
                      a2.work_state,
                      a2.city,
                      a2.hours,
                      a3.work_state,
                      a3.city,
                      a3.hours,
                      3 + a1.idtable,
                      ''
      FROM            #tAccrual a1
      LEFT OUTER JOIN #taccrual a2 ON a1.idtable = a2.idtable - 1
                                      AND a1.row_num = a2.row_num - 1
      LEFT OUTER JOIN #taccrual a3 ON a1.idtable = a3.idtable - 2
                                      AND a1.row_num = a3.row_num - 2
      WHERE           a1.row_num = 1;

      SET @SWGV_check_page = (CASE
                                WHEN @pcheck_page IS NULL
                                      OR @pcheck_page < 1 THEN
                                  1
                                ELSE
                                  @pcheck_page
                              END)
      SET @SWGV_return_rows = (CASE
                                 WHEN @preturn_rows IS NULL THEN
                                   1000
                                 ELSE
                                   @preturn_rows
                               END)
      SET @SWGV_offset = ((@SWGV_check_page - 1) * @SWGV_return_rows)
      SET @SWGV_sql = concat(
'select idpay_sheet, rowNum, earnings_description, work_dates, rate, units, earnings_amount, fringe_description, is_accrual, pay_date, work_state1, city1, hours1, work_state2, city2, hours2, work_state3, city3, hours3 from #tOutput order by is_accrual, accrual_order, rowNum OFFSET '
, @SWGV_offset, ' ROWS FETCH NEXT ', @SWGV_return_rows, ' ROWS ONLY')
    -- print @SWGV_sql
    SET @SWV_BinStr = @SWGV_sql

    EXECUTE(@SWV_BinStr)

    ----------------------------------------------------------------------------------------------------
    -- Drop Temp tables
    IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
      DROP TABLE #tAccrual

    IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
      DROP TABLE #tWorking

    IF OBJECT_ID('tempdb..#tNewWorking') IS NOT NULL
      DROP TABLE #tNewWorking

    IF OBJECT_ID('tempdb..#tNewWorking2') IS NOT NULL
      DROP TABLE #tNewWorking2

    IF OBJECT_ID('tempdb..#tOutput') IS NOT NULL
      DROP TABLE #tOutput
----------------------------------------------------------------------------------------------------
END



GO
GRANT EXECUTE ON  [dbo].[rp_print_pr_checks_earnings_features] TO [db_executor]
GO
