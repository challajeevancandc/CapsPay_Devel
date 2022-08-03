CREATE TABLE [CapsPay].[Sick_Time_Data]
    (
        [Sick_Time_Data_Id]                [INT]           NOT NULL IDENTITY(1, 1),
        [Client_Id]                        [INT]           NULL,
        [Eor_Employee_Id]                  [INT]           NULL,
        [Timecard_Gross_Id]                BIGINT          NULL,
        [Work_Start_Date]                  [DATE]          NULL,
        [Work_End_Date]                    [DATE]          NULL,
        [Total_Worked_Hours]               [DECIMAL](9, 2) NULL,
        [Sick_Time_Hours]                  [DECIMAL](8, 2) NULL
            CONSTRAINT [DF_Sick_Time_Data_Sick_Time_Hours]
                DEFAULT ((0)),
        [Sick_Taken_Hours]                 [DECIMAL](9, 2) NULL,
        [Is_Negative_Adjustment]           BIT             NULL,
        [Days_Gap]                         INT             NULL,
        [Is_Expired]                       BIT             NOT NULL
            DEFAULT ((0)),
        [Pay_Date]                         [DATE]          NULL,
        [Pay_Year]                         [INT]           NULL,
        [Last_Run_Date]                    [DATE]          NULL,
<<<<<<< HEAD
        [Is_Deleted]                       BIT             NOT NULL
            DEFAULT ((0))
=======
        [Is_Deleted]                       BIT             NOT NULL CONSTRAINT [DF_Sick_Time_Data_Is_Deleted]
            DEFAULT ((0)),
		[Is_Processed]                       BIT             NOT NULL CONSTRAINT [DF_Sick_Time_Data_Is_Processed]
            DEFAULT ((0)),
		 [Client_Sick_Time_Pool_Id]                         INT             NULL	
>>>>>>> 5d7c6b63a6 (#12691 Updated code and added new column)
    ) ON [PRIMARY];

ALTER TABLE [CapsPay].[Sick_Time_Data]
ADD
    CONSTRAINT [PK_Sick_Time_Data]
    PRIMARY KEY CLUSTERED ([Sick_Time_Data_Id]) ON [PRIMARY];
GO

CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id]) INCLUDE ([Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id_Days_Gap_Is_Expired] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id], [Days_Gap], [Is_Expired]) INCLUDE ([Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id_Is_Expired] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id], [Is_Expired]) INCLUDE ([Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id_Timecard_Gross_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Is_Expired_Timecard_Gross_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Client_Id], [Is_Expired],[Timecard_Gross_Id]) INCLUDE ([Eor_Employee_Id], [Work_Start_Date], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Day_Work_Start] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Day_Work_Start]) INCLUDE ([Client_Id], [Eor_Employee_Id],[Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Days_Gap_Is_Expired] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Days_Gap], [Is_Expired]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Eor_Employee_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Eor_Employee_Id]) INCLUDE ([Client_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date], [Total_Worked_Hours], [Sick_Time_Hours], [Sick_Taken_Hours], [Is_Negative_Adjustment], [Pay_Date], [Pay_Year], [Last_Run_Date], [Days_Gap], [Day_Work_Start], [Is_Expired], [Is_Deleted], [Is_Processed], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Eor_Employee_Id_Days_Gap_Is_Expired_Client_Sick_Time_Pool_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Eor_Employee_Id], [Days_Gap], [Is_Expired], [Client_Sick_Time_Pool_Id]) INCLUDE ([Client_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Eor_Employee_Id_Timecard_Gross_Id_Client_Sick_Time_Pool_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Eor_Employee_Id], [Timecard_Gross_Id], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Is_Expired] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Is_Expired]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id], [Work_Start_Date],[Work_End_Date], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Is_Expired_Is_Deleted_Is_Processed_Client_Sick_Time_Pool_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Is_Expired], [Is_Deleted], [Is_Processed],[Client_Sick_Time_Pool_Id]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date], [Total_Worked_Hours], [Sick_Time_Hours], [Sick_Taken_Hours], [Is_Negative_Adjustment], [Pay_Date], [Pay_Year], [Last_Run_Date], [Days_Gap], [Day_Work_Start])
GO
CREATE INDEX [IX_Sick_Time_Data_Timecard_Gross_Id_Days_Gap_Is_Expired] ON [Caps_Pay_Payroll_Test].[CapsPay].[Sick_Time_Data] ([Timecard_Gross_Id], [Days_Gap], [Is_Expired])
GO






