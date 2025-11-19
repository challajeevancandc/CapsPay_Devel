SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_update_check_report_ids_in_pay_sheet]
    @P_Invoice_Group_Id BIGINT,
    @P_Report_Id INT,
    @P_Report_Group_Id INT,
    @P_Pay_Sheet_Id BIGINT,
    @P_Output BIT
AS
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET NOCOUNT ON;
BEGIN

    BEGIN TRY

        DROP TABLE IF EXISTS #tmp_gross_lines;
        CREATE TABLE #tmp_gross_lines
        (
            Pay_Sheet_Id BIGINT,
            Work_Start_Date DATE,
            Work_End_Date DATE
        );

		IF (@P_Pay_Sheet_Id IS NOT NULL)
		BEGIN 
        INSERT INTO #tmp_gross_lines
        SELECT tch.Pay_Sheet_Id,
               tcg.Work_Start_Date AS Work_Start_Date,
               tcg.Work_End_Date AS Work_End_Date
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
                  AND  ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
        --Expenses  
        INSERT INTO #tmp_gross_lines
        SELECT tch.Pay_Sheet_Id,
               tce.Expense_Date AS Work_Start_Date,
               tce.Expense_Date AS Work_End_Date
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
              AND tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
              AND  ps.Pay_Sheet_Id = @P_Pay_Sheet_Id


        --Other Pay  
        INSERT INTO #tmp_gross_lines
        SELECT tch.Pay_Sheet_Id,
               tco.Other_Pay_Date AS Work_Start_Date,
               tco.Other_Pay_Date AS Work_End_Date
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
              AND  ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
			  END 
			  ELSE 
			  BEGIN 

			          INSERT INTO #tmp_gross_lines
        SELECT tch.Pay_Sheet_Id,
               tcg.Work_Start_Date AS Work_Start_Date,
               tcg.Work_End_Date AS Work_End_Date
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
              AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
              
        --Expenses  
        INSERT INTO #tmp_gross_lines
        SELECT tch.Pay_Sheet_Id,
               tce.Expense_Date AS Work_Start_Date,
               tce.Expense_Date AS Work_End_Date
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
              AND tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
              AND ps.Invoice_Group_Id = @P_Invoice_Group_Id

        --Other Pay  
        INSERT INTO #tmp_gross_lines
        SELECT tch.Pay_Sheet_Id,
               tco.Other_Pay_Date AS Work_Start_Date,
               tco.Other_Pay_Date AS Work_End_Date
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
              AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
			  END 

		DROP TABLE IF EXISTS #ttworking_pp;
		CREATE TABLE #ttworking_pp
			(
				Pay_Sheet_Id     BIGINT,
				pay_period_start DATE,
				pay_period_end   DATE
			);

		INSERT INTO #ttworking_pp		   
        SELECT tcg.Pay_Sheet_Id ,
               MIN(tcg.Work_Start_Date) AS pay_period_start,
               MAX(tcg.Work_End_Date) AS pay_period_end
        --INTO #ttworking_pp
        FROM #tmp_gross_lines tcg
        GROUP BY tcg.Pay_Sheet_Id;


        DECLARE @Year_End INT;

        SET @Year_End = YEAR(GETDATE()) + 5;



        --@P_Report_Id = 1 Payroll Check Generic - Static Pay Period
        IF (@P_Report_Id = 1054 or @P_Report_Id = 1045 or @P_Report_Id = 1020)
        BEGIN
            UPDATE #ttworking_pp
            SET pay_period_start = DATEADD(DAY, (-1 * DATEPART(WEEKDAY, pay_period_start)) + 1, pay_period_start),
                pay_period_end = DATEADD(DAY, 7 - DATEPART(WEEKDAY, pay_period_end), pay_period_end);
        END;

        --@P_Report_Id = 2 Payroll Check Generic -Semi-monthly
        IF (@P_Report_Id = 1078)
        BEGIN
            UPDATE #ttworking_pp
            SET pay_period_start = CASE
                                       WHEN DATEPART(DAY, pay_period_start) <= 15 THEN
                                           DATEADD(DAY, 1 - DATEPART(DAY, pay_period_start), pay_period_start)
                                       ELSE
                                           DATEADD(DAY, 16 - DATEPART(DAY, pay_period_start), pay_period_start)
                                   END,
                pay_period_end = CASE
                                     WHEN DATEPART(DAY, pay_period_end) <= 15 THEN
                                         DATEADD(DAY, 15 - DATEPART(DAY, pay_period_end), pay_period_end)
                                     ELSE
                                         EOMONTH(pay_period_end)
                                 END;

        END;

        --@P_Report_Id = 3 Payroll Check Generic - Biweekly
        IF (@P_Report_Id = 1079)
        BEGIN
            DECLARE @biweek_start_date DATE = '12/26/2021';
            DECLARE @start_date DATE = @biweek_start_date;
            DECLARE @end_date DATE = DATEADD(DAY, 13, @biweek_start_date);

            DROP TABLE IF EXISTS #biweekly_dates;

            CREATE TABLE #biweekly_dates
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                bi_weekly_start_date DATE,
                bi_weekly_end_date DATE
            );
            WHILE (YEAR(@end_date) <= @Year_End)
            BEGIN
                INSERT INTO #biweekly_dates
                (
                    bi_weekly_start_date,
                    bi_weekly_end_date
                )
                VALUES
                (   @start_date, -- bi_weekly_start_date - date
                    @end_date    -- bi_weekly_end_date - date
                    );

                SET @start_date = DATEADD(DAY, 14, @start_date);
                SET @end_date = DATEADD(DAY, 14, @end_date);

            END;
            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                           WD.bi_weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #biweekly_dates WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                         WD.bi_weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #biweekly_dates WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );
        END;

        --@P_Report_Id = 4 Payroll Check Generic - Weekly (Mon-Sun)
        IF (@P_Report_Id = 1080 OR @P_Report_Id = 1090 )
        BEGIN

            UPDATE #ttworking_pp
            SET pay_period_start = DATEADD(
                                              DAY,
                                              2
                                              - IIF(DATEPART(WEEKDAY, pay_period_start) = 1,
                                                    DATEPART(WEEKDAY, pay_period_start) + 7,
                                                    DATEPART(WEEKDAY, pay_period_start)),
                                              pay_period_start
                                          ),
                pay_period_end = DATEADD(
                                            DAY,
                                            8
                                            - IIF(DATEPART(WEEKDAY, pay_period_end) = 1,
                                                  DATEPART(WEEKDAY, pay_period_end) - 7 * -1,
                                                  DATEPART(WEEKDAY, pay_period_end)),
                                            pay_period_end
                                        );
        END;

        --@P_Report_Id = 5 Payroll Check Generic - Biweekly (Sun-sat)
        IF (@P_Report_Id = 1086)
        BEGIN
            DECLARE @biweek_start_date2 DATE = '01/01/2023';
            DECLARE @start_date2 DATE = @biweek_start_date2;
            DECLARE @end_date2 DATE = DATEADD(DAY, 13, @biweek_start_date2);

            DROP TABLE IF EXISTS #biweekly_dates2;

            CREATE TABLE #biweekly_dates2
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                bi_weekly_start_date DATE,
                bi_weekly_end_date DATE
            );
            WHILE (YEAR(@end_date2) <= @Year_End)
            BEGIN
                INSERT INTO #biweekly_dates2
                (
                    bi_weekly_start_date,
                    bi_weekly_end_date
                )
                VALUES
                (   @start_date2, -- bi_weekly_start_date - date
                    @end_date2    -- bi_weekly_end_date - date
                    );

                SET @start_date2 = DATEADD(DAY, 14, @start_date2);
                SET @end_date2 = DATEADD(DAY, 14, @end_date2);

            END;
            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                           WD.bi_weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #biweekly_dates2 WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                         WD.bi_weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #biweekly_dates2 WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );
        END;

        --@P_Report_Id = 6 Payroll Check Generic - Biweekly (Sat-Fri)
        IF (@P_Report_Id = 1097)
        BEGIN
            DECLARE @biweek_start_date2_Sat_Fri DATE = '12/31/2022';
            DECLARE @start_date2_Sat_Fri DATE = @biweek_start_date2_Sat_Fri;
            DECLARE @end_date2_Sat_Fri DATE = DATEADD(DAY, 13, @biweek_start_date2_Sat_Fri);

            DROP TABLE IF EXISTS #biweekly_dates2_Sat_Fri;

            CREATE TABLE #biweekly_dates2_Sat_Fri
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                bi_weekly_start_date DATE,
                bi_weekly_end_date DATE
            );
            WHILE (YEAR(@end_date2_Sat_Fri) <= @Year_End)
            BEGIN
                INSERT INTO #biweekly_dates2_Sat_Fri
                (
                    bi_weekly_start_date,
                    bi_weekly_end_date
                )
                VALUES
                (   @start_date2_Sat_Fri, -- bi_weekly_start_date - date
                    @end_date2_Sat_Fri    -- bi_weekly_end_date - date
                    );

                SET @start_date2_Sat_Fri = DATEADD(DAY, 14, @start_date2_Sat_Fri);
                SET @end_date2_Sat_Fri = DATEADD(DAY, 14, @end_date2_Sat_Fri);

            END;
            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                           WD.bi_weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #biweekly_dates2_Sat_Fri WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                         WD.bi_weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #biweekly_dates2_Sat_Fri WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );
        END;

        --@P_Report_Id = 7 Payroll Check Generic - Biweekly (Thu-wed)
        IF (@P_Report_Id = 1099)
        BEGIN
            DECLARE @biweek_start_date2_Thurs_Wed DATE = '2022-12-22';
            DECLARE @start_date2_Thurs_Wed DATE = @biweek_start_date2_Thurs_Wed;
            DECLARE @end_date2_Thurs_Wed DATE = DATEADD(DAY, 13, @biweek_start_date2_Thurs_Wed);

            DROP TABLE IF EXISTS #biweekly_dates2_Thurs_Wed;

            CREATE TABLE #biweekly_dates2_Thurs_Wed
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                bi_weekly_start_date DATE,
                bi_weekly_end_date DATE
            );
            WHILE (YEAR(@end_date2_Thurs_Wed) <= @Year_End)
            BEGIN
                INSERT INTO #biweekly_dates2_Thurs_Wed
                (
                    bi_weekly_start_date,
                    bi_weekly_end_date
                )
                VALUES
                (   @start_date2_Thurs_Wed, -- bi_weekly_start_date - date
                    @end_date2_Thurs_Wed    -- bi_weekly_end_date - date
                    );

                SET @start_date2_Thurs_Wed = DATEADD(DAY, 14, @start_date2_Thurs_Wed);
                SET @end_date2_Thurs_Wed = DATEADD(DAY, 14, @end_date2_Thurs_Wed);

            END;
            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                           WD.bi_weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #biweekly_dates2_Thurs_Wed WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                         WD.bi_weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #biweekly_dates2_Thurs_Wed WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );
        END;

        --@P_Report_Id = 8 Payroll Check Generic - Biweekly (Mon-Sun)
        IF (@P_Report_Id = 1100)
        BEGIN
            DECLARE @biweek_start_date2_Mon_Sun DATE = '12/19/2022';
            DECLARE @start_date2_Mon_Sun DATE = @biweek_start_date2_Mon_Sun;
            DECLARE @end_date2_Mon_Sun DATE = DATEADD(DAY, 13, @biweek_start_date2_Mon_Sun);

            DROP TABLE IF EXISTS #biweekly_dates2_Mon_Sun;

            CREATE TABLE #biweekly_dates2_Mon_Sun
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                bi_weekly_start_date DATE,
                bi_weekly_end_date DATE
            );
            WHILE (YEAR(@end_date2_Mon_Sun) <= @Year_End)
            BEGIN
                INSERT INTO #biweekly_dates2_Mon_Sun
                (
                    bi_weekly_start_date,
                    bi_weekly_end_date
                )
                VALUES
                (   @start_date2_Mon_Sun, -- bi_weekly_start_date - date
                    @end_date2_Mon_Sun    -- bi_weekly_end_date - date
                    );

                SET @start_date2_Mon_Sun = DATEADD(DAY, 14, @start_date2_Mon_Sun);
                SET @end_date2_Mon_Sun = DATEADD(DAY, 14, @end_date2_Mon_Sun);

            END;
            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                           WD.bi_weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #biweekly_dates2_Mon_Sun WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                         WD.bi_weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #biweekly_dates2_Mon_Sun WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );
        END;

        --@P_Report_Id = 9 Payroll Check Generic - weekly (Thu-wed)
        IF (@P_Report_Id = 1098)
        BEGIN
            DECLARE @week_start_date_Thurs_Wed DATE = '2022-12-22';
            DECLARE @start_date_Thurs_Wed DATE = @week_start_date_Thurs_Wed;
            DECLARE @end_date_Thurs_Wed DATE = DATEADD(DAY, 6, @week_start_date_Thurs_Wed);

            DROP TABLE IF EXISTS #weekly_dates2_Thurs_Wed;

            CREATE TABLE #weekly_dates2_Thurs_Wed
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                weekly_start_date DATE,
                weekly_end_date DATE
            );
            WHILE (YEAR(@end_date_Thurs_Wed) <= @Year_End)
            BEGIN
                INSERT INTO #weekly_dates2_Thurs_Wed
                (
                    weekly_start_date,
                    weekly_end_date
                )
                VALUES
                (   @start_date_Thurs_Wed, -- weekly_start_date - date
                    @end_date_Thurs_Wed    -- weekly_end_date - date
                    );

                SET @start_date_Thurs_Wed = DATEADD(DAY, 7, @start_date_Thurs_Wed);
                SET @end_date_Thurs_Wed = DATEADD(DAY, 7, @end_date_Thurs_Wed);

            END;
            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.weekly_start_date AND WD.weekly_end_date THEN
                                           WD.weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #weekly_dates2_Thurs_Wed WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN weekly_start_date AND weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.weekly_start_date AND WD.weekly_end_date THEN
                                         WD.weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #weekly_dates2_Thurs_Wed WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN weekly_start_date AND weekly_end_date
                  );
        END;

        --@P_Report_Id = 10 Payroll Check Generic - Biweekly (Mon-Sun-12/26/2022)
        IF (@P_Report_Id = 1101)
        BEGIN
            DECLARE @biweek_start_date_Mon_Sun DATE = '12/26/2022';
            DECLARE @start_date_Mon_Sun DATE = @biweek_start_date_Mon_Sun;
            DECLARE @end_date_Mon_Sun DATE = DATEADD(DAY, 13, @biweek_start_date_Mon_Sun);

            DROP TABLE IF EXISTS #biweekly_date_Mon_Sun;

            CREATE TABLE #biweekly_date_Mon_Sun
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                bi_weekly_start_date DATE,
                bi_weekly_end_date DATE
            );
            WHILE (YEAR(@end_date_Mon_Sun) <= @Year_End)
            BEGIN
                INSERT INTO #biweekly_date_Mon_Sun
                (
                    bi_weekly_start_date,
                    bi_weekly_end_date
                )
                VALUES
                (   @start_date_Mon_Sun, -- bi_weekly_start_date - date
                    @end_date_Mon_Sun    -- bi_weekly_end_date - date
                    );

                SET @start_date_Mon_Sun = DATEADD(DAY, 14, @start_date_Mon_Sun);
                SET @end_date_Mon_Sun = DATEADD(DAY, 14, @end_date_Mon_Sun);

            END;
            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                           WD.bi_weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #biweekly_date_Mon_Sun WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.bi_weekly_start_date AND WD.bi_weekly_end_date THEN
                                         WD.bi_weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #biweekly_date_Mon_Sun WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN bi_weekly_start_date AND bi_weekly_end_date
                  );
        END;


        --@P_Report_Id = 11 Payroll Check Generic - weekly (Sat-Fri)
        IF (@P_Report_Id = 1104)
        BEGIN
            DECLARE @week_start_date2_Sat_Fri DATE = '12/31/2022';
            DECLARE @start_date2_week_Sat_Fri DATE = @week_start_date2_Sat_Fri;
            DECLARE @end_date2_week_Sat_Fri DATE = DATEADD(DAY, 6, @week_start_date2_Sat_Fri);

            DROP TABLE IF EXISTS #weekly_dates2_Sat_Fri;

            CREATE TABLE #weekly_dates2_Sat_Fri
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                weekly_start_date DATE,
                weekly_end_date DATE
            );
            WHILE (YEAR(@end_date2_week_Sat_Fri) <= @Year_End)
            BEGIN
                INSERT INTO #weekly_dates2_Sat_Fri
                (
                    weekly_start_date,
                    weekly_end_date
                )
                VALUES
                (   @start_date2_week_Sat_Fri, -- weekly_start_date - date
                    @end_date2_week_Sat_Fri    -- weekly_end_date - date
                    );

                SET @start_date2_week_Sat_Fri = DATEADD(DAY, 7, @start_date2_week_Sat_Fri);
                SET @end_date2_week_Sat_Fri = DATEADD(DAY, 7, @end_date2_week_Sat_Fri);

            END;

            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.weekly_start_date AND WD.weekly_end_date THEN
                                           WD.weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #weekly_dates2_Sat_Fri WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN weekly_start_date AND weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.weekly_start_date AND WD.weekly_end_date THEN
                                         WD.weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #weekly_dates2_Sat_Fri WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN weekly_start_date AND weekly_end_date
                  );

        END;

        --@P_Report_Id = 13 Payroll Check Generic - Weekly (Tues-Mon)
        IF (@P_Report_Id = 1122)
        BEGIN
            DECLARE @week_start_date2_Tues_Mon DATE = '01/02/2024';
            DECLARE @start_date2_week_Tues_Mon DATE = @week_start_date2_Tues_Mon;
            DECLARE @end_date2_week_Tues_Mon DATE = DATEADD(DAY, 6, @week_start_date2_Tues_Mon);

            DROP TABLE IF EXISTS #weekly_dates2_Tues_Mon;

            CREATE TABLE #weekly_dates2_Tues_Mon
            (
                id INT IDENTITY(1, 1) PRIMARY KEY,
                weekly_start_date DATE,
                weekly_end_date DATE
            );
            WHILE (YEAR(@end_date2_week_Tues_Mon) <= @Year_End)
            BEGIN
                INSERT INTO #weekly_dates2_Tues_Mon
                (
                    weekly_start_date,
                    weekly_end_date
                )
                VALUES
                (   @start_date2_week_Tues_Mon, -- weekly_start_date - date
                    @end_date2_week_Tues_Mon    -- weekly_end_date - date
                    );

                SET @start_date2_week_Tues_Mon = DATEADD(DAY, 7, @start_date2_week_Tues_Mon);
                SET @end_date2_week_Tues_Mon = DATEADD(DAY, 7, @end_date2_week_Tues_Mon);

            END;

            UPDATE WP
            SET pay_period_start = CASE
                                       WHEN WP.pay_period_start
                                            BETWEEN WD.weekly_start_date AND WD.weekly_end_date THEN
                                           WD.weekly_start_date
                                       ELSE
                                           WP.pay_period_start
                                   END
            FROM #weekly_dates2_Tues_Mon WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_start
                  BETWEEN weekly_start_date AND weekly_end_date
                  );

            UPDATE WP
            SET pay_period_end = CASE
                                     WHEN WP.pay_period_end
                                          BETWEEN WD.weekly_start_date AND WD.weekly_end_date THEN
                                         WD.weekly_end_date
                                     ELSE
                                         WP.pay_period_end
                                 END
            FROM #weekly_dates2_Tues_Mon WD
                JOIN #ttworking_pp WP
                    ON 1 = 1
            WHERE (WP.pay_period_end
                  BETWEEN weekly_start_date AND weekly_end_date
                  );

        END;


        IF @P_Output = 0
        BEGIN

            UPDATE ps
            SET ps.Pay_Period_Start_Date = t.pay_period_start,
                ps.Pay_Period_End_Date = t.pay_period_end,
                ps.Report_Id = @P_Report_Id,
                ps.Report_Group_Id = @P_Report_Group_Id
            --SELECT ps.Check_Number,t.*
            FROM CapsPay.Ps_Pay_Sheet ps
                JOIN #ttworking_pp t
                    ON t.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0;
        END;
        ELSE
        BEGIN
            SELECT Pay_Sheet_Id,
                   pay_period_start,
                   pay_period_end
		     FROM #ttworking_pp;
        END;
    END TRY
    BEGIN CATCH

        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;

        SET @ErrorMessage
            = CONCAT(
                        'Error occured in procedure ',
                        ISNULL(ERROR_PROCEDURE(), 'no sproc'),
                        ' at line number ',
                        ISNULL(ERROR_LINE(), '0'),
                        ' and error message is ',
                        ERROR_MESSAGE()
                    );
        SET @ErrorSeverity = ERROR_SEVERITY();
        SET @ErrorState = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);

    END CATCH;
END;


GO

