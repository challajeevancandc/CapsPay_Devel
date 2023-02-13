SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_employee_worked_by_state_inquiry_list] @P_Eor_Employee_Id INT,
                                                                       @P_Office_Id       INT,
                                                                       @P_Work_State      VARCHAR(5),
                                                                       @P_All_Chk_Dates   BIT,
                                                                       @P_Chk_Date_From   DATE,
                                                                       @P_Chk_Date_To     DATE,
                                                                       @P_All_Work_Dates  BIT,
                                                                       @P_Work_Date_From  DATE,
                                                                       @P_Work_Date_To    DATE,
                                                                       @P_Order_By        VARCHAR(100),
                                                                       @P_Consolidated_By VARCHAR(2),--1 Show Daily Totals, 2 Show Weekly totals
                                                                       @P_Week_Start_Day  INT,--1 Saturday, 2 Sunday
                                                                       @P_Pageoffset      SMALLINT,
                                                                       @P_Pagelimit       SMALLINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(4000);

      IF OBJECT_ID('tempdb..#tmp_pre_result') IS NOT NULL
        DROP TABLE #tmp_pre_result

      IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
        DROP TABLE #tmp_result

      IF OBJECT_ID('tempdb..#tmp_emp_keys') IS NOT NULL
        DROP TABLE #tmp_emp_keys

      CREATE TABLE #tmp_pre_result
        (
           ssn                  VARCHAR(10),
           startofweek          DATE,
           endofweek            DATE,
           workstartdate        DATE,
           workenddate          DATE,
           workdays             INT,
           workstate            VARCHAR(2),
           payunits             DECIMAL(9, 2),
           grossamount          DECIMAL(20, 6),
           taxablegross         DECIMAL(20, 6),
           nontaxablegross      DECIMAL(20, 6),
           checknumbersassigned TINYINT,
           isadjustment         TINYINT
        )

      CREATE TABLE #tmp_result
        (
           ssn                  VARCHAR(10),
           workstartdate        DATE,
           workenddate          DATE,
           workdays             INT,
           workstate            VARCHAR(2),
           payunits             DECIMAL(9, 2),
           grossamount          DECIMAL(20, 2),
           taxablegross         DECIMAL(20, 2),
           nontaxablegross      DECIMAL(20, 2),
           checknumbersassigned TINYINT,
           isadjustment         TINYINT,
           offsetrecordscount   INT,
           detail_type          VARCHAR(15),
           id                   INT IDENTITY
        )

      INSERT INTO #tmp_pre_result
                  (ssn,
                   startofweek,
                   endofweek,
                   workstartdate,
                   workenddate,
                   workdays,
                   workstate,
                   payunits,
                   grossamount,
                   taxablegross,
                   nontaxablegross,
                   checknumbersassigned,
                   isadjustment)
      --Gross
      SELECT ssn,
             startofweek,
             endofweek,
             workstartdate,
             workenddate,
             --COUNT(DISTINCT workstartdate) AS workDays,
             SUM(workdays) AS workDays,
             workstate,
             SUM(payunits) AS payUnits,
             ROUND(SUM(grossamount), 2) AS grossAmount,
             ROUND(SUM(taxablegross), 2) AS taxableGross,
             ROUND(SUM(nontaxablegross), 2) AS nonTaxableGross,
             MAX(checknumbersassigned),
             MAX(isadjustment)
      FROM   (SELECT          COALESCE(emp_m.ssn, 0) AS ssn,
                              CASE
                                WHEN DATEPART(Dw, tcg.work_start_date) >= @P_Week_Start_Day THEN
                                  DATEADD(Day, -DATEPART(Dw, tcg.work_start_date) + @P_Week_Start_Day, tcg.work_start_date)
                                ELSE
                                  DATEADD(Day, -6, tcg.work_start_date)
                              END AS startOfWeek,
                              CASE
                                WHEN DATEPART(Dw, tcg.work_start_date) >= @P_Week_Start_Day THEN
                                  DATEADD(Day, 6, DATEADD(Day, -DATEPART(Dw, tcg.work_start_date) + @P_Week_Start_Day, tcg.work_start_date))
                                ELSE
                                  DATEADD(Day, 6, DATEADD(Day, -6, tcg.work_start_date))
                              END AS endOfWeek,
                              tcg.work_start_date AS workStartDate,
                              tcg.work_end_date AS workEndDate,
                              1 + (DATEDIFF(Day, Tcg.work_start_date, tcg.work_end_date)) AS workDays,
                              isnull(tcg.work_state, loc.loc_state) AS workState,
                              SUM(CASE
                                    WHEN tcg.is_expense = 0 THEN
                                      tcg.g_hours
                                    ELSE
                                      0
                                  END) AS payUnits,
                              SUM(tcg.g_gross) AS grossAmount,
                              SUM(CASE
                                    WHEN tcg.is_taxable = 1 THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END) AS taxableGross,
                              SUM(CASE
                                    WHEN tcg.is_taxable = 0 THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END) AS nonTaxableGross,
                              COALESCE(ig.is_check_numbers_assigned, 0) AS checkNumbersAssigned,
                              CASE
                                WHEN pb.batch_type = 'Adjustment'
                                      OR pb.batch_type = 'Reissue-Checks' THEN
                                  1
                                ELSE
                                  0
                              END AS isAdjustment
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                               AND tch.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              --LEFT JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
              --                                                        AND proj_loc.is_deleted = 0
              INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tcg.location_id, tch.location_id)
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                        AND inv.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                             AND ig.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
              WHERE           tcg.is_deleted = 0
                              AND emp.eor_employee_id = @P_Eor_Employee_Id
                              AND (@P_Work_State IS NULL
                                    OR @P_Work_State = isnull(tcg.work_state, loc.loc_state))
                              AND (@P_Office_Id IS NULL
                                    OR @P_Office_Id = COALESCE(pb.invoice_office_id, 0))
                              AND (@P_All_Work_Dates = 1
                                    OR (COALESCE(tcg.work_start_date, '') >= @P_Work_Date_From
                                        AND (COALESCE(Tcg.work_end_date, '') <= @P_Work_Date_To)))
                              AND (@P_All_Chk_Dates = 1
                                    OR (COALESCE(ig.pay_date, '') BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                              AND ps.check_number IS NOT NULL
                              AND ig.is_sent_to_accounting = 1
              GROUP           BY
                COALESCE(emp_m.ssn, 0),
                tcg.work_start_date,
                Tcg.work_end_date,
                1 + (DATEDIFF(Day, Tcg.work_start_date, tcg.work_end_date)),
                isnull(tcg.work_state, loc.loc_state),
                COALESCE(ig.is_check_numbers_assigned, 0),
                CASE
                  WHEN pb.batch_type = 'Adjustment'
                        OR pb.batch_type = 'Reissue-Checks' THEN
                    1
                  ELSE
                    0
                END
              UNION ALL
              --Expenses
              SELECT          COALESCE(emp_m.ssn, 0) AS ssn,
                              CASE
                                WHEN DATEPART(Dw, tce.expense_date) >= @P_Week_Start_Day THEN
                                  DATEADD(Day, -DATEPART(Dw, tce.expense_date) + @P_Week_Start_Day, tce.expense_date)
                                ELSE
                                  DATEADD(Day, -6, tce.expense_date)
                              END AS startOfWeek,
                              CASE
                                WHEN DATEPART(Dw, tce.expense_date) >= @P_Week_Start_Day THEN
                                  DATEADD(Day, 6, DATEADD(Day, -DATEPART(Dw, tce.expense_date) + @P_Week_Start_Day, tce.expense_date))
                                ELSE
                                  DATEADD(Day, 6, DATEADD(Day, -6, tce.expense_date))
                              END AS endOfWeek,
                              tce.expense_date AS workStartDate,
                              tce.expense_date AS workEndDate,
                              1 AS workDays,
                              isnull(loc.loc_state, tce.work_state) AS workState,
                              SUM(iif(tce.is_expense = 0, tce.expense_quantity, 0)) AS payUnits,
                              SUM(tce.expense_amount) AS grossAmount,
                              SUM(CASE
                                    WHEN tce.is_taxable = 1 THEN
                                      tce.expense_amount
                                    ELSE
                                      0
                                  END) AS taxableGross,
                              SUM(CASE
                                    WHEN tce.is_taxable = 0 THEN
                                      tce.expense_amount
                                    ELSE
                                      0
                                  END) AS nonTaxableGross,
                              COALESCE(ig.is_check_numbers_assigned, 0) AS checkNumbersAssigned,
                              CASE
                                WHEN pb.batch_type = 'Adjustment'
                                      OR pb.batch_type = 'Reissue-Checks' THEN
                                  1
                                ELSE
                                  0
                              END AS isAdjustment
              FROM            CapsPay.vw_tc_expense tce
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Su_Location loc ON loc.location_id = isnull(tce.location_id, tch.location_id)
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                        AND inv.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                             AND ig.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
              WHERE           tce.is_deleted = 0
                              AND emp.eor_employee_id = @P_Eor_Employee_Id
                              AND (@P_Work_State IS NULL
                                    OR @P_Work_State = isnull(loc.loc_state, tce.work_state))
                              AND (@P_Office_Id IS NULL
                                    OR @P_Office_Id = COALESCE(pb.invoice_office_id, 0))
                              AND (@P_All_Work_Dates = 1
                                    OR (COALESCE(tce.expense_date, '') BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
                              AND (@P_All_Chk_Dates = 1
                                    OR (COALESCE(ig.pay_date, '') BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                              AND ps.check_number IS NOT NULL
                              AND ig.is_sent_to_accounting = 1
              GROUP           BY
                COALESCE(emp_m.ssn, 0),
                tce.expense_date,
                isnull(loc.loc_state, tce.work_state),
                COALESCE(ig.is_check_numbers_assigned, 0),
                CASE
                  WHEN pb.batch_type = 'Adjustment'
                        OR pb.batch_type = 'Reissue-Checks' THEN
                    1
                  ELSE
                    0
                END
              UNION ALL
              --Other Pay
              SELECT          COALESCE(emp_m.ssn, 0) AS ssn,
                              CASE
                                WHEN DATEPART(Dw, tco.other_pay_date) >= @P_Week_Start_Day THEN
                                  DATEADD(Day, -DATEPART(Dw, tco.other_pay_date) + @P_Week_Start_Day, tco.other_pay_date)
                                ELSE
                                  DATEADD(Day, -6, tco.other_pay_date)
                              END AS startOfWeek,
                              CASE
                                WHEN DATEPART(Dw, tco.other_pay_date) >= @P_Week_Start_Day THEN
                                  DATEADD(Day, 6, DATEADD(Day, -DATEPART(Dw, tco.other_pay_date) + @P_Week_Start_Day, tco.other_pay_date))
                                ELSE
                                  DATEADD(Day, 6, DATEADD(Day, -6, tco.other_pay_date))
                              END AS endOfWeek,
                              tco.other_pay_date AS workStartDate,
                              tco.other_pay_date AS workEndDate,
                              1 AS workDays,
                              isnull(tco.work_state, loc.loc_state) AS workState,
                              SUM(iif(tco.is_expense = 0, tco.other_pay_quantity, 0)) AS payUnits,
                              SUM(tco.other_pay_total_gross) AS grossAmount,
                              SUM(CASE
                                    WHEN tco.is_taxable = 1 THEN
                                      tco.other_pay_total_gross
                                    ELSE
                                      0
                                  END) AS taxableGross,
                              SUM(CASE
                                    WHEN tco.is_taxable = 0 THEN
                                      tco.other_pay_total_gross
                                    ELSE
                                      0
                                  END) AS nonTaxableGross,
                              COALESCE(ig.is_check_numbers_assigned, 0) AS checkNumbersAssigned,
                              CASE
                                WHEN pb.batch_type = 'Adjustment'
                                      OR pb.batch_type = 'Reissue-Checks' THEN
                                  1
                                ELSE
                                  0
                              END AS isAdjustment
              FROM            CapsPay.vw_Tc_Other_Pay tco
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Su_Location loc ON loc.location_id = tch.location_id
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                        AND inv.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                             AND ig.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
              WHERE           tco.is_deleted = 0
                              AND emp.eor_employee_id = @P_Eor_Employee_Id
                              AND (@P_Work_State IS NULL
                                    OR @P_Work_State = isnull(tco.work_state, loc.loc_state))
                              AND (@P_Office_Id IS NULL
                                    OR @P_Office_Id = COALESCE(pb.invoice_office_id, 0))
                              AND (@P_All_Work_Dates = 1
                                    OR (COALESCE(tco.other_pay_date, '') BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
                              AND (@P_All_Chk_Dates = 1
                                    OR (COALESCE(ig.pay_date, '') BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                              AND ps.check_number IS NOT NULL
                              AND ig.is_sent_to_accounting = 1
              GROUP           BY
                COALESCE(emp_m.ssn, 0),
                tco.other_pay_date,
                isnull(tco.work_state, loc.loc_state),
                COALESCE(ig.is_check_numbers_assigned, 0),
                CASE
                  WHEN pb.batch_type = 'Adjustment'
                        OR pb.batch_type = 'Reissue-Checks' THEN
                    1
                  ELSE
                    0
                END) AS a
      GROUP  BY
        ssn,
        startofweek,
        endofweek,
        workstartdate,
        workenddate,
        workstate

    SET @P_Order_By = isnull(@P_Order_By, 'workStartDate')
	SET @Sql = iif(@P_Consolidated_By = 1, 'Insert Into #tmp_result Select ssn,workstartdate,workenddate,Count(distinct workstartdate) as workdays,workstate,SUM(payunits) AS payUnits,SUM(grossamount) AS grossAmount,SUM(taxablegross) AS taxableGross,SUM(nontaxablegross) AS nonTaxableGross,max(checkNumbersAssigned),max(isAdjustment),null as offsetRecordsCount, ''01-details'' as detail_type From #tmp_pre_result GROUP  BY ssn, workstartdate,workenddate,workstate ORDER BY '
								+ @P_Order_By + ' OFFSET '
								+ CONVERT(VARCHAR, @P_Pageoffset)
								+ ' ROWS FETCH NEXT '
								+ CONVERT(VARCHAR, @P_Pagelimit)
								+ ' ROWS ONLY', 'Insert Into #tmp_result Select ssn,
			MIN(workstartdate) as workstartdate,
			MAX(workenddate) as workenddate,
			COUNT(distinct workstartdate) as workdays,
			workstate,SUM(payunits) AS payUnits,
			SUM(grossamount) AS grossAmount,
			SUM(taxablegross) AS taxableGross,
			SUM(nontaxablegross) AS nonTaxableGross,
			MAX(checkNumbersAssigned) AS checkNumbersAssigned ,
			MAX(isAdjustment) AS isAdjustment,
			NULL as offsetRecordsCount, 
			''01-details'' as detail_type
			 From #tmp_pre_result GROUP  BY ssn, 
	startofweek,endofweek,workstate ORDER BY '
												+ @P_Order_By + ' OFFSET '
												+ CONVERT(VARCHAR, @P_Pageoffset)
												+ ' ROWS FETCH NEXT '
												+ CONVERT(VARCHAR, @P_Pagelimit)
												+ ' ROWS ONLY') 


      PRINT @Sql

      EXEC sp_executesql
        @Sql

      DECLARE @Tot_Workdays BIGINT

      SELECT @Tot_Workdays = SUM(workdays)
      FROM   #tmp_result

      INSERT INTO #tmp_result
      SELECT '' AS ssn,
             '' AS workStartDate,
             '' AS workEndDate,
             @Tot_Workdays AS workDays,
             '' AS workState,
             SUM(payunits) AS payUnits,
             SUM(grossamount) AS grossAmount,
             SUM(taxablegross) AS taxableGross,
             SUM(nontaxablegross) AS nonTaxableGross,
             0 AS checkNumbersAssigned,
             0 AS isAdjustment,
             iif(@P_Consolidated_By = 2, COUNT(DISTINCT startofweek), COUNT(*)) AS offsetRecordsCount,
             '02-Totals' AS detail_type
      FROM   #tmp_pre_result

      SELECT *
      FROM   #tmp_result
      ORDER  BY
        id
  END

Go 
