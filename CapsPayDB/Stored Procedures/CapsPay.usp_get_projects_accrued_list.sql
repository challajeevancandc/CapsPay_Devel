SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_get_projects_accrued_list] (@P_Project_Id           INT,
                                                           @P_Start_Of_Week_From   DATE,
                                                           @P_Start_Of_Week_To     DATE,
                                                           @P_Fringe_Type_Id       SMALLINT,
                                                           @P_Show_Pending_Batches BIT,
                                                           @P_Filter               VARCHAR(250),
                                                           @P_Order_By             VARCHAR(100),
                                                           @P_Offset               INT,
                                                           @P_Pagelimit            INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @Sql NVARCHAR(4000);

      IF OBJECT_ID('tempdb..#tmp_pre_results_details') IS NOT NULL
        DROP TABLE #tmp_pre_results_details;

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      SELECT          Cl_emp.employee_id AS Employeeid,
                      concat(Cl_emp.last_name, ', ', Cl_emp.first_name) AS Employeename,
                      Cl_emp.ssn AS Ssn,
                      Frt.fringe_type AS Fringetype,
                      Frl.pay_type_code AS Paytypecode,
                      Proj_emp.project_id AS projectId,
                      pb.batch_id AS batchNumber,
                      Tcf.fringe_amount AS Amount,
                      COALESCE(Hnw.paid_hnw, 0) AS Paidhnw,
                      Tch.start_of_week AS Fromdate,
                      Tch.start_of_week AS Todate
      INTO            #tmp_pre_results_details
      FROM            Capspay.Tc_Fringe tcf
      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tcf.timecard_day_id
                                                     AND Tcd.is_deleted = 0
                                                     AND Tcf.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                        AND Tch.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                             AND Pb.is_deleted = 0
      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                              AND Proj_emp.is_deleted = 0
      INNER JOIN      Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                    AND Cl_emp.is_deleted = 0
      INNER JOIN      Capspay.Fr_Fringe_Line frl ON Tcf.fr_fringe_line_id = Frl.fr_fringe_line_id AND frl.Is_Info_Only=0
      INNER JOIN      Capspay.Fr_Fringe_Type frt ON Frt.fr_fringe_type_id = Frl.fr_fringe_type_id
      LEFT OUTER JOIN (SELECT     Pb.project_id,
                                  Tcg.tc_fringe_payout_id
                       FROM       Capspay.Pa_Batch pb
                       INNER JOIN Capspay.Tc_Timecard_Header tch ON Pb.batch_id = Tch.batch_id
                                                                    AND Tch.is_deleted = 0
                       INNER JOIN CapsPay.tc_timecard_gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                                   AND Tcg.is_deleted = 0
                       WHERE      Pb.project_id = @P_Project_Id
                                  AND Pb.batch_type = 'Accr-Payout'
                                  AND Tcg.tc_fringe_payout_id IS NOT NULL
                                  AND Pb.is_deleted = 0) Paid_out ON Tcf.tc_fringe_id = Paid_out.tc_fringe_payout_id
      LEFT OUTER JOIN (SELECT          Tch.project_employee_id,
                                       SUM(tcg.g_gross) AS Paid_hnw
                       FROM            Capspay.Pa_Batch pb
                       INNER JOIN      Capspay.Tc_Timecard_Header tch ON Pb.batch_id = Tch.batch_id
                                                                         AND Tch.is_deleted = 0
                       INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                                      AND Tcd.is_deleted = 0
                       INNER JOIN      CapsPay.tc_timecard_gross tcg ON Tcd.timecard_day_id = tcg.timecard_day_id
                                                                        AND tcg.is_deleted = 0
                       LEFT OUTER JOIN (SELECT     Tcg.tc_timecard_day_hnw_payout_id
                                        FROM       CapsPay.tc_timecard_gross tcg
                                        INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                                                  AND Tcg.is_deleted = 0
                                                                                  AND Tcd.is_deleted = 0
                                        INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                                                     AND Tch.is_deleted = 0
                                        INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                                          AND Pb.is_deleted = 0
                                        WHERE      Pb.project_id = @P_Project_Id) Usedhnw ON Usedhnw.tc_timecard_day_hnw_payout_id = Tcd.timecard_day_id
                       WHERE           Pb.project_id = @P_Project_Id
                                       AND Pb.batch_type != 'Accr-Payout'
                                       AND Pb.batch_status != 'Open'
                                       AND tcg.tc_fringe_payout_id IS NULL
                                       AND Usedhnw.tc_timecard_day_hnw_payout_id IS NULL
                                       AND Pb.is_deleted = 0
                                       AND Tcd.g_time_out = 0
                                       /*pay_type_code is not matching when tc override to HRC type, changing condition to pay_type rather pay_type_code*/
                                       AND (tcg.pay_type_code = 'HOL'
                                             OR tcg.pay_type = '172')
                                       AND Tcd.work_status NOT IN ('Work', 'Travel', 'Idle', 'Paid Idle', 'Hold')
                                       AND Tcd.g_is_holiday = 1
                                       AND Tch.start_of_week BETWEEN isnull(@P_Start_Of_Week_From, Tch.start_of_week) AND isnull(@P_Start_Of_Week_To, Tch.start_of_week)
                       GROUP           BY
                        Tch.project_employee_id) Hnw ON Tch.project_employee_id = Hnw.project_employee_id
      WHERE           Proj_emp.project_id = @P_Project_Id
                      AND Paid_out.tc_fringe_payout_id IS NULL
                      AND Frl.is_pay_to_employee = 0
                      AND Frl.is_bill_to_client = 0
                      --AND Tcf.fringe_amount > 0
                      AND Tch.is_deleted = 0
                      AND (@P_Show_Pending_Batches = 1
                            OR pb.batch_status != 'Open')
                      AND Tch.start_of_week BETWEEN isnull(@P_Start_Of_Week_From, Tch.start_of_week) AND isnull(@P_Start_Of_Week_To, Tch.start_of_week)
                      AND Frt.fr_fringe_type_id = isnull(@P_Fringe_Type_Id, Frt.fr_fringe_type_id)

      SELECT employeeid,
             employeename,
             ssn,
             fringetype,
             paytypecode,
             projectid,
             CONVERT(VARCHAR(8000), NULL) AS batchNumber,
             SUM(amount) AS Amount,
             paidhnw AS Paidhnw,
             MIN(fromdate) AS Fromdate,
             MAX(todate) AS Todate,
             (SUM(amount) - COALESCE(paidhnw, 0)) AS payoutBalance,
             NULL AS totalCount,
             '01-details' AS detailType
      INTO   #tmp_pre_results
      FROM   #tmp_pre_results_details
      GROUP  BY
        employeeid,
        employeename,
        ssn,
        fringetype,
        paytypecode,
        projectid,
        paidhnw
	having sum(Amount)>0;

      UPDATE Tcd
      SET    tcd.batchNumber = a.batchNumber
      FROM   #tmp_pre_results tcd
             JOIN (SELECT DISTINCT
                          employeeid,
                          employeename,
                          ssn,
                          fringetype,
                          paytypecode,
                          projectid,
                          paidhnw,
                          STUFF((SELECT DISTINCT
                                        concat(',', td.batchNumber)
                                 FROM   #tmp_pre_results_details td
                                 WHERE  tcd.employeeid = td.employeeid
                                        AND tcd.fringetype = td.fringetype
                                        AND tcd.projectid = td.projectid
                                        AND tcd.paidhnw = td.paidhnw
                                        AND tcd.paytypecode = td.paytypecode
                                 FOR XML PATH('')), 1, 1, '') AS batchNumber
                   FROM   #tmp_pre_results_details tcd) AS a ON a.employeeid = tcd.employeeid
                                                                AND a.fringetype = tcd.fringetype
                                                                AND a.paytypecode = tcd.paytypecode
                                                                AND a.projectid = tcd.projectid
                                                                AND a.paidhnw = tcd.paidhnw

      --Offset @P_Offset Rows FETCH Next 101 Rows Only
      SELECT TOP 0 *
      INTO   #tmp_results
      FROM   #tmp_pre_results;

      ALTER TABLE #tmp_results
        ADD id INT IDENTITY PRIMARY KEY;

      SET @Sql = 'Insert INTO #tmp_results SELECT * FROM   #tmp_pre_results'
                 + @P_Filter + ' ORDER BY '
                 + isnull(@P_Order_By, 'employeename,ssn,Fringetype')
                 + ' Offset ' + CONVERT(VARCHAR, @P_Offset)
                 + ' Rows FETCH Next '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' Rows Only';

      EXECUTE sp_executesql
        @Sql;

      INSERT INTO #tmp_results
      SELECT 0 AS Employeeid,
             '' AS Employeename,
             '' AS Ssn,
             '' AS Fringetype,
             '' AS Paytypecode,
             0 AS projectId,
             '' AS batchNumber,
             0 AS Amount,
             0 AS Paidhnw,
             GETDATE() AS Fromdate,
             GETDATE() AS Todate,
             0 AS payoutBalance,
             COUNT(*) AS totalCount,
             '02-Totals' AS Detail_type
      FROM   #tmp_pre_results;

      SELECT *
      FROM   #tmp_results
      ORDER  BY
        id;

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;
  END;
  GO