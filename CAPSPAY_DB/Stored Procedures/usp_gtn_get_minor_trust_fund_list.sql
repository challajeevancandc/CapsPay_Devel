DROP PROCEDURE [CapsPay].[usp_gtn_get_minor_trust_fund_list]
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_get_minor_trust_fund_list]
    @P_Invoice_Group_Id BIGINT ,
    @P_Pay_Date DATE ,
    @P_User_Id INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY
            IF @P_Invoice_Group_Id IS NULL
               OR @P_Pay_Date IS NULL
                RETURN;

            IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
                DROP TABLE #tmp_gross_lines;

            SELECT *
            INTO   #tmp_gross_lines
            FROM   (--Gross
SELECT ig.Invoice_Group_Id ,
       tch.Timecard_Header_Id ,
       sched_occ.Schedule_Occupation_Id ,
       ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date ,
       tcg.Work_State ,
       tcg.G_Gross AS pay_amount
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                            AND tcd.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                                              AND tcg.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                                                          AND occ.Is_Deleted = 0
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                         AND sched_occ.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tcd.Project_Location_Id, tch.Project_Location_Id)
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                                                        AND loc.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0 AND ig.Invoice_Group_Id=@P_Invoice_Group_Id AND tcg.Is_Taxable=1
UNION ALL
--Hour card expenses with no timecard day
SELECT ig.Invoice_Group_Id ,
       tch.Timecard_Header_Id ,
       sched_occ.Schedule_Occupation_Id ,
       tcg.Work_Start_Date AS Work_Start_Date ,
       tcg.Work_State ,
       tcg.G_Gross AS pay_amount
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tcg.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                          AND occ.Is_Deleted = 0
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                         AND sched_occ.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = ISNULL(
                                                                                                              tcg.Project_Location_Id ,
                                                                                                              tch.Project_Location_Id
                                                                                                          )
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = proj_loc.Location_Id
                                                        AND loc.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0 AND ig.Invoice_Group_Id=@P_Invoice_Group_Id
       AND tcg.Timecard_Day_Id IS NULL AND tcg.Is_Taxable=1
--Expenses
UNION ALL
SELECT ig.Invoice_Group_Id ,
       tch.Timecard_Header_Id ,
       sched_occ.Schedule_Occupation_Id ,
       tce.Expense_Date AS Work_Start_Date ,
       loc.Loc_State AS work_state ,
       tce.Expense_Amount AS pay_amount
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Expense tce ( NOLOCK ) ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                                       AND tce.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = tch.Occupation_Id
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                         AND sched_occ.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = ISNULL(
                                                                                                              tce.Project_Location_Id ,
                                                                                                              tch.Project_Location_Id
                                                                                                          )
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                                                        AND loc.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0 AND ig.Invoice_Group_Id=@P_Invoice_Group_Id
       AND ISNULL(tch.Timecard_Type_Id, 0) != 5 AND tce.Is_Taxable=1
--Other Pay
UNION ALL
SELECT ig.Invoice_Group_Id ,
       tch.Timecard_Header_Id ,
       sched_occ.Schedule_Occupation_Id ,
       tco.Other_Pay_Date AS Work_Start_Date ,
       loc.Loc_State AS work_state ,
       tco.Other_Pay_Total_Gross AS pay_amount
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Other_Pay tco ( NOLOCK ) ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                                         AND tco.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = tch.Occupation_Id
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                         AND sched_occ.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = proj_loc.Location_Id
                                                        AND loc.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0 AND ig.Invoice_Group_Id=@P_Invoice_Group_Id
       AND ISNULL(tch.Timecard_Type_Id, 0) != 5 AND tco.Is_Taxable=1) AS a

            CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
                ON #tmp_gross_lines ( timecard_header_id );

            CREATE INDEX Ix_#tmp_gross_lines_schedule_occupation_id
                ON #tmp_gross_lines ( schedule_occupation_id );

            CREATE INDEX Ix_#tmp_gross_lines_work_state
                ON #tmp_gross_lines ( work_state );

            CREATE INDEX Ix_#tmp_gross_lines_work_start_date
                ON #tmp_gross_lines ( Work_Start_Date );

            IF OBJECT_ID('tempdb..#tmp_mtf') IS NOT NULL
                DROP TABLE #tmp_mtf;

            INSERT INTO CapsPay.Ps_Deduction (   Pay_Sheet_Id ,
                                                 Eor_Employee_Garnishment_Id ,
                                                 Eor_Employee_Minor_Trust_Fund_Id ,
                                                 Deduction_Date ,
                                                 Amount ,
                                                 Calc_By ,
                                                 Amount_Calculated_On ,
                                                 Is_Not_Taken ,
                                                 Is_Deleted ,
                                                 Update_Count ,
                                                 Created_On ,
                                                 Updated_On ,
                                                 Updated_By
                                             )
                        SELECT mtf.Pay_Sheet_id ,
                               NULL AS Eor_Employee_Garnishment_Id ,
                               mtf.eor_employee_minor_trust_fund_id ,
                               @P_Pay_Date AS Deduction_Date ,
                               COALESCE(ROUND(
                                                 ( sumGross
                                                   * mtf.withholdPercent
                                                 )
                                                 / 100 ,
                                                 2
                                             ) ,0) AS Amount ,
                               '%' AS Calc_By ,
                               COALESCE(sumGross, 0) AS Amount_Calculated_On ,
                               0 AS Is_Not_Taken ,
                               0 AS Is_Deleted ,
                               0 AS Update_Count ,
                               GETDATE() AS Created_On ,
                               GETDATE() AS Updated_On ,
                               @P_User_Id AS Updated_By
                        FROM   (   SELECT   ps.Pay_Sheet_Id AS Pay_Sheet_id ,
                                            emp_mtf.Eor_Employee_Minor_Trust_Fund_Id AS eor_employee_minor_trust_fund_id ,
                                            IIF(
                                                COALESCE(emp_mtf.Withhold_Percent, -1.00) >= COALESCE(minor_work.Percentage, minor_resident.Percentage, 15.00) ,
                                                emp_mtf.Withhold_Percent,
                                                COALESCE(minor_work.Percentage, minor_resident.Percentage, 15.00)) AS withholdPercent ,
                                            SUM(tcg.pay_amount) AS sumGross
                                   FROM     CapsPay.Pr_Invoice_Group ig
                                            INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                                  AND ps.Is_Deleted = 0
                                                                                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                                            INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                                         AND tch.Is_Deleted = 0
                                            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                          AND ISNULL(
                                                                                                                        tcha.Is_Negative_Adjustment ,
                                                                                                                        0
                                                                                                                    ) = 0
                                                                                                          AND (   tch.Timecard_Header_Adjusted_From_Id IS NULL
                                                                                                                  OR tcha.Is_Adjust_EOR = 1
                                                                                                              )
                                                                                                          AND tcha.Is_Deleted = 0
                                            INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                                              AND pb.Is_Deleted = 0
                                            INNER JOIN CapsPay.Eo_Eor_Employee emp ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                                                                                      AND ig.Eor_Id = emp.Eor_Id
                                                                                      AND emp.Is_Deleted = 0
                                            INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                                                               AND emp_m.Is_Deleted = 0
                                            INNER JOIN CapsPay.Eo_Eor_Employee_Address perm_addr ON emp.Eor_Employee_Id = perm_addr.Eor_Employee_Id
                                                                                                    AND perm_addr.Addr_Type = 'P'
                                                                                                    AND perm_addr.Is_Deleted = 0
                                            INNER JOIN CapsPay.Aa_Employee_Type emp_type ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                                                                                            AND emp_type.Is_Deleted = 0
                                            INNER JOIN #tmp_gross_lines tcg ON tch.Timecard_Header_Id = tcg.timecard_header_id
                                            LEFT OUTER JOIN CapsPay.Su_Minor_Trust minor_resident ON minor_resident.[State] = perm_addr.[State]
                                            LEFT OUTER JOIN CapsPay.Su_Minor_Trust minor_work ON minor_work.[State] = tcg.work_state
                                                                                                 AND minor_resident.[State] IS NULL
                                            INNER JOIN CapsPay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.Schedule_Occupation_Id
                                                                                             AND (   (   COALESCE(occ.Is_Talent, 0) = 1
                                                                                                         AND (   minor_work.[State] = 'CA'
                                                                                                                 OR minor_resident.[State] = 'CA'
                                                                                                             )
                                                                                                     ) --Only apply MTF when CA Talent  
                                                                                                     OR (   COALESCE(occ.Is_Nymtf, 0) = 1
                                                                                                            AND (   minor_work.[State] = 'NY'
                                                                                                                    OR minor_resident.[State] = 'NY'
                                                                                                                )
                                                                                                        ) --Only apply MTF when CA Talent                                       
                                                                                                     OR COALESCE(minor_work.Is_Talent_Only, minor_resident.Is_Talent_Only, 1) != 1
                                                                                                 )
                                                                                             -- and work is in CA, other States continue to process all minors - Ticket --2130   
                                                                                             AND occ.Is_Deleted = 0 --Now use is_talent_only ind                                      - Ticket --2212   
                                            LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund emp_mtf ON emp.Eor_Employee_Id = emp_mtf.Eor_Employee_Id
                                                                                                                AND emp_mtf.Is_Active = 1
                                                                                                                AND CAST(emp_mtf.Effective_Date AS DATE) <= @P_Pay_Date
                                                                                                                AND COALESCE(emp_mtf.[Expiry_Date], '2099-12-31') > @P_Pay_Date
                                                                                                                AND DATEADD(
                                                                                                                               YEAR ,
                                                                                                                               COALESCE(minor_work.Cutoff_Age, COALESCE(minor_resident.Cutoff_Age, 18)),
                                                                                                                               emp_m.Birth_Date
                                                                                                                           ) > @P_Pay_Date
                                                                                                                -- Ensure Employee is under 18  
                                                                                                                AND emp_m.Birth_Date <= @P_Pay_Date -- Exclude Employees with DOB in future   
                                                                                                                AND (   COALESCE(emp_mtf.[State], 'XX') = COALESCE(minor_resident.[State], 'YY')
                                                                                                                        OR COALESCE(emp_mtf.[State], 'XX') = COALESCE(minor_work.[State], 'YY')
                                                                                                                    )
                                                                                                                AND emp_mtf.Is_Deleted = 0
                                   WHERE    ig.Invoice_Group_Id = @P_Invoice_Group_Id
                                            AND ig.Is_Deleted = 0
                                            AND ISNULL(
                                                          tcha.Is_Negative_Adjustment ,
                                                          0
                                                      ) = 0
                                            AND (   minor_resident.[State] IS NOT NULL
                                                    OR minor_work.[State] IS NOT NULL
                                                )
                                            AND DATEADD(
                                                           YEAR ,
                                                           COALESCE(minor_work.Cutoff_Age, COALESCE(minor_resident.Cutoff_Age, 18)),
                                                           emp_m.Birth_Date
                                                       ) >= @P_Pay_Date
                                            AND perm_addr.Eor_Employee_Address_Id = (   SELECT   TOP ( 1 ) paddr2.Eor_Employee_Address_Id
                                                                                        FROM     CapsPay.Eo_Eor_Employee_Address paddr2
                                                                                        WHERE    emp.Eor_Employee_Id = paddr2.Eor_Employee_Id
                                                                                                 AND paddr2.Addr_Type = 'P'
                                                                                                 AND paddr2.Is_Deleted = 0
                                                                                                 AND COALESCE(tcg.Work_Start_Date, pb.Work_Start_Date) >= CAST(paddr2.Effective_Date AS DATE)
                                                                                        ORDER BY paddr2.Effective_Date DESC
                                                                                    )
                                            AND (   COALESCE(minor_work.[State], minor_resident.[State], 'PA') != 'PA'
                                                    OR perm_addr.[State] = 'PA'
                                                ) -- If work is in PA, must also reside in PA - Ticket --2265  
                                   GROUP BY ps.Pay_Sheet_Id ,
                                            emp_mtf.Eor_Employee_Minor_Trust_Fund_Id ,
                                            IIF(
                                                COALESCE(emp_mtf.Withhold_Percent, -1.00) >= COALESCE(minor_work.Percentage, minor_resident.Percentage, 15.00) ,
                                                emp_mtf.Withhold_Percent,
                                                COALESCE(minor_work.Percentage, minor_resident.Percentage, 15.00))
                               ) AS mtf;
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;




