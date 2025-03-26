SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE VIEW CapsPay.vw_Tc_Timecard_Gross
AS
    SELECT
            tcg.Timecard_Gross_Id,
            tcg.Timecard_Header_Id,
            tcg.Timecard_Day_Id,
            tcg.Tk1_Val,
            tcg.Tk2_Val,
            tcg.Tk3_Val,
            tcg.Tk4_Val,
            tcg.Tk5_Val,
            tcg.Tk6_Val,
            tcg.Tk7_Val,
            tcg.Tk8_Val,
            tcg.Tk9_Val,
            tcg.Tk10_Val,
            tcg.Pay_Type_Code,
            tcg.Pay_Type,
            tcg.G_Mp1units,
            tcg.G_Mp2units,
            tcg.G_Is_Force,
            tcg.G_Calc_Pay_Rate,
            tcg.G_Mult,
            CASE
                WHEN pb.Batch_Type = 'Pensiononly'
                    THEN
                    0
                ELSE
                    tcg.G_Hours
            END                            AS G_Hours,
            CASE
                WHEN pb.Batch_Type = 'Pensiononly'
                    THEN
                    0
                ELSE
                    tcg.G_Gross
            END                            AS G_Gross,
            tcg.Is_Actual_Work,
            tcg.Is_Pensionable,
            tcg.Is_Compable,
            tcg.Is_Billable,
            tcg.Is_Holidayable,
            tcg.Is_Vacationable,
            tcg.Is_Taxable,
            CASE
                WHEN pb.Batch_Type = 'Pensiononly'
                    THEN
                    tcg.G_Hours
                ELSE
                    tcg.G_Pension_Hours
            END                            AS G_Pension_Hours,
            CASE
                WHEN pb.Batch_Type = 'Pensiononly'
                    THEN
                    tcg.G_Gross
                ELSE
                    0
            END                            AS Pension_Amount,
            tcg.Is_From_Calc,
            tcg.Schedule_Occupation_Id,
            tcg.Tc_Fringe_Payout_Id,
            tcg.Tc_Timecard_Day_Hnw_Payout_Id,
            tcg.Is_Deleted,
            tcg.Update_Count,
            tcg.Updated_On,
            tcg.Updated_By,
            tcg.Temp_Id,
            tcg.Hourly_Scale_Rate,
            tcg.Benefit_Hourly_Scale_Rate,
            tcg.Pay_Type_Id,
            tcg.Scale,
            tcg.Job_Gl,
            tcg.Proj_Gl,
            tcg.Work_Div,
            tcg.Work_Dept,
            tcg.Is_Hide_Rate,
            tcg.Is_Override_Sick_Time_Hours,
            tcg.Sick_Time_Hours,
            tcg.Is_Override_Pay_Amount,
            tcg.Work_State,
            tcg.Actual_Work_Hours,
            tcg.Sort_Order,
            tcg.Is_Multiple,
            tcg.Is_Usage,
            tcg.Exp_Mask,
            tcg.Exp_Mask_Corp,
            tcg.Is_Commissionable,
            tcg.Is_Expense,
            tcg.Is_Feesable,
            tcg.Is_Misc,
            tcg.Is_Other_Pay,
            tcg.Is_Supplemental_Pay,
            tcg.Rev_Mask,
            tcg.Rev_Mask_Corp,
            tcg.Client_Prod_Job_Num_Id,
            tcg.Voucher_Number,
            tcg.Work_Zone,
            tcg.Work_Status,
            tcg.Work_Day_Num,
            tcg.Is_On_Prod,
            tcg.Work_Start_Date,
            tcg.Work_End_Date,
            tcg.Pay_Rate,
            tcg.Hourly_Pay_Rate,
            tcg.Hourly_Ot_Rate,
            tcg.Geocode,
            tcg.Project_Employee_Id,
            tcg.Contract_Id,
            tcg.Union_Local_Id,
            tcg.Union_Id,
            tcg.Project_Location_Id,
            tcg.Expense_Location,
            tcg.Occupation_Id,
            tcg.Location_Id,
            tcg.Is_Split,
            tcg.Is_Pay_Type_Sick_Time_Accrual,
            ISNULL(tcg.is_worked_hours, 0) AS is_worked_hours,
            tcg.G_Pension_Gross,
            tcg.G_Pension_Units,
            tcg.Is_Cfwt_Exempt,
            tcg.Created_On,
            tcg.Is_Sick_Pay,
            tcg.Is_Meal_Penalty,
            tcg.Is_Nondiscretionary,
            tcg.Exempt_Hours
    FROM
            CapsPay.Tc_Timecard_Gross  AS tcg WITH (NOLOCK)
        JOIN
            CapsPay.Tc_Timecard_Header AS tch WITH (NOLOCK)
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
        JOIN
            CapsPay.Pa_Batch           pb WITH (NOLOCK)
                ON pb.Batch_Id = tch.Batch_Id;
GO