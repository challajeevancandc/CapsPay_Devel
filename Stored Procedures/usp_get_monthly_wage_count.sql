DROP PROCEDURE Capspay.[usp_get_monthly_wage_count]

Go

CREATE PROCEDURE Capspay.[usp_get_monthly_wage_count] (@P_Eor_Id          TINYINT,
                                                       @P_All_Work_Dates  BIT,
                                                       @P_Work_Start_Date DATE,
                                                       @P_Work_End_Date   DATE,
                                                       @P_All_Pay_Dates   BIT,
                                                       @P_Pay_Date_From   DATE,
                                                       @P_Pay_Date_To     DATE,
                                                       @P_Work_State      VARCHAR(2))
AS
  BEGIN
      IF @P_Eor_Id IS NULL
        RETURN;

      BEGIN Try
          SELECT workstate,
                 SUM(monthtodategross) AS monthToDateGross,
                 SUM(monthtodatecount) AS monthToDateCount
          FROM   (
                 --TC Gross
                 SELECT          iif(tcg.work_state = ''
                                      OR tcg.work_state IS NULL
                                      OR tcg.work_state = '0', '[NO STATE]', tcg.work_state) AS workState,
                                 tcg.g_gross AS monthToDateGross,
                                 1 AS monthToDateCount
                 FROM            Capspay.Tc_Timecard_Gross tcg
                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                                   AND tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                AND tcd.is_deleted = 0
                                                                AND tcg.timecard_day_id = tcd.timecard_day_id
                 INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_finalized = 1
                                                                AND ig.eor_id = @P_Eor_Id
                                                                AND ig.is_deleted = 0
                 WHERE           tcg.is_deleted = 0
                                 AND (@P_Work_State IS NULL
                                       OR iif(tcg.work_state = ''
                                               OR tcg.work_state IS NULL, '[NO STATE]', tcg.work_state) = @P_Work_State)
                                 AND (@P_All_Work_Dates = 1
                                       OR (COALESCE(tcg.work_start_date, '') >= @P_Work_Start_Date
                                           AND COALESCE(tcg.work_end_date, '') <= @P_Work_End_Date))
                                 AND (@P_All_Pay_Dates = 1
                                       OR (COALESCE(ig.pay_date, '') BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To))
                 UNION ALL
                 --TC Expenses
                 SELECT          iif(loc.[loc_state] IS NULL, '[NO STATE]', loc.[loc_state]) AS workState,
                                 format(tce.expense_amount, '0.00') AS monthToDateGross,
                                 1 AS monthToDateCount
                 FROM            Capspay.Tc_Expense tce
                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                                   AND tch.is_deleted = 0
                                                                   AND isnull(tch.timecard_type_id, 0) != 5
                 INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_finalized = 1
                                                                AND ig.eor_id = @P_Eor_Id
                                                                AND ig.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, tch.location_id)
                                                            AND loc.is_deleted = 0
                 WHERE           tce.is_deleted = 0
                                 AND (@P_Work_State IS NULL
                                       OR iif(loc.[loc_state] IS NULL, '[NO STATE]', loc.[loc_state]) = @P_Work_State)
                                 AND (@P_All_Work_Dates = 1
                                       OR (COALESCE(tce.expense_date, '') >= @P_Work_Start_Date
                                           AND COALESCE(tce.expense_date, '') <= @P_Work_End_Date))
                                 AND (@P_All_Pay_Dates = 1
                                       OR (COALESCE(ig.pay_date, '') BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To))
                  UNION ALL
                  --TC Other Pay
                  SELECT          iif(loc.[loc_state] IS NULL, '[NO STATE]', loc.[loc_state]) AS workState,
                                  format(tco.other_pay_total_gross, '0.00') AS monthToDateGross,
                                  1 AS monthToDateCount
                  FROM            Capspay.Tc_Other_Pay tco
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                                    AND tch.is_deleted = 0
                                                                    AND isnull(tch.timecard_type_id, 0) != 5
                  INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                         AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                            AND inv.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                 AND ig.is_finalized = 1
                                                                 AND ig.eor_id = @P_Eor_Id
                                                                 AND ig.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = tch.location_id
                                                             AND loc.is_deleted = 0
                  WHERE           tco.is_deleted = 0
                                  AND (@P_Work_State IS NULL
                                        OR iif(loc.[loc_state] IS NULL, '[NO STATE]', loc.[loc_state]) = @P_Work_State)
                                  AND (@P_All_Work_Dates = 1
                                        OR (COALESCE(tco.other_pay_date, '') >= @P_Work_Start_Date
                                            AND COALESCE(tco.other_pay_date, '') <= @P_Work_End_Date))
                                  AND (@P_All_Pay_Dates = 1
                                        OR (COALESCE(ig.pay_date, '') BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To))) AS a
          GROUP  BY
            workstate
          ORDER  BY
            workstate
      END Try

      BEGIN Catch
          THROW;
      END Catch;
  END 
