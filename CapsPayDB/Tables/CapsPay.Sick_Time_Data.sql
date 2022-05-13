CREATE TABLE [CapsPay].[Sick_Time_Data]
    (
        [Sick_Time_Data_Id]                [INT]           NOT NULL IDENTITY(1, 1),
        [Client_Id]                        [INT]           NULL,
        [Eor_Employee_Id]                  [INT]           NULL,
        [Timecard_Header_Id]               [INT]           NULL,
        [Timecard_Header_Adjusted_From_Id] [INT]           NULL,
        [Timecard_Gross_Id]                BIGINT          NULL,
        [Sick_Rule_Id]                     [INT]           NULL,
        [Work_Start_Date]                  [DATE]          NULL,
        [Work_End_Date]                    [DATE]          NULL,
        [Total_Worked_Hours]               [DECIMAL](9, 2) NULL,
        [Sick_Time_Hours]                  [DECIMAL](8, 2) NULL
            CONSTRAINT [DF_Sick_Time_Data_Sick_Time_Hours]
                DEFAULT ((0)),
        [Sick_Taken_Hours]                 [DECIMAL](9, 2) NULL,
        [Is_Sick_Time_Accrual]             [BIT]           NULL
            CONSTRAINT [DF_Sick_Time_Data_Is_Sick_Time_Accrual]
                DEFAULT ((1)),
        [Work_State]                       [VARCHAR](20)   NULL,
        [Zip]                              [VARCHAR](10)   NULL,
        [Is_Negative_Adjustment]           BIT             NULL,
        [Days_Gap]                         INT             NULL,
		[Day_Work_Start]                   DATE            NULL,
        [Is_Expired]                       BIT             NOT NULL
            DEFAULT ((0)),
        [Pay_Date]                         [DATE]          NULL,
        [Pay_Year]                         [INT]           NULL,
        [Last_Run_Date]                    [DATE]          NULL,
        [Is_Deleted]                       BIT             NOT NULL
            DEFAULT ((0))
    ) ON [PRIMARY];

ALTER TABLE [CapsPay].[Sick_Time_Data]
ADD
    CONSTRAINT [PK_Sick_Time_Data]
    PRIMARY KEY CLUSTERED ([Sick_Time_Data_Id]) ON [PRIMARY];
GO