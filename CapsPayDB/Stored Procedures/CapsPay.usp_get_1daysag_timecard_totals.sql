SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_1daysag_timecard_totals](@P_Timecard_Header_Id BIGINT)
AS
    SET TRANSACTION Isolation Level READ Uncommitted;
    SET Nocount ON;

  BEGIN
      IF OBJECT_ID('tempdb..#tch_totals') IS NOT NULL
        DROP TABLE #tch_totals

      IF OBJECT_ID('tempdb..#tmp_fringe_totals') IS NOT NULL
        DROP TABLE #tmp_fringe_totals

      CREATE TABLE #tch_totals
        (
           Id         INT IDENTITY,
           Sortorder  DECIMAL(10, 2),
           Keyfield   VARCHAR(4000),
           Valuefield DECIMAL(18, 2),
		 Account VARCHAR(300),
		 SourceIds VARCHAR(MAX),
		 SourceType VARCHAR(20),
		 Tk1_Val VARCHAR(100),
		 Tk2_Val VARCHAR(100),
		 Tk3_Val VARCHAR(100),
		 Tk4_Val VARCHAR(100),
		 Tk5_Val VARCHAR(100),
		 Tk6_Val VARCHAR(100),
		 Tk7_Val VARCHAR(100),
		 Tk8_Val VARCHAR(100),
		 Tk9_Val VARCHAR(100),
		 Tk10_Val VARCHAR(100)
        )

      BEGIN Try
          INSERT INTO #tch_totals
          SELECT     1 + CONVERT(DECIMAL(10, 2), row_number()
                                                   OVER (
                                                     ORDER BY ( Tcg.G_mult / 100.00 ) )) / 100 AS Sortorder,
                     Concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',IIF(tcg.pay_type_code LIKE 'HOL%','H',CONVERT(VARCHAR,tcd.G_Work_Day_Num)),') ', SUM(Tcg.G_hours), iif(isnull(Tcg.Pay_type_code, '') LIKE '%Day%', ' Day(s) ', ' Hours X '), format((Tcg.G_mult / 100.00), '0.00')
                     ,
                     ' @ ',
                     IIF(Tcg.hourly_pay_rate=0,Tcg.g_calc_pay_rate,Tcg.hourly_pay_rate), ' (', Tcg.Pay_type_code, ')') As Keyfield,
                     Sum(Tcg.G_gross) AS Valuefield,
				 REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.') AS Account,
			 STRING_AGG(CAST(Tcg.Timecard_Gross_Id AS VARCHAR), ',') AS SourceIds,
			 'GROSS' AS SourceType,
			 tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
			 tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          FROM       CapsPay.vw_tc_timecard_gross Tcg
          INNER JOIN Capspay.Tc_timecard_header Tch ON Tch.Timecard_header_id = Tcg.Timecard_header_id
                                                       AND Tch.Is_deleted = 0
	     LEFT JOIN capspay.tc_timecard_day tcd ON tcd.timecard_day_id=tcg.timecard_day_id AND tcd.is_deleted=0
          WHERE      Tcg.Is_deleted = 0
                     AND Tcg.Pay_type_code NOT LIKE 'FR%'
                     AND Tcg.Pay_type_code NOT LIKE 'MP%'
                     AND Tcg.Pay_type_code NOT LIKE 'RESTV%'
                     AND Tcg.Pay_type_code NOT LIKE 'NP%'
                     AND Tcg.Pay_type_code NOT LIKE 'LD%'
                     AND Tcg.Timecard_header_id = @P_Timecard_Header_Id
          GROUP      BY
            Tcg.Pay_type_code,
            ISNULL(Tcg.Work_start_date,tcd.g_date),tcd.G_Work_Day_Num,
            Tcg.G_mult,
            IIF(Tcg.hourly_pay_rate=0,Tcg.g_calc_pay_rate,Tcg.hourly_pay_rate),
            Tch.Rate_units,
		  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.'),
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          HAVING
            Sum(Tcg.G_gross) > 0
          ORDER      BY
            Tcg.G_mult,
            Tcg.Pay_type_code,
            IIF(Tcg.hourly_pay_rate=0,Tcg.g_calc_pay_rate,Tcg.hourly_pay_rate)

          INSERT INTO #tch_totals
          SELECT 2 AS Sortorder,
                 concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',tcd.G_Work_Day_Num,') ','Meal Penalties/Allowances/Buy-Outs (MP) ',CONVERT(VARCHAR,SUM(tcg.G_Mp1units)),' / ',CONVERT(VARCHAR,SUM(tcg.G_Mp2units))) AS Keyfield,
                 SUM(Tcg.G_gross) AS Valuefield,
			  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.') AS Account,
		  STRING_AGG(CAST(Tcg.Timecard_Gross_Id AS VARCHAR), ',') AS SourceIds,
		  'GROSS' AS SourceType,
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          FROM   CapsPay.vw_tc_timecard_gross tcg
		LEFT JOIN capspay.tc_timecard_day tcd ON tcd.timecard_day_id=tcg.timecard_day_id AND tcd.is_deleted=0
          WHERE  Tcg.Is_deleted = 0
                 AND Tcg.Pay_type_code LIKE 'MP%'
                 AND Tcg.Timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            ISNULL(Tcg.Work_start_date,tcd.g_date),tcd.G_Work_Day_Num,
		  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.'),
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          HAVING
            SUM(Tcg.G_gross) > 0

          INSERT INTO #tch_totals
          SELECT 2.1 AS Sortorder,
                 Concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',tcd.G_Work_Day_Num,') ','Rest Violation Penalties (RV)') AS Keyfield,
                 SUM(Tcg.G_gross) AS Valuefield,
			  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.') AS Account,
		  STRING_AGG(CAST(Tcg.Timecard_Gross_Id AS VARCHAR), ',') AS SourceIds,
		  'GROSS' AS SourceType,
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          FROM   CapsPay.vw_tc_timecard_gross tcg
		LEFT JOIN capspay.tc_timecard_day tcd ON tcd.timecard_day_id=tcg.timecard_day_id AND tcd.is_deleted=0
          WHERE  Tcg.Is_deleted = 0
                 AND Tcg.Pay_type_code LIKE 'RESTV%'
                 AND Tcg.Timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            Concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',tcd.G_Work_Day_Num,') ','Rest Violation Penalties (RV)'),
		  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.'),
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          HAVING
            SUM(Tcg.G_gross) > 0

          INSERT INTO #tch_totals
          SELECT 2.2 AS Sortorder,
                 Concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',tcd.G_Work_Day_Num,') ','Night Premiums (NP)') AS Keyfield,
                 SUM(Tcg.G_gross) AS Valuefield,
			  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.') AS Account,
		  STRING_AGG(CAST(Tcg.Timecard_Gross_Id AS VARCHAR), ',') AS SourceIds,
		  'GROSS' AS SourceType,
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          FROM   CapsPay.vw_tc_timecard_gross tcg
		LEFT JOIN capspay.tc_timecard_day tcd ON tcd.timecard_day_id=tcg.timecard_day_id AND tcd.is_deleted=0
          WHERE  Tcg.Is_deleted = 0
                 AND Tcg.Pay_type_code LIKE 'NP%'
                 AND Tcg.Timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            Concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',tcd.G_Work_Day_Num,') ','Night Premiums (NP)'),
		  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.'),
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          HAVING
            SUM(Tcg.G_gross) > 0

          INSERT INTO #tch_totals
          SELECT 2.2 AS Sortorder,
                 Concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',tcd.G_Work_Day_Num,') ','Long Day Penalties (LD)') AS Keyfield,
                 SUM(Tcg.G_gross) AS Valuefield,
			  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.') AS Account,
		  STRING_AGG(CAST(Tcg.Timecard_Gross_Id AS VARCHAR), ',') AS SourceIds,
		  'GROSS' AS SourceType,
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          FROM   CapsPay.vw_tc_timecard_gross tcg
		LEFT JOIN capspay.tc_timecard_day tcd ON tcd.timecard_day_id=tcg.timecard_day_id AND tcd.is_deleted=0
          WHERE  Tcg.Is_deleted = 0
                 AND Tcg.Pay_type_code LIKE 'LD%'
                 AND Tcg.Timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            Concat(format(ISNULL(Tcg.Work_start_date,tcd.g_date), 'MM-dd'), ' - (',tcd.G_Work_Day_Num,') ','Long Day Penalties (LD)'),
		  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.'),
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          HAVING
            SUM(Tcg.G_gross) > 0

          INSERT INTO #tch_totals
          SELECT *
          FROM   (SELECT     3 AS Sortorder,
                             concat(format(Tce.Expense_date, 'MM-dd'), ' - ', 'Expenses: ', Exp_def.Expense_description) AS Keyfield,
                             SUM(Tce.Expense_amount) AS Valuefield,
					    REPLACE(CONCAT(tce.Tk1_Val,'.',tce.Tk2_Val,'.',tce.Tk3_Val,'.',tce.Tk4_Val,'.',tce.Tk5_Val,'.',tce.Tk6_Val,'.',tce.Tk7_Val,'.',tce.Tk8_Val,'.',tce.Tk9_Val,'.',tce.Tk10_Val),'..','.') AS Account,
				    STRING_AGG(CAST(Tce.Timecard_Expense_Id AS VARCHAR), ',') AS SourceIds,
			    'EXPENSE' AS SourceType,
			    tce.Tk1_Val, tce.Tk2_Val, tce.Tk3_Val, tce.Tk4_Val, tce.Tk5_Val,
			    tce.Tk6_Val, tce.Tk7_Val, tce.Tk8_Val, tce.Tk9_Val, tce.Tk10_Val
                  FROM       CapsPay.vw_tc_expense tce
                  INNER JOIN Capspay.As_expense_definition exp_def ON Exp_def.Expense_definition_id = Tce.Expense_definition_id
                                                                      AND Exp_def.Is_deleted = 0
                  WHERE      Tce.Is_deleted = 0
                             AND Tce.Timecard_header_id = @P_Timecard_Header_Id
                  GROUP      BY
                   concat(format(Tce.Expense_date, 'MM-dd'), ' - ', 'Expenses: ', Exp_def.Expense_description),
			    REPLACE(CONCAT(tce.Tk1_Val,'.',tce.Tk2_Val,'.',tce.Tk3_Val,'.',tce.Tk4_Val,'.',tce.Tk5_Val,'.',tce.Tk6_Val,'.',tce.Tk7_Val,'.',tce.Tk8_Val,'.',tce.Tk9_Val,'.',tce.Tk10_Val),'..','.'),
			    tce.Tk1_Val, tce.Tk2_Val, tce.Tk3_Val, tce.Tk4_Val, tce.Tk5_Val,
			    tce.Tk6_Val, tce.Tk7_Val, tce.Tk8_Val, tce.Tk9_Val, tce.Tk10_Val) AS A
          WHERE  isnull(A.Valuefield, 0) > 0

		INSERT INTO #tch_totals
          SELECT     3.1 AS Sortorder,
                     Concat(format(Tcg.Other_Pay_Date, 'MM-dd'), ' - Other Pay: ',other_pay_def.Description) As Keyfield,
                     Sum(Tcg.Other_Pay_Total_Gross) AS Valuefield,
				 REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.') AS Account,
			 STRING_AGG(CAST(Tcg.Timecard_Other_Pay_Id AS VARCHAR), ',') AS SourceIds,
			 'OTHER_PAY' AS SourceType,
			 tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
			 tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          FROM       CapsPay.vw_Tc_Other_Pay Tcg
          INNER JOIN Capspay.Tc_timecard_header Tch ON Tch.Timecard_header_id = Tcg.Timecard_header_id
                                                       AND Tch.Is_deleted = 0
	     INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def ON other_pay_def.Other_Pay_Definition_Id = Tcg.Other_Pay_Definition_Id AND other_pay_def.Is_Deleted=0
          WHERE      Tcg.Is_deleted = 0
                     AND Tcg.Timecard_header_id = @P_Timecard_Header_Id
          GROUP      BY
            Tcg.Other_Pay_Date,other_pay_def.Description,
		  REPLACE(CONCAT(tcg.Tk1_Val,'.',tcg.Tk2_Val,'.',tcg.Tk3_Val,'.',tcg.Tk4_Val,'.',tcg.Tk5_Val,'.',tcg.Tk6_Val,'.',tcg.Tk7_Val,'.',tcg.Tk8_Val,'.',tcg.Tk9_Val,'.',tcg.Tk10_Val),'..','.'),
		  tcg.Tk1_Val, tcg.Tk2_Val, tcg.Tk3_Val, tcg.Tk4_Val, tcg.Tk5_Val,
		  tcg.Tk6_Val, tcg.Tk7_Val, tcg.Tk8_Val, tcg.Tk9_Val, tcg.Tk10_Val
          ORDER      BY
            Tcg.Other_Pay_Date

          INSERT INTO #tch_totals
                        SELECT 4 AS sortOrder ,
                               '--------------- TOTAL GROSS PAY ---------------' AS keyField ,
                               SUM(valueField) AS valueField,
							   NULL AS Account,
							   NULL AS SourceIds,
							   'TOTAL' AS SourceType,
							   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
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
                               ) AS a
							   HAVING SUM(valueField)>0

          SELECT Sortorder AS Sortorder,
                 Keyfield AS Keyfield,
                 Valuefield AS Valuefield,
			  IIF(REPLACE(REPLACE(REPLACE(
			  Account
			  ,'..','.'),'..','.'),'..','.') ='.',NULL,REPLACE(REPLACE(REPLACE(
			  Account
			  ,'..','.'),'..','.'),'..','.'))
			  AS Account,
			  SourceIds AS sourceIds,
			  SourceType AS sourceType,
			  Tk1_Val AS tk1Val, Tk2_Val AS tk2Val, Tk3_Val AS tk3Val, Tk4_Val AS tk4Val, Tk5_Val AS tk5Val,
			  Tk6_Val AS tk6Val, Tk7_Val AS tk7Val, Tk8_Val AS tk8Val, Tk9_Val AS tk9Val, Tk10_Val AS tk10Val
          FROM   #tch_totals
          ORDER  BY
            Id,
            Sortorder
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END
GO
