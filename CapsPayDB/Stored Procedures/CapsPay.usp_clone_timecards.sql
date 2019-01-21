SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_clone_timecards
    @P_Clone_Timecard_Header_Id BIGINT ,
    @P_Eor_Employee_Id_List VARCHAR(MAX) ,
    @P_User_Id INT ,
    @P_Error_Msg VARCHAR(8000) OUT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @SQL NVARCHAR(MAX);
        DECLARE @V_Eor_Employee_Id_List VARCHAR(MAX);
        DECLARE @V_Client_Id INT;
        DECLARE @V_Project_Id INT;
        BEGIN TRY
            BEGIN TRAN;
            SELECT DISTINCT @V_Client_Id = proj.Client_Id ,
                   @V_Project_Id = proj.Project_Id
            FROM   CapsPay.Tc_Timecard_Header tch
                   JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                               AND pb.Is_Deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
            WHERE  tch.Is_Deleted = 0
                   AND tch.Timecard_Header_Id = @P_Clone_Timecard_Header_Id;

            SET @V_Eor_Employee_Id_List = 'Select '
                                          + REPLACE(
                                                       @P_Eor_Employee_Id_List ,
                                                       ',' ,
                                                       ' UNION ALL SELECT '
                                                   );

            IF OBJECT_ID('tempdb..#tmp_emp_List') IS NOT NULL
                DROP TABLE #tmp_emp_List;

            CREATE TABLE #tmp_emp_List
                (
                    Eor_Employee_Id BIGINT
                );

            SET @SQL = N'INSERT INTO #tmp_emp_List '
                       + @V_Eor_Employee_Id_List;
            --PRINT @SQL;

            EXEC sp_executesql @SQL;

            IF OBJECT_ID('tempdb..#tmp_employee_details') IS NOT NULL
                DROP TABLE #tmp_employee_details;

            CREATE TABLE #tmp_employee_details
                (
                    Clone_Timecard_Header_Id BIGINT ,
                    Clone_Eor_Employee_Id BIGINT ,
                    Clone_Employee_Id BIGINT NULL ,
                    Clone_Project_Employee_Id BIGINT NULL ,
                    Clone_Contract_Id INT NULL ,
                    Clone_Union_Contract_Id INT NULL ,
                    Clone_Schedule_Id INT NULL ,
                    Clone_Schedule_Occupation_Id INT NULL ,
                    Clone_Occupation_Id INT NULL ,
                    Eor_Employee_Id BIGINT ,
                    Employee_Id BIGINT NULL ,
                    Project_Employee_Id BIGINT NULL ,
                    Contract_Id INT NULL ,
                    Union_Contract_Id INT NULL ,
                    Schedule_Id INT NULL ,
                    Schedule_Occupation_Id INT NULL ,
                    Occupation_Id INT NULL
                );

            INSERT INTO #tmp_employee_details (   Clone_Timecard_Header_Id ,
                                                  Clone_Eor_Employee_Id ,
                                                  Clone_Employee_Id ,
                                                  Clone_Project_Employee_Id ,
                                                  Clone_Contract_Id ,
                                                  Clone_Union_Contract_Id ,
                                                  Clone_Schedule_Id ,
                                                  Clone_Schedule_Occupation_Id ,
                                                  Clone_Occupation_Id ,
                                                  Eor_Employee_Id
                                              )
                        SELECT @P_Clone_Timecard_Header_Id ,
                               NULL ,
                               NULL ,
                               tcg.Project_Employee_Id ,
                               tcg.Contract_Id ,
                               uncont.Union_Contract_Id ,
                               schedocc.Schedule_Id ,
                               schedocc.Schedule_Occupation_Id ,
                               tcg.Occupation_Id ,
                               emp.Eor_Employee_Id
                        FROM   #tmp_emp_List emp
                               JOIN CapsPay.Tc_Timecard_Gross tcg ON 1 = 1
                                                                     AND tcg.Is_Deleted = 0
                               JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Contract_Id = tcg.Contract_Id
                                                                        AND uncont.Union_Local_Id = tcg.Union_Local_Id
                                                                        AND uncont.Is_Deleted = 0
                               JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                                                                               AND schedocc.Is_Deleted = 0
                        WHERE  tcg.Timecard_Header_Id = @P_Clone_Timecard_Header_Id;

            UPDATE emp
            SET    emp.Clone_Eor_Employee_Id = cl_emp.Eor_Employee_Id ,
                   emp.Clone_Employee_Id = cl_emp.Employee_Id
            FROM   #tmp_employee_details emp
                   JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = emp.Clone_Project_Employee_Id
                                                                AND proj_emp.Is_Deleted = 0
                   JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Employee_Id = proj_emp.Employee_Id
                                                      AND cl_emp.Is_Deleted = 0;

            UPDATE empd
            SET    empd.Employee_Id = cl_emp.Employee_Id
            FROM   #tmp_emp_List emp
                   JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                      AND cl_emp.Is_Deleted = 0
                   JOIN #tmp_employee_details empd ON empd.Eor_Employee_Id = emp.Eor_Employee_Id
            WHERE  cl_emp.Client_Id = @V_Client_Id;

            UPDATE empd
            SET    empd.Project_Employee_Id = proj_emp.Project_Employee_Id ,
                   empd.Contract_Id = proj_emp.Contract_Id ,
                   empd.Union_Contract_Id = proj_emp.Union_Contract_Id ,
                   empd.Schedule_Id = proj_emp.Schedule_Id
            FROM   #tmp_emp_List emp
                   JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                      AND cl_emp.Is_Deleted = 0
                   JOIN #tmp_employee_details empd ON empd.Eor_Employee_Id = emp.Eor_Employee_Id
                   JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Employee_Id = cl_emp.Employee_Id
                                                                AND proj_emp.Is_Deleted = 0
                                                                AND proj_emp.Contract_Id = empd.Clone_Contract_Id
                                                                AND proj_emp.Union_Contract_Id = empd.Clone_Union_Contract_Id
                                                                AND proj_emp.Schedule_Id = empd.Clone_Schedule_Id
            WHERE  cl_emp.Client_Id = @V_Client_Id
                   AND proj_emp.Project_Id = @V_Project_Id;

            IF OBJECT_ID('tempdb..#tmp_clone_tc_proj_emp') IS NOT NULL
                DROP TABLE #tmp_clone_tc_proj_emp;

            SELECT DISTINCT proj_emp.Contract_Id ,
                   proj_emp.Union_Contract_Id ,
                   proj_emp.Schedule_Id ,
                   proj_emp.Hire_Location_Id ,
                   proj_emp.Wcomp_Type_Code ,
                   proj_emp.Is_On_Producer_Week ,
                   proj_emp.Is_Overtime_Exempt ,
                   proj_emp.Is_Restrict_To_8_Per_Day ,
                   proj_emp.Is_Allow_Pay_Below_Scale ,
                   proj_emp.Accrual_Paid_Unworked_Hol ,
                   proj_emp.Card_Number ,
                   proj_emp.Is_Active ,
                   proj_emp.Is_Pay_Expense_Sep_Check ,
                   proj_emp.Department_Id ,
                   tcg.Schedule_Occupation_Id ,
                   @P_Clone_Timecard_Header_Id AS Clone_Timecard_Header_Id
            INTO   #tmp_clone_tc_proj_emp
            FROM   CapsPay.Tc_Timecard_Header tch
                   INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                               AND tcg.Is_Deleted = 0
                   INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tcg.Project_Employee_Id
                                                                      AND proj_emp.Is_Deleted = 0
            WHERE  tch.Timecard_Header_Id = @P_Clone_Timecard_Header_Id;

            IF OBJECT_ID('tempdb..#tmp_clone_tc_occ') IS NOT NULL
                DROP TABLE #tmp_clone_tc_occ;

            SELECT DISTINCT occ.Schedule_Occupation_Id ,
                   occ.Pay_Rate ,
                   occ.Distant_Pay_Rate ,
                   occ.Rate_Units ,
                   occ.Hourly_Pay_Rate ,
                   occ.Distant_Hourly_Pay_Rate ,
                   occ.Is_Pay_Premium_Ot ,
                   occ.Ot_Premium_Based_On ,
                   occ.Distant_Ot_Premium_Based_On ,
                   occ.Hourly_Ot_Rate ,
                   occ.Distant_Hourly_Ot_Rate ,
                   occ.Min_Call_Hrs ,
                   occ.Guarantee_Hours ,
                   occ.Distant_Guarantee_Hours ,
                   occ.Guarantee_Days ,
                   occ.Distant_Guarantee_Days ,
                   occ.Prod_Fee ,
                   occ.Distant_Prod_Fee ,
                   occ.Prod_Fee_Cap ,
                   occ.Distant_Prod_Fee_Cap ,
                   occ.Prod_Fee_Units ,
                   occ.Tk1_Default ,
                   occ.Tk2_Default ,
                   occ.Tk3_Default ,
                   occ.Tk4_Default ,
                   occ.Tk5_Default ,
                   occ.Tk6_Default ,
                   occ.Tk7_Default ,
                   occ.Tk8_Default ,
                   occ.Tk9_Default ,
                   occ.Tk10_Default ,
                   occ.Distant_Tk1_Default ,
                   occ.Distant_Tk2_Default ,
                   occ.Distant_Tk3_Default ,
                   occ.Distant_Tk4_Default ,
                   occ.Distant_Tk5_Default ,
                   occ.Distant_Tk6_Default ,
                   occ.Distant_Tk7_Default ,
                   occ.Distant_Tk8_Default ,
                   occ.Distant_Tk9_Default ,
                   occ.Distant_Tk10_Default ,
                   @P_Clone_Timecard_Header_Id AS Clone_Timecard_Header_Id
            INTO   #tmp_clone_tc_occ
            FROM   CapsPay.Tc_Timecard_Header tch
                   INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                               AND tcg.Is_Deleted = 0
                   INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tcg.Project_Employee_Id
                                                                      AND proj_emp.Is_Deleted = 0
                   INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tcg.Occupation_Id
                                                           AND occ.Is_Deleted = 0
            WHERE  tch.Timecard_Header_Id = @P_Clone_Timecard_Header_Id;

            UPDATE empd
            SET    empd.Schedule_Occupation_Id = clone_proj_emp.Schedule_Occupation_Id
            FROM   #tmp_employee_details empd
                   JOIN #tmp_clone_tc_proj_emp clone_proj_emp ON empd.Clone_Timecard_Header_Id = clone_proj_emp.Clone_Timecard_Header_Id;

            UPDATE empd
            SET    empd.Occupation_Id = occ.Occupation_Id
            FROM   #tmp_employee_details empd
                   INNER JOIN CapsPay.Em_Occupation occ ON occ.Project_Employee_Id = empd.Project_Employee_Id
                                                           AND occ.Schedule_Occupation_Id = empd.Schedule_Occupation_Id
            WHERE  occ.Is_Deleted = 0;


            -- Client Employee creation
            IF EXISTS (   SELECT 1
                          FROM   #tmp_employee_details
                          WHERE  Employee_Id IS NULL
                      )
                BEGIN
                    INSERT INTO CapsPay.Em_Employee (   Client_Id ,
                                                        Last_Name ,
                                                        First_Name ,
                                                        Ssn ,
                                                        Wcomp_Type_Code ,
                                                        Am_Employee_Num ,
                                                        Email ,
                                                        Suta_State ,
                                                        Is_Corp_Ind ,
                                                        Is_Deleted ,
                                                        Update_Count ,
                                                        Updated_On ,
                                                        Updated_By ,
                                                        Eor_Employee_Id ,
                                                        Source
                                                    )
                                SELECT DISTINCT @V_Client_Id ,
                                       emp_m.Last_Name AS Last_name ,
                                       emp_m.First_Name AS First_name ,
                                       emp_m.SSN AS Ssn ,
                                       'CREW' AS Wcomp_type_code ,
                                       emp_m.SSN AS Am_employee_num ,
                                       emp_m.Email AS Email ,
                                       NULL AS Suta_state ,
                                       IIF(emp.Employee_Type_Id = 2, 1, 0) AS Is_corp_ind ,
                                       0 AS Is_deleted ,
                                       0 AS Update_count ,
                                       GETDATE() AS Updated_on ,
                                       @P_User_Id AS Updated_by ,
                                       empd.Eor_Employee_Id AS Eor_employee_id ,
                                       'Clone'
                                FROM   #tmp_employee_details empd
                                       INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = empd.Eor_Employee_Id
                                                                                 AND emp.Is_Deleted = 0
                                       INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                                                          AND emp_m.Is_Deleted = 0
                                WHERE  emp.Is_Deleted = 0
                                       AND empd.Employee_Id IS NULL;

                    UPDATE empd
                    SET    empd.Employee_Id = emp.Employee_Id
                    FROM   #tmp_employee_details empd
                           JOIN CapsPay.Em_Employee emp ON emp.Eor_Employee_Id = empd.Eor_Employee_Id
                                                           AND emp.Is_Deleted = 0
                    WHERE  empd.Employee_Id IS NULL
                           AND emp.Client_Id = @V_Client_Id;
                END;

            -- Project Employee creation
            IF EXISTS (   SELECT 1
                          FROM   #tmp_employee_details
                          WHERE  Project_Employee_Id IS NULL
                      )
                BEGIN
                    INSERT INTO CapsPay.Em_Project_Employee (   Project_Id ,
                                                                Employee_Id ,
                                                                Contract_Id ,
                                                                Union_Contract_Id ,
                                                                Schedule_Id ,
                                                                Hire_Location_Id ,
                                                                Wcomp_Type_Code ,
                                                                Is_On_Producer_Week ,
                                                                Is_Overtime_Exempt ,
                                                                Is_Restrict_To_8_Per_Day ,
                                                                Is_Allow_Pay_Below_Scale ,
                                                                Accrual_Paid_Unworked_Hol ,
                                                                Card_Number ,
                                                                Is_Active ,
                                                                Is_Pay_Expense_Sep_Check ,
                                                                Is_Deleted ,
                                                                Update_Count ,
                                                                Updated_On ,
                                                                Updated_By ,
                                                                Department_Id ,
                                                                Source
                                                            )
                                SELECT DISTINCT @V_Project_Id AS project_id ,
                                       empd.Employee_Id AS Employee_id ,
                                       clone_proj_emp.Contract_Id ,
                                       clone_proj_emp.Union_Contract_Id ,
                                       clone_proj_emp.Schedule_Id ,
                                       clone_proj_emp.Hire_Location_Id ,
                                       clone_proj_emp.Wcomp_Type_Code ,
                                       clone_proj_emp.Is_On_Producer_Week ,
                                       clone_proj_emp.Is_Overtime_Exempt ,
                                       clone_proj_emp.Is_Restrict_To_8_Per_Day ,
                                       clone_proj_emp.Is_Allow_Pay_Below_Scale ,
                                       clone_proj_emp.Accrual_Paid_Unworked_Hol ,
                                       clone_proj_emp.Card_Number ,
                                       clone_proj_emp.Is_Active ,
                                       clone_proj_emp.Is_Pay_Expense_Sep_Check ,
                                       0 AS Is_deleted ,
                                       0 AS Update_count ,
                                       GETDATE() AS Updated_on ,
                                       @P_User_Id AS Updated_by ,
                                       clone_proj_emp.Department_Id ,
                                       'Clone'
                                FROM   #tmp_employee_details empd
                                       INNER JOIN #tmp_clone_tc_proj_emp clone_proj_emp ON 1 = 1
                                WHERE  empd.Project_Employee_Id IS NULL;

                    UPDATE empd
                    SET    empd.Contract_Id = projemp.Contract_Id ,
                           empd.Union_Contract_Id = projemp.Union_Contract_Id ,
                           empd.Schedule_Id = projemp.Schedule_Id ,
                           empd.Project_Employee_Id = projemp.Project_Employee_Id
                    FROM   #tmp_employee_details empd
                           JOIN CapsPay.Em_Employee emp ON emp.Eor_Employee_Id = empd.Eor_Employee_Id
						   AND emp.Employee_Id = empd.Employee_Id
                                                           AND emp.Is_Deleted = 0
                           JOIN CapsPay.Em_Project_Employee projemp ON projemp.Employee_Id = emp.Employee_Id
						   AND ISNULL(projemp.Contract_Id,0) = ISNULL(empd.Clone_Contract_Id,0) AND ISNULL(projemp.Union_Contract_Id,0) = ISNULL(empd.Clone_Union_Contract_Id,0)
						   AND ISNULL(projemp.Schedule_Id,0) = ISNULL(empd.Clone_Schedule_Id,0)
                                                                       AND projemp.Is_Deleted = 0
                    WHERE  empd.Project_Employee_Id IS NULL
                           AND emp.Client_Id = @V_Client_Id
                           AND projemp.Project_Id = @V_Project_Id;
                END;

            -- Occupation creation
            IF EXISTS (   SELECT 1
                          FROM   #tmp_employee_details
                          WHERE  Occupation_Id IS NULL
                      )
                BEGIN

                    INSERT INTO CapsPay.Em_Occupation (   Project_Employee_Id ,
                                                          Schedule_Occupation_Id ,
                                                          Effective_Date ,
                                                          Pay_Rate ,
                                                          Distant_Pay_Rate ,
                                                          Rate_Units ,
                                                          Hourly_Pay_Rate ,
                                                          Distant_Hourly_Pay_Rate ,
                                                          Is_Pay_Premium_Ot ,
                                                          Ot_Premium_Based_On ,
                                                          Distant_Ot_Premium_Based_On ,
                                                          Hourly_Ot_Rate ,
                                                          Distant_Hourly_Ot_Rate ,
                                                          Min_Call_Hrs ,
                                                          Guarantee_Hours ,
                                                          Distant_Guarantee_Hours ,
                                                          Guarantee_Days ,
                                                          Distant_Guarantee_Days ,
                                                          Prod_Fee ,
                                                          Distant_Prod_Fee ,
                                                          Prod_Fee_Cap ,
                                                          Distant_Prod_Fee_Cap ,
                                                          Prod_Fee_Units ,
                                                          Tk1_Default ,
                                                          Tk2_Default ,
                                                          Tk3_Default ,
                                                          Tk4_Default ,
                                                          Tk5_Default ,
                                                          Tk6_Default ,
                                                          Tk7_Default ,
                                                          Tk8_Default ,
                                                          Tk9_Default ,
                                                          Tk10_Default ,
                                                          Distant_Tk1_Default ,
                                                          Distant_Tk2_Default ,
                                                          Distant_Tk3_Default ,
                                                          Distant_Tk4_Default ,
                                                          Distant_Tk5_Default ,
                                                          Distant_Tk6_Default ,
                                                          Distant_Tk7_Default ,
                                                          Distant_Tk8_Default ,
                                                          Distant_Tk9_Default ,
                                                          Distant_Tk10_Default ,
                                                          Is_Deleted ,
                                                          Update_Count ,
                                                          Updated_On ,
                                                          Updated_By
                                                      )
                                SELECT DISTINCT empd.Project_Employee_Id ,
                                       empd.Schedule_Occupation_Id ,
                                       GETDATE() AS Effective_Date ,
                                       clone_occ.Pay_Rate ,
                                       clone_occ.Distant_Pay_Rate ,
                                       clone_occ.Rate_Units ,
                                       clone_occ.Hourly_Pay_Rate ,
                                       clone_occ.Distant_Hourly_Pay_Rate ,
                                       clone_occ.Is_Pay_Premium_Ot ,
                                       clone_occ.Ot_Premium_Based_On ,
                                       clone_occ.Distant_Ot_Premium_Based_On ,
                                       clone_occ.Hourly_Ot_Rate ,
                                       clone_occ.Distant_Hourly_Ot_Rate ,
                                       clone_occ.Min_Call_Hrs ,
                                       clone_occ.Guarantee_Hours ,
                                       clone_occ.Distant_Guarantee_Hours ,
                                       clone_occ.Guarantee_Days ,
                                       clone_occ.Distant_Guarantee_Days ,
                                       clone_occ.Prod_Fee ,
                                       clone_occ.Distant_Prod_Fee ,
                                       clone_occ.Prod_Fee_Cap ,
                                       clone_occ.Distant_Prod_Fee_Cap ,
                                       clone_occ.Prod_Fee_Units ,
                                       clone_occ.Tk1_Default ,
                                       clone_occ.Tk2_Default ,
                                       clone_occ.Tk3_Default ,
                                       clone_occ.Tk4_Default ,
                                       clone_occ.Tk5_Default ,
                                       clone_occ.Tk6_Default ,
                                       clone_occ.Tk7_Default ,
                                       clone_occ.Tk8_Default ,
                                       clone_occ.Tk9_Default ,
                                       clone_occ.Tk10_Default ,
                                       clone_occ.Distant_Tk1_Default ,
                                       clone_occ.Distant_Tk2_Default ,
                                       clone_occ.Distant_Tk3_Default ,
                                       clone_occ.Distant_Tk4_Default ,
                                       clone_occ.Distant_Tk5_Default ,
                                       clone_occ.Distant_Tk6_Default ,
                                       clone_occ.Distant_Tk7_Default ,
                                       clone_occ.Distant_Tk8_Default ,
                                       clone_occ.Distant_Tk9_Default ,
                                       clone_occ.Distant_Tk10_Default ,
                                       0 AS Is_Deleted ,
                                       0 AS Update_Count ,
                                       GETDATE() AS Updated_On ,
                                       @P_User_Id Updated_By
                                FROM   #tmp_employee_details empd
                                       INNER JOIN #tmp_clone_tc_occ clone_occ ON clone_occ.Clone_Timecard_Header_Id = empd.Clone_Timecard_Header_Id
                                WHERE  empd.Occupation_Id IS NULL;

                    UPDATE empd
                    SET    empd.Occupation_Id = occ.Occupation_Id
                    FROM   #tmp_employee_details empd
                           JOIN CapsPay.Em_Occupation occ ON occ.Project_Employee_Id = empd.Project_Employee_Id
                                                             AND occ.Schedule_Occupation_Id = empd.Schedule_Occupation_Id
                                                             AND occ.Is_Deleted = 0
                    WHERE  empd.Occupation_Id IS NULL;

                END;

            -- TC Header creation
            INSERT INTO CapsPay.Tc_Timecard_Header (   Location_Id ,
                                                       Project_Location_Id ,
                                                       Client_Prod_Job_Num_Id ,
                                                       Created_By ,
                                                       Start_Of_Week ,
                                                       Contract_Id ,
                                                       Is_No_Pension ,
                                                       Occupation_Id ,
                                                       Pay_Rate ,
                                                       Rate_Units ,
                                                       Hourly_Pay_Rate ,
                                                       Is_Pay_Premium_Ot ,
                                                       Ot_Premium_Based_On ,
                                                       Hourly_Ot_Rate ,
                                                       Prior_Period_Work_Days ,
                                                       Is_Override_Consec_Days ,
                                                       Guarantee_Hours ,
                                                       Guarantee_Days ,
                                                       Min_Call_Hrs ,
                                                       Is_Payout_Holiday ,
                                                       Is_Payout_Vacation ,
                                                       Is_Payout_Ot_Only ,
                                                       Is_Payout_St_Only ,
                                                       Total_Gross ,
                                                       Total_Expenses ,
                                                       Total_Otherpay ,
                                                       Estimated_Gross ,
                                                       Pay_Freq ,
                                                       Voucher_Number ,
                                                       Is_New_Commercial ,
                                                       Hire_Location_Id ,
                                                       Is_Allow_Partial_Work_Week ,
                                                       Pay_Sheet_Id ,
                                                       Is_Deductions_Calced ,
                                                       Is_Fringes_Calced ,
                                                       Temp_Id ,
                                                       Is_Deleted ,
                                                       Update_Count ,
                                                       Created_On ,
                                                       Updated_On ,
                                                       Updated_By ,
                                                       Batch_Id ,
                                                       Project_Employee_Id ,
                                                       Eor_Employee_Id ,
                                                       Timecard_Header_Adjusted_From_Id ,
                                                       Is_Reduce_Fwt_To_Avoid_Recoup ,
                                                       Is_Reduce_Swt_To_Avoid_Recoup ,
                                                       Resident_Geocode ,
                                                       Work_Period_D ,
                                                       Work_Period_W ,
                                                       Work_Period_Bw ,
                                                       Work_Period_Sm ,
                                                       Work_Period_M ,
                                                       Work_Period_Q ,
                                                       Work_Period_Sa ,
                                                       Work_Period_A ,
                                                       Check_Memo ,
                                                       Is_Flagged ,
                                                       Is_Cfwt_Exempt ,
                                                       Is_Sick_Time_Accrual ,
                                                       Union_Local_Id ,
                                                       Timecard_Type_Id ,
                                                       Prev_Timecard_Type_Id ,
                                                       Is_Calc_Error ,
                                                       Timecard_Header_Overriden_From_Id ,
                                                       Is_Sick_Time_Processed
                                                   )
                        SELECT DISTINCT Tch.Location_Id ,
                               Tch.Project_Location_Id ,
                               Tch.Client_Prod_Job_Num_Id ,
                               @P_User_Id AS created_by ,
                               Tch.Start_Of_Week ,
                               Tch.Contract_Id ,
                               Tch.Is_No_Pension ,
                               a.Occupation_Id ,
                               Tch.Pay_Rate ,
                               Tch.Rate_Units ,
                               Tch.Hourly_Pay_Rate ,
                               Tch.Is_Pay_Premium_Ot ,
                               Tch.Ot_Premium_Based_On ,
                               Tch.Hourly_Ot_Rate ,
                               Tch.Prior_Period_Work_Days ,
                               Tch.Is_Override_Consec_Days ,
                               Tch.Guarantee_Hours ,
                               Tch.Guarantee_Days ,
                               Tch.Min_Call_Hrs ,
                               Tch.Is_Payout_Holiday ,
                               Tch.Is_Payout_Vacation ,
                               Tch.Is_Payout_Ot_Only ,
                               Tch.Is_Payout_St_Only ,
                               Tch.Total_Gross ,
                               Tch.Total_Expenses ,
                               Tch.Total_Otherpay ,
                               Tch.Estimated_Gross ,
                               Tch.Pay_Freq ,
                               Tch.Voucher_Number ,
                               Tch.Is_New_Commercial ,
                               Tch.Hire_Location_Id ,
                               Tch.Is_Allow_Partial_Work_Week ,
                               NULL AS Pay_sheet_id ,
                               Tch.Is_Deductions_Calced ,
                               Tch.Is_Fringes_Calced ,
                               @P_Clone_Timecard_Header_Id AS Temp_id ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               GETDATE() AS Created_on ,
                               GETDATE() AS Updated_on ,
                               @P_User_Id AS Updated_by ,
                               Tch.Batch_Id ,
                               a.Project_Employee_Id AS Project_employee_id ,
                               empd.Eor_Employee_Id AS Eor_employee_id ,
                               NULL AS Timecard_header_adjusted_from_id ,
                               Tch.Is_Reduce_Fwt_To_Avoid_Recoup AS Is_reduce_fwt_to_avoid_recoup ,
                               Tch.Is_Reduce_Swt_To_Avoid_Recoup AS Is_reduce_swt_to_avoid_recoup ,
                               Tch.Resident_Geocode ,
                               Tch.Work_Period_D ,
                               Tch.Work_Period_W ,
                               Tch.Work_Period_Bw ,
                               Tch.Work_Period_Sm ,
                               Tch.Work_Period_M ,
                               Tch.Work_Period_Q ,
                               Tch.Work_Period_Sa ,
                               Tch.Work_Period_A ,
                               Tch.Check_Memo ,
                               Tch.Is_Flagged ,
                               Tch.Is_Cfwt_Exempt ,
                               Tch.Is_Sick_Time_Accrual ,
                               Tch.Union_Local_Id ,
                               Tch.Timecard_Type_Id ,
                               Tch.Prev_Timecard_Type_Id ,
                               Tch.Is_Calc_Error ,
                               NULL AS Timecard_Header_Overriden_From_Id ,
                               0 AS Is_Sick_Time_Processed
                        FROM   CapsPay.Tc_Timecard_Header Tch
                               INNER JOIN #tmp_employee_details empd ON empd.Clone_Timecard_Header_Id = Tch.Timecard_Header_Id
                               INNER JOIN (   SELECT   Clone_Timecard_Header_Id ,
                                                       Eor_Employee_Id ,
                                                       MAX(Project_Employee_Id) AS Project_Employee_Id ,
                                                       MAX(Occupation_Id) AS Occupation_Id
                                              FROM     #tmp_employee_details
                                              GROUP BY Clone_Timecard_Header_Id ,
                                                       Eor_Employee_Id
                                          ) AS a ON a.Clone_Timecard_Header_Id = empd.Clone_Timecard_Header_Id
                                                    AND a.Eor_Employee_Id = empd.Eor_Employee_Id
                        WHERE  Tch.Is_Deleted = 0
                               AND Tch.Timecard_Header_Id = @P_Clone_Timecard_Header_Id;

            -- TC Header TK creation
            INSERT INTO CapsPay.Tc_Timecard_Header_Tk (   Timecard_Header_Id ,
                                                          Tk1_Val ,
                                                          Tk2_Val ,
                                                          Tk3_Val ,
                                                          Tk4_Val ,
                                                          Tk5_Val ,
                                                          Tk6_Val ,
                                                          Tk7_Val ,
                                                          Tk8_Val ,
                                                          Tk9_Val ,
                                                          Tk10_Val ,
                                                          Is_Deleted ,
                                                          Update_Count ,
                                                          Updated_On ,
                                                          Updated_By
                                                      )
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               tch_tk.Tk1_Val ,
                               tch_tk.Tk2_Val ,
                               tch_tk.Tk3_Val ,
                               tch_tk.Tk4_Val ,
                               tch_tk.Tk5_Val ,
                               tch_tk.Tk6_Val ,
                               tch_tk.Tk7_Val ,
                               tch_tk.Tk8_Val ,
                               tch_tk.Tk9_Val ,
                               tch_tk.Tk10_Val ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               GETDATE() AS Updated_on ,
                               @P_User_Id AS Updated_by
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header clone_tch ON tch.Temp_Id = clone_tch.Timecard_Header_Id
                               INNER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            -- TC Header Adjustment creation
            INSERT INTO CapsPay.Tc_Timecard_Header_Adjustment (   Timecard_Header_Id ,
                                                                  Is_Negative_Adjustment ,
                                                                  Is_Adjust_Billing ,
                                                                  Is_Adjust_EOR ,
                                                                  Is_Void_Check ,
                                                                  Is_Net_Returned ,
                                                                  Is_Adjust_Orig_Geocode ,
                                                                  Is_Adjust_Orig_Fed_State_W4 ,
                                                                  Is_Adjust_Pending_EOR_Tax ,
                                                                  Is_Check_Reissue ,
                                                                  Is_Force_Mtf_Refund ,
                                                                  Is_Force_Garnishments_Refund ,
                                                                  Adjustment_Type ,
                                                                  Void_Type ,
                                                                  Is_Deleted ,
                                                                  Update_Count ,
                                                                  Created_By ,
                                                                  Created_On ,
                                                                  Updated_By ,
                                                                  Updated_On ,
                                                                  Is_Pension_Adjustment
                                                              )
                        SELECT DISTINCT tch.Timecard_Header_Id AS Timecard_header_id ,
                               tcha.Is_Negative_Adjustment AS Is_negative_adjustment ,
                               tcha.Is_Adjust_Billing AS Is_adjust_billing ,
                               tcha.Is_Adjust_EOR AS Is_adjust_eor ,
                               tcha.Is_Void_Check AS Is_void_check ,
                               tcha.Is_Net_Returned AS Is_net_returned ,
                               tcha.Is_Adjust_Orig_Geocode AS Is_adjust_orig_geocode ,
                               tcha.Is_Adjust_Orig_Fed_State_W4 AS Is_adjust_orig_fed_state_w4 ,
                               tcha.Is_Adjust_Pending_EOR_Tax AS Is_adjust_pending_eor_tax ,
                               tcha.Is_Check_Reissue AS Is_check_reissue ,
                               tcha.Is_Force_Mtf_Refund AS Is_force_mtf_refund ,
                               tcha.Is_Force_Garnishments_Refund AS Is_force_garnishments_refund ,
                               tcha.Adjustment_Type AS Adjustment_type ,
                               tcha.Void_Type AS Void_type ,
                               tcha.Is_Deleted AS Is_deleted ,
                               0 AS Update_count ,
                               @P_User_Id AS Created_by ,
                               GETDATE() AS Created_on ,
                               @P_User_Id AS Updated_by ,
                               GETDATE() AS Updated_on ,
                               tcha.Is_Pension_Adjustment
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tch.Temp_Id = tcha.Timecard_Header_Id
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            -- TC Day creation
            INSERT INTO CapsPay.Tc_Timecard_Day (   Timecard_Header_Id ,
                                                    G_Grid_Index ,
                                                    Tk1_Val ,
                                                    Tk2_Val ,
                                                    Tk3_Val ,
                                                    Tk4_Val ,
                                                    Tk5_Val ,
                                                    Tk6_Val ,
                                                    Tk7_Val ,
                                                    Tk8_Val ,
                                                    Tk9_Val ,
                                                    Tk10_Val ,
                                                    Location_Id ,
                                                    Project_Location_Id ,
                                                    Client_Prod_Job_Num_Id ,
                                                    Occupation_Id ,
                                                    Schedule_Occupation_Id ,
                                                    G_Date ,
                                                    G_Day_Of_Week ,
                                                    G_Work_Day_Num ,
                                                    Work_Status ,
                                                    Pay_Rate ,
                                                    Hourly_Pay_Rate ,
                                                    Ot_Premium_Based_On ,
                                                    Hourly_Ot_Rate ,
                                                    G_Guarantee_Hours ,
                                                    G_Is_Waive_Mp1 ,
                                                    G_Is_Waive_Mp2 ,
                                                    G_Is_Apply_Grace_Period_1 ,
                                                    G_Is_Apply_Grace_Period_2 ,
                                                    G_Is_Apply_Wrap_Period ,
                                                    G_Is_Work ,
                                                    G_Is_On_Prod ,
                                                    G_Is_Idle ,
                                                    G_Is_Holiday ,
                                                    G_Is_Travel ,
                                                    G_Work_Zone ,
                                                    Travel_To_Leave ,
                                                    Travel_To_Arrive ,
                                                    G_Unpaid_Travel_Hours_To ,
                                                    Sag_Makeup_Ward_To_In ,
                                                    Sag_Makeup_Ward_To_Out ,
                                                    G_Time_In ,
                                                    G_Is_Ndb ,
                                                    G_Is_Half_Day ,
                                                    G_Time_Ndb_In ,
                                                    G_Time_Ndb_Out ,
                                                    G_Time_M1_Out ,
                                                    G_Time_M1_In ,
                                                    G_Is_Walking_M1 ,
                                                    G_Time_M2_Out ,
                                                    G_Time_M2_In ,
                                                    G_Is_Walking_M2 ,
                                                    G_Time_Set_Dismissal ,
                                                    G_Time_Out ,
                                                    G_Travel_Hours ,
                                                    G_Unpaid_Travel_Hours_From ,
                                                    Sag_Makeup_Ward_From_In ,
                                                    Sag_Makeup_Ward_From_Out ,
                                                    Travel_From_Leave ,
                                                    Travel_From_Arrive ,
                                                    Sag_Wardrobe ,
                                                    Sag_Stunt_Adj ,
                                                    Sag_Smoke_Pay ,
                                                    Sag_Wet_Pay ,
                                                    Sag_Nude_Pay ,
                                                    OT_rule_name ,
                                                    MP_rule_name ,
                                                    CD_rule_name ,
                                                    RV_rule_name ,
                                                    COD_rule_name ,
                                                    Rv_Hours ,
                                                    Rv_Hours_Override ,
                                                    NP_rule_name ,
                                                    G_Is_Wet ,
                                                    G_Is_Smoke ,
                                                    G_Is_Dust ,
                                                    G_Is_Snow ,
                                                    G_Is_Wig ,
                                                    G_Is_Makeup ,
                                                    G_Is_Additional_Spot ,
                                                    G_Is_Photodouble ,
                                                    G_Is_Integration ,
                                                    G_Is_Foreign_Use ,
                                                    G_Bump ,
                                                    G_Allowance ,
                                                    G_Other_Adjustment ,
                                                    G_Stunt_Adjustment ,
                                                    Is_Day_Ended_In_Gold ,
                                                    G_Pension_Hours ,
                                                    Actual_Unpaid_Travel_Hours ,
                                                    G_Is_Calc_Prod_Fee ,
                                                    Unworked_Paid_Hrs ,
                                                    Is_Wk_Tot_Include_Travel ,
                                                    Venue_High_Hours ,
                                                    Venue_High_Maint ,
                                                    Venue_Construct_Hours ,
                                                    Venue_Construct_Maint ,
                                                    Venue_Rigging_Hours ,
                                                    Venue_Rigging_Maint ,
                                                    Venue_Loading_100 ,
                                                    Venue_Loading_150 ,
                                                    Venue_Loading_200 ,
                                                    Is_Truck_Loading_Bump ,
                                                    Job_100 ,
                                                    Job_150 ,
                                                    Job_200 ,
                                                    G_Punch_Time_In ,
                                                    G_Punch_Time_M1_Out ,
                                                    G_Punch_Time_M1_In ,
                                                    G_Punch_Time_Out ,
                                                    Is_Venue_Meal_Paid ,
                                                    Venue_Base_Maint_100 ,
                                                    Venue_Base_Maint_150 ,
                                                    Venue_Base_Maint_200 ,
                                                    Worked_1X_Hours ,
                                                    Worked_All_Hours ,
                                                    Paid_1X_Hours ,
                                                    Paid_All_Hours ,
                                                    Is_Hourcard_Day ,
                                                    Is_Deleted ,
                                                    Update_Count ,
                                                    Updated_On ,
                                                    Updated_By ,
                                                    Temp_Id ,
                                                    Sick_Or_Vacation ,
                                                    Sick_Or_Vacation_Hrs ,
                                                    Ot_Rule_Id ,
                                                    Meal_Penalty_Id ,
                                                    Hg_Consec_Day_Rule_Id ,
                                                    Hg_Change_Of_Day_Rule_Id ,
                                                    Hg_Rest_Violation_Rule_Id ,
                                                    Night_Premium_Id
                                                )
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               tcd.G_Grid_Index ,
                               tcd.Tk1_Val ,
                               tcd.Tk2_Val ,
                               tcd.Tk3_Val ,
                               tcd.Tk4_Val ,
                               tcd.Tk5_Val ,
                               tcd.Tk6_Val ,
                               tcd.Tk7_Val ,
                               tcd.Tk8_Val ,
                               tcd.Tk9_Val ,
                               tcd.Tk10_Val ,
                               tcd.Location_Id ,
                               tcd.Project_Location_Id ,
                               tcd.Client_Prod_Job_Num_Id ,
                               empd.Occupation_Id ,
                               tcd.Schedule_Occupation_Id ,
                               tcd.G_Date ,
                               tcd.G_Day_Of_Week ,
                               tcd.G_Work_Day_Num ,
                               tcd.Work_Status ,
                               tcd.Pay_Rate ,
                               tcd.Hourly_Pay_Rate ,
                               tcd.Ot_Premium_Based_On ,
                               tcd.Hourly_Ot_Rate ,
                               tcd.G_Guarantee_Hours ,
                               tcd.G_Is_Waive_Mp1 ,
                               tcd.G_Is_Waive_Mp2 ,
                               tcd.G_Is_Apply_Grace_Period_1 ,
                               tcd.G_Is_Apply_Grace_Period_2 ,
                               tcd.G_Is_Apply_Wrap_Period ,
                               tcd.G_Is_Work ,
                               tcd.G_Is_On_Prod ,
                               tcd.G_Is_Idle ,
                               tcd.G_Is_Holiday ,
                               tcd.G_Is_Travel ,
                               tcd.G_Work_Zone ,
                               tcd.Travel_To_Leave ,
                               tcd.Travel_To_Arrive ,
                               tcd.G_Unpaid_Travel_Hours_To ,
                               tcd.Sag_Makeup_Ward_To_In ,
                               tcd.Sag_Makeup_Ward_To_Out ,
                               tcd.G_Time_In ,
                               tcd.G_Is_Ndb ,
                               tcd.G_Is_Half_Day ,
                               tcd.G_Time_Ndb_In ,
                               tcd.G_Time_Ndb_Out ,
                               tcd.G_Time_M1_Out ,
                               tcd.G_Time_M1_In ,
                               tcd.G_Is_Walking_M1 ,
                               tcd.G_Time_M2_Out ,
                               tcd.G_Time_M2_In ,
                               tcd.G_Is_Walking_M2 ,
                               tcd.G_Time_Set_Dismissal ,
                               tcd.G_Time_Out ,
                               tcd.G_Travel_Hours ,
                               tcd.G_Unpaid_Travel_Hours_From ,
                               tcd.Sag_Makeup_Ward_From_In ,
                               tcd.Sag_Makeup_Ward_From_Out ,
                               tcd.Travel_From_Leave ,
                               tcd.Travel_From_Arrive ,
                               tcd.Sag_Wardrobe ,
                               tcd.Sag_Stunt_Adj ,
                               tcd.Sag_Smoke_Pay ,
                               tcd.Sag_Wet_Pay ,
                               tcd.Sag_Nude_Pay ,
                               tcd.OT_rule_name ,
                               tcd.MP_rule_name ,
                               tcd.CD_rule_name ,
                               tcd.RV_rule_name ,
                               tcd.COD_rule_name ,
                               tcd.Rv_Hours ,
                               tcd.Rv_Hours_Override ,
                               tcd.NP_rule_name ,
                               tcd.G_Is_Wet ,
                               tcd.G_Is_Smoke ,
                               tcd.G_Is_Dust ,
                               tcd.G_Is_Snow ,
                               tcd.G_Is_Wig ,
                               tcd.G_Is_Makeup ,
                               tcd.G_Is_Additional_Spot ,
                               tcd.G_Is_Photodouble ,
                               tcd.G_Is_Integration ,
                               tcd.G_Is_Foreign_Use ,
                               tcd.G_Bump ,
                               tcd.G_Allowance ,
                               tcd.G_Other_Adjustment ,
                               tcd.G_Stunt_Adjustment ,
                               tcd.Is_Day_Ended_In_Gold ,
                               tcd.G_Pension_Hours ,
                               tcd.Actual_Unpaid_Travel_Hours ,
                               tcd.G_Is_Calc_Prod_Fee ,
                               tcd.Unworked_Paid_Hrs ,
                               tcd.Is_Wk_Tot_Include_Travel ,
                               tcd.Venue_High_Hours ,
                               tcd.Venue_High_Maint ,
                               tcd.Venue_Construct_Hours ,
                               tcd.Venue_Construct_Maint ,
                               tcd.Venue_Rigging_Hours ,
                               tcd.Venue_Rigging_Maint ,
                               tcd.Venue_Loading_100 ,
                               tcd.Venue_Loading_150 ,
                               tcd.Venue_Loading_200 ,
                               tcd.Is_Truck_Loading_Bump ,
                               tcd.Job_100 ,
                               tcd.Job_150 ,
                               tcd.Job_200 ,
                               tcd.G_Punch_Time_In ,
                               tcd.G_Punch_Time_M1_Out ,
                               tcd.G_Punch_Time_M1_In ,
                               tcd.G_Punch_Time_Out ,
                               tcd.Is_Venue_Meal_Paid ,
                               tcd.Venue_Base_Maint_100 ,
                               tcd.Venue_Base_Maint_150 ,
                               tcd.Venue_Base_Maint_200 ,
                               tcd.Worked_1X_Hours ,
                               tcd.Worked_All_Hours ,
                               tcd.Paid_1X_Hours ,
                               tcd.Paid_All_Hours ,
                               tcd.Is_Hourcard_Day ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               GETDATE() AS Updated_on ,
                               @P_User_Id AS Updated_by ,
                               tcd.Timecard_Day_Id AS Temp_id ,
                               tcd.Sick_Or_Vacation ,
                               tcd.Sick_Or_Vacation_Hrs ,
                               tcd.Ot_Rule_Id ,
                               tcd.Meal_Penalty_Id ,
                               tcd.Hg_Consec_Day_Rule_Id ,
                               tcd.Hg_Change_Of_Day_Rule_Id ,
                               tcd.Hg_Rest_Violation_Rule_Id ,
                               tcd.Night_Premium_Id
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header clone_tch ON tch.Temp_Id = clone_tch.Timecard_Header_Id
                                                                                  AND clone_tch.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                         AND tcd.Is_Deleted = 0
                               INNER JOIN #tmp_employee_details empd ON empd.Clone_Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                        AND empd.Eor_Employee_Id = tch.Eor_Employee_Id
                                                                        --AND empd.Clone_Occupation_Id=tcd.Occupation_Id
                                                                        AND empd.Clone_Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            -- TC Gross creation
            INSERT INTO CapsPay.Tc_Timecard_Gross (   Timecard_Header_Id ,
                                                      Timecard_Day_Id ,
                                                      Tk1_Val ,
                                                      Tk2_Val ,
                                                      Tk3_Val ,
                                                      Tk4_Val ,
                                                      Tk5_Val ,
                                                      Tk6_Val ,
                                                      Tk7_Val ,
                                                      Tk8_Val ,
                                                      Tk9_Val ,
                                                      Tk10_Val ,
                                                      Pay_Type_Code ,
                                                      Pay_Type ,
                                                      G_Mp1units ,
                                                      G_Mp2units ,
                                                      G_Is_Force ,
                                                      G_Calc_Pay_Rate ,
                                                      G_Mult ,
                                                      G_Hours ,
                                                      G_Gross ,
                                                      Is_Actual_Work ,
                                                      Is_Pensionable ,
                                                      Is_Compable ,
                                                      Is_Billable ,
                                                      Is_Holidayable ,
                                                      Is_Vacationable ,
                                                      Is_Taxable ,
                                                      G_Pension_Hours ,
                                                      Is_From_Calc ,
                                                      Schedule_Occupation_Id ,
                                                      Tc_Fringe_Payout_Id ,
                                                      Tc_Timecard_Day_Hnw_Payout_Id ,
                                                      Is_Deleted ,
                                                      Update_Count ,
                                                      Updated_On ,
                                                      Updated_By ,
                                                      Temp_Id ,
                                                      Hourly_Scale_Rate ,
                                                      Benefit_Hourly_Scale_Rate ,
                                                      Pay_Type_Id ,
                                                      Scale ,
                                                      Job_Gl ,
                                                      Proj_Gl ,
                                                      Work_Div ,
                                                      Work_Dept ,
                                                      Is_Hide_Rate ,
                                                      Is_Override_Sick_Time_Hours ,
                                                      Sick_Time_Hours ,
                                                      Is_Override_Pay_Amount ,
                                                      Work_State ,
                                                      Actual_Work_Hours ,
                                                      Sort_Order ,
                                                      Is_Multiple ,
                                                      Is_Usage ,
                                                      Exp_Mask ,
                                                      Exp_Mask_Corp ,
                                                      Is_Commissionable ,
                                                      Is_Expense ,
                                                      Is_Feesable ,
                                                      Is_Misc ,
                                                      Is_Other_Pay ,
                                                      Is_Supplemental_Pay ,
                                                      Rev_Mask ,
                                                      Rev_Mask_Corp ,
                                                      Client_Prod_Job_Num_Id ,
                                                      Voucher_Number ,
                                                      Work_Zone ,
                                                      Work_Status ,
                                                      Work_Day_Num ,
                                                      Is_On_Prod ,
                                                      Work_Start_Date ,
                                                      Work_End_Date ,
                                                      Pay_Rate ,
                                                      Hourly_Pay_Rate ,
                                                      Hourly_Ot_Rate ,
                                                      Geocode ,
                                                      Project_Employee_Id ,
                                                      Contract_Id ,
                                                      Union_Local_Id ,
                                                      Union_Id ,
                                                      Project_Location_Id ,
                                                      Expense_Location ,
                                                      Occupation_Id ,
                                                      Location_Id ,
                                                      Is_Split ,
                                                      Is_Pay_Type_Sick_Time_Accrual ,
                                                      is_worked_hours
                                                  )
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               tcd.Timecard_Day_Id ,
                               tcg.Tk1_Val ,
                               tcg.Tk2_Val ,
                               tcg.Tk3_Val ,
                               tcg.Tk4_Val ,
                               tcg.Tk5_Val ,
                               tcg.Tk6_Val ,
                               tcg.Tk7_Val ,
                               tcg.Tk8_Val ,
                               tcg.Tk9_Val ,
                               tcg.Tk10_Val ,
                               tcg.Pay_Type_Code ,
                               tcg.Pay_Type ,
                               tcg.G_Mp1units ,
                               tcg.G_Mp2units ,
                               tcg.G_Is_Force ,
                               tcg.G_Calc_Pay_Rate ,
                               tcg.G_Mult ,
                               tcg.G_Hours ,
                               tcg.G_Gross ,
                               tcg.Is_Actual_Work ,
                               tcg.Is_Pensionable ,
                               tcg.Is_Compable ,
                               tcg.Is_Billable ,
                               tcg.Is_Holidayable ,
                               tcg.Is_Vacationable ,
                               tcg.Is_Taxable ,
                               tcg.G_Pension_Hours ,
                               tcg.Is_From_Calc ,
                               tcg.Schedule_Occupation_Id ,
                               NULL AS Tc_fringe_payout_id ,
                               NULL AS Tc_timecard_day_hnw_payout_id ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               GETDATE() AS Updated_on ,
                               @P_User_Id AS Updated_by ,
                               tcg.Timecard_Gross_Id AS Temp_id ,
                               tcg.Hourly_Scale_Rate ,
                               tcg.Benefit_Hourly_Scale_Rate ,
                               tcg.Pay_Type_Id ,
                               tcg.Scale ,
                               tcg.Job_Gl ,
                               tcg.Proj_Gl ,
                               tcg.Work_Div ,
                               tcg.Work_Dept ,
                               tcg.Is_Hide_Rate ,
                               tcg.Is_Override_Sick_Time_Hours ,
                               tcg.Sick_Time_Hours ,
                               tcg.Is_Override_Pay_Amount ,
                               tcg.Work_State ,
                               tcg.Actual_Work_Hours ,
                               tcg.Sort_Order ,
                               tcg.Is_Multiple ,
                               tcg.Is_Usage ,
                               tcg.Exp_Mask ,
                               tcg.Exp_Mask_Corp ,
                               tcg.Is_Commissionable ,
                               tcg.Is_Expense ,
                               tcg.Is_Feesable ,
                               tcg.Is_Misc ,
                               tcg.Is_Other_Pay ,
                               tcg.Is_Supplemental_Pay ,
                               tcg.Rev_Mask ,
                               tcg.Rev_Mask_Corp ,
                               tcg.Client_Prod_Job_Num_Id ,
                               tcg.Voucher_Number ,
                               tcg.Work_Zone ,
                               tcg.Work_Status ,
                               tcg.Work_Day_Num ,
                               tcg.Is_On_Prod ,
                               tcg.Work_Start_Date ,
                               tcg.Work_End_Date ,
                               tcg.Pay_Rate ,
                               tcg.Hourly_Pay_Rate ,
                               tcg.Hourly_Ot_Rate ,
                               tcg.Geocode ,
                               empd.Project_Employee_Id ,
                               tcg.Contract_Id ,
                               tcg.Union_Local_Id ,
                               tcg.Union_Id ,
                               tcg.Project_Location_Id ,
                               tcg.Expense_Location ,
                               empd.Occupation_Id ,
                               tcg.Location_Id ,
                               tcg.Is_Split AS is_split ,
                               tcg.Is_Pay_Type_Sick_Time_Accrual ,
                               tcg.is_worked_hours
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header clone_tch ON tch.Temp_Id = clone_tch.Timecard_Header_Id
                                                                                  AND clone_tch.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Timecard_Day clone_tcd ON clone_tcd.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                               AND clone_tcd.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                           AND tcg.Timecard_Day_Id = clone_tcd.Timecard_Day_Id
                                                                           AND tcg.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Temp_Id = clone_tcd.Timecard_Day_Id
                                                                         AND tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                         AND tcd.Schedule_Occupation_Id = clone_tcd.Schedule_Occupation_Id
                                                                         AND tcd.Location_Id = clone_tcd.Location_Id
                                                                         AND tcd.Project_Location_Id = clone_tcd.Project_Location_Id
                                                                         AND tcd.Is_Deleted = 0
                               INNER JOIN #tmp_employee_details empd ON empd.Clone_Timecard_Header_Id = clone_tch.Timecard_Header_Id
                               JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Union_Contract_Id = empd.Union_Contract_Id
                                                                        AND uncont.Is_Deleted = 0
                                                                        AND empd.Eor_Employee_Id = tch.Eor_Employee_Id
                                                                        AND tcg.Project_Employee_Id = empd.Clone_Project_Employee_Id
                                                                        AND tcg.Schedule_Occupation_Id = empd.Clone_Schedule_Occupation_Id
                                                                        AND tcg.Occupation_Id = empd.Clone_Occupation_Id
                                                                        AND tcg.Contract_Id = empd.Clone_Contract_Id
                                                                        AND uncont.Union_Local_Id = tcg.Union_Local_Id
                                                                        --AND tcg.Location_Id = tcd.Location_Id
                                                                        AND tcg.Project_Location_Id = tcd.Project_Location_Id
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            -- TC Fringe creation
            INSERT INTO CapsPay.Tc_Fringe (   Fr_Fringe_Line_Id ,
                                              Timecard_Header_Id ,
                                              Timecard_Day_Id ,
                                              Schedule_Occupation_Id ,
                                              Multiplier_Code ,
                                              Fringe_Rate ,
                                              Calc_By ,
                                              Fringe_Quantity ,
                                              Fringe_Amount ,
                                              Client_Prod_Job_Num_Id ,
                                              Tk1_Val_Fringe ,
                                              Tk1_Val ,
                                              Tk2_Val ,
                                              Tk3_Val ,
                                              Tk4_Val ,
                                              Tk5_Val ,
                                              Tk6_Val ,
                                              Tk7_Val ,
                                              Tk8_Val ,
                                              Tk9_Val ,
                                              Tk10_Val ,
                                              Is_Payout_Pending ,
                                              Fringe_Effective_Date ,
                                              Is_Deleted ,
                                              Update_Count ,
                                              Updated_On ,
                                              Updated_By ,
                                              Temp_Id
                                          )
                        SELECT DISTINCT clone_tcf.Fr_Fringe_Line_Id ,
                               tch.Timecard_Header_Id ,
                               tcd.Timecard_Day_Id ,
                               clone_tcf.Schedule_Occupation_Id ,
                               clone_tcf.Multiplier_Code ,
                               clone_tcf.Fringe_Rate ,
                               clone_tcf.Calc_By ,
                               clone_tcf.Fringe_Quantity ,
                               clone_tcf.Fringe_Amount ,
                               clone_tcf.Client_Prod_Job_Num_Id ,
                               clone_tcf.Tk1_Val_Fringe ,
                               clone_tcf.Tk1_Val ,
                               clone_tcf.Tk2_Val ,
                               clone_tcf.Tk3_Val ,
                               clone_tcf.Tk4_Val ,
                               clone_tcf.Tk5_Val ,
                               clone_tcf.Tk6_Val ,
                               clone_tcf.Tk7_Val ,
                               clone_tcf.Tk8_Val ,
                               clone_tcf.Tk9_Val ,
                               clone_tcf.Tk10_Val ,
                               clone_tcf.Is_Payout_Pending ,
                               clone_tcf.Fringe_Effective_Date ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               0 AS Updated_on ,
                               @P_User_Id AS Updated_by ,
                               clone_tcf.Tc_Fringe_Id AS Temp_id
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header clone_tch ON tch.Temp_Id = clone_tch.Timecard_Header_Id
                                                                                  AND clone_tch.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Timecard_Day clone_tcd ON clone_tcd.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                               AND clone_tcd.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Temp_Id = clone_tcd.Timecard_Day_Id
                                                                         AND tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                         AND tcd.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Fringe clone_tcf ON clone_tcf.Timecard_Day_Id = clone_tcd.Timecard_Day_Id
                                                                         AND clone_tcf.Is_Deleted = 0
                                                                         AND clone_tcf.Schedule_Occupation_Id = clone_tcd.Schedule_Occupation_Id
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            -- TC Expense creation
            INSERT INTO CapsPay.Tc_Expense (   Expense_Definition_Id ,
                                               Timecard_Header_Id ,
                                               Client_Prod_Job_Num_Id ,
                                               Tk1_Val ,
                                               Tk2_Val ,
                                               Tk3_Val ,
                                               Tk4_Val ,
                                               Tk5_Val ,
                                               Tk6_Val ,
                                               Tk7_Val ,
                                               Tk8_Val ,
                                               Tk9_Val ,
                                               Tk10_Val ,
                                               Expense_Date ,
                                               Expense_Rate ,
                                               Location_Id ,
                                               Expense_Quantity ,
                                               Expense_Amount ,
                                               Is_Deleted ,
                                               Update_Count ,
                                               Updated_On ,
                                               Updated_By ,
                                               Temp_Id ,
                                               Expense_Location ,
                                               Project_Location_Id ,
                                               Is_Split ,
                                               Sort_Order ,
                                               Is_Multiple ,
                                               Is_Usage ,
                                               Is_Session ,
                                               Scale ,
                                               Is_Vacation ,
                                               Is_Holiday ,
                                               Is_Misc ,
                                               Is_Expense ,
                                               Is_Taxable ,
                                               Is_Compable ,
                                               Is_Fringeable ,
                                               Is_Commissionable ,
                                               Is_Feesable ,
                                               Rev_Mask ,
                                               Exp_Mask ,
                                               Rev_Mask_Corp ,
                                               Exp_Mask_Corp ,
                                               Is_Supplemental_Pay ,
                                               Pay_Type_Id ,
                                               is_worked_hours
                                           )
                        SELECT DISTINCT clone_tce.Expense_Definition_Id ,
                               tch.Timecard_Header_Id ,
                               clone_tce.Client_Prod_Job_Num_Id ,
                               clone_tce.Tk1_Val ,
                               clone_tce.Tk2_Val ,
                               clone_tce.Tk3_Val ,
                               clone_tce.Tk4_Val ,
                               clone_tce.Tk5_Val ,
                               clone_tce.Tk6_Val ,
                               clone_tce.Tk7_Val ,
                               clone_tce.Tk8_Val ,
                               clone_tce.Tk9_Val ,
                               clone_tce.Tk10_Val ,
                               clone_tce.Expense_Date ,
                               clone_tce.Expense_Rate ,
                               clone_tce.Location_Id ,
                               clone_tce.Expense_Quantity ,
                               clone_tce.Expense_Amount ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               GETDATE() AS Updated_on ,
                               @P_User_Id AS Updated_by ,
                               clone_tce.Timecard_Expense_Id AS Temp_id ,
                               clone_tce.Expense_Location ,
                               clone_tce.Project_Location_Id ,
                               clone_tce.Is_Split ,
                               clone_tce.Sort_Order ,
                               clone_tce.Is_Multiple ,
                               clone_tce.Is_Usage ,
                               clone_tce.Is_Session ,
                               clone_tce.Scale ,
                               clone_tce.Is_Vacation ,
                               clone_tce.Is_Holiday ,
                               clone_tce.Is_Misc ,
                               clone_tce.Is_Expense ,
                               clone_tce.Is_Taxable ,
                               clone_tce.Is_Compable ,
                               clone_tce.Is_Fringeable ,
                               clone_tce.Is_Commissionable ,
                               clone_tce.Is_Feesable ,
                               clone_tce.Rev_Mask ,
                               clone_tce.Exp_Mask ,
                               clone_tce.Rev_Mask_Corp ,
                               clone_tce.Exp_Mask_Corp ,
                               clone_tce.Is_Supplemental_Pay ,
                               clone_tce.Pay_Type_Id ,
                               clone_tce.is_worked_hours
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header clone_tch ON tch.Temp_Id = clone_tch.Timecard_Header_Id
                                                                                  AND clone_tch.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Expense clone_tce ON clone_tce.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                          AND clone_tce.Is_Deleted = 0
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            -- TC Other Pay creation
            INSERT INTO CapsPay.Tc_Other_Pay (   Other_Pay_Definition_Id ,
                                                 Timecard_Header_Id ,
                                                 Timecard_Day_Id ,
                                                 Other_Pay_Date ,
                                                 Other_Pay_Rate ,
                                                 Other_Pay_Quantity ,
                                                 Other_Pay_Total_Gross ,
                                                 Tk1_Val ,
                                                 Tk2_Val ,
                                                 Tk3_Val ,
                                                 Tk4_Val ,
                                                 Tk5_Val ,
                                                 Tk6_Val ,
                                                 Tk7_Val ,
                                                 Tk8_Val ,
                                                 Tk9_Val ,
                                                 Tk10_Val ,
                                                 Is_Deleted ,
                                                 Update_Count ,
                                                 Updated_On ,
                                                 Updated_By ,
                                                 Temp_Id ,
                                                 Sort_Order ,
                                                 Is_Multiple ,
                                                 Is_Usage ,
                                                 Is_Session ,
                                                 Scale ,
                                                 Is_Vacation ,
                                                 Is_Holiday ,
                                                 Is_Misc ,
                                                 Is_Expense ,
                                                 Is_Taxable ,
                                                 Is_Compable ,
                                                 Is_Fringeable ,
                                                 Is_Commissionable ,
                                                 Is_Feesable ,
                                                 Rev_Mask ,
                                                 Exp_Mask ,
                                                 Rev_Mask_Corp ,
                                                 Exp_Mask_Corp ,
                                                 Is_Supplemental_Pay ,
                                                 Pay_Type_Id
                                             )
                        SELECT DISTINCT clone_tco.Other_Pay_Definition_Id ,
                               tch.Timecard_Header_Id ,
                               clone_tco.Timecard_Day_Id ,
                               clone_tco.Other_Pay_Date ,
                               clone_tco.Other_Pay_Rate ,
                               clone_tco.Other_Pay_Quantity ,
                               clone_tco.Other_Pay_Total_Gross ,
                               clone_tco.Tk1_Val ,
                               clone_tco.Tk2_Val ,
                               clone_tco.Tk3_Val ,
                               clone_tco.Tk4_Val ,
                               clone_tco.Tk5_Val ,
                               clone_tco.Tk6_Val ,
                               clone_tco.Tk7_Val ,
                               clone_tco.Tk8_Val ,
                               clone_tco.Tk9_Val ,
                               clone_tco.Tk10_Val ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               GETDATE() AS Updated_on ,
                               @P_User_Id AS Updated_by ,
                               clone_tco.Timecard_Other_Pay_Id AS Temp_id ,
                               clone_tco.Sort_Order ,
                               clone_tco.Is_Multiple ,
                               clone_tco.Is_Usage ,
                               clone_tco.Is_Session ,
                               clone_tco.Scale ,
                               clone_tco.Is_Vacation ,
                               clone_tco.Is_Holiday ,
                               clone_tco.Is_Misc ,
                               clone_tco.Is_Expense ,
                               clone_tco.Is_Taxable ,
                               clone_tco.Is_Compable ,
                               clone_tco.Is_Fringeable ,
                               clone_tco.Is_Commissionable ,
                               clone_tco.Is_Feesable ,
                               clone_tco.Rev_Mask ,
                               clone_tco.Exp_Mask ,
                               clone_tco.Rev_Mask_Corp ,
                               clone_tco.Exp_Mask_Corp ,
                               clone_tco.Is_Supplemental_Pay ,
                               clone_tco.Pay_Type_Id
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header clone_tch ON tch.Temp_Id = clone_tch.Timecard_Header_Id
                                                                                  AND clone_tch.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Other_Pay clone_tco ON clone_tco.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                            AND clone_tco.Is_Deleted = 0
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            -- TC Deduction creation
            INSERT INTO CapsPay.Tc_Timecard_Deduction (   Timecard_Header_Id ,
                                                          Deduction_Type_Id ,
                                                          Eor_Employee_Deduction_Id ,
                                                          Union_Contract_Deduction_Id ,
                                                          Batch_Deduction_Id ,
                                                          Eor_Employee_Garnishment_Id ,
                                                          Eor_Employee_Minor_Trust_Fund_Id ,
                                                          Client_Prod_Job_Num_Id ,
                                                          Deduction_Date ,
                                                          Amount ,
                                                          Amount_Calculated_On ,
                                                          Is_Not_Taken ,
                                                          Is_One_Time_Deduction ,
                                                          Is_Zero_Net ,
                                                          Calc_By ,
                                                          Calc_Rate ,
                                                          Pr_Vendor_Id ,
                                                          Tk1_Val ,
                                                          Tk2_Val ,
                                                          Tk3_Val ,
                                                          Tk4_Val ,
                                                          Tk5_Val ,
                                                          Tk6_Val ,
                                                          Tk7_Val ,
                                                          Tk8_Val ,
                                                          Tk9_Val ,
                                                          Tk10_Val ,
                                                          Note ,
                                                          Is_Deleted ,
                                                          Update_Count ,
                                                          Created_On ,
                                                          Updated_On ,
                                                          Updated_By ,
                                                          Is_Split
                                                      )
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               clone_tco.Deduction_Type_Id ,
                               NULL AS eor_employee_deduction_id ,
                               clone_tco.Union_Contract_Deduction_Id ,
                               clone_tco.Batch_Deduction_Id ,
                               NULL AS eor_employee_garnishment_id ,
                               NULL AS eor_employee_minor_trust_fund_id ,
                               clone_tco.Client_Prod_Job_Num_Id ,
                               clone_tco.Deduction_Date ,
                               clone_tco.Amount ,
                               clone_tco.Amount_Calculated_On ,
                               clone_tco.Is_Not_Taken ,
                               clone_tco.Is_One_Time_Deduction ,
                               clone_tco.Is_Zero_Net ,
                               clone_tco.Calc_By ,
                               clone_tco.Calc_Rate ,
                               clone_tco.Pr_Vendor_Id ,
                               clone_tco.Tk1_Val ,
                               clone_tco.Tk2_Val ,
                               clone_tco.Tk3_Val ,
                               clone_tco.Tk4_Val ,
                               clone_tco.Tk5_Val ,
                               clone_tco.Tk6_Val ,
                               clone_tco.Tk7_Val ,
                               clone_tco.Tk8_Val ,
                               clone_tco.Tk9_Val ,
                               clone_tco.Tk10_Val ,
                               clone_tco.Note ,
                               0 AS Is_deleted ,
                               0 AS Update_count ,
                               GETDATE() AS Created_on ,
                               GETDATE() AS Updated_on ,
                               @P_User_Id AS Updated_by ,
                               clone_tco.Is_Split AS Is_split
                        FROM   CapsPay.Tc_Timecard_Header tch
                               INNER JOIN CapsPay.Tc_Timecard_Header clone_tch ON tch.Temp_Id = clone_tch.Timecard_Header_Id
                                                                                  AND clone_tch.Is_Deleted = 0
                               INNER JOIN CapsPay.Tc_Timecard_Deduction clone_tco ON clone_tco.Timecard_Header_Id = clone_tch.Timecard_Header_Id
                                                                                     AND clone_tco.Is_Deleted = 0
                        WHERE  tch.Is_Deleted = 0
                               AND tch.Temp_Id = @P_Clone_Timecard_Header_Id;


            --Updating temp id null for reuse
            UPDATE CapsPay.Tc_Timecard_Day
            SET    Temp_Id = NULL
            FROM   CapsPay.Tc_Timecard_Day Tcd
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = Tcd.Timecard_Header_Id
                                                                AND tch.Is_Deleted = 0
            WHERE  tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            UPDATE CapsPay.Tc_Timecard_Gross
            SET    Temp_Id = NULL
            FROM   CapsPay.Tc_Timecard_Gross tcg
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                AND tch.Is_Deleted = 0
            WHERE  tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            UPDATE CapsPay.Tc_Fringe
            SET    Temp_Id = NULL
            FROM   CapsPay.Tc_Fringe tcf
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                AND tch.Is_Deleted = 0
            WHERE  tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            UPDATE CapsPay.Tc_Expense
            SET    Temp_Id = NULL
            FROM   CapsPay.Tc_Expense tce
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                                                                AND tch.Is_Deleted = 0
            WHERE  tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            UPDATE CapsPay.Tc_Other_Pay
            SET    Temp_Id = NULL
            FROM   CapsPay.Tc_Other_Pay tco
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
                                                                AND tch.Is_Deleted = 0
            WHERE  tch.Temp_Id = @P_Clone_Timecard_Header_Id;

            UPDATE CapsPay.Tc_Timecard_Header
            SET    Tc_Timecard_Header.Temp_Id = NULL
            WHERE  Tc_Timecard_Header.Temp_Id = @P_Clone_Timecard_Header_Id;

            COMMIT TRAN;
        END TRY
        BEGIN CATCH
            ROLLBACK TRAN;
            SET @P_Error_Msg = ERROR_MESSAGE();
        END CATCH;
    END;