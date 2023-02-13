SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_get_timecard_totals]
    (
        @P_Timecard_Header_Id BIGINT
    )
AS
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;

    BEGIN
        DECLARE @V_Fringe_Line_Count INT;

        CREATE TABLE #tch_totals
            (
                id INT IDENTITY ,
                sortorder DECIMAL(10, 2) ,
                keyfield VARCHAR(4000) ,
                valuefield DECIMAL(18, 2)
            );

        BEGIN TRY
            INSERT INTO #tch_totals
                        SELECT   1
                                 + CONVERT(
                                              DECIMAL(10, 2) ,
                                              ROW_NUMBER() OVER ( ORDER BY ( CONVERT(
                                                                                        FLOAT ,
                                                                                        tcg.G_Mult
                                                                                        / 100.000000
                                                                                    )
                                                                           )
                                                                )
                                          ) / 100 AS sortOrder ,
                                 CONCAT(
                                           SUM(tcg.G_Hours) ,
                                           IIF(
                                               ISNULL(tcg.Pay_Type_Code, '') LIKE '%Day%' ,
                                               ' Day(s) ' ,
                                               ' Hours X '),
                                           CONVERT(
                                                      FLOAT ,
                                                      ( tcg.G_Mult / 100.00 )
                                                  ) ,
                                           ' @ ' ,
                                           IIF(
                                               ISNULL(tcg.Pay_Type_Code, '') LIKE '%DAY%' ,
                                               tcg.Hourly_Pay_Rate,
                                               tcg.G_Calc_Pay_Rate),
                                           ' (' ,
                                           tcg.Pay_Type_Code,
                                           ')'
                                       ) AS keyField ,
                                 SUM(tcg.G_Gross) AS valueField
                        FROM     CapsPay.vw_tc_timecard_gross tcg
                                 INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                              AND tch.Is_Deleted = 0
                        WHERE    tcg.Is_Deleted = 0
                                 AND tcg.Pay_Type_Code NOT LIKE 'FR%'
                                 AND tcg.Pay_Type_Code NOT LIKE 'MP%'
                                 AND tcg.Pay_Type_Code NOT LIKE 'RESTV%'
                                 AND tcg.Pay_Type_Code NOT LIKE 'NP%'
                                 AND tcg.Pay_Type_Code NOT LIKE 'LD%'
                                 AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                        GROUP BY tcg.Pay_Type_Code ,
                                 tcg.G_Mult ,
                                 IIF(
                                     ISNULL(tcg.Pay_Type_Code, '') LIKE '%DAY%' ,
                                     tcg.Hourly_Pay_Rate,
                                     tcg.G_Calc_Pay_Rate) ,
                                 tch.Rate_Units
                        HAVING   SUM(tcg.G_Gross) > 0
                        ORDER BY tcg.G_Mult ,
                                 tcg.Pay_Type_Code ,
                                 IIF(
                                     ISNULL(tcg.Pay_Type_Code, '') LIKE '%DAY%' ,
                                     tcg.Hourly_Pay_Rate,
                                     tcg.G_Calc_Pay_Rate);

            INSERT INTO #tch_totals
                        SELECT   2 AS sortOrder ,
                                 'Meal Penalties/Allowances/Buy-Outs (MP)' AS keyField ,
                                 SUM(tcg.G_Gross) AS valueField
                        FROM     CapsPay.vw_tc_timecard_gross tcg
                        WHERE    tcg.Is_Deleted = 0
                                 AND tcg.Pay_Type_Code LIKE 'MP%'
                                 AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                        GROUP BY tcg.Pay_Type_Code
                        HAVING   SUM(tcg.G_Gross) > 0;

            INSERT INTO #tch_totals
                        SELECT   2.1 AS sortOrder ,
                                 'Rest Violation Penalties (RV)' AS keyField ,
                                 SUM(tcg.G_Gross) AS valueField
                        FROM     CapsPay.vw_tc_timecard_gross tcg
                        WHERE    tcg.Is_Deleted = 0
                                 AND tcg.Pay_Type_Code LIKE 'RESTV%'
                                 AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                        GROUP BY tcg.Pay_Type_Code
                        HAVING   SUM(tcg.G_Gross) > 0;

            INSERT INTO #tch_totals
                        SELECT   2.2 AS sortOrder ,
                                 'Night Premiums (NP)' AS keyField ,
                                 SUM(tcg.G_Gross) AS valueField
                        FROM     CapsPay.vw_tc_timecard_gross tcg
                        WHERE    tcg.Is_Deleted = 0
                                 AND tcg.Pay_Type_Code LIKE 'NP%'
                                 AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                        GROUP BY tcg.Pay_Type_Code
                        HAVING   SUM(tcg.G_Gross) > 0;

            INSERT INTO #tch_totals
                        SELECT   2.2 AS sortOrder ,
                                 'Long Day Penalties (LD)' AS keyField ,
                                 SUM(tcg.G_Gross) AS valueField
                        FROM     CapsPay.vw_tc_timecard_gross tcg
                        WHERE    tcg.Is_Deleted = 0
                                 AND tcg.Pay_Type_Code LIKE 'LD%'
                                 AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                        GROUP BY tcg.Pay_Type_Code
                        HAVING   SUM(tcg.G_Gross) > 0;

            INSERT INTO #tch_totals
                        SELECT *
                        FROM   (   SELECT 3 AS sortOrder ,
                                          'Expenses' AS keyField ,
                                          SUM(tce.Expense_Amount) AS valueField
                                   FROM   CapsPay.vw_tc_expense tce
                                   WHERE  tce.Is_Deleted = 0
                                          AND tce.Timecard_Header_Id = @P_Timecard_Header_Id
                               ) AS a
                        WHERE  ISNULL(a.valueField, 0) > 0;

            INSERT INTO #tch_totals
                        SELECT 4 AS sortOrder ,
                               'Total' AS keyField ,
                               SUM(valueField) AS valueField
                        FROM   (   SELECT tcg.G_Gross AS valueField
                                   FROM   CapsPay.vw_tc_timecard_gross tcg
                                   WHERE  tcg.Is_Deleted = 0
                                          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                                          AND tcg.Pay_Type_Code NOT LIKE 'FR%'
                                   UNION ALL
                                   SELECT tcg.Expense_Amount AS valueField
                                   FROM   CapsPay.vw_tc_expense tcg
                                          INNER JOIN CapsPay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.Expense_Definition_Id = tcg.Expense_Definition_Id
                                                                                                         AND exp_def.Is_Deleted = 0
                                   WHERE  tcg.Is_Deleted = 0
                                          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                                          AND exp_def.Expense_Code NOT LIKE 'FR%'
                                   UNION ALL
                                   SELECT tcg.Other_Pay_Total_Gross AS valueField
                                   FROM   CapsPay.vw_Tc_Other_Pay tcg
                                          INNER JOIN CapsPay.As_Other_Pay_Definition exp_def ( NOLOCK ) ON exp_def.Other_Pay_Definition_Id = tcg.Other_Pay_Definition_Id
                                                                                                           AND exp_def.Is_Deleted = 0
                                   WHERE  tcg.Is_Deleted = 0
                                          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                                          AND exp_def.Other_Pay_Code NOT LIKE 'FR%'
                               ) AS a;

            SELECT   5
                     + CONVERT(
                                  DECIMAL(10, 2) ,
                                  ROW_NUMBER() OVER ( ORDER BY ( CONVERT(
                                                                            FLOAT ,
                                                                            ( tcg.G_Mult
                                                                              / 100.000000
                                                                            )
                                                                        )
                                                               )
                                                    )
                              ) / 100 AS sortOrder ,
                     CONCAT(
                               SUM(tcg.G_Hours) ,
                               ' Hours X ' ,
                               CONVERT(FLOAT, ( tcg.G_Mult / 100.000000 )),
                               ' @ ' ,
                               tcg.Hourly_Pay_Rate,
                               ' (' ,
                               tcg.Pay_Type_Code,
                               ')'
                           ) AS keyField ,
                     SUM(tcg.G_Gross) AS valueField
            INTO     #tmp_fringe_totals
            FROM     CapsPay.vw_tc_timecard_gross tcg
            WHERE    tcg.Is_Deleted = 0
                     AND tcg.Pay_Type_Code LIKE 'FR%'
                     AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
            GROUP BY tcg.Pay_Type_Code ,
                     tcg.G_Mult ,
                     tcg.Hourly_Pay_Rate;

            SET @V_Fringe_Line_Count = (   SELECT COUNT(*)
                                           FROM   #tmp_fringe_totals
                                       );

            IF @V_Fringe_Line_Count > 1
                BEGIN
                    INSERT INTO #tch_totals
                                SELECT 5 ,
                                       'Employee Fringes' ,
                                       SUM(valueField)
                                FROM   #tmp_fringe_totals
                                WHERE  ISNULL(valueField, 0) > 0;
                END;
            ELSE
                BEGIN
                    INSERT INTO #tch_totals
                                SELECT sortOrder ,
                                       keyField ,
                                       valueField
                                FROM   #tmp_fringe_totals
                                WHERE  ISNULL(valueField, 0) > 0;
                END;

            INSERT INTO #tch_totals
                        SELECT *
                        FROM   (   SELECT 6 AS sortOrder ,
                                          'Employer Fringes' AS keyField ,
                                          COALESCE(SUM(Fringe_Amount), 0) AS valueField
                                   FROM   CapsPay.Tc_Fringe AS tcf
                                          INNER JOIN CapsPay.Fr_Fringe_Line fl ON fl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                                   --AND fl.is_deleted = 0  
                                   /*removed is_deleted=0, because used fringe lines deleted */
                                   WHERE  tcf.Is_Deleted = 0
                                          AND fl.Is_Bill_To_Client = 1
                                          AND Timecard_Header_Id = @P_Timecard_Header_Id
                               ) AS a
                        WHERE  ISNULL(a.valueField, 0) > 0;

            SELECT   sortorder AS sortOrder ,
                     keyfield AS keyField ,
                     valuefield AS valueField
            FROM     #tch_totals
            ORDER BY id ,
                     sortOrder;
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;