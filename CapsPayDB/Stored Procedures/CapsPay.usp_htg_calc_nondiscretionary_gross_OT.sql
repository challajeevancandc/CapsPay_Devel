SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_htg_calc_nondiscretionary_gross_OT]
    @P_Timecard_Header_Id BIGINT,
    @P_User_Id            INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY
            DROP TABLE IF EXISTS #tmp_keys;
            DROP TABLE IF EXISTS #tmp_nondisc_gross;
            DROP TABLE IF EXISTS #tmp_total_nondisc_gross;
            DROP TABLE IF EXISTS #tmp_final;
            DROP TABLE IF EXISTS #tmp_total_work_hours;
			DROP TABLE IF EXISTS #tmp_keys_Detail;

            IF @P_User_Id IS NULL
                SET @P_User_Id =
                (
                    SELECT
                        Updated_By
                    FROM
                        CapsPay.Tc_Timecard_Header
                    WHERE
                        Timecard_Header_Id = @P_Timecard_Header_Id
                );

            -- Tmp Key insert  
            -- Applies to Non union workers in CA and having wages.

            SELECT
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Day_Id,
                    tcd.G_Date                                                                 AS G_Date,
                    IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate)                          AS Pay_Rate,
                    IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours) AS Guarantee_Hours,
                    tcg.G_Hours                                                                AS work_hours,
                    tch.Rate_Units,
                    tcg.Union_Local_Id,
                    tcg.Work_State,
                   CASE
                        WHEN
                            (
                                Eor_Id = 3
                                OR
                                    (
                                        sched_occ.Description LIKE '%exempt%'
                                        AND sched_occ.Description NOT LIKE '%non-exempt%'
                                    )
                            )
                            THEN
                            1
                        ELSE
                            0
                    END																			AS IsExempt,
					tcg.G_Calc_Pay_Rate															AS Calc_Pay_Rate,
					pb.Batch_Type																AS BatchType,
					tch.Timecard_Type_Id														AS Timecard_TypeId,
					CASE WHEN tch.Timecard_Type_Id = 1 
							  AND (DATEPART(WEEKDAY,tcg.Work_Start_Date) IN (1,7) AND pt.Pay_Type = '15' )
								THEN 1 
									ELSE pt.Is_Regular_Pay			
										END														AS Regular_Pay
            INTO
                    #tmp_keys_Detail
            FROM
                    CapsPay.Tc_Timecard_Header     tch
                JOIN
                    CapsPay.Tc_Timecard_Day        tcd
                        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcd.Is_Deleted = 0
                JOIN
                    CapsPay.Pa_Batch               pb
                        ON pb.Batch_Id = tch.Batch_Id
                           AND pb.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project             proj
                        ON proj.Project_Id = pb.Project_Id
                           AND proj.Is_Deleted = 0
                           AND proj.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Cl_Client              cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                           AND cl.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Ax_Union_Local         un
                        ON un.Union_Local_Id = tch.Union_Local_Id
                           AND un.Is_Deleted = 0
                           AND un.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Tc_Timecard_Gross      tcg
                        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                           AND tcg.Is_Deleted = 0
                           AND tcg.Union_Id = 'NON'
                JOIN
                    CapsPay.Pr_Pay_Type            pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                JOIN
                    CapsPay.Hg_Schedule_Occupation sched_occ
                        ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                        tcg.Schedule_Occupation_Id,
                                                                        tcd.Schedule_Occupation_Id
                                                                    )
            WHERE
                    tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                    AND tcg.Is_Actual_Work = 1
                    AND tcg.G_Gross > 0.00;

            SELECT
                Timecard_Header_Id,
                Timecard_Day_Id,
                G_Date,
                Pay_Rate,
                Guarantee_Hours,
                SUM(work_hours) AS work_hours,
                Rate_Units,
                Union_Local_Id,
                Work_State,
                IsExempt,
				Calc_Pay_Rate,
				BatchType,
				Timecard_TypeId,
				Regular_Pay
            INTO
                #tmp_keys
            FROM
                #tmp_keys_Detail
            WHERE
                Timecard_Header_Id = @P_Timecard_Header_Id
            GROUP BY
                Timecard_Header_Id,
                Timecard_Day_Id,
                G_Date,
                Pay_Rate,
                Guarantee_Hours,
                Rate_Units,
                Union_Local_Id,
                Work_State,
                IsExempt,
				Calc_Pay_Rate,
				BatchType,
				Timecard_TypeId,
				Regular_Pay;

            -- Temp key gross

            DROP TABLE IF EXISTS #tmp_nondisc_gross;

            SELECT
                tmp.Timecard_Header_Id,
                tmp.Work_Start_Date,
                tmp.G_Gross,
                tmp.Pay_Rate,
                tmp.source,
                tmp.Pay_Type_Id
            INTO
                #tmp_nondisc_gross
            FROM
                (
                    SELECT
                            tcg.Timecard_Header_Id,
                            tcg.Work_Start_Date,
                            tcg.G_Gross,
                            tcg.Pay_Rate,
                            'gross' AS source,
                            tcg.Pay_Type_Id
                    FROM
                            (
                                SELECT DISTINCT
                                       Timecard_Header_Id
                                FROM
                                       #tmp_keys
                            )                         tkey
                        JOIN
                            CapsPay.Tc_Timecard_Gross tcg
                                ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                   AND tcg.Is_Deleted = 0
                        JOIN
                            CapsPay.Pr_Pay_Type       pt
                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                   AND pt.Is_Deleted = 0
                                   AND pt.Is_Nondiscretionary = 1
                    UNION ALL
                    SELECT
                            tkey.Timecard_Header_Id,
                            tcg.Expense_Date,
                            tcg.Expense_Amount,
                            tcg.Expense_Rate,
                            'expense' AS source,
                            tcg.Pay_Type_Id
                    FROM
                            (
                                SELECT DISTINCT
                                       Timecard_Header_Id
                                FROM
                                       #tmp_keys
                            )                   tkey
                        JOIN
                            CapsPay.Tc_Expense  tcg
                                ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                   AND tcg.Is_Deleted = 0
                        JOIN
                            CapsPay.Pr_Pay_Type pt
                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                   AND pt.Is_Deleted = 0
                                   AND pt.Is_Nondiscretionary = 1
                    UNION ALL
                    SELECT
                            tcg.Timecard_Header_Id,
                            tcg.Other_Pay_Date,
                            tcg.Other_Pay_Total_Gross,
                            tcg.Other_Pay_Rate,
                            'otherpay' AS source,
                            tcg.Pay_Type_Id
                    FROM
                            (
                                SELECT DISTINCT
                                       Timecard_Header_Id
                                FROM
                                       #tmp_keys
                            )                    tkey
                        JOIN
                            CapsPay.Tc_Other_Pay tcg
                                ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                   AND tcg.Is_Deleted = 0
                        JOIN
                            CapsPay.Pr_Pay_Type  pt
                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                   AND pt.Is_Deleted = 0
                                   AND pt.Is_Nondiscretionary = 1
                ) tmp;

            DROP TABLE IF EXISTS #tmp_total_nondisc_gross;
            SELECT
                Timecard_Header_Id,
                SUM(G_Gross) AS nondiscgross
            INTO
                #tmp_total_nondisc_gross
            FROM
                #tmp_nondisc_gross
            GROUP BY
                Timecard_Header_Id;

            DROP TABLE IF EXISTS #tmp_total_work_hours;
            SELECT
                Timecard_Header_Id,
                SUM(work_hours) AS total_work_hours
            INTO
                #tmp_total_work_hours
            FROM
                #tmp_keys
				WHERE Regular_Pay = 1
            GROUP BY
                Timecard_Header_Id;

            -- non-exempt employee when they are getting paid overtime  
            DROP TABLE IF EXISTS #tmp_final;
            SELECT  DISTINCT
                    tmpkey.Timecard_Header_Id,
                    tmpkey.Pay_Rate,
                    tcg.nondiscgross,
                    tch.Work_Start_Date,
                    IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, twh.total_work_hours) AS g_hours,
                    tmpkey.Rate_Units,
					CASE  WHEN Timecard_TypeId  = 1 
							THEN Calc_Pay_Rate +(tcg.nondiscgross / twh.total_work_hours)
						ELSE
                    CASE
                        WHEN tmpkey.Rate_Units IN (
                                                      'D', 'W'
                                                  )
                            THEN
                    (tmpkey.Pay_Rate / tmpkey.Guarantee_Hours) + (tcg.nondiscgross / twh.total_work_hours)
                        ELSE
                        tmpkey.Pay_Rate + (tcg.nondiscgross / twh.total_work_hours)
                    END                                                                           
					END																			 AS new_payrate
            INTO
                    #tmp_final
            FROM
                    #tmp_total_nondisc_gross  tcg
                JOIN
                    CapsPay.Tc_Timecard_Gross tch
                        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tch.Is_Deleted = 0
                JOIN
                    #tmp_keys                 tmpkey
                        ON tmpkey.Timecard_Header_Id = tcg.Timecard_Header_Id
                           AND tmpkey.G_Date = tch.Work_Start_Date
						   AND tmpkey.Work_State = 'CA'
                JOIN
                    #tmp_total_work_hours     twh
                        ON twh.Timecard_Header_Id = tcg.Timecard_Header_Id
            WHERE
                    tmpkey.IsExempt = 0;

            UPDATE
                    tcg
            SET
                    tcg.G_Calc_Pay_Rate = final.new_payrate,
                    tcg.G_Gross = CONVERT(DECIMAL(20, 2), (tcg.G_Hours * final.new_payrate * tcg.Scale)),
                    tcg.Updated_On = GETDATE(),
                    tcg.Updated_By = @P_User_Id,
                    tcg.Hourly_Ot_Rate = new_payrate,
                    tcg.Hourly_Pay_Rate = new_payrate
            FROM
                    CapsPay.Tc_Timecard_Gross tcg
                JOIN
                    #tmp_final                final
                        ON final.Timecard_Header_Id = tcg.Timecard_Header_Id
                           AND final.Work_Start_Date = tcg.Work_Start_Date
                JOIN
                    #tmp_keys                 tkey
                        ON tkey.Timecard_Header_Id = final.Timecard_Header_Id
                JOIN
                    CapsPay.Pr_Tax_States     st
                        ON tkey.Work_State = st.State_Code
                           AND st.Is_Deleted = 0
                           AND st.Is_Nondiscretionary = 1
                           AND st.Is_Affects_OT_Rule = 1
                JOIN
                    CapsPay.Pr_Pay_Type       pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                           AND pt.Is_Overtime_Pay = 1
                           AND pt.Is_Deleted = 0
            WHERE
                    tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                    AND tcg.Is_Deleted = 0
                    AND ISNULL(tcg.Is_Meal_Penalty, 0) = 0
                    AND tkey.IsExempt = 0;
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


