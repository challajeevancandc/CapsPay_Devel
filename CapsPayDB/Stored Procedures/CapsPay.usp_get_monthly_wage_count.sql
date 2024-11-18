SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_monthly_wage_count] (@P_Eor_Id          TINYINT,
                                                         @P_All_Work_Dates  BIT,
                                                         @P_Work_Start_Date DATE,
                                                         @P_Work_End_Date   DATE,
                                                         @P_All_Pay_Dates   BIT,
                                                         @P_Pay_Date_From   DATE,
                                                         @P_Pay_Date_To     DATE,
                                                         @P_Work_State      VARCHAR(2))
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      IF @P_Eor_Id IS NULL
        RETURN;

      BEGIN Try
          IF OBJECT_ID('tempdb..#tmp_batches') IS NOT NULL
            DROP TABLE #tmp_batches;

          SELECT     pb.batch_id
          INTO       #tmp_batches
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.is_finalized = 1
                     AND ig.eor_id = @P_Eor_Id
                     AND (@P_All_Pay_Dates = 1
                           OR (COALESCE(ig.pay_date, '') BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To))

          CREATE INDEX Ix_#tmp_batches
            ON #tmp_batches(batch_id)

          SELECT workstate,
                 SUM(monthtodategross) AS monthToDateGross,
                 SUM(monthtodatecount) AS monthToDateCount
          FROM   (
                 --TC Gross
                 SELECT          iif(isnull(tcg.work_state, loc.loc_state) = ' '
                                      OR isnull(tcg.work_state, loc.loc_state) IS NULL
                                      OR tcg.work_state = '0', '[NO STATE]', isnull(tcg.work_state, loc.loc_state)) AS workState,
                                 tcg.g_gross AS monthToDateGross,
                                 1 AS monthToDateCount
                 FROM            #tmp_batches pb
                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                                   AND tch.is_deleted = 0
                 INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                 LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                                         AND proj_loc.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = isnull(proj_loc.location_id, tch.location_id)
                 WHERE           tcg.is_deleted = 0
                                 AND (@P_Work_State IS NULL
                                       OR iif(isnull(tcg.work_state, loc.loc_state) = ' '
                                               OR isnull(tcg.work_state, loc.loc_state) IS NULL
                                               OR tcg.work_state = '0', '[NO STATE]', isnull(tcg.work_state, loc.loc_state)) = @P_Work_State)
                                 AND (@P_All_Work_Dates = 1
                                       OR (COALESCE(tcg.work_start_date, '') >= @P_Work_Start_Date
                                           AND COALESCE(tcg.work_end_date, '') <= @P_Work_End_Date))
                 UNION ALL
                 --TC Expenses			  
                 SELECT          iif(COALESCE(tce.Work_State,loc.[loc_state]) = ' ', '[NO STATE]', COALESCE(tce.Work_State,loc.[loc_state],'[NO STATE]')) AS workState,
                                 format(tce.expense_amount, '0.00') AS monthToDateGross,
                                 1 AS monthToDateCount
                 FROM            #tmp_batches pb
                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                 INNER JOIN      CapsPay.vw_tc_expense tce ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND isnull(tch.timecard_type_id, 0) != 5
                 LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, tch.location_id)
                                                            AND loc.is_deleted = 0
                 WHERE           tce.is_deleted = 0
                                 AND (@P_Work_State IS NULL
                                       OR iif(COALESCE(tce.Work_State,loc.[loc_state]) = ' ', '[NO STATE]', COALESCE(tce.Work_State,loc.[loc_state],'[NO STATE]')) = @P_Work_State)
                                 AND (@P_All_Work_Dates = 1
                                       OR (COALESCE(tce.expense_date, '') >= @P_Work_Start_Date
                                           AND COALESCE(tce.expense_date, '') <= @P_Work_End_Date))
                  UNION ALL
                  --TC Other Pay
                  SELECT          
			   iif(COALESCE(tco.Work_State,loc.[loc_state]) = ' ', '[NO STATE]', COALESCE(tco.Work_State,loc.[loc_state],'[NO STATE]')) AS workState,
                                  format(tco.other_pay_total_gross, '0.00') AS monthToDateGross,
                                  1 AS monthToDateCount
                  FROM            #tmp_batches pb
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                  INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tch.timecard_header_id = tco.timecard_header_id
                                                              AND tch.is_deleted = 0
                                                              AND isnull(tch.timecard_type_id, 0) != 5
                  LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = tch.location_id
                                                             AND loc.is_deleted = 0
                  WHERE           tco.is_deleted = 0
                                  AND (@P_Work_State IS NULL
                                        OR iif(COALESCE(tco.Work_State,loc.[loc_state]) = ' ', '[NO STATE]', COALESCE(tco.Work_State,loc.[loc_state],'[NO STATE]')) = @P_Work_State)
                                  AND (@P_All_Work_Dates = 1
                                        OR (COALESCE(tco.other_pay_date, '') >= @P_Work_Start_Date
                                            AND COALESCE(tco.other_pay_date, '') <= @P_Work_End_Date))) AS a
          GROUP  BY
            workstate
          ORDER  BY
            workstate
      END Try

      BEGIN Catch
          THROW;
      END Catch;
  END

GO
