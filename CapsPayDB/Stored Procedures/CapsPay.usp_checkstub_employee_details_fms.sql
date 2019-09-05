CREATE PROCEDURE CapsPay.usp_checkstub_employee_details_fms @P_Check_Number BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      CREATE TABLE #tmp_results
        (
           checknumber    BIGINT,
           eorid          TINYINT,
           ssn            VARCHAR(15),
           paydate        DATE,
           clientid       INT,
           projectid      INT,
           updatedby      BIGINT,
           firstname      VARCHAR(50),
           lastname       VARCHAR(50),
           workstartdate  DATE,
           workenddate    DATE,
           taxyear        SMALLINT,
           checkamount    DECIMAL(18, 2),
           checkgross     DECIMAL(20, 6),
           isvoided       VARCHAR(10),
           employeeid     BIGINT,
           paysheetid     BIGINT,
           checkstatus    VARCHAR(50),
           prodconame     VARCHAR(100),
           projecttitle   VARCHAR(50),
           weekendingdate DATE
        );

      IF (@P_Check_Number IS NOT NULL)
        BEGIN
            INSERT INTO #tmp_results
            SELECT     ps.check_number AS checkNumber,
                       ig.eor_id AS eorId,
                       ps.ssn AS ssn,
                       ps.pay_date AS payDate,
                       ig.client_id AS clientId,
                       ig.project_id AS projectId,
                       ps.updated_by AS updatedBy,
                       ps.first_name AS firstName,
                       ps.last_name AS lastName,
                       CONVERT(DATE, NULL) AS workStartDate,
                       CONVERT(DATE, NULL) AS workEndDate,
                       YEAR(ps.pay_date) AS taxYear,
                       ps.net_amount AS checkAmount,
                       0.00 AS checkGross,
                       iif(pp.payment_status = 'V', 'true', 'false') AS isVoided,
                       ps.eor_employee_id AS employeeId,
                       ps.pay_sheet_id AS paySheetId,
                       iif (pp.payment_status IS NULL , '', pp.payment_status)  AS checkStatus,
                       tca.production_company_name AS prodcoName,
                       proj.proj_name AS projectTitle,
                       GETDATE() AS weekEndingDate
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps ON ps.invoice_group_id = ig.invoice_group_id
            INNER JOIN CapsPay.Tc_Timecard_Header AS tch ON tch.pay_sheet_id = ps.pay_sheet_id
            INNER JOIN CapsPay.Tc_Timecard_Gross AS tcg ON tcg.timecard_header_id = tch.timecard_header_id
            INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
            INNER JOIN CapsPay.Cl_Project AS proj ON ig.project_id = proj.project_id
            INNER JOIN CapsPay.Cl_Client AS cl ON cl.client_id = proj.client_id
            INNER JOIN CapsPay.Aa_Tca_Hierarchy AS tca ON tca.cc_prodco = cl.cc_prodco
            WHERE      ps.file_reference_id IS NULL
                       AND ig.is_checks_printed = 1
                       AND ps.is_deleted = 0
                       AND ig.is_deleted = 0
                       AND tch.is_deleted = 0
                       AND tcg.is_deleted = 0
                       AND pp.is_deleted = 0
                       AND ps.check_number = @P_Check_Number
            GROUP      BY
              ps.check_number,
              ig.eor_id,
              ps.ssn,
              ps.pay_date,
              ig.client_id,
              ig.project_id,
              ps.updated_by,
              ps.first_name,
              ps.last_name,
              YEAR(ps.pay_date),
              ps.net_amount,
              iif(pp.payment_status = 'V', 'true', 'false'),
              ps.eor_employee_id,
              ps.pay_sheet_id,
              pp.payment_status,
              tca.production_company_name,
              proj.proj_name;
        END;
      ELSE
        BEGIN
            INSERT INTO #tmp_results
            SELECT     DISTINCT TOP 10000
                       ps.check_number AS checkNumber,
                       ig.eor_id AS eorId,
                       ps.ssn AS ssn,
                       ps.pay_date AS payDate,
                       ig.client_id AS clientId,
                       ig.project_id AS projectId,
                       ps.updated_by AS updatedBy,
                       ps.first_name AS firstName,
                       ps.last_name AS lastName,
                       CONVERT(DATE, NULL) AS workStartDate,
                       CONVERT(DATE, NULL) AS workEndDate,
                       YEAR(ps.pay_date) AS taxYear,
                       ps.net_amount AS checkAmount,
                       0.00 AS checkGross,
                       iif(pp.payment_status = 'V', 'true', 'false') AS isVoided,
                       ps.eor_employee_id AS employeeId,
                       ps.pay_sheet_id AS paySheetId,
                       iif (pp.payment_status IS NULL , '', pp.payment_status)  AS checkStatus,
                       tca.production_company_name AS prodcoName,
                       proj.proj_name AS projectTitle,
                       GETDATE() AS weekEndingDate
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps ON ps.invoice_group_id = ig.invoice_group_id
            INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
            INNER JOIN CapsPay.Cl_Project AS proj ON ig.project_id = proj.project_id
            INNER JOIN CapsPay.Cl_Client AS cl ON cl.client_id = proj.client_id
            INNER JOIN CapsPay.Aa_Tca_Hierarchy AS tca ON tca.cc_prodco = cl.cc_prodco
            WHERE      ps.file_reference_id IS NULL
                       AND (ig.is_checks_printed = 1
                             OR ps.is_override = 1)
                       AND ps.is_deleted = 0
                       AND ig.is_deleted = 0
                       AND pp.is_deleted = 0;

            UPDATE Rs
            SET    rs.workstartdate = a.work_start_date,
                   rs.workenddate = a.work_end_date,
                   rs.weekendingdate = DATEADD(DAY, 7 - DATEPART(WEEKDAY, a.work_end_date), a.work_end_date)
            FROM   #tmp_results rs
                   JOIN (SELECT res.paysheetid,
                                MIN(tcg.work_start_date) AS Work_Start_Date,
                                MAX(tcg.work_end_date) AS Work_End_Date
                         FROM   #tmp_results res
                         JOIN   CapsPay.Tc_Timecard_Header tch ON res.paysheetid = tch.pay_sheet_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                 AND tcg.is_deleted = 0
                         GROUP  BY
                          res.paysheetid) AS a ON a.paysheetid = rs.paysheetid;
        END;

      SELECT *
      FROM   #tmp_results

      SELECT tmp_tcg.pay_sheet_id AS pay_sheet_id,
             SUM(tmp_tcg.pay_amount) AS pay_amount
      INTO   #tmp_gross
      FROM   (SELECT     tcg.g_gross AS pay_amount,
                         res.paysheetid AS pay_sheet_id
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              UNION ALL
              SELECT     tce.expense_amount AS pay_amount,
                         tch.pay_sheet_id
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.Tc_Expense tce (NOLOCK) ON tch.timecard_header_id = tce.timecard_header_id
                                                            AND tce.is_deleted = 0
              WHERE      isnull(tch.timecard_type_id, 0) != 5
              UNION ALL
              SELECT     tco.other_pay_total_gross AS pay_amount,
                         tch.pay_sheet_id
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.Tc_Other_Pay tco (NOLOCK) ON tch.timecard_header_id = tco.timecard_header_id
                                                              AND tco.is_deleted = 0
              WHERE      isnull(tch.timecard_type_id, 0) != 5) AS tmp_tcg
      GROUP  BY
        pay_sheet_id

      UPDATE Res
      SET    res.checkgross = tcg.pay_amount
      FROM   #tmp_results res
             INNER JOIN #tmp_gross tcg ON res.paysheetid = tcg.pay_sheet_id

      SELECT *
      FROM   #tmp_results

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross;
  END;

