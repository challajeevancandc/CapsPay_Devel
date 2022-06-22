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
