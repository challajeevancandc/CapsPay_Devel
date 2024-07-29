SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_401ksummary]
    @P_Client_Id VARCHAR(MAX) ,
    @P_Project_Id VARCHAR(MAX) ,
    @P_Invoice_From BIGINT ,
    @P_Invoice_To BIGINT ,
    @P_Batch_From BIGINT ,
    @P_Batch_To BIGINT ,
    @P_Invoice_Date_From DATE ,
    @P_Invoice_Date_To DATE ,
    @P_Check_Date_From DATE ,
    @P_Check_Date_To DATE ,
    @P_Pay_Year SMALLINT ,
    @P_Sort_By VARCHAR(50) ,
    @P_Print_Params BIT ,
    @P_Eor TINYINT ,
    @P_User_Id INT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
        DECLARE @V_Mindate DATE;
        DECLARE @V_Maxdate DATE;
        DECLARE @V_Param_Str VARCHAR(8000);
        DECLARE @V_User_Name VARCHAR(100);
        DECLARE @V_Logo_Path VARCHAR(200);
        DECLARE @V_Corp_Name VARCHAR(45);
        DECLARE @V_Report_Title VARCHAR(19);
        DECLARE @Sql NVARCHAR(MAX);

        IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id;

        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = 'INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
            DROP TABLE #tmp_project_id;

        CREATE TABLE #tmp_project_id
            (
                project_id INT
            );

        SET @Sql = 'INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        -- Development
        IF ISNULL(@P_Eor, '') = '57' -- running from CR, not Application (or DB verify)
            BEGIN
                SET @P_Eor = '1';
                SET @P_Client_Id = NULL;
                SET @P_Project_Id = NULL;
                SET @P_Invoice_From = NULL;
                SET @P_Invoice_To = NULL;
                SET @P_Batch_From = NULL;
                SET @P_Batch_To = NULL;
                SET @P_Invoice_Date_From = '2014-05-01';
                SET @P_Invoice_Date_To = '2014-05-31';
                SET @P_Check_Date_From = NULL;
                SET @P_Check_Date_To = NULL;
                SET @P_Pay_Year = NULL;
                SET @P_Sort_By = 'Invoice';
                SET @P_User_Id = (   SELECT Security_User_Id
                                     FROM   CapsPay.Sys_Security_User
                                     WHERE  [User_Id] = 'manusd'
                                            AND Is_Deleted = 0
                                 );
            END;

        --  -----------------------------------
        --  check for valid parameters/set defaults
        --  -----------------------------------
        --  if year is null, set to year of date params, or current year
    IF @P_Pay_Year IS NULL
        BEGIN
            IF @P_Check_Date_From IS NOT NULL
                BEGIN
                    SET @P_Pay_Year = YEAR(@P_Check_Date_From);
                END;
            ELSE IF @P_Invoice_Date_From IS NOT NULL
                BEGIN
                    SET @P_Pay_Year = YEAR(@P_Invoice_Date_From);
                END;
            ELSE IF @P_Invoice_From IS NOT NULL
                BEGIN
                    SET @P_Pay_Year = (   SELECT TOP 1 YEAR(ig.Pay_Date)
                                          FROM   CapsPay.Pr_Invoice inv
                                                 JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                                                     AND ig.Is_Deleted = 0
                                          WHERE  inv.Is_Deleted = 0
                                                 AND inv.Invoice_Num = @P_Invoice_From
                                      );
                END;
            ELSE IF @P_Batch_From IS NOT NULL
                BEGIN
                    SET @P_Pay_Year = (   SELECT TOP 1 YEAR(ig.Pay_Date)
                                          FROM   CapsPay.Pa_Batch pb
                                                 JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id
                                                                                AND inv.Is_Deleted = 0
                                                 JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                                                     AND ig.Is_Deleted = 0
                                          WHERE  pb.Is_Deleted = 0
                                                 AND pb.Batch_Id = @P_Batch_From
                                      );
                END;
            ELSE
                BEGIN
                    SET @P_Pay_Year = YEAR(GETDATE());
                END;
        END;

        IF @P_Sort_By IS NULL
            SET @P_Sort_By = 'SSN';

        --  -----------------------------------
        --  Parameter/criteria string
        --  -----------------------------------
        SET @V_Param_Str = 'Parameters used to run this ';

        IF @P_Client_Id IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(
                                             @V_Param_Str ,
                                             'Client: ' ,
                                       ( SELECT STUFF(
                                                    (   SELECT   DISTINCT CONCAT(
                                                                                    ';' ,
                                                                                    icl.Am_Customer_Num
                                                                                )
                                                        FROM     CapsPay.Cl_Client icl
                                                                 JOIN #tmp_client_id ON #tmp_client_id.client_id = icl.Client_Id
                                                        ORDER BY CONCAT(
                                                                           ';' ,
                                                                           icl.Am_Customer_Num
                                                                       )
                                                        FOR XML PATH('')
                                                    ) ,
                                                    1 ,
                                                    1 ,
                                                    ''
                                                     ) AS Client_name
                                       ) ,
                                             ';    '
                                         );

            END;

        IF @P_Project_Id IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(
                                             @V_Param_Str ,
                                             'Project: ' ,
                                       ( SELECT DISTINCT STUFF(
                                                             (   SELECT   DISTINCT CONCAT(
                                                                                             ';' ,
                                                                                             icl.Proj_Name
                                                                                         )
                                                                 FROM     CapsPay.Cl_Project icl
                                                                          JOIN #tmp_project_id ON #tmp_project_id.project_id = icl.Project_Id
                                                                 ORDER BY CONCAT(
                                                                                    ';' ,
                                                                                    icl.Proj_Name
                                                                                )
                                                                 FOR XML PATH('')
                                                             ) ,
                                                             1 ,
                                                             1 ,
                                                             ''
                                                              ) AS Proj_Name
                                       ) ,
                                             ';    '
                                         );
            END;

        IF @P_Invoice_From IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(
                                             @V_Param_Str ,
                                             'Invoice: ' ,
                                             @P_Invoice_From
                                         );

                IF @P_Invoice_To IS NOT NULL
                   AND @P_Invoice_To != @P_Invoice_From
                    SET @V_Param_Str = CONCAT(
                                                 @V_Param_Str ,
                                                 ' to ' ,
                                                 @P_Invoice_To ,
                                                 ';    '
                                             );
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @P_Batch_From IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(
                                             @V_Param_Str ,
                                             'Batch: ' ,
                                             @P_Batch_From
                                         );

                IF @P_Batch_To IS NOT NULL
                   AND @P_Batch_To != @P_Batch_From
                    SET @V_Param_Str = CONCAT(
                                                 @V_Param_Str ,
                                                 ' to ' ,
                                                 @P_Batch_To ,
                                                 ';    '
                                             );
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @P_Invoice_Date_From IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(
                                             @V_Param_Str ,
                                             'Invoice Date: ' ,
                                             FORMAT(
                                                       CONVERT(
                                                                  DATE ,
                                                                  @P_Invoice_Date_From
                                                              ) ,
                                                       'MM/dd/yyyy'
                                                   )
                                         );

                IF @P_Invoice_Date_To IS NOT NULL
                   AND @P_Invoice_Date_To != @P_Invoice_Date_From
                    SET @V_Param_Str = CONCAT(
                                                 @V_Param_Str ,
                                                 ' to ' ,
                                                 FORMAT(
                                                           CONVERT(
                                                                      DATE ,
                                                                      @P_Invoice_Date_To
                                                                  ) ,
                                                           'MM/dd/yyyy'
                                                       ) ,
                                                 ';    '
                                             );
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @P_Check_Date_From IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(
                                             @V_Param_Str ,
                                             'Check Date: ' ,
                                             FORMAT(
                                                       CONVERT(
                                                                  DATE ,
                                                                  @P_Check_Date_From
                                                              ) ,
                                                       'MM/dd/yyyy'
                                                   )
                                         );

                IF @P_Check_Date_To IS NOT NULL
                   AND @P_Check_Date_To != @P_Check_Date_From
                    SET @V_Param_Str = CONCAT(
                                                 @V_Param_Str ,
                                                 ' to ' ,
                                                 FORMAT(
                                                           CONVERT(
                                                                      DATE ,
                                                                      @P_Check_Date_To
                                                                  ) ,
                                                           'MM/dd/yyyy'
                                                       ) ,
                                                 ';    '
                                             );
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @P_Pay_Year IS NOT NULL
            SET @V_Param_Str = CONCAT(
                                         @V_Param_Str ,
                                         'Year: ' ,
                                         @P_Pay_Year ,
                                         ';    '
                                     );

        IF @P_Sort_By IS NOT NULL
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Sort By: ', @P_Sort_By);
        ELSE
            SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');

        --	---------------------------
        -- 	Temporary tables/globals
        --	---------------------------
        SET @V_User_Name = (   SELECT CONCAT(
                                                ISNULL(usr.First_Name, '') ,
                                                ' ' ,
                                                ISNULL(usr.Last_Name, '')
                                            )
                               FROM   CapsPay.Sys_Security_User usr
                               WHERE  usr.Security_User_Id = @P_User_Id
                           );
        SET @V_Logo_Path = (   SELECT Logo_Path
                               FROM   CapsPay.Aa_Eor
                               WHERE  Eor_Id = @P_Eor
                                      AND Is_Deleted = 0
                           );
        SET @V_Corp_Name = (   SELECT Corp_Name
                               FROM   CapsPay.Aa_Eor
                               WHERE  Eor_Id = @P_Eor
                                      AND Is_Deleted = 0
                           );
        SET @V_Report_Title = '401K Summary Report';

        --	-----------------------
        --	date range for YTD based on dates entered or other params (invoice, batch, client...)
        --	-----------------------
        IF @P_Invoice_Date_From IS NOT NULL
            BEGIN
                SET @V_Mindate = @P_Invoice_Date_From;
                SET @V_Maxdate = @P_Invoice_Date_To;
            END;

        IF @P_Check_Date_From IS NOT NULL
            BEGIN
                SET @V_Mindate = @P_Check_Date_From;
                SET @V_Maxdate = @P_Check_Date_To;
            END;

        IF @P_Invoice_Date_From IS NULL
           AND @P_Check_Date_From IS NULL --	full year 
            BEGIN
                SET @V_Mindate = CONCAT(
                                           ISNULL(
                                                     @P_Pay_Year ,
                                                     YEAR(GETDATE())
                                                 ) ,
                                           '-01-01 00:00:00'
                                       );
                SET @V_Maxdate = CONCAT(
                                           ISNULL(
                                                     @P_Pay_Year ,
                                                     YEAR(GETDATE())
                                                 ) ,
                                           '-12-31 23:59:59'
                                       );
            END;

		IF @P_Invoice_Date_From IS NULL
			AND @P_Check_Date_From IS NULL --	full year 
			AND  @P_Batch_From IS NOT NULL
			BEGIN

				SELECT @V_Maxdate = MAX(ig.Pay_Date)
				FROM   CapsPay.Pa_Batch pb
						JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id
														AND inv.Is_Deleted = 0
						JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
															AND ig.Is_Deleted = 0
				WHERE  pb.Batch_Id >= @P_Batch_From
						AND pb.Batch_Id <= @P_Batch_To
						AND pb.Is_Deleted = 0
			END;

		IF @P_Invoice_Date_From IS NULL
			AND @P_Check_Date_From IS NULL --	full year 
			AND   @P_Invoice_From IS NOT NULL
			BEGIN

				SELECT @V_Maxdate = MAX(ig.Pay_Date)
				FROM   CapsPay.Pr_Invoice inv
						JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
															AND ig.Is_Deleted = 0
				WHERE  inv.Invoice_Num >= @P_Invoice_From
						AND inv.Invoice_Num <= @P_Invoice_To
						AND inv.Is_Deleted = 0
			END;

        IF OBJECT_ID('tempdb..#tblPeriodKeys') IS NOT NULL
            DROP TABLE #tblperiodkeys;

        IF OBJECT_ID('tempdb..#tblKeys') IS NOT NULL
            DROP TABLE #tblkeys;

        IF OBJECT_ID('tempdb..#tblTx') IS NOT NULL
            DROP TABLE #tbltx;

        IF OBJECT_ID('tempdb..#tblTx2') IS NOT NULL
            DROP TABLE #tbltx2;

        IF OBJECT_ID('tempdb..#tblXc') IS NOT NULL
            DROP TABLE #tblxc;

        IF OBJECT_ID('tempdb..#tblXc2') IS NOT NULL
            DROP TABLE #tblxc2;

        IF OBJECT_ID('tempdb..#tblTxSum') IS NOT NULL
            DROP TABLE #tbltxsum;

        IF @V_Mindate IS NULL
            SELECT @V_Mindate = MIN(ig.Pay_Date) ,
                   @V_Maxdate = MAX(ig.Pay_Date)
            FROM   CapsPay.Tc_Timecard_Header tch
                   INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                            AND sheet.Is_Deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                     AND pb.Is_Deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id
                                                        AND inv.Is_Deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                             AND ig.Is_Deleted = 0
                   INNER JOIN CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id
                   INNER JOIN CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id
            WHERE  (   @P_Invoice_From IS NULL
                       OR (   inv.Invoice_Num >= @P_Invoice_From
                              AND inv.Invoice_Num <= @P_Invoice_To
                          )
                   )
                   AND (   @P_Batch_From IS NULL
                           OR (   pb.Batch_Id >= @P_Batch_From
                                  AND pb.Batch_Id <= @P_Batch_To
                              )
                       )
                   AND (   @P_Client_Id IS NULL
                           OR ( cl.Client_Id IN (   SELECT *
                                                    FROM   #tmp_client_id
                                                )
                              )
                       )
                   AND (   @P_Project_Id IS NULL
                           OR ( proj.Project_Id IN (   SELECT *
                                                       FROM   #tmp_project_id
                                                   )
                              )
                       )
                   AND (   @P_Invoice_Date_From IS NULL
                           OR ( ig.Pay_Date
                   BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
                              )
                       )
                   AND (   @P_Pay_Year IS NULL
                           OR ( YEAR(ig.Pay_Date) = @P_Pay_Year )
                       )
                   AND ig.Is_Sent_To_Accounting = 1
                   AND ig.Eor_Id = @P_Eor;


        -- keys
        SELECT DISTINCT cl.Client_Id AS Client_id ,
               CASE WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                        clAddr.Production_Company
                    ELSE cl.Client_Name
               END AS Client_Name ,
               proj.Project_Id AS Project_id ,
               proj.Proj_Name AS Proj_Name ,
               sheet.Eor_Employee_Id AS eor_employee_id ,
               pb.Batch_Id AS Batch_id ,
               tch.Timecard_Header_Id ,
               ig.Pay_Date AS pay_date ,
               1 AS is_in_period
        INTO   #tblperiodkeys
        FROM   CapsPay.Tc_Timecard_Header tch
               INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                 AND pb.Is_Deleted = 0
                                                 AND tch.Is_Deleted = 0
               INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id
                                                    AND inv.Is_Deleted = 0
               INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                         AND ig.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id
               INNER JOIN CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id
               LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr ON cl.Client_Id = clAddr.Client_Id
                                                                     AND clAddr.Addr_Type = 'P'
                                                                     AND clAddr.Is_Deleted = 0
               INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                        AND sheet.Is_Deleted = 0
               INNER JOIN CapsPay.Tc_Timecard_Deduction deduction ON tch.Timecard_Header_Id = deduction.Timecard_Header_Id
                                                                     AND deduction.Is_Not_Taken = 0
                                                                     AND deduction.Is_Deleted = 0
               INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON deduction.Deduction_Type_Id = ded_type.Deduction_Type_Id
                                                                AND ded_type.Is_Deleted = 0
               INNER JOIN CapsPay.Pr_Deduction_Class ded_class ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                                                                  AND ded_class.Is_Deleted = 0
        WHERE  (   @P_Invoice_From IS NULL
                   OR (   inv.Invoice_Num >= @P_Invoice_From
                          AND inv.Invoice_Num <= @P_Invoice_To
                      )
               )
               AND (   @P_Batch_From IS NULL
                       OR (   pb.Batch_Id >= @P_Batch_From
                              AND pb.Batch_Id <= @P_Batch_To
                          )
                   )
               AND (   @P_Client_Id IS NULL
                       OR ( cl.Client_Id IN (   SELECT *
                                                FROM   #tmp_client_id
                                            )
                          )
                   )
               AND (   @P_Project_Id IS NULL
                       OR ( proj.Project_Id IN (   SELECT *
                                                   FROM   #tmp_project_id
                                               )
                          )
                   )
               AND (   @P_Invoice_Date_From IS NULL
                       OR ( ig.Pay_Date
               BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
                          )
                   )
               AND (   @P_Check_Date_From IS NULL
                       OR ( sheet.Pay_Date
               BETWEEN @P_Check_Date_From AND @P_Check_Date_To
                          )
                   )
               AND (   @P_Pay_Year IS NULL
                       OR ( YEAR(ig.Pay_Date) = @P_Pay_Year )
                   )
               AND ded_class.Deduction_Class_Id IN ( 2, 3, 5, 6 )
               AND ig.Is_Sent_To_Accounting = 1
               AND ig.Eor_Id = @P_Eor;

        CREATE INDEX Idx_tblperiodkeys_timecard_header_id
            ON #tblperiodkeys ( Timecard_Header_Id );

        SELECT DISTINCT Client_Name AS Client_Name ,
               Proj_Name AS Proj_Name ,
               Timecard_Header_Id
        INTO   #tblkeys
        FROM   #tblperiodkeys;

        IF OBJECT_ID('tempdb..#tmp_gross_work_end_dates') IS NOT NULL
            DROP TABLE #tmp_gross_work_end_dates;

        CREATE TABLE #tmp_gross_work_end_dates
            (
                timecard_header_id BIGINT ,
                work_end_date DATE
            );


        INSERT INTO #tmp_gross_work_end_dates
                    SELECT tch.Timecard_Header_Id ,
                           tcg.Work_End_Date
                    FROM   CapsPay.Tc_Timecard_Header tch
                           INNER JOIN #tblkeys ON #tblkeys.Timecard_Header_Id = tch.Timecard_Header_Id
                           INNER JOIN CapsPay.tc_timecard_gross tcg ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                       AND tcg.Is_Deleted = 0
                    UNION ALL
                    SELECT tch.Timecard_Header_Id ,
                           tce.Expense_Date
                    FROM   CapsPay.Tc_Timecard_Header tch
                           INNER JOIN #tblkeys ON #tblkeys.Timecard_Header_Id = tch.Timecard_Header_Id
                           INNER JOIN CapsPay.tc_expense tce ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                                                                AND tce.Is_Deleted = 0
                    UNION ALL
                    SELECT tch.Timecard_Header_Id ,
                           tco.Other_Pay_Date
                    FROM   CapsPay.Tc_Timecard_Header tch
                           INNER JOIN #tblkeys ON #tblkeys.Timecard_Header_Id = tch.Timecard_Header_Id
                           INNER JOIN CapsPay.Tc_Other_Pay tco ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
                                                                  AND tco.Is_Deleted = 0;

        CREATE INDEX Idx_#tmp_gross_work_end_dates_Timecard_Header_Id
            ON #tmp_gross_work_end_dates ( timecard_header_id );

        --	employee deductions
        SELECT   #tblkeys.Client_Name AS Client_Name ,
                 #tblkeys.Proj_Name AS Proj_Name ,
                 tch.Timecard_Header_Id ,
                 eor_emp.Eor_Employee_Id AS eor_employee_id ,
                 emp_m.SSN AS SSN ,
                 CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) AS SSN_masked ,
                 CONCAT(
                           ( ISNULL(CONCAT(emp_m.Last_Name, ', '), '')) ,
                           ISNULL(emp_m.First_Name, ''),
                           ( ISNULL(CONCAT(' ', emp_m.Middle_Initial), ''))
                       ) AS employee_name ,
                 loan_out.Fed_Id AS fed_id ,
                 loan_out.Corp_Name AS corp_name ,
                 (   SELECT MAX(tcg.work_end_date)
                     FROM   #tmp_gross_work_end_dates tcg
                     WHERE  tcg.timecard_header_id = tch.Timecard_Header_Id
                 ) AS due_date ,
                 ded_class.Description AS x401_type ,
                 ded_type.Description AS x401_description ,
                 CONVERT(
                            DECIMAL(18, 2) ,
                            SUM(   CASE WHEN is_in_period = 1 THEN
                                            ISNULL(
                                                      deduction.Amount_Calculated_On ,
                                                      0
                                                  )
                                        ELSE 0
                                   END
                               )
                        ) AS x401_quantity ,
                 CONVERT(
                            DECIMAL(18, 2) ,
                            SUM(   CASE WHEN is_in_period = 1 THEN
                                            ISNULL(deduction.Amount, 0)
                                        ELSE 0
                                   END
                               )
                        ) AS x401_amount ,
                 CONVERT(DECIMAL(18, 2), 0.00) AS x401YTD_quantity ,
                 CONVERT(DECIMAL(18, 2), 0.00) AS x401YTD_amount,
				 CONVERT(DECIMAL(18, 2), 0.00) AS xER_quantity ,
                 CONVERT(DECIMAL(18, 2), 0.00) AS xER_amount,
				 CONVERT(DECIMAL(18, 2), 0.00) AS xERYTD_quantity ,
                 CONVERT(DECIMAL(18, 2), 0.00) AS xERYTD_amount
        INTO     #tbltx
        FROM     #tblkeys
                 INNER JOIN CapsPay.Tc_Timecard_Header tch ON #tblkeys.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tch.Is_Deleted = 0
                 INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                          AND sheet.Is_Deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
                                                               AND eor_emp.Is_Deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                                                                    AND emp_m.Is_Deleted = 0
                 LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
                                                                    AND loan_out.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Timecard_Deduction deduction ON tch.Timecard_Header_Id = deduction.Timecard_Header_Id
                                                                       AND deduction.Is_Not_Taken = 0
                                                                       AND deduction.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON deduction.Deduction_Type_Id = ded_type.Deduction_Type_Id
                                                                  AND ded_type.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Deduction_Class ded_class ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                                                                    AND ded_class.Is_Deleted = 0
                 INNER JOIN #tblperiodkeys ON tch.Timecard_Header_Id = #tblperiodkeys.Timecard_Header_Id
                 INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                   AND pb.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id
                                                      AND inv.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                           AND ig.Is_Deleted = 0
                 LEFT JOIN CapsPay.Eo_Eor_Employee_Deduction emp_ded ON deduction.Eor_Employee_Deduction_Id = emp_ded.Eor_Employee_Deduction_Id
                                                                        AND emp_ded.Is_Deleted = 0
        WHERE    ig.Pay_Date <= @V_Maxdate
                 AND @P_Pay_Year = YEAR(ig.Pay_Date)
                 AND ded_class.Deduction_Class_Id IN ( 2, 3, 5, 6 )
                 AND ig.Is_Sent_To_Accounting = 1
                 AND ig.Eor_Id = @P_Eor
        GROUP BY #tblkeys.Client_Name ,
                 #tblkeys.Proj_Name ,
                 tch.Timecard_Header_Id ,
                 eor_emp.Eor_Employee_Id ,
                 emp_m.SSN ,
                 CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) ,
                 CONCAT(
                           ( ISNULL(CONCAT(emp_m.Last_Name, ', '), '')) ,
                           ISNULL(emp_m.First_Name, ''),
                           ( ISNULL(CONCAT(' ', emp_m.Middle_Initial), ''))
                       ) ,
                 loan_out.Fed_Id ,
                 loan_out.Corp_Name ,
                 ded_class.Description ,
                 ded_type.Description;

        CREATE INDEX Idx_tbltx_Timecard_Header_Id
            ON #tbltx ( Timecard_Header_Id );

        --	employee ytd deductions
        INSERT INTO #tbltx
                    SELECT   CASE WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                                      clAddr.Production_Company
                                  ELSE cl.Client_Name
                             END AS Client_Name ,
                             proj.Proj_Name AS Proj_Name ,
                             tch.Timecard_Header_Id ,
                             eor_emp.Eor_Employee_Id AS eor_employee_id ,
                             emp_m.SSN AS SSN ,
                             CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) AS SSN_masked ,
                             CONCAT(
                                       ( ISNULL(
                                                   CONCAT(emp_m.Last_Name, ', ') ,
                                                   ''
                                               )
                                       ) ,
                                       ISNULL(emp_m.First_Name, ''),
                                       ( ISNULL(
                                                   CONCAT(
                                                             ' ' ,
                                                             emp_m.Middle_Initial
                                                         ) ,
                                                   ''
                                               )
                                       )
                                   ) AS employee_name ,
                             loan_out.Fed_Id AS fed_id ,
                             loan_out.Corp_Name AS corp_name ,
                             (   SELECT MAX(tcg.work_end_date)
                                 FROM   #tmp_gross_work_end_dates tcg
                                 WHERE  tcg.timecard_header_id = tch.Timecard_Header_Id
                             ) AS due_date ,
                             ded_class.Description AS x401_type ,
                             ded_type.Description AS x401_description ,
                             0.00 AS x401_quantity ,
                             0.00 AS x401_amount ,
                             SUM(ISNULL(deduction.Amount_Calculated_On, 0)) AS x401YTD_quantity ,
                             SUM(ISNULL(deduction.Amount, 0)) AS x401YTD_amount,
				             CONVERT(DECIMAL(18, 2), 0.00) AS xER_quantity ,
                             CONVERT(DECIMAL(18, 2), 0.00) AS xER_amount,
				             CONVERT(DECIMAL(18, 2), 0.00) AS xERYTD_quantity ,
                             CONVERT(DECIMAL(18, 2), 0.00) AS xERYTD_amount
                    FROM     CapsPay.Tc_Timecard_Header tch
                             INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                                      AND sheet.Is_Deleted = 0
                             INNER JOIN (   SELECT DISTINCT eor_employee_id,Client_id
                                            FROM   #tblperiodkeys
                                        ) #tblperiodkeys ON #tblperiodkeys.eor_employee_id = sheet.Eor_Employee_Id
                             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
                                                                           AND eor_emp.Is_Deleted = 0
                             INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                                                                                AND emp_m.Is_Deleted = 0
                             LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
                                                                                AND loan_out.Is_Deleted = 0
                             INNER JOIN CapsPay.Tc_Timecard_Deduction deduction ON tch.Timecard_Header_Id = deduction.Timecard_Header_Id
                                                                                   AND deduction.Is_Not_Taken = 0
                                                                                   AND deduction.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON deduction.Deduction_Type_Id = ded_type.Deduction_Type_Id
                                                                              AND ded_type.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Deduction_Class ded_class ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                                                                                AND ded_class.Is_Deleted = 0
                             INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                               AND pb.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id
                                                                  AND inv.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                                       AND ig.Is_Deleted = 0
                             LEFT JOIN CapsPay.Eo_Eor_Employee_Deduction emp_ded ON deduction.Eor_Employee_Deduction_Id = emp_ded.Eor_Employee_Deduction_Id
                                                                                    AND emp_ded.Is_Deleted = 0
                             INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                                   AND proj.Is_Deleted = 0
                             INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Client_Id = #tblperiodkeys.Client_id
                                                                AND cl.Is_Deleted = 0
                             LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr ON cl.Client_Id = clAddr.Client_Id
                                                                                   AND clAddr.Addr_Type = 'P'
                                                                                   AND clAddr.Is_Deleted = 0
                    WHERE    ig.Pay_Date <= @V_Maxdate
                             AND tch.Is_Deleted = 0
                             AND ( ISNULL(@P_Pay_Year, YEAR(GETDATE())) = YEAR(ig.Pay_Date)
                                 )
                             AND ded_class.Deduction_Class_Id IN ( 2, 3, 5, 6 )
                             AND ig.Is_Sent_To_Accounting = 1
                             AND ig.Eor_Id = @P_Eor
							AND (   @P_Client_Id IS NULL
									OR ( cl.Client_Id IN (   SELECT *
															FROM   #tmp_client_id
														)
										)
								)
							AND (   @P_Project_Id IS NULL
									OR ( proj.Project_Id IN (   SELECT *
																FROM   #tmp_project_id
															)
										)
								)
                    GROUP BY CASE WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                                      clAddr.Production_Company
                                  ELSE cl.Client_Name
                             END ,
                             proj.Proj_Name ,
                             tch.Timecard_Header_Id ,
                             eor_emp.Eor_Employee_Id ,
                             emp_m.SSN ,
                             CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) ,
                             CONCAT(
                                       ( ISNULL(
                                                   CONCAT(
                                                             emp_m.Last_Name ,
                                                             ', '
                                                         ) ,
                                                   ''
                                               )
                                       ) ,
                                       ISNULL(emp_m.First_Name, ''),
                                       ( ISNULL(
                                                   CONCAT(
                                                             ' ' ,
                                                             emp_m.Middle_Initial
                                                         ) ,
                                                   ''
                                               )
                                       )
                                   ) ,
                             loan_out.Fed_Id ,
                             loan_out.Corp_Name ,
                             ded_class.Description ,
                             ded_type.Description;

        --	---------------------
        --	employer contrib
        --	---------------------
        INSERT INTO #tbltx
                    SELECT   #tblkeys.Client_Name AS Client_Name ,
                             #tblkeys.Proj_Name AS Proj_Name ,
                             tch.Timecard_Header_Id ,
                             eor_emp.Eor_Employee_Id AS eor_employee_id ,
                             emp_m.SSN AS SSN ,
                             CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) AS SSN_masked ,
                             CONCAT(
                                       ( ISNULL(
                                                   CONCAT(emp_m.Last_Name, ', ') ,
                                                   ''
                                               )
                                       ) ,
                                       ISNULL(emp_m.First_Name, ''),
                                       ( ISNULL(
                                                   CONCAT(
                                                             ' ' ,
                                                             emp_m.Middle_Initial
                                                         ) ,
                                                   ''
                                               )
                                       )
                                   ) AS employee_name ,
                             loan_out.Fed_Id AS fed_id ,
                             loan_out.Corp_Name AS corp_name ,
                             (   SELECT MAX(tcg.work_end_date)
                                 FROM   #tmp_gross_work_end_dates tcg
                                 WHERE  tcg.timecard_header_id = tch.Timecard_Header_Id
                             ) AS due_date ,
                             '401K' AS x401_type ,
                             IIF(ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.00, 'ER Match Current',frType.Description) AS x401_description ,
                             SUM(   CASE WHEN is_in_period = 1 AND frLine.Is_Info_Only=0 THEN
                                             ISNULL(billing.Fringe_Quantity, 0)
                                         ELSE 0
                                    END
                                ) AS x401_quantity ,
                             SUM(   CASE WHEN is_in_period = 1 AND frLine.Is_Info_Only=0 THEN
                                             ISNULL(billing.Fringe_Amount, 0)
                                         ELSE 0
                                    END
                                ) AS x401_amount ,
                             0 AS x401YTD_quantity ,
                             0 AS x401YTD_amount,
							 SUM(   CASE WHEN ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.0 THEN
                                             ISNULL(billing.Fringe_Quantity, 0)
                                         ELSE 0
                                    END
                                ) AS xER_quantity ,
                             SUM(   CASE WHEN ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.0 THEN
                                             ISNULL(billing.Fringe_Amount, 0)
                                         ELSE 0
                                    END
                                ) AS xER_amount ,
                             0 AS xERYTD_quantity ,
                             0 AS xERYTD_amount
                    FROM     #tblkeys
                             INNER JOIN CapsPay.Tc_Timecard_Header tch ON #tblkeys.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                          AND tch.Is_Deleted = 0
                             INNER JOIN CapsPay.Tc_Fringe billing ON tch.Timecard_Header_Id = billing.Timecard_Header_Id
                                                                     AND billing.Is_Deleted = 0
                             INNER JOIN CapsPay.Fr_Fringe_Line frLine ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id 
                             --AND frline.is_deleted = 0
                             /*removed is_deleted=0, because used fringe lines deleted */
                             INNER JOIN CapsPay.Fr_Fringe_Type frType ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
                                                                         AND frType.Is_Deleted = 0
                             INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                                      AND sheet.Is_Deleted = 0
                             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
                                                                           AND eor_emp.Is_Deleted = 0
                             INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                                                                                AND emp_m.Is_Deleted = 0
                             LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
                                                                                AND loan_out.Is_Deleted = 0
                             INNER JOIN #tblperiodkeys ON tch.Timecard_Header_Id = #tblperiodkeys.Timecard_Header_Id
                             INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                               AND pb.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id
                                                                  AND inv.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                                       AND ig.Is_Deleted = 0
                    WHERE    (   frType.Is_401K = 1
                                 AND frLine.Is_Pay_To_Employee = 0
                             )
                             AND ig.Pay_Date <= @V_Maxdate
                             AND @P_Pay_Year = YEAR(ig.Pay_Date)
                             AND ig.Is_Sent_To_Accounting = 1
                             AND ig.Eor_Id = @P_Eor
                    GROUP BY #tblkeys.Client_Name ,
                             #tblkeys.Proj_Name ,
                             tch.Timecard_Header_Id ,
                             eor_emp.Eor_Employee_Id ,
                             emp_m.SSN ,
                             CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) ,
                             CONCAT(
                                       ( ISNULL(
                                                   CONCAT(
                                                             emp_m.Last_Name ,
                                                             ', '
                                                         ) ,
                                                   ''
                                               )
                                       ) ,
                                       ISNULL(emp_m.First_Name, ''),
                                       ( ISNULL(
                                                   CONCAT(
                                                             ' ' ,
                                                             emp_m.Middle_Initial
                                                         ) ,
                                                   ''
                                               )
                                       )
                                   ) ,
                             loan_out.Fed_Id ,
                             loan_out.Corp_Name ,
                             IIF(ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.00, 'ER Match Current',frType.Description);

        --	---------------------
        --	employer ytd contrib
        --	---------------------
        INSERT INTO #tbltx
                    SELECT   CASE WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                                      clAddr.Production_Company
                                  ELSE cl.Client_Name
                             END AS Client_Name ,
                             proj.Proj_Name AS Proj_Name ,
                             tch.Timecard_Header_Id ,
                             eor_emp.Eor_Employee_Id AS eor_employee_id ,
                             emp_m.SSN AS SSN ,
                             CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) AS SSN_masked ,
                             CONCAT(
                                       ( ISNULL(
                                                   CONCAT(emp_m.Last_Name, ', ') ,
                                                   ''
                                               )
                                       ) ,
                                       ISNULL(emp_m.First_Name, ''),
                                       ( ISNULL(
                                                   CONCAT(
                                                             ' ' ,
                                                             emp_m.Middle_Initial
                                                         ) ,
                                                   ''
                                               )
                                       )
                                   ) AS employee_name ,
                             loan_out.Fed_Id AS fed_id ,
                             loan_out.Corp_Name AS corp_name ,
                             (   SELECT MAX(tcg.work_end_date)
                                 FROM   #tmp_gross_work_end_dates tcg
                                 WHERE  tcg.timecard_header_id = tch.Timecard_Header_Id
                             ) AS due_date ,
                             '401K' AS x401_type ,
                             IIF(ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.00, 'ER Match YTD',frType.Description) AS x401_description ,
                             0 AS x401_quantity ,
                             0 AS x401_amount ,
                             SUM(CASE WHEN frLine.Is_Info_Only=0 THEN
							 ISNULL(billing.Fringe_Quantity, 0)
							 ELSE 0 END
							 ) AS x401YTD_quantity ,
                             SUM( CASE WHEN frLine.Is_Info_Only=0 THEN
							 ISNULL(billing.Fringe_Amount, 0)
							 ELSE 0
							 END ) AS x401YTD_amount,
							 0 AS xER_quantity ,
                             0 AS xER_amount ,
                             SUM(CASE WHEN ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.0
							 THEN
							 ISNULL(billing.Fringe_Quantity, 0)
							 ELSE 0
							 END ) AS xERYTD_quantity ,
                             SUM( CASE WHEN ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.0
							 THEN
							 ISNULL(billing.Fringe_Amount, 0)
							 ELSE 0 END ) AS xERYTD_amount
                    FROM     CapsPay.Tc_Timecard_Header tch
                             INNER JOIN CapsPay.Tc_Fringe billing ON tch.Timecard_Header_Id = billing.Timecard_Header_Id
                                                                     AND billing.Is_Deleted = 0
                             INNER JOIN CapsPay.Fr_Fringe_Line frLine ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id 
                             --AND frline.is_deleted = 0
                             /*removed is_deleted=0, because used fringe lines deleted */
                             INNER JOIN CapsPay.Fr_Fringe_Type frType ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
                                                                         AND frType.Is_Deleted = 0
                             INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                                      AND sheet.Is_Deleted = 0
                             INNER JOIN (   SELECT DISTINCT eor_employee_id,Client_id
                                            FROM   #tblperiodkeys
                                        ) #tblperiodkeys ON #tblperiodkeys.eor_employee_id = sheet.Eor_Employee_Id
                             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
                                                                           AND eor_emp.Is_Deleted = 0
                             INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                                                                                AND emp_m.Is_Deleted = 0
                             LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
                                                                                AND loan_out.Is_Deleted = 0
                             INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                               AND pb.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id
                                                                  AND inv.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                                       AND ig.Is_Deleted = 0
                             INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                                   AND proj.Is_Deleted = 0
                             INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cl.Client_Id AND cl.Client_Id = #tblperiodkeys.Client_id
                                                                AND cl.Is_Deleted = 0
                             LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr ON cl.Client_Id = clAddr.Client_Id
                                                                                   AND clAddr.Addr_Type = 'P'
                                                                                   AND clAddr.Is_Deleted = 0
                    WHERE    (   frType.Is_401K = 1
                                 AND frLine.Is_Pay_To_Employee = 0
                             )
                             AND ig.Pay_Date <= @V_Maxdate
                             AND tch.Is_Deleted = 0
                             AND (   ISNULL(@P_Pay_Year, YEAR(GETDATE())) = YEAR(ig.Pay_Date)
                                 )
                             AND ig.Is_Sent_To_Accounting = 1
                             AND ig.Eor_Id = @P_Eor
							AND (   @P_Client_Id IS NULL
									OR ( cl.Client_Id IN (   SELECT *
															FROM   #tmp_client_id
														)
										)
								)
							AND (   @P_Project_Id IS NULL
									OR ( proj.Project_Id IN (   SELECT *
																FROM   #tmp_project_id
															)
										)
								)
               AND (   @P_Client_Id IS NULL
                       OR ( cl.Client_Id IN (   SELECT *
                                                FROM   #tmp_client_id
                                            )
                          )
                   )
               AND (   @P_Project_Id IS NULL
                       OR ( proj.Project_Id IN (   SELECT *
                                                   FROM   #tmp_project_id
                                               )
                          )
                   )
                    GROUP BY CASE WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                                      clAddr.Production_Company
                                  ELSE cl.Client_Name
                             END ,
                             proj.Proj_Name ,
                             tch.Timecard_Header_Id ,
                             eor_emp.Eor_Employee_Id ,
                             emp_m.SSN ,
                             CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) ,
                             CONCAT(
                                       ( ISNULL(
                                                   CONCAT(
                                                             emp_m.Last_Name ,
                                                             ', '
                                                         ) ,
                                                   ''
                                               )
                                       ) ,
                                       ISNULL(emp_m.First_Name, ''),
                                       ( ISNULL(
                                                   CONCAT(
                                                             ' ' ,
                                                             emp_m.Middle_Initial
                                                         ) ,
                                                   ''
                                               )
                                       )
                                   ) ,
                             loan_out.Fed_Id ,
                             loan_out.Corp_Name ,
                             IIF(ISNULL(frLine.Is_Info_Only,0)=0 AND billing.Er_Match_Max_Percent>0.00, 'ER Match YTD',frType.Description);

        --	YTD headers and amount
        SELECT *
        INTO   #tbltx2
        FROM   #tbltx;

        INSERT #tbltx
               SELECT #tbltx2.Client_Name ,
                      #tbltx2.Proj_Name ,
                      #tbltx2.Timecard_Header_Id ,
                      #tbltx2.eor_employee_id ,
                      #tbltx2.SSN ,
                      #tbltx2.SSN_masked ,
                      #tbltx2.employee_name ,
                      #tbltx2.fed_id ,
                      #tbltx2.corp_name ,
                      #tbltx2.due_date ,
                      #tbltx2.x401_type ,
                      CONCAT('YTD ', #tbltx2.x401_description) AS x401_description ,
                      #tbltx2.x401YTD_quantity AS x401_quantity ,
                      #tbltx2.x401YTD_amount AS x401_amount ,
                      0 AS x401YTD_quantity ,
                      0 AS x401YTD_amount,
					  0 AS x401_quantity ,
                      0 AS x401_amount ,
                      0 AS x401YTD_quantity ,
                      0 AS x401YTD_amount
               FROM   #tbltx2
			   WHERE #tbltx2.x401_type='401K' AND  #tbltx2.x401_description='401K';
			   
       --  find distinct 401Ks within grouping
        SELECT   Client_Name ,
                 Proj_Name ,
                 x401_description ,
                 0 AS rowNum
        INTO     #tblxc
        FROM     #tbltx
		WHERE   x401_description NOT LIKE 'ER Match%'
        GROUP BY Client_Name ,
                 Proj_Name ,
                 x401_description
        ORDER BY Client_Name ,
                 Proj_Name ,
                 x401_description;

        CREATE INDEX Idx_#tblxc_x401_description
            ON #tblxc ( x401_description );

        SELECT TOP 0 *
        INTO   #tblxc2
        FROM   #tblxc;

        INSERT #tblxc2
               SELECT *
               FROM   #tblxc;

        --  sequence number within the pay sheet
        UPDATE #tblxc
        SET    rowNum = (   SELECT COUNT(*)
                            FROM   #tblxc2 t2
                            WHERE  t2.Client_Name = #tblxc.Client_Name
                                   AND t2.Proj_Name = #tblxc.Proj_Name
                                   AND t2.x401_description <= #tblxc.x401_description
								   AND t2.x401_description NOT LIKE 'ER Match%'
                        );

        --	aggregate taxes
        SELECT   Client_Name ,
                 Proj_Name ,
                 MAX(period_begin) AS period_begin ,
                 MAX(period_end) AS period_end ,
                 MAX(tx.due_date) AS due_date ,
                 SSN ,
                 --	tch.Project_employee_id,
                 MAX(SSN_masked) AS SSN_masked ,
                 MAX(employee_name) AS employee_name ,
                 MAX(t1_hdr) AS t1_hdr ,
                 MAX(t2_hdr) AS t2_hdr ,
                 MAX(t3_hdr) AS t3_hdr ,
                 MAX(t4_hdr) AS t4_hdr ,
                 MAX(t5_hdr) AS t5_hdr ,
                 MAX(t6_hdr) AS t6_hdr ,
                 MAX(t7_hdr) AS t7_hdr ,
                 MAX(t8_hdr) AS t8_hdr ,
                 SUM(t1_amount) AS t1_amount ,
                 SUM(t2_amount) AS t2_amount ,
                 SUM(t3_amount) AS t3_amount ,
                 SUM(t4_amount) AS t4_amount ,
                 SUM(t5_amount) AS t5_amount ,
                 SUM(t6_amount) AS t6_amount ,
                 SUM(t7_amount) AS t7_amount ,
                 SUM(t8_amount) AS t8_amount ,
                 @V_User_Name AS AM_cReportUser ,
                 @V_Corp_Name AS AM_cCompany ,
                 @V_Report_Title AS AM_cTitle ,
                 CASE WHEN @P_Print_Params = 1 THEN @V_Param_Str
                      ELSE ''
                 END AS paramStr,
				 sum(tx.xER_amount) AS ER_amount,
				 sum(tx.xERYTD_amount) AS ERYTD_amount
        INTO     #tbltxsum
        FROM     (   SELECT #tbltx.Client_Name ,
                            #tbltx.Proj_Name ,
                            @V_Mindate AS period_begin ,
                            @V_Maxdate AS period_end ,
                            #tbltx.due_date ,
                            #tbltx.SSN ,
                            #tbltx.SSN_masked ,
                            #tbltx.employee_name ,
                            CASE WHEN #tblxc.rowNum = 1 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t1_hdr ,
                            CASE WHEN #tblxc.rowNum = 2 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t2_hdr ,
                            CASE WHEN #tblxc.rowNum = 3 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t3_hdr ,
                            CASE WHEN #tblxc.rowNum = 4 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t4_hdr ,
                            CASE WHEN #tblxc.rowNum = 5 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t5_hdr ,
                            CASE WHEN #tblxc.rowNum = 6 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t6_hdr ,
                            CASE WHEN #tblxc.rowNum = 7 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t7_hdr ,
                            CASE WHEN #tblxc.rowNum = 8 THEN
                                     #tblxc.x401_description
                                 ELSE NULL
                            END AS t8_hdr ,
                            CASE WHEN #tblxc.rowNum = 1 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t1_amount ,
                            CASE WHEN #tblxc.rowNum = 2 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t2_amount ,
                            CASE WHEN #tblxc.rowNum = 3 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t3_amount ,
                            CASE WHEN #tblxc.rowNum = 4 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t4_amount ,
                            CASE WHEN #tblxc.rowNum = 5 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t5_amount ,
                            CASE WHEN #tblxc.rowNum = 6 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t6_amount ,
                            CASE WHEN #tblxc.rowNum = 7 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t7_amount ,
                            CASE WHEN #tblxc.rowNum = 8 THEN #tbltx.x401_amount
                                 ELSE 0
                            END AS t8_amount,
							isnull(xER_amount,0) AS xER_amount,
							isnull(xERYTD_amount,0) AS xERYTD_amount
                     FROM   #tbltx
                            LEFT JOIN #tblxc ON #tbltx.Client_Name = #tblxc.Client_Name
                                                AND #tbltx.Proj_Name = #tblxc.Proj_Name
                                                AND #tbltx.x401_description = #tblxc.x401_description
                 ) tx
        GROUP BY Client_Name ,
                 Proj_Name ,
                 SSN;

        -- 	update null col headers
        UPDATE #tbltxsum
        SET    t1_hdr = h.t1_hdr ,
               t2_hdr = h.t2_hdr ,
               t3_hdr = h.t3_hdr ,
               t4_hdr = h.t4_hdr ,
               t5_hdr = h.t5_hdr ,
               t6_hdr = h.t6_hdr ,
               t7_hdr = h.t7_hdr ,
               t8_hdr = h.t8_hdr
        FROM   #tbltxsum t
               INNER JOIN (   SELECT   Client_Name ,
                                       Proj_Name ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 1 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t1_hdr ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 2 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t2_hdr ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 3 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t3_hdr ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 4 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t4_hdr ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 5 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t5_hdr ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 6 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t6_hdr ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 7 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t7_hdr ,
                                       MAX(   CASE WHEN #tblxc.rowNum = 8 THEN
                                                       #tblxc.x401_description
                                                   ELSE NULL
                                              END
                                          ) AS t8_hdr
                              FROM     #tblxc
                              GROUP BY Client_Name ,
                                       Proj_Name
                          ) h ON t.Client_Name = h.Client_Name
                                 AND t.Proj_Name = h.Proj_Name;

        SELECT   Client_Name,
                 Proj_Name,
                 CONCAT(CONVERT(VARCHAR(10), period_begin, 101) ,' - ',CONVERT(VARCHAR(10), period_end, 101)) AS period_begin,
                 due_date,
                 SSN,
                 SSN_masked,
                 employee_name,
                 t1_hdr,
                 t2_hdr,
                 t3_hdr,
                 t4_hdr,
                 t5_hdr,
                 t6_hdr,
                 t7_hdr,
                 t8_hdr,
                 t1_amount,
                 t2_amount,
                 t3_amount,
                 t4_amount,
                 t5_amount,
                 t6_amount,
                 t7_amount,
                 t8_amount,
                 AM_cReportUser,
                 AM_cCompany,
                 AM_cTitle,
                 paramStr,
				 ER_amount,
				 ERYTD_amount
        FROM     #tbltxsum
        ORDER BY Client_Name ,
                 Proj_Name ,
                 CASE WHEN @P_Sort_By = 'SSN' THEN SSN
                      ELSE ''
                 END ,
                 employee_name ,
                 SSN;

        IF OBJECT_ID('tempdb..#tblPeriodKeys') IS NOT NULL
            DROP TABLE #tblperiodkeys;

        IF OBJECT_ID('tempdb..#tblKeys') IS NOT NULL
            DROP TABLE #tblkeys;

        IF OBJECT_ID('tempdb..#tblTx') IS NOT NULL
            DROP TABLE #tbltx;

        IF OBJECT_ID('tempdb..#tblTx2') IS NOT NULL
            DROP TABLE #tbltx2;

        IF OBJECT_ID('tempdb..#tblXc') IS NOT NULL
            DROP TABLE #tblxc;

        IF OBJECT_ID('tempdb..#tblXc2') IS NOT NULL
            DROP TABLE #tblxc2;

        IF OBJECT_ID('tempdb..#tblTxSum') IS NOT NULL
            DROP TABLE #tbltxsum;
    END;

GO
