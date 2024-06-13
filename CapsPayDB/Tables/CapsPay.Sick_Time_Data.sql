CREATE TABLE [CapsPay].[Sick_Time_Data]
    (
        [Sick_Time_Data_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
        [Client_Id]                        [INT]           NULL,
        [Eor_Employee_Id]                  [INT]           NULL,
        [Timecard_Gross_Id]                BIGINT          NULL,
        [Work_Start_Date]                  [DATE]          NULL,
        [Work_End_Date]                    [DATE]          NULL,
        [Total_Worked_Hours]               [DECIMAL](9, 2) NULL,
        [Sick_Taken_Hours]                 [DECIMAL](9, 2) NULL,
        [Is_Negative_Adjustment]           BIT             NULL,
        [Days_Gap]                         INT             NULL,
		[Day_Work_Start]                   DATE            NULL,
        [Is_Expired]                       BIT             NOT NULL
            DEFAULT ((0)),
        [Pay_Date]                         [DATE]          NULL,
        [Pay_Year]                         [INT]           NULL,
        [Last_Run_Date]                    [DATE]          NULL,
        [Is_Deleted]                       BIT             NOT NULL CONSTRAINT [DF_Sick_Time_Data_Is_Deleted]
            DEFAULT ((0)),
		[Is_Processed]                     BIT             NOT NULL CONSTRAINT [DF_Sick_Time_Data_Is_Processed]
            DEFAULT ((0)),
		 [Client_Sick_Time_Pool_Id]                        INT             NULL,
		 [Created_On]                      DATETIME        NOT NULL DEFAULT((GETDATE())) 
    ) ON [PRIMARY];

ALTER TABLE [CapsPay].[Sick_Time_Data]
ADD
    CONSTRAINT [PK_Sick_Time_Data]
    PRIMARY KEY CLUSTERED ([Sick_Time_Data_Id]) ON [PRIMARY];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_Data]
ON [CapsPay].[Sick_Time_Data]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sick_Time_Data (Sick_Time_Data_Id,
                                                              Client_Id,
                                                              Eor_Employee_Id,
                                                              Timecard_Gross_Id,
                                                              Work_Start_Date,
                                                              Work_End_Date,
                                                              Total_Worked_Hours,
                                                              Sick_Taken_Hours,
                                                              Is_Negative_Adjustment,
                                                              Days_Gap,
                                                              Day_Work_Start,
                                                              Is_Expired,
                                                              Pay_Date,
                                                              Pay_Year,
                                                              Last_Run_Date,
                                                              Is_Deleted,
                                                              Is_Processed,
                                                              Client_Sick_Time_Pool_Id,
                                                              Created_On)
    SELECT      dd.Sick_Time_Data_Id,
                dd.Client_Id,
                dd.Eor_Employee_Id,
                dd.Timecard_Gross_Id,
                dd.Work_Start_Date,
                dd.Work_End_Date,
                dd.Total_Worked_Hours,
                dd.Sick_Taken_Hours,
                dd.Is_Negative_Adjustment,
                dd.Days_Gap,
                dd.Day_Work_Start,
                dd.Is_Expired,
                dd.Pay_Date,
                dd.Pay_Year,
                dd.Last_Run_Date,
                dd.Is_Deleted,
                dd.Is_Processed,
                dd.Client_Sick_Time_Pool_Id,
                dd.Created_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Sick_Time_Data_Id = dd.Sick_Time_Data_Id
     WHERE      (   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
               OR   ISNULL(id.Timecard_Gross_Id, 0) != ISNULL(dd.Timecard_Gross_Id, 0)
               OR   ISNULL(id.Work_Start_Date, '') != ISNULL(dd.Work_Start_Date, '')
               OR   ISNULL(id.Work_End_Date, '') != ISNULL(dd.Work_End_Date, '')
               OR   ISNULL(id.Total_Worked_Hours, 0) != ISNULL(dd.Total_Worked_Hours, 0)
               OR   ISNULL(id.Sick_Taken_Hours, 0) != ISNULL(dd.Sick_Taken_Hours, 0)
               OR   ISNULL(id.Is_Negative_Adjustment, 0) != ISNULL(dd.Is_Negative_Adjustment, 0)
               OR   ISNULL(id.Days_Gap, 0) != ISNULL(dd.Days_Gap, 0)
               OR   ISNULL(id.Day_Work_Start, '') != ISNULL(dd.Day_Work_Start, '')
               OR   ISNULL(id.Is_Expired, 0) != ISNULL(dd.Is_Expired, 0)
               OR   ISNULL(id.Pay_Date, '') != ISNULL(dd.Pay_Date, '')
               OR   ISNULL(id.Pay_Year, 0) != ISNULL(dd.Pay_Year, 0)
               OR   ISNULL(id.Last_Run_Date, '') != ISNULL(dd.Last_Run_Date, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Is_Processed, 0) != ISNULL(dd.Is_Processed, 0)
               OR   ISNULL(id.Client_Sick_Time_Pool_Id, 0) != ISNULL(dd.Client_Sick_Time_Pool_Id, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, ''));
END;

GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id] ON [CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id]) INCLUDE ([Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id_Days_Gap_Is_Expired] ON [CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id], [Days_Gap], [Is_Expired]) INCLUDE ([Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id_Is_Expired] ON [CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id], [Is_Expired]) INCLUDE ([Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Eor_Employee_Id_Timecard_Gross_Id] ON [CapsPay].[Sick_Time_Data] ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Client_Id_Is_Expired_Timecard_Gross_Id] ON [CapsPay].[Sick_Time_Data] ([Client_Id], [Is_Expired],[Timecard_Gross_Id]) INCLUDE ([Eor_Employee_Id], [Work_Start_Date], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Day_Work_Start] ON [CapsPay].[Sick_Time_Data] ([Day_Work_Start]) INCLUDE ([Client_Id], [Eor_Employee_Id],[Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Days_Gap_Is_Expired] ON [CapsPay].[Sick_Time_Data] ([Days_Gap], [Is_Expired]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Eor_Employee_Id] ON [CapsPay].[Sick_Time_Data] ([Eor_Employee_Id]) INCLUDE ([Client_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date], [Total_Worked_Hours], [Sick_Taken_Hours], [Is_Negative_Adjustment], [Pay_Date], [Pay_Year], [Last_Run_Date], [Days_Gap], [Day_Work_Start], [Is_Expired], [Is_Deleted], [Is_Processed], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Eor_Employee_Id_Days_Gap_Is_Expired_Client_Sick_Time_Pool_Id] ON [CapsPay].[Sick_Time_Data] ([Eor_Employee_Id], [Days_Gap], [Is_Expired], [Client_Sick_Time_Pool_Id]) INCLUDE ([Client_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date])
GO
CREATE INDEX [IX_Sick_Time_Data_Eor_Employee_Id_Timecard_Gross_Id_Client_Sick_Time_Pool_Id] ON [CapsPay].[Sick_Time_Data] ([Eor_Employee_Id], [Timecard_Gross_Id], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Is_Expired] ON [CapsPay].[Sick_Time_Data] ([Is_Expired]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id], [Work_Start_Date],[Work_End_Date], [Client_Sick_Time_Pool_Id])
GO
CREATE INDEX [IX_Sick_Time_Data_Is_Expired_Is_Deleted_Is_Processed_Client_Sick_Time_Pool_Id] ON [CapsPay].[Sick_Time_Data] ([Is_Expired], [Is_Deleted], [Is_Processed],[Client_Sick_Time_Pool_Id]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Timecard_Gross_Id], [Work_Start_Date], [Work_End_Date], [Total_Worked_Hours], [Sick_Taken_Hours], [Is_Negative_Adjustment], [Pay_Date], [Pay_Year], [Last_Run_Date], [Days_Gap], [Day_Work_Start])
GO
CREATE INDEX [IX_Sick_Time_Data_Timecard_Gross_Id_Days_Gap_Is_Expired] ON [CapsPay].[Sick_Time_Data] ([Timecard_Gross_Id], [Days_Gap], [Is_Expired])
GO
CREATE INDEX IX_Sick_Time_Data_Timecard_Gross_Id ON CapsPay.Sick_Time_Data (Timecard_Gross_Id)
GO 






