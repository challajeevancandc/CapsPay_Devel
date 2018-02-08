CREATE INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_Client_Id_Eor_Employee_Id_Work_State_City_is_deleted]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data]
    (
        [Client_Id] ,
        [Eor_Employee_Id] ,
        [Work_State] ,
        [City] ,
        [is_deleted]
    )
    INCLUDE ( [first_worked_date] );
GO
CREATE INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_Eor_Employee_Id]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data]
    ( [Eor_Employee_Id] );
GO
CREATE NONCLUSTERED INDEX [Ix_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed_Is_Deleted]
    ON CapsPay.[Sick_Time_Accrual_Caps_Weekly_Data]
    (
        Is_Processed ASC ,
        is_deleted ASC
    )
    INCLUDE
    (
        City ,
        Client_Employee_Count ,
        Client_Id ,
        Employee_Work_Days ,
        Eor_Employee_Id ,
        first_worked_date ,
        Hire_Date ,
        Last_Paid_Date ,
        Last_Worked_Date ,
        processed_week_number ,
        Rehire_Date ,
        Sick_Time_Applied_Hours ,
        Work_State ,
        Worked_Hours ,
        total_worked_hours
    )
    WITH DROP_EXISTING;
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_Data]
    ( [Eor_Employee_Id] )
    INCLUDE
    (
        [Employee_Accrual_Id] ,
        [Client_Id] ,
        [Work_State] ,
        [City] ,
        [Total_Worked_Hours] ,
        [Total_Sick_Time_Availble] ,
        [Total_Sick_Time_Taken] ,
        [Last_Worked_Date] ,
        [Last_Paid_Date] ,
        [Rehire_Date] ,
        [Last_Run_Date] ,
        [Num_Worked_Days] ,
        [Is_Eligible] ,
        [prev_year_sick_time_available] ,
        [partial_hours] ,
        [rule_id] ,
        [is_deleted] ,
        [processed_week_number] ,
        [tmp_id]
    );
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_is_deleted_Last_Run_Date]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_Data]
    (
        [Eor_Employee_Id] ,
        [is_deleted] ,
        [Last_Run_Date]
    )
    INCLUDE
    (
        [Client_Id] ,
        [Work_State] ,
        [City] ,
        [Total_Worked_Hours] ,
        [Total_Sick_Time_Availble] ,
        [Total_Sick_Time_Taken] ,
        [Num_Worked_Days] ,
        [Is_Eligible] ,
        [prev_year_sick_time_available] ,
        [rule_id]
    );
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_Data_is_deleted]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_Data]
    ( [is_deleted] )
    INCLUDE
    (
        [Employee_Accrual_Id] ,
        [Total_Worked_Hours] ,
        [Total_Sick_Time_Availble] ,
        [Total_Sick_Time_Taken] ,
        [Last_Worked_Date] ,
        [Last_Paid_Date] ,
        [Last_Run_Date] ,
        [Num_Worked_Days] ,
        [Is_Eligible] ,
        [partial_hours] ,
        [rule_id] ,
        [tmp_id] ,
        [prev_year_sick_time_available] ,
        Eor_Employee_Id ,
        Client_Id
    )
    WITH DROP_EXISTING;
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_Data_is_deleted_Last_Run_Date]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_Data]
    (
        [is_deleted] ,
        [Last_Run_Date]
    )
    INCLUDE
    (
        [Client_Id] ,
        [Eor_Employee_Id] ,
        [Work_State] ,
        [City] ,
        [Total_Worked_Hours] ,
        [Total_Sick_Time_Availble] ,
        [Total_Sick_Time_Taken] ,
        [Num_Worked_Days] ,
        [Is_Eligible] ,
        [prev_year_sick_time_available] ,
        [rule_id]
    );
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_Data_Is_Eligible]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_Data]
    ( [Is_Eligible] )
    INCLUDE
    (
        [Employee_Accrual_Id] ,
        [Client_Id] ,
        [Eor_Employee_Id] ,
        [rule_id]
    );
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_Data_rule_id]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_Data]
    ( [rule_id] )
    INCLUDE
    (
        [Employee_Accrual_Id] ,
        [Client_Id] ,
        [Eor_Employee_Id] ,
        [Total_Worked_Hours] ,
        [Total_Sick_Time_Availble] ,
        [Total_Sick_Time_Taken] ,
        [Last_Run_Date] ,
        [prev_year_sick_time_available] ,
        [is_deleted]
    );
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_History_Data_is_deleted]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_History_Data]
    ( [is_deleted] )
    INCLUDE
    (
        [Client_Id] ,
        [Eor_Employee_Id] ,
        [Last_Worked_Date] ,
        [rule_id]
    );
GO
CREATE INDEX [IX_Sick_Time_Accrual_Processed_History_Data_rule_id]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Sick_Time_Accrual_Processed_History_Data]
    ( [rule_id] )
    INCLUDE
    (
        [Processeed_History_Id] ,
        [Client_Id] ,
        [Eor_Employee_Id] ,
        [Total_Sick_Time_Availble] ,
        [prev_year_sick_time_available]
    );
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_is_deleted]
    ON CapsPay.[Tc_Timecard_Header] ( Is_Deleted ASC )
    INCLUDE
    (
        Batch_Id ,
        Timecard_Header_Id ,
        Is_Sick_Time_Processed ,
        Client_Prod_Job_Num_Id ,
        Contract_Id ,
        Eor_Employee_Id ,
        Hire_Location_Id ,
        Is_Cfwt_Exempt ,
        Is_No_Pension ,
        Location_Id ,
        Occupation_Id ,
        Pay_Sheet_Id ,
        Project_Employee_Id ,
        Project_Location_Id ,
        Resident_Geocode ,
        Start_Of_Week ,
        Timecard_Header_Adjusted_From_Id ,
        Timecard_Type_Id ,
        Union_Local_Id ,
        Voucher_Number ,
        Work_Period_A ,
        Work_Period_Bw ,
        Work_Period_D ,
        Work_Period_M ,
        Work_Period_Q ,
        Work_Period_Sa ,
        Work_Period_Sm ,
        Work_Period_W
    )
    WITH DROP_EXISTING;
GO
CREATE INDEX [IX_Tc_Timecard_Header_Is_Deleted_Is_Sick_Time_Processed]
    ON [Caps_Pay_Payroll_Stage].[CapsPay].[Tc_Timecard_Header]
    (
        [Is_Deleted] ,
        [Is_Sick_Time_Processed]
    )
    INCLUDE
    (
        [Timecard_Header_Id] ,
        [Location_Id] ,
        [Project_Location_Id] ,
        [Occupation_Id] ,
        [Pay_Sheet_Id] ,
        [Batch_Id] ,
        [Project_Employee_Id] ,
        [Timecard_Type_Id]
    );
GO