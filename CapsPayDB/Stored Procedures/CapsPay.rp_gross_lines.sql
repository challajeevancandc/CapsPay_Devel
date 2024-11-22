CREATE PROCEDURE [CapsPay].[rp_gross_lines]
    (@P_Timecard_Header_Id AS CapsPay.[utp_tbl_id] READONLY)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @V_Tbl_Timecard_Header_Id AS CapsPay.utp_tbl_id;

        INSERT INTO @V_Tbl_Timecard_Header_Id
                    SELECT
                        Id
                    FROM
                        @P_Timecard_Header_Id;

        --Gross
        SELECT
                cl.Client_Id,
                cl.Am_Customer_Num,
                proj.Project_Id,
                proj.Proj_Name,
                ig.Invoice_Group_Id,
                ig.Pay_Date                                                                                  Invoiced_Date,
                emp_m.SSN,
                inv.Invoice_Id,
                inv.Invoice_Num,
                pb.Batch_Id,
                tch.Timecard_Header_Id,
                tcd.Timecard_Day_Id,
                tcg.Timecard_Gross_Id,
                NULL                                                                                         AS Timecard_Expense_Id,
                NULL                                                                                         AS Timecard_Other_Pay_Id,
                ISNULL(tcg.Project_Employee_Id, tch.Project_Employee_Id)                                     AS Project_Employee_Id,
                tch.Eor_Employee_Id,
                cont.Contract_Id,
                un.Union_Local_Id,
                un.Union_Id,
                tch.Hire_Location_Id,
                ISNULL(tcg.Voucher_Number, tch.Voucher_Number)                                               AS Voucher_Number,
                loc.Location_Id,
                proj_loc.Project_Location_Id,
                COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
                occ.Occupation_Id,
                sched_occ.Schedule_Occupation_Id,
                --tcg.work_status,
                sched_occ.Occ_Code,
                sched_occ.[Description]                                                                      AS occ_desc,
                COALESCE(tcg.Pay_Rate, tcd.Pay_Rate, tch.Pay_Rate)                                           AS pay_rate,
                COALESCE(tcg.Hourly_Pay_Rate, tcd.Hourly_Pay_Rate, tch.Hourly_Pay_Rate)                      AS Hourly_Pay_Rate,
                COALESCE(tcg.Hourly_Ot_Rate, tcd.Hourly_Ot_Rate, tch.Hourly_Ot_Rate)                         AS Hourly_Ot_Rate,
                --tcd.g_guarantee_hours,
                ISNULL(tcg.Work_Start_Date, tcd.G_Date)                                                      AS Work_Start_Date,
                ISNULL(tcg.Work_End_Date, tcd.G_Date)                                                        AS Work_End_Date,
                --tcd.g_grid_index,
                tch.Rate_Units,
                --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                tcg.Work_State,
                COALESCE(tcg.Tk1_Val, tcd.Tk1_Val, tch_tk.Tk1_Val)                                           AS tk1_val,
                COALESCE(tcg.Tk2_Val, tcd.Tk2_Val, tch_tk.Tk2_Val)                                           AS tk2_val,
                COALESCE(tcg.Tk3_Val, tcd.Tk3_Val, tch_tk.Tk3_Val)                                           AS tk3_val,
                COALESCE(tcg.Tk4_Val, tcd.Tk4_Val, tch_tk.Tk4_Val)                                           AS tk4_val,
                COALESCE(tcg.Tk5_Val, tcd.Tk5_Val, tch_tk.Tk5_Val)                                           AS tk5_val,
                COALESCE(tcg.Tk6_Val, tcd.Tk6_Val, tch_tk.Tk6_Val)                                           AS tk6_val,
                COALESCE(tcg.Tk7_Val, tcd.Tk7_Val, tch_tk.Tk7_Val)                                           AS tk7_val,
                COALESCE(tcg.Tk8_Val, tcd.Tk8_Val, tch_tk.Tk8_Val)                                           AS tk8_val,
                COALESCE(tcg.Tk9_Val, tcd.Tk9_Val, tch_tk.Tk9_Val)                                           AS tk9_val,
                COALESCE(tcg.Tk10_Val, tcd.Tk10_Val, tch_tk.Tk10_Val)                                        AS tk10_val,
                tcg.Pay_Type_Code                                                                            AS Pay_Type_Code,
                tcg.Pay_Type,
                tcg.G_Calc_Pay_Rate                                                                          AS calc_rate,
                tcg.G_Mult                                                                                   AS multiplier,
                tcg.G_Hours                                                                                  AS pay_units,
                tcg.G_Gross                                                                                  AS pay_amount,
                tcg.Actual_Work_Hours,
                tcg.G_Pension_Hours                                                                          AS pension_hours,
                tcg.Hourly_Scale_Rate,
                tcg.Benefit_Hourly_Scale_Rate,
                tcg.Sort_Order,
                tcg.Pay_Type_Id,
                tcg.Is_Multiple,
                tcg.Is_Usage,
                tcg.Is_Other_Pay,
                tcg.Scale,
                tcg.Is_Vacationable                                                                          AS is_vacation,
                tcg.Is_Holidayable                                                                           AS is_holiday,
                tcg.Is_Misc,
                tcg.Is_Expense,
                tcg.Is_Taxable,
                tcg.Is_Compable,
                tcg.Is_Pensionable                                                                           AS is_fringeable,
                tcg.Is_Commissionable,
                tcg.Is_Feesable,
                tcg.Rev_Mask,
                tcg.Exp_Mask,
                --tcg.work_zone,
                --tcg.is_on_prod,
                tcg.Job_Gl,
                tcg.Proj_Gl,
                tcg.Work_Div,
                tcg.Work_Dept,
                tcg.Rev_Mask_Corp,
                tcg.Exp_Mask_Corp,
                tcg.Is_Supplemental_Pay,
                tcg.Geocode,
                ps.Pay_Sheet_Id,
                ps.Pay_Date                                                                                  AS Check_Date,
                tcg.Is_Override_Pay_Amount,
                tcg.Is_Hide_Rate,
                tcg.Is_Override_Sick_Time_Hours,
                tcg.Sick_Time_Hours
        FROM
                CapsPay.Tc_Timecard_Header     tch
            INNER JOIN
                @V_Tbl_Timecard_Header_Id      p
                    ON p.Id = tch.Timecard_Header_Id
            INNER JOIN
                CapsPay.Tc_Timecard_Day        tcd
                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
            INNER JOIN
                CapsPay.vw_Tc_Timecard_Gross   tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                       AND tcg.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pa_Batch               pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project             proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client              cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice             inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice_Group       ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Employee        emp
                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                       AND emp.Eor_Id = cl.Eor_Id
            LEFT OUTER JOIN
                CapsPay.Eo_Eor_Employee_Master emp_m
                    ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                       AND emp_m.Is_Deleted = 0
            INNER JOIN
                CapsPay.Em_Occupation          occ
                    ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                       AND occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation sched_occ
                    ON sched_occ.Schedule_Occupation_Id = COALESCE(
                                                                      tcg.Schedule_Occupation_Id,
                                                                      tcd.Schedule_Occupation_Id,
                                                                      occ.Schedule_Occupation_Id
                                                                  )
                       AND sched_occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule            sched
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Cl_Project_Location    proj_loc
                    ON proj_loc.Project_Location_Id = COALESCE(
                                                                  tcg.Project_Location_Id, tcd.Project_Location_Id,
                                                                  tch.Project_Location_Id
                                                              )
                       AND proj_loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Su_Location            loc
                    ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                       AND loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Contract            cont
                    ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                       AND cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ax_Union_Local         un
                    ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                       AND un.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Tc_Timecard_Header_Tk  tch_tk
                    ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tch_tk.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Ps_Pay_Sheet           ps
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
        WHERE
                tch.Is_Deleted = 0
        UNION ALL
        --Hour card expenses with no timecard day
        SELECT
                cl.Client_Id,
                cl.Am_Customer_Num,
                proj.Project_Id,
                proj.Proj_Name,
                ig.Invoice_Group_Id,
                ig.Pay_Date                                                      Invoiced_Date,
                emp_m.SSN,
                inv.Invoice_Id,
                inv.Invoice_Num,
                pb.Batch_Id,
                tch.Timecard_Header_Id,
                NULL                                                             AS timecard_day_id,
                tcg.Timecard_Gross_Id,
                NULL                                                             AS Timecard_Expense_Id,
                NULL                                                             AS Timecard_Other_Pay_Id,
                ISNULL(tcg.Project_Employee_Id, tch.Project_Employee_Id)         AS Project_Employee_Id,
                tch.Eor_Employee_Id,
                cont.Contract_Id,
                un.Union_Local_Id,
                un.Union_Id,
                tch.Hire_Location_Id,
                ISNULL(tcg.Voucher_Number, tch.Voucher_Number)                   AS Voucher_Number,
                loc.Location_Id,
                proj_loc.Project_Location_Id,
                COALESCE(tcg.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
                occ.Occupation_Id,
                sched_occ.Schedule_Occupation_Id,
                --tcg.work_status,
                sched_occ.Occ_Code,
                sched_occ.[Description]                                          AS occ_desc,
                COALESCE(tcg.Pay_Rate, tch.Pay_Rate)                             AS pay_rate,
                COALESCE(tcg.Hourly_Pay_Rate, tch.Hourly_Pay_Rate)               AS Hourly_Pay_Rate,
                COALESCE(tcg.Hourly_Ot_Rate, tch.Hourly_Ot_Rate)                 AS Hourly_Ot_Rate,
                --tcd.g_guarantee_hours,
                tcg.Work_Start_Date                                              AS Work_Start_Date,
                tcg.Work_End_Date                                                AS Work_End_Date,
                --tcd.g_grid_index,
                tch.Rate_Units,
                --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                tcg.Work_State,
                COALESCE(tcg.Tk1_Val, tch_tk.Tk1_Val)                            AS tk1_val,
                COALESCE(tcg.Tk2_Val, tch_tk.Tk2_Val)                            AS tk2_val,
                COALESCE(tcg.Tk3_Val, tch_tk.Tk3_Val)                            AS tk3_val,
                COALESCE(tcg.Tk4_Val, tch_tk.Tk4_Val)                            AS tk4_val,
                COALESCE(tcg.Tk5_Val, tch_tk.Tk5_Val)                            AS tk5_val,
                COALESCE(tcg.Tk6_Val, tch_tk.Tk6_Val)                            AS tk6_val,
                COALESCE(tcg.Tk7_Val, tch_tk.Tk7_Val)                            AS tk7_val,
                COALESCE(tcg.Tk8_Val, tch_tk.Tk8_Val)                            AS tk8_val,
                COALESCE(tcg.Tk9_Val, tch_tk.Tk9_Val)                            AS tk9_val,
                COALESCE(tcg.Tk10_Val, tch_tk.Tk10_Val)                          AS tk10_val,
                tcg.Pay_Type_Code                                                AS Pay_Type_Code,
                tcg.Pay_Type,
                tcg.G_Calc_Pay_Rate                                              AS calc_rate,
                tcg.G_Mult                                                       AS multiplier,
                tcg.G_Hours                                                      AS pay_units,
                tcg.G_Gross                                                      AS pay_amount,
                tcg.Actual_Work_Hours,
                tcg.G_Pension_Hours                                              AS pension_hours,
                tcg.Hourly_Scale_Rate,
                tcg.Benefit_Hourly_Scale_Rate,
                tcg.Sort_Order,
                tcg.Pay_Type_Id,
                tcg.Is_Multiple,
                tcg.Is_Usage,
                tcg.Is_Other_Pay,
                tcg.Scale,
                tcg.Is_Vacationable                                              AS is_vacation,
                tcg.Is_Holidayable                                               AS is_holiday,
                tcg.Is_Misc,
                tcg.Is_Expense,
                tcg.Is_Taxable,
                tcg.Is_Compable,
                tcg.Is_Pensionable                                               AS is_fringeable,
                tcg.Is_Commissionable,
                tcg.Is_Feesable,
                tcg.Rev_Mask,
                tcg.Exp_Mask,
                --tcg.work_zone,
                --tcg.is_on_prod,
                tcg.Job_Gl,
                tcg.Proj_Gl,
                tcg.Work_Div,
                tcg.Work_Dept,
                tcg.Rev_Mask_Corp,
                tcg.Exp_Mask_Corp,
                tcg.Is_Supplemental_Pay,
                tcg.Geocode,
                ps.Pay_Sheet_Id,
                ps.Pay_Date                                                      AS Check_Date,
                tcg.Is_Override_Pay_Amount,
                tcg.Is_Hide_Rate,
                tcg.Is_Override_Sick_Time_Hours,
                tcg.Sick_Time_Hours
        FROM
                CapsPay.Tc_Timecard_Header     tch
            INNER JOIN
                @V_Tbl_Timecard_Header_Id      p
                    ON p.Id = tch.Timecard_Header_Id
            INNER JOIN
                CapsPay.vw_Tc_Timecard_Gross   tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pa_Batch               pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project             proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client              cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice             inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice_Group       ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Employee        emp
                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                       AND emp.Eor_Id = cl.Eor_Id
            LEFT OUTER JOIN
                CapsPay.Eo_Eor_Employee_Master emp_m
                    ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                       AND emp_m.Is_Deleted = 0
            INNER JOIN
                CapsPay.Em_Occupation          occ
                    ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                       AND occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation sched_occ
                    ON sched_occ.Schedule_Occupation_Id = COALESCE(
                                                                      tcg.Schedule_Occupation_Id,
                                                                      occ.Schedule_Occupation_Id
                                                                  )
                       AND sched_occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule            sched
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Cl_Project_Location    proj_loc
                    ON proj_loc.Project_Location_Id = ISNULL(tcg.Project_Location_Id, tch.Project_Location_Id)
                       AND proj_loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Su_Location            loc
                    ON loc.Location_Id = proj_loc.Location_Id
                       AND loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Contract            cont
                    ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                       AND cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ax_Union_Local         un
                    ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                       AND un.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Tc_Timecard_Header_Tk  tch_tk
                    ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tch_tk.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Ps_Pay_Sheet           ps
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
        WHERE
                tch.Is_Deleted = 0
                AND tcg.Timecard_Day_Id IS NULL
        --Expenses
        UNION ALL
        SELECT
                cl.Client_Id,
                cl.Am_Customer_Num,
                proj.Project_Id,
                proj.Proj_Name,
                ig.Invoice_Group_Id,
                ig.Pay_Date                                                                             Invoiced_Date,
                emp_m.SSN,
                inv.Invoice_Id,
                inv.Invoice_Num,
                pb.Batch_Id,
                tch.Timecard_Header_Id,
                NULL                                                                                    AS timecard_day_id,
                NULL                                                                                    AS timecard_gross_id,
                tce.Timecard_Expense_Id                                                                 AS Timecard_Expense_Id,
                NULL                                                                                    AS Timecard_Other_Pay_Id,
                tch.Project_Employee_Id                                                                 AS Project_Employee_Id,
                tch.Eor_Employee_Id,
                cont.Contract_Id,
                un.Union_Local_Id,
                un.Union_Id,
                tch.Hire_Location_Id,
                tch.Voucher_Number                                                                      AS Voucher_Number,
                loc.Location_Id,
                proj_loc.Project_Location_Id,
                COALESCE(tce.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id)                        AS Client_Prod_Job_Num_Id,
                occ.Occupation_Id,
                sched_occ.Schedule_Occupation_Id,
                --NULL AS work_status,
                sched_occ.Occ_Code,
                sched_occ.[Description]                                                                 AS occ_desc,
                tce.Expense_Rate                                                                        AS pay_rate,
                tch.Hourly_Pay_Rate                                                                     AS Hourly_Pay_Rate,
                tch.Hourly_Ot_Rate                                                                      AS Hourly_Ot_Rate,
                --0 AS g_guarantee_hours,
                tce.Expense_Date                                                                        AS Work_Start_Date,
                tce.Expense_Date                                                                        AS Work_End_Date,
                --99 AS g_grid_index,
                tch.Rate_Units,
                --99 AS Work_Day_Num,
                loc.Loc_State                                                                           AS work_state,
                COALESCE(tce.Tk1_Val, tch_tk.Tk1_Val)                                                   AS tk1_val,
                COALESCE(tce.Tk2_Val, tch_tk.Tk2_Val)                                                   AS tk2_val,
                COALESCE(tce.Tk3_Val, tch_tk.Tk3_Val)                                                   AS tk3_val,
                COALESCE(tce.Tk4_Val, tch_tk.Tk4_Val)                                                   AS tk4_val,
                COALESCE(tce.Tk5_Val, tch_tk.Tk5_Val)                                                   AS tk5_val,
                COALESCE(tce.Tk6_Val, tch_tk.Tk6_Val)                                                   AS tk6_val,
                COALESCE(tce.Tk7_Val, tch_tk.Tk7_Val)                                                   AS tk7_val,
                COALESCE(tce.Tk8_Val, tch_tk.Tk8_Val)                                                   AS tk8_val,
                COALESCE(tce.Tk9_Val, tch_tk.Tk9_Val)                                                   AS tk9_val,
                COALESCE(tce.Tk10_Val, tch_tk.Tk10_Val)                                                 AS tk10_val,
                exp_def.Expense_Code                                                                    AS Pay_Type_Code,
                exp_def.Am_Pay_Code                                                                     AS Pay_type,
                tce.Expense_Rate                                                                        AS calc_rate,
                100                                                                                     AS multiplier,
                tce.Expense_Quantity                                                                    AS pay_units,
                tce.Expense_Amount                                                                      AS pay_amount,
                0                                                                                       AS actual_work_hours,
                IIF(tce.Is_Fringeable = 1, IIF(tce.Expense_Quantity = 0, 1.0, tce.Expense_Quantity), 0) AS pension_hours,
                0                                                                                       AS hourly_scale_rate,
                0                                                                                       AS benefit_hourly_scale_rate,
                tce.Sort_Order                                                                          AS sort_order,
                tce.Pay_Type_Id,
                tce.Is_Multiple                                                                         AS is_multiple,
                tce.Is_Usage                                                                            AS is_usage,
                0                                                                                       AS is_other_pay,
                Scale                                                                                   AS scale,
                tce.Is_Vacation                                                                         AS is_vacation,
                tce.Is_Holiday                                                                          AS is_holiday,
                tce.Is_Misc                                                                             AS is_misc,
                tce.Is_Expense                                                                          AS is_expense,
                tce.Is_Taxable,
                tce.Is_Compable                                                                         AS is_compable,
                tce.Is_Fringeable                                                                       AS is_fringeable,
                tce.Is_Commissionable                                                                   AS is_commissionable,
                tce.Is_Feesable                                                                         AS is_feesable,
                tce.Rev_Mask                                                                            AS rev_mask,
                tce.Exp_Mask                                                                            AS exp_mask,
                --NULL AS work_zone,
                --0 AS is_on_prod,
                NULL                                                                                    AS job_gl,
                NULL                                                                                    AS proj_gl,
                NULL                                                                                    AS work_div,
                NULL                                                                                    AS work_dept,
                Rev_Mask_Corp                                                                           AS rev_mask_corp,
                Exp_Mask_Corp                                                                           AS exp_mask_corp,
                Is_Supplemental_Pay                                                                     AS is_supplemental_pay,
                loc.Geocode,
                ps.Pay_Sheet_Id,
                ps.Pay_Date                                                                             AS Check_Date,
                0                                                                                       AS is_override_pay_amount,
                0                                                                                       AS is_hide_rate,
                0                                                                                       AS is_override_sick_time_hours,
                0                                                                                       AS sick_time_hours
        FROM
                CapsPay.Tc_Timecard_Header     tch
            INNER JOIN
                @V_Tbl_Timecard_Header_Id      p
                    ON p.Id = tch.Timecard_Header_Id
            INNER JOIN
                CapsPay.vw_Tc_Expense          tce
                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tce.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pa_Batch               pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project             proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client              cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice             inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice_Group       ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Employee        emp
                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                       AND emp.Eor_Id = cl.Eor_Id
            LEFT OUTER JOIN
                CapsPay.Eo_Eor_Employee_Master emp_m
                    ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                       AND emp_m.Is_Deleted = 0
            INNER JOIN
                CapsPay.Em_Occupation          occ
                    ON occ.Occupation_Id = tch.Occupation_Id
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation sched_occ
                    ON sched_occ.Schedule_Occupation_Id = COALESCE(
                                                                      tce.Schedule_Occupation_Id,
                                                                      occ.Schedule_Occupation_Id
                                                                  )
                       AND sched_occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule            sched
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Cl_Project_Location    proj_loc
                    ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                       AND proj_loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Su_Location            loc
                    ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                       AND loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Contract            cont
                    ON cont.Contract_Id = tch.Contract_Id
                       AND cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ax_Union_Local         un
                    ON un.Union_Local_Id = tch.Union_Local_Id
                       AND un.Is_Deleted = 0
            INNER JOIN
                CapsPay.As_Expense_Definition  exp_def
                    ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                       AND exp_def.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Tc_Timecard_Header_Tk  tch_tk
                    ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tch_tk.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Ps_Pay_Sheet           ps
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
        WHERE
                tch.Is_Deleted = 0
                AND ISNULL(tch.Timecard_Type_Id, 0) != 5
        --Other Pay
        UNION ALL
        SELECT
                cl.Client_Id,
                cl.Am_Customer_Num,
                proj.Project_Id,
                proj.Proj_Name,
                ig.Invoice_Group_Id,
                ig.Pay_Date                                                                                 Invoiced_Date,
                emp_m.SSN,
                inv.Invoice_Id,
                inv.Invoice_Num,
                pb.Batch_Id,
                tch.Timecard_Header_Id,
                NULL                                                                                        AS timecard_day_id,
                NULL                                                                                        AS timecard_gross_id,
                NULL                                                                                        AS Timecard_Expense_Id,
                tco.Timecard_Other_Pay_Id                                                                   AS Timecard_Other_Pay_Id,
                tch.Project_Employee_Id                                                                     AS Project_Employee_Id,
                tch.Eor_Employee_Id,
                cont.Contract_Id,
                un.Union_Local_Id,
                un.Union_Id,
                tch.Hire_Location_Id,
                tch.Voucher_Number                                                                          AS Voucher_Number,
                loc.Location_Id,
                proj_loc.Project_Location_Id,
                tch.Client_Prod_Job_Num_Id                                                                  AS Client_Prod_Job_Num_Id,
                occ.Occupation_Id,
                sched_occ.Schedule_Occupation_Id,
                --NULL AS work_status,
                sched_occ.Occ_Code,
                sched_occ.[Description]                                                                     AS occ_desc,
                tco.Other_Pay_Rate                                                                          AS pay_rate,
                tch.Hourly_Pay_Rate                                                                         AS Hourly_Pay_Rate,
                tch.Hourly_Ot_Rate                                                                          AS Hourly_Ot_Rate,
                --0 AS g_guarantee_hours,
                tco.Other_Pay_Date                                                                          AS Work_Start_Date,
                tco.Other_Pay_Date                                                                          AS Work_End_Date,
                --NULL AS g_grid_index,
                tch.Rate_Units,
                --NULL AS Work_Day_Num,
                loc.Loc_State                                                                               AS work_state,
                COALESCE(tco.Tk1_Val, tch_tk.Tk1_Val)                                                       AS tk1_val,
                COALESCE(tco.Tk2_Val, tch_tk.Tk2_Val)                                                       AS tk2_val,
                COALESCE(tco.Tk3_Val, tch_tk.Tk3_Val)                                                       AS tk3_val,
                COALESCE(tco.Tk4_Val, tch_tk.Tk4_Val)                                                       AS tk4_val,
                COALESCE(tco.Tk5_Val, tch_tk.Tk5_Val)                                                       AS tk5_val,
                COALESCE(tco.Tk6_Val, tch_tk.Tk6_Val)                                                       AS tk6_val,
                COALESCE(tco.Tk7_Val, tch_tk.Tk7_Val)                                                       AS tk7_val,
                COALESCE(tco.Tk8_Val, tch_tk.Tk8_Val)                                                       AS tk8_val,
                COALESCE(tco.Tk9_Val, tch_tk.Tk9_Val)                                                       AS tk9_val,
                COALESCE(tco.Tk10_Val, tch_tk.Tk10_Val)                                                     AS tk10_val,
                other_pay_def.Other_Pay_Code                                                                AS Pay_Type_Code,
                other_pay_def.Am_Pay_Code                                                                   AS Pay_type,
                tco.Other_Pay_Rate                                                                          AS calc_rate,
                100                                                                                         AS multiplier,
                tco.Other_Pay_Quantity                                                                      AS pay_units,
                tco.Other_Pay_Total_Gross                                                                   AS pay_amount,
                0                                                                                           AS actual_work_hours,
                IIF(tco.Is_Fringeable = 1, IIF(tco.Other_Pay_Quantity = 0, 1.0, tco.Other_Pay_Quantity), 0) AS pension_hours,
                0                                                                                           AS hourly_scale_rate,
                0                                                                                           AS benefit_hourly_scale_rate,
                Sort_Order                                                                                  AS sort_order,
                tco.Pay_Type_Id,
                Is_Multiple                                                                                 AS is_multiple,
                Is_Usage                                                                                    AS is_usage,
                1                                                                                           AS is_other_pay,
                Scale                                                                                       AS scale,
                Is_Vacation                                                                                 is_vacation,
                Is_Holiday                                                                                  is_holiday,
                Is_Misc                                                                                     AS is_misc,
                Is_Expense                                                                                  AS is_expense,
                Is_Taxable                                                                                  AS is_taxable,
                Is_Compable                                                                                 AS is_compable,
                Is_Fringeable                                                                               is_fringeable,
                Is_Commissionable                                                                           AS is_commissionable,
                Is_Feesable                                                                                 AS is_feesable,
                Rev_Mask                                                                                    AS rev_mask,
                Exp_Mask                                                                                    AS exp_mask,
                --NULL AS work_zone,
                --1 AS is_on_prod,
                NULL                                                                                        AS job_gl,
                NULL                                                                                        AS proj_gl,
                NULL                                                                                        AS work_div,
                NULL                                                                                        AS work_dept,
                Rev_Mask_Corp                                                                               AS rev_mask_corp,
                Exp_Mask_Corp                                                                               AS exp_mask_corp,
                tco.Is_Supplemental_Pay                                                                     AS is_supplemental_pay,
                loc.Geocode,
                ps.Pay_Sheet_Id,
                ps.Pay_Date                                                                                 AS Check_Date,
                0                                                                                           AS is_override_pay_amount,
                0                                                                                           AS is_hide_rate,
                0                                                                                           AS is_override_sick_time_hours,
                0                                                                                           AS sick_time_hours
        FROM
                CapsPay.Tc_Timecard_Header      tch
            INNER JOIN
                @V_Tbl_Timecard_Header_Id       p
                    ON p.Id = tch.Timecard_Header_Id
            INNER JOIN
                CapsPay.vw_Tc_Other_Pay         tco
                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tco.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pa_Batch                pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project              proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client               cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice              inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Pr_Invoice_Group        ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Employee         emp
                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                       AND emp.Eor_Id = cl.Eor_Id
            LEFT OUTER JOIN
                CapsPay.Eo_Eor_Employee_Master  emp_m
                    ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                       AND emp_m.Is_Deleted = 0
            INNER JOIN
                CapsPay.Em_Occupation           occ
                    ON occ.Occupation_Id = tch.Occupation_Id
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation  sched_occ
                    ON sched_occ.Schedule_Occupation_Id = COALESCE(
                                                                      tco.Schedule_Occupation_Id,
                                                                      occ.Schedule_Occupation_Id
                                                                  )
                       AND sched_occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule             sched
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Cl_Project_Location     proj_loc
                    ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                       AND proj_loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Su_Location             loc
                    ON loc.Location_Id = proj_loc.Location_Id
                       AND loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Contract             cont
                    ON cont.Contract_Id = tch.Contract_Id
                       AND cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ax_Union_Local          un
                    ON un.Union_Local_Id = tch.Union_Local_Id
                       AND un.Is_Deleted = 0
            INNER JOIN
                CapsPay.As_Other_Pay_Definition other_pay_def
                    ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                       AND other_pay_def.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Tc_Timecard_Header_Tk   tch_tk
                    ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tch_tk.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Ps_Pay_Sheet            ps
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
        WHERE
                tch.Is_Deleted = 0
                AND ISNULL(tch.Timecard_Type_Id, 0) != 5;
    END;


GO