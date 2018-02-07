CREATE PROCEDURE [CapsPay].[usp_get_validTax_amount]
    @P_Invoice_Group_Id BIGINT ,
    @P_Timecard_Header_Id BIGINT ,
    @P_Eor_Employee_Id BIGINT ,
    @P_Tax_Type_Id INT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
        DECLARE @Emp_Pay_Freq VARCHAR(5);
        DECLARE @Multimecards INT;

        SELECT DISTINCT @Emp_Pay_Freq = emp.Pay_Frequency
        FROM   CapsPay.Eo_Eor_Employee emp
        WHERE  emp.Eor_Employee_Id = @P_Eor_Employee_Id
               AND emp.Is_Deleted = 0;

        SELECT @Multimecards = COUNT(DISTINCT Timecard_Header_Id)
        FROM   CapsPay.Tc_Timecard_Header tch
               JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                               AND ps.Is_Deleted = 0
        WHERE  tch.Eor_Employee_Id = @P_Eor_Employee_Id
               AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
               AND tch.Is_Deleted = 0;

        IF OBJECT_ID('tempdb..#tmp_timecard_work_period') IS NOT NULL
            DROP TABLE #tmp_timecard_work_period;

        IF OBJECT_ID('tempdb..#tmp_work_period') IS NOT NULL
            DROP TABLE #tmp_work_period;

        IF OBJECT_ID('tempdb..#tmp_current_worked_weeks') IS NOT NULL
            DROP TABLE #tmp_current_worked_weeks;

        IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
            DROP TABLE #tmp_gross;

        IF OBJECT_ID('tempdb..#old_data') IS NOT NULL
            DROP TABLE #old_data;

        IF OBJECT_ID('tempdb..#cur_data') IS NOT NULL
            DROP TABLE #cur_data;

        SELECT CONCAT(
                         CONVERT(VARCHAR, YEAR(tcg.Work_Start_Date)) ,
                         CASE WHEN @Emp_Pay_Freq = 'W' THEN
                                  DATEPART(WEEK, tcg.Work_Start_Date)
                              WHEN @Emp_Pay_Freq = 'BW' THEN
                                  FLOOR(DATEPART(Wk, tcg.Work_Start_Date) / 2)
                                  + DATEPART(Wk, tcg.Work_Start_Date) % 2
                              WHEN @Emp_Pay_Freq = 'SM' THEN
                                  CASE WHEN DATEPART(Dd, tcg.Work_Start_Date) <= 15 THEN
                         (( DATEPART(Mm, tcg.Work_Start_Date) * 2 ) - 1 )
                                       ELSE
                         ( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                  END
                              WHEN @Emp_Pay_Freq = 'M' THEN
                                  DATEPART(MONTH, tcg.Work_Start_Date)
                              WHEN @Emp_Pay_Freq = 'Q' THEN
                                  DATEPART(QUARTER, tcg.Work_Start_Date)
                              WHEN @Emp_Pay_Freq = 'SA' THEN
                                  CASE WHEN DATEPART(Mm, tcg.Work_Start_Date) < 7 THEN
                                           1
                                       ELSE 2
                                  END
                              WHEN @Emp_Pay_Freq = 'A' THEN ''
                         END
                     ) AS workperiod
        INTO   #tmp_timecard_work_period
        FROM   CapsPay.Tc_Timecard_Header tch
               JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                     AND tcg.Is_Deleted = 0
        WHERE  tch.Timecard_Header_Id = @P_Timecard_Header_Id
               AND tch.Is_Deleted = 0;

        IF OBJECT_ID('tempdb..#tmp_old_tax_data') IS NOT NULL
            DROP TABLE #tmp_old_tax_data;

        IF OBJECT_ID('tempdb..#tmp_current_tax_data') IS NOT NULL
            DROP TABLE #tmp_current_tax_data;

        IF OBJECT_ID('tempdb..#old_tax_details') IS NOT NULL
            DROP TABLE #old_tax_details;

        IF ( @Multimecards > 1 )
            BEGIN
                SELECT   DISTINCT MAX(tch.Timecard_Header_Id) AS Timecard_Header_Id ,
                         tch.Start_Of_Week ,
                         CONCAT(
                                   CONVERT(VARCHAR, YEAR(tcg.Work_Start_Date)) ,
                                   CASE WHEN @Emp_Pay_Freq = 'W' THEN
                                            DATEPART(WEEK, tcg.Work_Start_Date)
                                        WHEN @Emp_Pay_Freq = 'BW' THEN
                                            FLOOR(DATEPART(
                                                              Wk ,
                                                              tcg.Work_Start_Date
                                                          ) / 2
                                                 )
                                            + DATEPART(Wk, tcg.Work_Start_Date)
                                            % 2
                                        WHEN @Emp_Pay_Freq = 'SM' THEN
                                            CASE WHEN DATEPART(
                                                                  Dd ,
                                                                  tcg.Work_Start_Date
                                                              ) <= 15 THEN
                                   (( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                    - 1
                                   )
                                                 ELSE
                                   ( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                            END
                                        WHEN @Emp_Pay_Freq = 'M' THEN
                                            DATEPART(MONTH, tcg.Work_Start_Date)
                                        WHEN @Emp_Pay_Freq = 'Q' THEN
                                            DATEPART(
                                                        QUARTER ,
                                                        tcg.Work_Start_Date
                                                    )
                                        WHEN @Emp_Pay_Freq = 'SA' THEN
                                            CASE WHEN DATEPART(
                                                                  Mm ,
                                                                  tcg.Work_Start_Date
                                                              ) < 7 THEN 1
                                                 ELSE 2
                                            END
                                        WHEN @Emp_Pay_Freq = 'A' THEN ''
                                   END
                               ) AS Work_Period
                INTO     #tmp_work_period
                FROM     CapsPay.Ps_Pay_Sheet ps
                         INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                      AND tch.Is_Deleted = 0
                         JOIN CapsPay.Eo_Eor_Employee eor ON eor.Eor_Employee_Id = tch.Eor_Employee_Id
                                                             AND eor.Is_Deleted = 0
                         JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                               AND tcg.Is_Deleted = 0
                WHERE    ps.Eor_Employee_Id = @P_Eor_Employee_Id
                         AND tch.Is_Deleted = 0
                         AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
                GROUP BY eor.Pay_Frequency ,
                         tch.Start_Of_Week ,
                         tcg.Work_State ,
                         CONCAT(
                                   CONVERT(VARCHAR, YEAR(tcg.Work_Start_Date)) ,
                                   CASE WHEN @Emp_Pay_Freq = 'W' THEN
                                            DATEPART(
                                                        WEEK ,
                                                        tcg.Work_Start_Date
                                                    )
                                        WHEN @Emp_Pay_Freq = 'BW' THEN
                                            FLOOR(DATEPART(
                                                              Wk ,
                                                              tcg.Work_Start_Date
                                                          ) / 2
                                                 )
                                            + DATEPART(
                                                          Wk ,
                                                          tcg.Work_Start_Date
                                                      ) % 2
                                        WHEN @Emp_Pay_Freq = 'SM' THEN
                                            CASE WHEN DATEPART(
                                                                  Dd ,
                                                                  tcg.Work_Start_Date
                                                              ) <= 15 THEN
                                   (( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                    - 1
                                   )
                                                 ELSE
                                   ( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                            END
                                        WHEN @Emp_Pay_Freq = 'M' THEN
                                            DATEPART(
                                                        MONTH ,
                                                        tcg.Work_Start_Date
                                                    )
                                        WHEN @Emp_Pay_Freq = 'Q' THEN
                                            DATEPART(
                                                        QUARTER ,
                                                        tcg.Work_Start_Date
                                                    )
                                        WHEN @Emp_Pay_Freq = 'SA' THEN
                                            CASE WHEN DATEPART(
                                                                  Mm ,
                                                                  tcg.Work_Start_Date
                                                              ) < 7 THEN 1
                                                 ELSE 2
                                            END
                                        WHEN @Emp_Pay_Freq = 'A' THEN ''
                                   END
                               )
                ORDER BY tch.Start_Of_Week;

                IF NOT EXISTS (   SELECT 1
                                  FROM   #tmp_work_period
                                  WHERE  Timecard_Header_Id = @P_Timecard_Header_Id
                              )
                    RETURN;
            END;

        SELECT   tax.Ps_Eor_Tax_Id ,
                 tch.Timecard_Header_Id ,
                 CONCAT(
                           CONVERT(VARCHAR, YEAR(tcg.Work_Start_Date)) ,
                           CASE WHEN @Emp_Pay_Freq = 'W' THEN
                                    DATEPART(WEEK, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'BW' THEN
                                    FLOOR(DATEPART(Wk, tcg.Work_Start_Date) / 2)
                                    + DATEPART(Wk, tcg.Work_Start_Date) % 2
                                WHEN @Emp_Pay_Freq = 'SM' THEN
                                    CASE WHEN DATEPART(Dd, tcg.Work_Start_Date) <= 15 THEN
                           (( DATEPART(Mm, tcg.Work_Start_Date) * 2 ) - 1 )
                                         ELSE
                           ( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                    END
                                WHEN @Emp_Pay_Freq = 'M' THEN
                                    DATEPART(MONTH, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'Q' THEN
                                    DATEPART(QUARTER, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'SA' THEN
                                    CASE WHEN DATEPART(Mm, tcg.Work_Start_Date) < 7 THEN
                                             1
                                         ELSE 2
                                    END
                                WHEN @Emp_Pay_Freq = 'A' THEN ''
                           END
                       ) AS Work_Period ,
                 CONVERT(DECIMAL(22, 4), 0) AS taxalreadydeducted ,
                 CASE WHEN eor.Pay_Frequency = 'W' THEN
                 ( non.Tax_Rate * non.Wage_Base_W ) / 100
                      WHEN eor.Pay_Frequency = 'BW' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 2.000000 ) / 100
                      WHEN eor.Pay_Frequency = 'SM' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 24.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'M' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 12.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'Q' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * ( 52.000000 / 4.000000 ))
                 / 100
                      WHEN eor.Pay_Frequency = 'SA' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * ( 52.000000 / 2.000000 ))
                 / 100
                      WHEN eor.Pay_Frequency = 'A' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 52.000000 ) / 100
                 END AS limit ,
                 SUM(tcg.G_Gross) AS G_Gross ,
                 non.Tax_Rate AS Tax_Rate ,
                 non.Wage_Base_W AS Wage_Base_W,
				 tcg.work_state
        INTO     #old_tax_details
        FROM     CapsPay.Ps_Pay_Sheet ps
                 JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                        AND tch.Is_Deleted = 0
                 JOIN CapsPay.Eo_Eor_Employee eor ON eor.Eor_Employee_Id = tch.Eor_Employee_Id
                                                     AND eor.Is_Deleted = 0
                 JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                                AND tax.Is_Deleted = 0
                 JOIN CapsPay.Pr_Tax_Non_Symmetry non ON non.Tax_Type_Id = @P_Tax_Type_Id
                                                         AND non.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                             AND tcg.Is_Deleted = 0
				 JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id AND invg.Is_Deleted=0
        WHERE    ps.Eor_Employee_Id = @P_Eor_Employee_Id
                 AND tch.Is_Deleted = 0
				 AND invg.Is_Checks_Printed = 1
                 AND tax.Tax_Type_Id = @P_Tax_Type_Id
                 AND ps.Invoice_Group_Id != @P_Invoice_Group_Id
        GROUP BY tax.Ps_Eor_Tax_Id ,
                 tch.Timecard_Header_Id ,
				 tcg.work_state,
                 CONCAT(
                           CONVERT(VARCHAR, YEAR(tcg.Work_Start_Date)) ,
                           CASE WHEN @Emp_Pay_Freq = 'W' THEN
                                    DATEPART(WEEK, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'BW' THEN
                                    FLOOR(DATEPART(Wk, tcg.Work_Start_Date)
                                          / 2
                                         )
                                    + DATEPART(Wk, tcg.Work_Start_Date) % 2
                                WHEN @Emp_Pay_Freq = 'SM' THEN
                                    CASE WHEN DATEPART(
                                                          Dd ,
                                                          tcg.Work_Start_Date
                                                      ) <= 15 THEN
                           (( DATEPART(Mm, tcg.Work_Start_Date) * 2 ) - 1 )
                                         ELSE
                           ( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                    END
                                WHEN @Emp_Pay_Freq = 'M' THEN
                                    DATEPART(MONTH, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'Q' THEN
                                    DATEPART(QUARTER, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'SA' THEN
                                    CASE WHEN DATEPART(
                                                          Mm ,
                                                          tcg.Work_Start_Date
                                                      ) < 7 THEN 1
                                         ELSE 2
                                    END
                                WHEN @Emp_Pay_Freq = 'A' THEN ''
                           END
                       ) ,
                 CASE WHEN eor.Pay_Frequency = 'W' THEN
                 ( non.Tax_Rate * non.Wage_Base_W ) / 100
                      WHEN eor.Pay_Frequency = 'BW' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 2.000000 ) / 100
                      WHEN eor.Pay_Frequency = 'SM' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 24.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'M' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 12.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'Q' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 4.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'SA' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 2.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'A' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 52.000000 ) / 100
                 END ,
                 non.Tax_Rate ,
                 non.Wage_Base_W;


				 --SELECT * FROM #old_tax_details
        UPDATE #old_tax_details
        SET    taxalreadydeducted = tax.Amount
        FROM   #old_tax_details otd
               JOIN CapsPay.Ps_Eor_Tax tax ON tax.Ps_Eor_Tax_Id = otd.Ps_Eor_Tax_Id
			                                  AND tax.State = otd.Work_State
                                              AND tax.Is_Deleted = 0;

        SELECT   Work_Period ,
                 SUM(taxalreadydeducted) AS taxalreadydeducted ,
                 limit ,
                 SUM(G_Gross) AS G_Gross ,
                 Tax_Rate ,
                 Wage_Base_W
        INTO     #tmp_old_tax_data
        FROM     #old_tax_details AS a
        GROUP BY Work_Period ,
                 limit ,
                 Tax_Rate ,
                 Wage_Base_W;
				-- SELECT * FROM #old_tax_details

        SELECT   CONCAT(
                           CONVERT(VARCHAR, YEAR(tcg.Work_Start_Date)) ,
                           CASE WHEN @Emp_Pay_Freq = 'W' THEN
                                    DATEPART(WEEK, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'BW' THEN
                                    FLOOR(DATEPART(Wk, tcg.Work_Start_Date) / 2)
                                    + DATEPART(Wk, tcg.Work_Start_Date) % 2
                                WHEN @Emp_Pay_Freq = 'SM' THEN
                                    CASE WHEN DATEPART(Dd, tcg.Work_Start_Date) <= 15 THEN
                           (( DATEPART(Mm, tcg.Work_Start_Date) * 2 ) - 1 )
                                         ELSE
                           ( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                    END
                                WHEN @Emp_Pay_Freq = 'M' THEN
                                    DATEPART(MONTH, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'Q' THEN
                                    DATEPART(QUARTER, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'SA' THEN
                                    CASE WHEN DATEPART(Mm, tcg.Work_Start_Date) < 7 THEN
                                             1
                                         ELSE 2
                                    END
                                WHEN @Emp_Pay_Freq = 'A' THEN ''
                           END
                       ) AS Work_Period ,
                 SUM(tcg.G_Gross) AS G_Gross ,
                 non.Tax_Rate AS Tax_Rate ,
                 non.Wage_Base_W AS Wage_Base_W ,
                 CASE WHEN eor.Pay_Frequency = 'W' THEN
                 ( non.Tax_Rate * non.Wage_Base_W ) / 100
                      WHEN eor.Pay_Frequency = 'BW' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 2.000000 ) / 100
                      WHEN eor.Pay_Frequency = 'SM' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 24.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'M' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 12.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'Q' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * ( 52.000000 / 4.000000 ))
                 / 100
                      WHEN eor.Pay_Frequency = 'SA' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * ( 52.000000 / 2.000000 ))
                 / 100
                      WHEN eor.Pay_Frequency = 'A' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 52.000000 ) / 100
                 END AS limit ,
                 eor.Pay_Frequency AS Pay_Frequency ,
                 DATEPART(WEEK, tcg.Work_Start_Date) AS workperiodweek ,
                 IIF(tch.Timecard_Type_Id IN (5,3) ,
                     IIF(
                         DATEDIFF(
                                     DAY ,
                                     MIN(tcg.Work_Start_Date),
                                     MAX(tcg.Work_End_Date)
                                 ) / 7
                         + IIF(
                               DATEDIFF(
                                           DAY ,
                                           MIN(tcg.Work_Start_Date),
                                           MAX(tcg.Work_End_Date)
                                       ) % 7 > 0 ,
                               1 ,
                               0) = 0 ,
                         DATEDIFF(
                                     DAY ,
                                     MIN(tcg.Work_Start_Date),
                                     MAX(tcg.Work_End_Date)
                                 ) / 7
                         + IIF(
                               DATEDIFF(
                                           DAY ,
                                           MIN(tcg.Work_Start_Date),
                                           MAX(tcg.Work_End_Date)
                                       ) % 7 > 0 ,
                               1 ,
                               0) + 1,
                         DATEDIFF(
                                     DAY ,
                                     MIN(tcg.Work_Start_Date),
                                     MAX(tcg.Work_End_Date)
                                 ) / 7
                         + IIF(
                               DATEDIFF(
                                           DAY ,
                                           MIN(tcg.Work_Start_Date),
                                           MAX(tcg.Work_End_Date)
                                       ) % 7 > 0 ,
                               1 ,
                               0)),
                     0) AS hrc_week_count ,
                 tch.Timecard_Type_Id,
				 ps.Invoice_Group_Id,
				 invg.Is_Checks_Printed 
        INTO     #tmp_current_worked_weeks
        FROM     CapsPay.Ps_Pay_Sheet ps
		         INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id AND invg.Is_Deleted=0
                 INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                              AND tch.Is_Deleted = 0
                 JOIN CapsPay.Eo_Eor_Employee eor ON eor.Eor_Employee_Id = tch.Eor_Employee_Id
                                                     AND eor.Is_Deleted = 0
                 JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                       AND tcg.Is_Deleted = 0
                                                       AND tcg.Is_Taxable = 1
                 JOIN CapsPay.Pr_Tax_Non_Symmetry non ON non.Tax_Type_Id = @P_Tax_Type_Id
                                                         AND non.Is_Deleted = 0
                 JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = non.Tax_Type_Id
                                                AND pt.Tax_Type_Id = @P_Tax_Type_Id
                                                AND pt.State = tcg.Work_State
        WHERE    ps.Eor_Employee_Id = @P_Eor_Employee_Id
                 AND tch.Is_Deleted = 0
                 --AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
        GROUP BY eor.Pay_Frequency ,
                 non.Tax_Rate ,
                 non.Wage_Base_W ,
                 tch.Timecard_Type_Id ,
                 DATEPART(WEEK, tcg.Work_Start_Date) ,
                 CASE WHEN eor.Pay_Frequency = 'W' THEN
                 ( non.Tax_Rate * non.Wage_Base_W ) / 100
                      WHEN eor.Pay_Frequency = 'BW' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 2.000000 ) / 100
                      WHEN eor.Pay_Frequency = 'SM' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 24.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'M' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 12.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'Q' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 4.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'SA' THEN
                 (( non.Tax_Rate * non.Wage_Base_W )
                  * ( 52.000000 / 2.000000 )
                 ) / 100
                      WHEN eor.Pay_Frequency = 'A' THEN
                 (( non.Tax_Rate * non.Wage_Base_W ) * 52.000000 ) / 100
                 END ,
                 CONCAT(
                           CONVERT(VARCHAR, YEAR(tcg.Work_Start_Date)) ,
                           CASE WHEN @Emp_Pay_Freq = 'W' THEN
                                    DATEPART(WEEK, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'BW' THEN
                                    FLOOR(DATEPART(Wk, tcg.Work_Start_Date)
                                          / 2
                                         )
                                    + DATEPART(Wk, tcg.Work_Start_Date) % 2
                                WHEN @Emp_Pay_Freq = 'SM' THEN
                                    CASE WHEN DATEPART(
                                                          Dd ,
                                                          tcg.Work_Start_Date
                                                      ) <= 15 THEN
                           (( DATEPART(Mm, tcg.Work_Start_Date) * 2 ) - 1 )
                                         ELSE
                           ( DATEPART(Mm, tcg.Work_Start_Date) * 2 )
                                    END
                                WHEN @Emp_Pay_Freq = 'M' THEN
                                    DATEPART(MONTH, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'Q' THEN
                                    DATEPART(QUARTER, tcg.Work_Start_Date)
                                WHEN @Emp_Pay_Freq = 'SA' THEN
                                    CASE WHEN DATEPART(
                                                          Mm ,
                                                          tcg.Work_Start_Date
                                                      ) < 7 THEN 1
                                         ELSE 2
                                    END
                                WHEN @Emp_Pay_Freq = 'A' THEN ''
                           END
                       ),ps.Invoice_Group_Id,invg.Is_Checks_Printed;

					   --SELECT *  FROM #tmp_current_worked_weeks

        SELECT CONVERT(
                          DECIMAL(22, 4) ,
                          CASE WHEN a.Timecard_Type_Id  IN (5,3) THEN
                                   IIF(a.Pay_Frequency = 'W' ,
                                       IIF(
                                           a.G_Gross / a.hrc_week_count < a.Wage_Base_W ,
                                           (( a.G_Gross / a.hrc_week_count )
                                            * a.Tax_Rate
                                           ) / 100,
                                           ( a.Wage_Base_W * a.Tax_Rate )
                                           / 100),
                                       IIF(
                                           a.G_Gross / a.hrc_week_count < a.Wage_Base_W ,
                                           (( a.G_Gross / a.hrc_week_count )
                                            * a.Tax_Rate
                                           ) / 100,
                                           ( a.Wage_Base_W * a.Tax_Rate )
                                           / 100) * a.hrc_week_count)
                               ELSE
                                   CASE WHEN a.Pay_Frequency = 'W' THEN
                                            IIF(a.G_Gross < a.Wage_Base_W ,
                                                ( a.G_Gross * a.Tax_Rate )
                                                / 100,
                                                ( a.Wage_Base_W * a.Tax_Rate )
                                                / 100)
                                        WHEN a.Pay_Frequency = 'BW' THEN
                                            IIF(a.G_Gross / 2 < a.Wage_Base_W ,
                                                ((( a.G_Gross / 2 )
                                                  * a.Tax_Rate
                                                 ) / 100
                                                )
                                                * 2.000000,
                                                (( a.Wage_Base_W * a.Tax_Rate )
                                                 / 100
                                                )
                                                *   (   SELECT COUNT(DISTINCT
                                                                        workperiodweek
                                                                    )
                                                        FROM   #tmp_current_worked_weeks curweek
                                                        WHERE  curweek.Work_Period = a.Work_Period
                                                    ))
                                        WHEN a.Pay_Frequency = 'SM' THEN
                                            IIF(
                                                a.G_Gross
                                                / ( 52.000000 / 24.000000 ) < a.Wage_Base_W ,
                                                (( a.G_Gross
                                                   / ( 52.000000 / 24.000000 )
                                                   * a.Tax_Rate
                                                 ) / 100
                                                )
                                                * (( a.Wage_Base_W
                                                     * a.Tax_Rate
                                                   ) / 100
                                                  )
                                                * ( IIF(
                                                           (   SELECT COUNT(DISTINCT
                                                                               workperiodweek
                                                                           )
                                                               FROM   #tmp_current_worked_weeks curweek
                                                               WHERE  curweek.Work_Period = a.Work_Period
                                                           ) = 3 ,
                                                           ( 52.000000
                                                             / 24.000000
                                                           ) ,
                                                        (   SELECT COUNT(DISTINCT
                                                                            workperiodweek
                                                                        )
                                                            FROM   #tmp_current_worked_weeks curweek
                                                            WHERE  curweek.Work_Period = a.Work_Period
                                                        ))
                                                  ) ,
                                                (( a.Wage_Base_W * a.Tax_Rate )
                                                 / 100
                                                )
                                                * ( IIF(
                                                           (   SELECT COUNT(DISTINCT
                                                                               workperiodweek
                                                                           )
                                                               FROM   #tmp_current_worked_weeks curweek
                                                               WHERE  curweek.Work_Period = a.Work_Period
                                                           ) = 3 ,
                                                           ( 52.000000
                                                             / 24.000000
                                                           ) ,
                                                        (   SELECT COUNT(DISTINCT
                                                                            workperiodweek
                                                                        )
                                                            FROM   #tmp_current_worked_weeks curweek
                                                            WHERE  curweek.Work_Period = a.Work_Period
                                                        ))
                                                  ))
                                        WHEN a.Pay_Frequency = 'M' THEN
                                            IIF(
                                                a.G_Gross
                                                / ( 52.000000 / 12.000000 ) < a.Wage_Base_W ,
                                                (( a.G_Gross
                                                   / ( 52.000000 / 12.000000 )
                                                   * a.Tax_Rate
                                                 ) / 100
                                                )
                                                *   (   SELECT COUNT(DISTINCT
                                                                        workperiodweek
                                                                    )
                                                        FROM   #tmp_current_worked_weeks curweek
                                                        WHERE  curweek.Work_Period = a.Work_Period
                                                    ) ,
                                                (( a.Wage_Base_W * a.Tax_Rate )
                                                 / 100
                                                )
                                                * ( 52.000000 / 12.000000 ))
                                        WHEN a.Pay_Frequency = 'Q' THEN
                                            IIF(
                                                a.G_Gross
                                                / ( 52.000000 / 4.000000 ) < a.Wage_Base_W ,
                                                (( a.G_Gross
                                                   / ( 52.000000 / 4.000000 )
                                                   * a.Tax_Rate
                                                 ) / 100
                                                )
                                                *   (   SELECT COUNT(DISTINCT
                                                                        workperiodweek
                                                                    )
                                                        FROM   #tmp_current_worked_weeks curweek
                                                        WHERE  curweek.Work_Period = a.Work_Period
                                                    ) ,
                                                (( a.Wage_Base_W * a.Tax_Rate )
                                                 / 100
                                                )
                                                * ( 52.000000 / 4.000000 ))
                                        WHEN a.Pay_Frequency = 'SA' THEN
                                            IIF(
                                                a.G_Gross
                                                / ( 52.000000 / 2.000000 ) < a.Wage_Base_W ,
                                                (( a.G_Gross
                                                   / ( 52.000000 / 2.000000 )
                                                   * a.Tax_Rate
                                                 ) / 100
                                                )
                                                *   (   SELECT COUNT(DISTINCT
                                                                        workperiodweek
                                                                    )
                                                        FROM   #tmp_current_worked_weeks curweek
                                                        WHERE  curweek.Work_Period = a.Work_Period
                                                    ) ,
                                                (( a.Wage_Base_W * a.Tax_Rate )
                                                 / 100
                                                )
                                                * ( 52.000000 / 2.000000 ))
                                        WHEN a.Pay_Frequency = 'A' THEN
                                            IIF(
                                                a.G_Gross / ( 52.000000 ) < a.Wage_Base_W ,
                                                (( a.G_Gross / ( 52.000000 )
                                                   * a.Tax_Rate
                                                 ) / 100
                                                )
                                                *   (   SELECT COUNT(DISTINCT
                                                                        workperiodweek
                                                                    )
                                                        FROM   #tmp_current_worked_weeks curweek
                                                        WHERE  curweek.Work_Period = a.Work_Period
                                                    ) ,
                                                (( a.Wage_Base_W * a.Tax_Rate )
                                                 / 100
                                                ) * ( 52.000000 ))
                                   END
                          END
                      ) AS tax_amount ,
               a.Work_Period ,
               CASE WHEN a.Timecard_Type_Id  IN (5,3) THEN
                        IIF(a.Pay_Frequency = 'W' ,
                            ( a.Tax_Rate * a.Wage_Base_W ) / 100,
                            (( a.Tax_Rate * a.Wage_Base_W )
                             * a.hrc_week_count
                            ) / 100)
                    ELSE
                        CASE WHEN a.Pay_Frequency = 'W' THEN
               ( a.Tax_Rate * a.Wage_Base_W ) / 100
                             WHEN a.Pay_Frequency = 'BW' THEN
               (( a.Tax_Rate * a.Wage_Base_W )
                *   (   SELECT COUNT(DISTINCT workperiodweek)
                        FROM   #tmp_current_worked_weeks curweek
                        WHERE  curweek.Work_Period = a.Work_Period
                    )
               ) / 100
                             WHEN a.Pay_Frequency = 'SM' THEN
               (( a.Tax_Rate * a.Wage_Base_W )
                *   (   SELECT COUNT(DISTINCT workperiodweek)
                        FROM   #tmp_current_worked_weeks curweek
                        WHERE  curweek.Work_Period = a.Work_Period
                    )
               ) / 100
                             WHEN a.Pay_Frequency = 'M' THEN
               (( a.Tax_Rate * a.Wage_Base_W )
                *   (   SELECT COUNT(DISTINCT workperiodweek)
                        FROM   #tmp_current_worked_weeks curweek
                        WHERE  curweek.Work_Period = a.Work_Period
                    )
               ) / 100
                             WHEN a.Pay_Frequency = 'Q' THEN
               (( a.Tax_Rate * a.Wage_Base_W )
                *   (   SELECT COUNT(DISTINCT workperiodweek)
                        FROM   #tmp_current_worked_weeks curweek
                        WHERE  curweek.Work_Period = a.Work_Period
                    )
               ) / 100
                             WHEN a.Pay_Frequency = 'SA' THEN
               (( a.Tax_Rate * a.Wage_Base_W )
                *   (   SELECT COUNT(DISTINCT workperiodweek)
                        FROM   #tmp_current_worked_weeks curweek
                        WHERE  curweek.Work_Period = a.Work_Period
                    )
               ) / 100
                             WHEN a.Pay_Frequency = 'A' THEN
               (( a.Tax_Rate * a.Wage_Base_W )
                *   (   SELECT COUNT(DISTINCT workperiodweek)
                        FROM   #tmp_current_worked_weeks curweek
                        WHERE  curweek.Work_Period = a.Work_Period
                    )
               ) / 100
                        END
               END AS limit ,
               a.G_Gross,
			   a.Invoice_Group_Id,
			   a.workperiodweek,
			   a.Is_Checks_Printed
        INTO   #tmp_current_tax_data
        FROM   #tmp_current_worked_weeks a;
		SELECT SUM(tax_amount) AS tax_amount,
			   work_period,
			   limit,
			   SUM(g_gross) AS g_gross
		INTO   #old_data
		FROM   #tmp_current_tax_data
		WHERE  invoice_group_id != @P_Invoice_Group_Id AND Is_Checks_Printed= 1
		GROUP BY Work_Period,limit


		SELECT SUM(tax_amount) AS tax_amount,
			   work_period,
			   limit,
			   SUM(g_gross) AS g_gross,
			   invoice_group_id
		INTO   #cur_data
		FROM   #tmp_current_tax_data
		WHERE  invoice_group_id = @P_Invoice_Group_Id
		GROUP BY Work_Period,limit,workperiodweek,Invoice_Group_Id



		UPDATE #tmp_old_tax_data
		SET    taxalreadydeducted = olddata.tax_amount
		FROM   #tmp_old_tax_data old
			   JOIN #old_data olddata ON olddata.work_period = old.work_period

		UPDATE #cur_data
		SET    tax_amount = iif(old_data.taxalreadydeducted >= iif (old_data.limit > cdata.limit, old_data.limit, cdata.limit), 0.00,
												iif((iif (old_data.limit > cdata.limit, old_data.limit - taxalreadydeducted, cdata.limit - taxalreadydeducted)) < cdata.tax_amount,
												iif (old_data.limit > cdata.limit,
												old_data.limit - taxalreadydeducted, cdata.limit - taxalreadydeducted), cdata.tax_amount))
		FROM   #cur_data cdata
			   LEFT JOIN #tmp_old_tax_data old_data ON old_data.work_period = cdata.work_period 


        SELECT SUM(   CASE WHEN limit < tax_amount THEN limit
                           ELSE tax_amount
                      END
                  ) AS tax_amount
        FROM   (   SELECT *
                   FROM   #cur_data
               ) AS b;
    END;