USE [Caps_Pay_Payroll_Dev_Redesign];
GO

/****** Object:  StoredProcedure [CapsPay].[usp_duplicate_payments_inquiry_list]    Script Date: 11/5/2017 6:34:25 PM ******/
SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO


CREATE PROCEDURE [CapsPay].[usp_duplicate_payments_inquiry_list]
    (
        @P_Client_Id INT ,
        @P_Project_Id INT ,
        @P_Batch_Id BIGINT ,
        @P_Is_Check_Payment_Type INT ,
        @P_Show_All_Batches BIT ,
        @P_Is_Check_Performance_Type BIT ,
        @P_Is_Check_Costcode BIT ,
        @P_Is_Check_Cpjn BIT ,
        @P_Show_All_Projects BIT ,
        @P_Work_Start_Date_From DATE ,
        @P_Work_Start_Date_To DATE ,
        @P_Filter VARCHAR(250) ,
        @P_Order_By VARCHAR(100) ,
        @P_Offset SMALLINT ,
        @P_Pagelimit SMALLINT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        IF OBJECT_ID('tempdb..#dpk_pmt_keys') IS NOT NULL
            DROP TABLE #dpk_pmt_keys;

        IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
            DROP TABLE #tmp_pre_results;

        IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
            DROP TABLE #tmp_results;

        BEGIN TRY
            DECLARE @Sql NVARCHAR(4000);

            CREATE TABLE #dpk_pmt_keys
                (
                    id INT IDENTITY PRIMARY KEY ,
                    Lastname VARCHAR(1000) ,
                    Firstname VARCHAR(1000) ,
                    Ssn VARCHAR(100) ,
                    Projectname VARCHAR(1000) ,
                    Batch_Id BIGINT ,
                    Performancetype VARCHAR(1500) ,
                    Payunits DECIMAL(9, 2) ,
                    Payrate DECIMAL(16, 6) ,
                    Payamount DECIMAL(20, 6) ,
                    Isadjustment BIT ,
                    Batchstatus VARCHAR(1000) ,
                    timecard_gross_id BIGINT ,
                    timecard_header_id BIGINT ,
                    timecard_day_id BIGINT ,
                    eor_employee_id INT ,
                    project_id INT ,
                    client_id INT ,
                    pay_type_id SMALLINT ,
                    pay_type VARCHAR(50) ,
                    work_start_date DATE ,
                    occ_code VARCHAR(100) ,
                    tk1_val VARCHAR(20) ,
                    client_prod_job_num_id INT ,
                    lines VARCHAR(10)
                );

            INSERT INTO #dpk_pmt_keys
                        SELECT *
                        FROM   (   SELECT DISTINCT Emp_m.Last_Name AS Lastname ,
                                          Emp_m.First_Name AS Firstname ,
                                          Emp_m.SSN AS Ssn ,
                                          proj.Proj_Name AS Projectname ,
                                          tch.Batch_Id ,
                                          CONCAT(
                                                    sched_occ.Occ_Code ,
                                                    '-' ,
                                                    sched_occ.[Description]
                                                ) AS Performancetype ,
                                          tcg.G_Hours AS Payunits ,
                                          ISNULL(tcg.Pay_Rate, tcd.Pay_Rate) AS Payrate ,
                                          tcg.G_Gross AS Payamount ,
                                          IIF(
                                              tcha.Timecard_Header_Id IS NOT NULL ,
                                              1 ,
                                              0) AS Isadjustment ,
                                          pb.Batch_Status AS Batchstatus ,
                                          tcg.Timecard_Gross_Id ,
                                          tch.Timecard_Header_Id ,
                                          tcd.Timecard_Day_Id ,
                                          tch.Eor_Employee_Id ,
                                          proj.Project_Id ,
                                          proj.Client_Id ,
                                          tcg.Pay_Type_Id ,
                                          tcg.Pay_Type ,
                                          ISNULL(
                                                    tcg.Work_Start_Date ,
                                                    tcd.G_Date
                                                ) AS Work_start_date ,
                                          sched_occ.Occ_Code ,
                                          tcg.Tk1_Val ,
                                          COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_prod_job_num_id ,
                                          'gross' AS Lines
                                   FROM   CapsPay.Tc_Timecard_Header tch
                                          INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                    AND tcd.Is_Deleted = 0
                                          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                                      AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                                                                                      AND tcg.Is_Deleted = 0
                                          INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                                            AND pb.Is_Deleted = 0
                                          INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                                                AND proj.Is_Deleted = 0
                                          INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                                             AND cl.Is_Deleted = 0
                                          INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                                                                                  AND occ.Is_Deleted = 0
                                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                                 AND sched_occ.Is_Deleted = 0
                                          INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                                                    AND emp.Is_Deleted = 0
                                          INNER JOIN CapsPay.Eo_Eor_Employee_Master Emp_m ON Emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                                                             AND Emp_m.Is_Deleted = 0
                                          LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                  AND tcha.Is_Deleted = 0
                                   WHERE  tch.Is_Deleted = 0
                                          AND pb.Batch_Type != 'Adjustment'
                                          AND pb.Batch_Type != 'Reissue-Checks'
                                          AND cl.Client_Id = @P_Client_Id
                                          AND (   @P_Work_Start_Date_From IS NULL
                                                  OR ( ISNULL(
                                                                 tcg.Work_Start_Date ,
                                                                 tcd.G_Date
                                                             )
                                          BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To
                                                     )
                                              )
                                          AND (   @P_Show_All_Projects = 1
                                                  OR ( proj.Project_Id = @P_Project_Id )
                                              )
                                          AND (   @P_Show_All_Batches = 1
                                                  OR pb.Batch_Id = @P_Batch_Id
                                              )
                                   UNION ALL
                                   SELECT DISTINCT Emp_m.Last_Name AS Lastname ,
                                          Emp_m.First_Name AS Firstname ,
                                          Emp_m.SSN AS Ssn ,
                                          proj.Proj_Name AS Projectname ,
                                          tch.Batch_Id ,
                                          CONCAT(
                                                    sched_occ.Occ_Code ,
                                                    '-' ,
                                                    sched_occ.[Description]
                                                ) AS Performancetype ,
                                          tce.Expense_Quantity AS Payunits ,
                                          ISNULL(tce.Expense_Rate, tch.Pay_Rate) AS Payrate ,
                                          tce.Expense_Amount AS Payamount ,
                                          IIF(
                                              tcha.Timecard_Header_Id IS NOT NULL ,
                                              1 ,
                                              0) AS Isadjustment ,
                                          pb.Batch_Status AS Batchstatus ,
                                          tce.Timecard_Expense_Id ,
                                          tch.Timecard_Header_Id ,
                                          NULL ,
                                          tch.Eor_Employee_Id ,
                                          proj.Project_Id ,
                                          proj.Client_Id ,
                                          tce.Pay_Type_Id ,
                                          NULL AS pay_type ,
                                          tce.Expense_Date ,
                                          sched_occ.Occ_Code ,
                                          tce.Tk1_Val ,
                                          ISNULL(
                                                    tce.Client_Prod_Job_Num_Id ,
                                                    tch.Client_Prod_Job_Num_Id
                                                ) AS Client_prod_job_num_id ,
                                          'expense' AS Lines
                                   FROM   CapsPay.Tc_Timecard_Header tch
                                          INNER JOIN CapsPay.Tc_Expense tce ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                                                                               AND tce.Is_Deleted = 0
                                          INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                                            AND pb.Is_Deleted = 0
                                          INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                                                AND proj.Is_Deleted = 0
                                          INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                                             AND cl.Is_Deleted = 0
                                          INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id
                                                                                  AND occ.Is_Deleted = 0
                                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                                 AND sched_occ.Is_Deleted = 0
                                          INNER JOIN CapsPay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                                                                                                         AND exp_def.Is_Deleted = 0
                                          INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                                                    AND emp.Is_Deleted = 0
                                          INNER JOIN CapsPay.Eo_Eor_Employee_Master Emp_m ON Emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                                                             AND Emp_m.Is_Deleted = 0
                                          LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                  AND tcha.Is_Deleted = 0
                                   WHERE  tch.Is_Deleted = 0
                                          AND pb.Batch_Type != 'Adjustment'
                                          AND pb.Batch_Type != 'Reissue-Checks'
                                          AND ISNULL(tch.Timecard_Type_Id, 0) != 5
                                          AND cl.Client_Id = @P_Client_Id
                                          AND (   @P_Work_Start_Date_From IS NULL
                                                  OR ( tce.Expense_Date
                                          BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To
                                                     )
                                              )
                                          AND (   @P_Show_All_Projects = 1
                                                  OR ( proj.Project_Id = @P_Project_Id )
                                              )
                                          AND (   @P_Show_All_Batches = 1
                                                  OR pb.Batch_Id = @P_Batch_Id
                                              )
                                   UNION ALL
                                   SELECT DISTINCT Emp_m.Last_Name AS Lastname ,
                                          Emp_m.First_Name AS Firstname ,
                                          Emp_m.SSN AS Ssn ,
                                          proj.Proj_Name AS Projectname ,
                                          tch.Batch_Id ,
                                          CONCAT(
                                                    sched_occ.Occ_Code ,
                                                    '-' ,
                                                    sched_occ.[Description]
                                                ) AS Performancetype ,
                                          tco.Other_Pay_Quantity AS Payunits ,
                                          ISNULL(
                                                    tco.Other_Pay_Rate ,
                                                    tch.Pay_Rate
                                                ) AS Payrate ,
                                          tco.Other_Pay_Total_Gross AS Payamount ,
                                          IIF(
                                              tcha.Timecard_Header_Id IS NOT NULL ,
                                              1 ,
                                              0) AS Isadjustment ,
                                          pb.Batch_Status AS Batchstatus ,
                                          tco.Timecard_Other_Pay_Id ,
                                          tch.Timecard_Header_Id ,
                                          NULL ,
                                          tch.Eor_Employee_Id ,
                                          proj.Project_Id ,
                                          proj.Client_Id ,
                                          tco.Pay_Type_Id ,
                                          NULL AS pay_type ,
                                          tco.Other_Pay_Date ,
                                          sched_occ.Occ_Code ,
                                          tco.Tk1_Val ,
                                          tch.Client_Prod_Job_Num_Id ,
                                          'otherpay' AS Lines
                                   FROM   CapsPay.Tc_Timecard_Header tch
                                          INNER JOIN CapsPay.Tc_Other_Pay tco ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
                                                                                 AND tco.Is_Deleted = 0
                                          INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                                            AND pb.Is_Deleted = 0
                                          INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                                                AND proj.Is_Deleted = 0
                                          INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                                             AND cl.Is_Deleted = 0
                                          INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id
                                                                                  AND occ.Is_Deleted = 0
                                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                                 AND sched_occ.Is_Deleted = 0
                                          INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                                                                                                                 AND other_pay_def.Is_Deleted = 0
                                          INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                                                    AND emp.Is_Deleted = 0
                                          INNER JOIN CapsPay.Eo_Eor_Employee_Master Emp_m ON Emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                                                             AND Emp_m.Is_Deleted = 0
                                          LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                  AND tcha.Is_Deleted = 0
                                   WHERE  tch.Is_Deleted = 0
                                          AND pb.Batch_Type != 'Adjustment'
                                          AND pb.Batch_Type != 'Reissue-Checks'
                                          AND ISNULL(tch.Timecard_Type_Id, 0) != 5
                                          AND cl.Client_Id = @P_Client_Id
                                          AND (   @P_Work_Start_Date_From IS NULL
                                                  OR ( tco.Other_Pay_Date
                                          BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To
                                                     )
                                              )
                                          AND (   @P_Show_All_Projects = 1
                                                  OR ( proj.Project_Id = @P_Project_Id )
                                              )
                                          AND (   @P_Show_All_Batches = 1
                                                  OR pb.Batch_Id = @P_Batch_Id
                                              )
                               ) AS A;

            CREATE INDEX IX_#dpk_pmt_keys
                ON #dpk_pmt_keys
                (
                    client_id ,
                    project_id ,
                    Batch_Id ,
                    timecard_gross_id ,
                    timecard_header_id ,
                    timecard_day_id ,
                    eor_employee_id ,
                    pay_type_id ,
                    pay_type ,
                    occ_code ,
                    tk1_val ,
                    client_prod_job_num_id ,
                    lines
                )
                INCLUDE
                (
                    Lastname ,
                    Firstname ,
                    Ssn ,
                    Projectname ,
                    Performancetype ,
                    Payunits ,
                    Payrate ,
                    Payamount ,
                    Isadjustment ,
                    Batchstatus
                );

            CREATE TABLE #tmp_pre_results
                (
                    lastname VARCHAR(50) ,
                    firstname VARCHAR(50) ,
                    ssn VARCHAR(10) ,
                    projectname VARCHAR(45) ,
                    batchid BIGINT ,
                    workstartdate DATE ,
                    performancetype VARCHAR(500) ,
                    paymenttype VARCHAR(20) ,
                    costcode VARCHAR(20) ,
                    clientprojectjobnumber VARCHAR(50) ,
                    payunits DECIMAL(9, 2) ,
                    payrate DECIMAL(16, 6) ,
                    payamount DECIMAL(20, 6) ,
                    timecardheaderid BIGINT ,
                    isadjustment BIT ,
                    batchstatus VARCHAR(100) ,
                    timecard_gross_id BIGINT ,
                    totalcount BIGINT ,
                    detailtype VARCHAR(10)
                );

            CREATE TABLE #tmp_results
                (
                    id INT IDENTITY ,
                    lastname VARCHAR(50) ,
                    firstname VARCHAR(50) ,
                    ssn VARCHAR(10) ,
                    projectname VARCHAR(45) ,
                    batchid BIGINT ,
                    workstartdate DATE ,
                    performancetype VARCHAR(500) ,
                    paymenttype VARCHAR(20) ,
                    costcode VARCHAR(20) ,
                    clientprojectjobnumber VARCHAR(50) ,
                    payunits DECIMAL(9, 2) ,
                    payrate DECIMAL(16, 6) ,
                    payamount DECIMAL(20, 6) ,
                    timecardheaderid BIGINT ,
                    isadjustment BIT ,
                    batchstatus VARCHAR(100) ,
                    timecard_gross_id BIGINT ,
                    totalcount BIGINT ,
                    detailtype VARCHAR(10)
                );

            INSERT INTO #tmp_pre_results (   lastname ,
                                             firstname ,
                                             ssn ,
                                             projectname ,
                                             batchid ,
                                             workstartdate ,
                                             performancetype ,
                                             paymenttype ,
                                             costcode ,
                                             clientprojectjobnumber ,
                                             payunits ,
                                             payrate ,
                                             payamount ,
                                             timecardheaderid ,
                                             isadjustment ,
                                             batchstatus ,
                                             timecard_gross_id ,
                                             totalcount ,
                                             detailtype
                                         )
                        SELECT DISTINCT dpk2.Lastname AS Lastname ,
                               dpk2.Firstname AS Firstname ,
                               dpk2.Ssn AS Ssn ,
                               dpk2.Projectname AS Projectname ,
                               dpk2.Batch_Id AS Batchid ,
                               dpk2.work_start_date AS Workstartdate ,
                               dpk2.Performancetype AS Performancetype ,
                               dpk2.pay_type AS Paymenttype ,
                               dpk2.tk1_val AS Costcode ,
                               cpjn.Prod_Job_Num AS Clientprojectjobnumber ,
                               dpk2.Payunits AS Payunits ,
                               dpk2.Payrate AS Payrate ,
                               dpk2.Payamount AS Payamount ,
                               dpk2.timecard_header_id AS Timecardheaderid ,
                               dpk2.Isadjustment AS Isadjustment ,
                               dpk2.Batchstatus AS Batchstatus ,
                               dpk2.timecard_gross_id ,
                               NULL AS Totalcount ,
                               '01-details' AS Detailtype
                        FROM   #dpk_pmt_keys dpk
                               INNER JOIN #dpk_pmt_keys dpk2 ON dpk2.client_id = dpk.client_id
                                                                AND dpk.lines = dpk2.lines
                               LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.Client_Prod_Job_Num_Id = dpk2.client_prod_job_num_id
                        WHERE  dpk2.work_start_date = dpk.work_start_date
                               AND dpk2.eor_employee_id = dpk.eor_employee_id
                               AND (   @P_Show_All_Projects = 1
                                       OR dpk2.project_id = dpk.project_id
                                   )
                               AND dpk2.timecard_gross_id != dpk.timecard_gross_id
                               AND (   @P_Is_Check_Payment_Type = 0
                                       OR (   ISNULL(dpk2.pay_type_id, '') = ISNULL(
                                                                                       dpk.pay_type_id ,
                                                                                       ''
                                                                                   )
                                              AND ISNULL(dpk2.pay_type, '') = ISNULL(
                                                                                        dpk.pay_type ,
                                                                                        ''
                                                                                    )
                                          )
                                   )
                               AND (   @P_Is_Check_Costcode = 0
                                       OR ( COALESCE(dpk2.tk1_val, '') = COALESCE(dpk.tk1_val, ''))
                                   )
                               AND (   @P_Is_Check_Cpjn = 0
                                       OR ( COALESCE(dpk2.client_prod_job_num_id, '') = COALESCE(dpk.client_prod_job_num_id, ''))
                                   )
                               AND (   @P_Is_Check_Performance_Type = 0
                                       OR ISNULL(dpk2.occ_code, '') = ISNULL(
                                                                                dpk.occ_code ,
                                                                                ''
                                                                            )
                                   );

            --Results Insert
            SET @Sql = 'INSERT INTO #tmp_results SELECT * FROM #tmp_pre_results WHERE 1 = 1'
                       + ISNULL(@P_Filter, ' and 2=2 ') + 'ORDER BY '
                       + ISNULL(@P_Order_By, ' 1 ') + ' OFFSET '
                       + CONVERT(VARCHAR, @P_Offset) + ' ROWS FETCH NEXT '
                       + CONVERT(VARCHAR, @P_Pagelimit) + ' ROWS ONLY';

            EXECUTE sp_executesql @Sql;

            --Total Records Insert
            SET @Sql = 'INSERT INTO #tmp_results SELECT '''' AS lastName, '''' AS firstName, '''' AS ssn, NULL AS projectName, 
	   NULL AS batchId, NULL AS workStartDate, '''' AS performanceType, NULL AS paymentType, NULL AS costCode, NULL AS clientProjectJobNumber, NULL AS payUnits, NULL AS payRate, 
	   NULL AS payAmount, NULL AS timecardHeaderId, 0 AS isAdjustment, NULL AS batchStatus, null, COUNT(*) AS totalCount, ''02-Totals'' AS detailType FROM #tmp_pre_results WHERE 1 = 1'
                       + @P_Filter;

            --PRINT @Sql
            EXECUTE sp_executesql @Sql;

            SELECT   *
            FROM     #tmp_results
            ORDER BY id;
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;

        IF OBJECT_ID('tempdb..#dpk_pmt_keys') IS NOT NULL
            DROP TABLE #dpk_pmt_keys;

        IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
            DROP TABLE #tmp_pre_results;

        IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
            DROP TABLE #tmp_results;
    END;

GO


