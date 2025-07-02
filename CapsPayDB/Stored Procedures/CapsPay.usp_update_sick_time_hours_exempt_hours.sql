SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_update_sick_time_hours_exempt_hours] @P_Batch_Id BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN

        BEGIN TRY

            IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
                DROP TABLE #tmp;

            DROP TABLE IF EXISTS #tmp;
            SELECT
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Gross_Id,
                    tcg.G_Hours,
                    tcg.Pay_Type_Id,
                    tcg.Sick_Time_Hours,
                    CASE
                        WHEN
                            (
                                (
                                    sched_occ.Description LIKE '%exempt%'
                                    AND sched_occ.Description NOT LIKE '%non-exempt%'
                                )
                                OR cl.Eor_Id = 3
                            )
                            THEN
                            1
                        ELSE
                            0
                    END                          IsExempt,
                    tcg.Work_Start_Date,
                    tcg.Work_End_Date,
                    tch.Eor_Employee_Id,
                    cl.Eor_Id,
                    0                            AS IsCalculated,
                    CONVERT(DECIMAL(9, 2), NULL) AS ExemptHours,
                    pt.Is_Sicktime_Accrual,
                    CASE
                        WHEN
                            (
                                pt.Is_Sicktime_Accrual = 1
                                OR pt.Is_Sick_Pay = 1
                            )
                            THEN
                            1
                        ELSE
                            0
                    END                          isSickTimeCalc,


					 CASE
                        WHEN
                            (
                                pt.is_expense = 1
                                OR pt.Is_Sick_Pay = 1
                            )
                            THEN
                            0
                        ELSE
                            1
                    END                          isexemptCalc,
                    tcg.Actual_Work_Hours,
					hgs.Is_Exempt_Ind
            INTO
                    #tmp
            FROM
                    CapsPay.Pa_Batch                      pb
                INNER JOIN
                    CapsPay.Tc_Timecard_Header            tch
                        ON tch.Batch_Id = pb.Batch_Id
                           AND tch.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Tc_Timecard_Day               tcd
                        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcd.Is_Deleted = 0
                INNER JOIN
                    CapsPay.vw_Tc_Timecard_Gross          tcg
                        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                           AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                INNER JOIN
                    CapsPay.Cl_Project                    proj
                        ON proj.Project_Id = pb.Project_Id
                           AND proj.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Cl_Client                     cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Pr_Pay_Type                   pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                           AND pt.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule_Occupation        sched_occ
                        ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                        tcg.Schedule_Occupation_Id,
                                                                        tcd.Schedule_Occupation_Id
                                                                    )
               INNER JOIN Capspay.hg_schedule hgs 
			            ON hgs.Schedule_Id = sched_occ.Schedule_Id 
			                AND hgs.is_deleted=0

                LEFT JOIN
                    CapsPay.Tc_Timecard_Header_Adjustment tcha
                        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcha.Is_Deleted = 0
            WHERE
                    ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                    AND pb.Is_Deleted = 0
                    AND tch.Is_Sick_Time_Processed = 0
                    AND pb.Batch_Id = @P_Batch_Id;

            DROP TABLE IF EXISTS #tmp_emp_greater_1_pay;
            SELECT
                Eor_Employee_Id,
                Work_Start_Date
            INTO
                #tmp_emp_greater_1_pay
            FROM
                #tmp
            WHERE
                (
                    IsExempt = 1
                    OR Eor_Id = 3
                )
            GROUP BY
                Eor_Employee_Id,
                Work_Start_Date
            HAVING
                SUM(G_Hours) > 1;


            DROP TABLE IF EXISTS #tmp_emp_greater_1_pay_exempt;
            SELECT
                Eor_Employee_Id,
                Work_Start_Date
            INTO
                #tmp_emp_greater_1_pay_exempt
            FROM
                #tmp
            WHERE
                (
                    IsExempt = 1
                    OR Eor_Id = 3
                )
            GROUP BY
                Eor_Employee_Id,
                Work_Start_Date
            HAVING
                SUM(G_Hours) > 1;

            UPDATE
                #tmp
            SET
                Sick_Time_Hours = G_Hours,
                IsCalculated = 1
            WHERE
                IsExempt = 0
                AND Eor_Id != 3
                AND isSickTimeCalc = 1;

            UPDATE
                    #tmp
            SET
                    Sick_Time_Hours = G_Hours,
                    IsCalculated = 1
            FROM
                    #tmp
                JOIN
                    #tmp_emp_greater_1_pay
                        ON #tmp_emp_greater_1_pay.Eor_Employee_Id = #tmp.Eor_Employee_Id
                           AND #tmp_emp_greater_1_pay.Work_Start_Date = #tmp.Work_Start_Date
            WHERE
                    (
                        IsExempt = 1
                        OR Eor_Id = 3
                    )
                    AND IsCalculated = 0
                    AND isSickTimeCalc = 1;


--calculate actual work hours when zero 
     UPDATE t
	 SET t.Actual_Work_Hours=G_Hours
	 FROM #tmp t
	 WHERE t.Actual_Work_Hours=0
	 AND t.Is_Exempt_Ind=1
	 AND t.isexemptCalc=1


            UPDATE
                #tmp
            SET
                Sick_Time_Hours = CASE
                                      WHEN isSickTimeCalc = 1
                                          THEN
                                          G_Hours * 8
                                          * IIF(Work_Start_Date != Work_End_Date,
                                                DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1,
                                                1)
                                      ELSE
                                          Sick_Time_Hours
                                  END,
               
                IsCalculated = 1
            FROM
                #tmp
            WHERE
                (
                    IsExempt = 1
                    OR Eor_Id = 3
                )
                AND IsCalculated = 0
                AND G_Hours <= 1;

  UPDATE
                #tmp
            SET
                
                ExemptHours = Actual_Work_Hours * 8
                              * IIF(Work_Start_Date != Work_End_Date,
                                    DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1,
                                    1),
                IsCalculated = 1
            FROM
                #tmp
            WHERE
                (
                    IsExempt = 1
                    OR Eor_Id = 3
                )
                AND isexemptCalc = 1
                AND G_Hours <= 1;

            UPDATE
                    tcg
            SET
                    tcg.Sick_Time_Hours = #tmp.Sick_Time_Hours
            FROM
                    CapsPay.Tc_Timecard_Gross tcg
                JOIN
                    #tmp
                        ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
            WHERE
                    ISNULL(tcg.Sick_Time_Hours, 0.00) != ISNULL(#tmp.Sick_Time_Hours, 0.00)
                    AND #tmp.isSickTimeCalc = 1;


            UPDATE
                    tcg
            SET
                    tcg.Exempt_Hours = #tmp.ExemptHours
            FROM
                    CapsPay.Tc_Timecard_Gross tcg
                JOIN
                    #tmp
                        ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
            WHERE
                    ISNULL(tcg.Exempt_Hours, 0.00) != ISNULL(#tmp.ExemptHours, 0.00)
					AND #tmp.isexemptCalc=1

            UPDATE
                    tcg
            SET
                    tcg.Exempt_Hours = #tmp.ExemptHours
            FROM
                    CapsPay.Tc_Timecard_Gross tcg
                JOIN
                    #tmp
                        ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
            WHERE
                    ISNULL(tcg.Exempt_Hours, 0.00) = 0.00
                    AND #tmp.ExemptHours IS NULL;

            DROP TABLE IF EXISTS #tmp_emp_greater_1_pay_range;
            SELECT
                *
            INTO
                #tmp_emp_greater_1_pay_range
            FROM
                #tmp t
            WHERE
                (
                    t.IsExempt = 1
                    OR t.Eor_Id = 3
                )
                AND t.Work_Start_Date = t.Work_End_Date
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #tmp i
                    WHERE
                        t.Eor_Employee_Id = i.Eor_Employee_Id
                        AND t.Timecard_Gross_Id != i.Timecard_Gross_Id
                        AND
                            (
                                (t.Work_Start_Date
                        BETWEEN i.Work_Start_Date AND i.Work_End_Date
                                )
                                OR (t.Work_End_Date
                        BETWEEN i.Work_Start_Date AND i.Work_End_Date
                                   )
                            )
                        AND i.G_Hours > 0
                )
                AND t.G_Hours > 0;



            DROP TABLE IF EXISTS #paidmorethanoneunit;
            SELECT
                Eor_Employee_Id,
                Work_Start_Date
            INTO
                #paidmorethanoneunit
            FROM
                #tmp_emp_greater_1_pay_range
            GROUP BY
                Eor_Employee_Id,
                Work_Start_Date
            HAVING
                SUM(Actual_Work_Hours) > 1;



DROP TABLE IF EXISTS #tmp_emp_greater_1_pay_range_exempt;
            SELECT
                *
            INTO
                #tmp_emp_greater_1_pay_range_exempt
            FROM
                #tmp t
            WHERE
                (
                    t.IsExempt = 1
                    OR t.Eor_Id = 3
                )
                AND t.Work_Start_Date = t.Work_End_Date
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #tmp i
                    WHERE
                        t.Eor_Employee_Id = i.Eor_Employee_Id
                        AND t.Timecard_Gross_Id != i.Timecard_Gross_Id
                        AND
                            (
                                (t.Work_Start_Date
                        BETWEEN i.Work_Start_Date AND i.Work_End_Date
                                )
                                OR (t.Work_End_Date
                        BETWEEN i.Work_Start_Date AND i.Work_End_Date
                                   )
                            )
                        AND i.G_Hours > 0
                )
                AND t.G_Hours > 0;

            DROP TABLE IF EXISTS #paidmorethanoneunit_exempt;
            SELECT
                Eor_Employee_Id,
                Work_Start_Date
            INTO
                #paidmorethanoneunit_exempt
            FROM
                #tmp_emp_greater_1_pay_range_exempt
            GROUP BY
                Eor_Employee_Id,
                Work_Start_Date
            HAVING
                SUM(Actual_Work_Hours) > 1;

            UPDATE
                    tcg
            SET
                    tcg.Sick_Time_Hours = i.G_Hours
            FROM
                    CapsPay.Tc_Timecard_Gross    tcg
                JOIN
                    #tmp_emp_greater_1_pay_range i
                        ON i.Timecard_Gross_Id = tcg.Timecard_Gross_Id
                JOIN
                    #paidmorethanoneunit         pmu
                        ON pmu.Eor_Employee_Id = i.Eor_Employee_Id
                           AND pmu.Work_Start_Date = i.Work_Start_Date
            WHERE
                    ISNULL(tcg.Sick_Time_Hours, 0.00) != ISNULL(i.G_Hours, 0.00)
                    AND i.isSickTimeCalc = 1;


 
        END TRY
        BEGIN CATCH

            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);

        END CATCH;
    END;