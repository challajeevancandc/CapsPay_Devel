CREATE TABLE [CapsPay].[Hg_Night_Premium_Detail]
(
[Night_Premium_Detail_Id] [int] NOT NULL IDENTITY(45, 1) NOT FOR REPLICATION,
[Night_Premium_Id] [int] NULL,
[Called_To_Work_Begin] [decimal] (9, 2) NULL,
[Called_To_Work_End] [decimal] (9, 2) NULL,
[Work_Day_Start_Begin] [decimal] (9, 2) NULL,
[Work_Day_Start_End] [decimal] (9, 2) NULL,
[Premium_Percentage] [decimal] (9, 2) NULL,
[Is_Pay_On_1X_Only] [bit] NULL,
[Is_Pay_At_1X_Only] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Is_Pay_At_1X_Only] DEFAULT ((0)),
[Is_Pay_Worked_Only] [bit] NULL,
[Is_Pay_On_Gold_Time] [bit] NULL,
[Max_Hourly_Rate] [decimal] (16, 6) NULL,
[Is_Incl_Travel_Am] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Is_Incl_Travel_Am] DEFAULT ((0)),
[Is_Incl_Travel_Pm] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Is_Incl_Travel_Pm] DEFAULT ((0)),
[Is_Incl_Mkup_Am] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Incl_Mkup_Am] DEFAULT ((0)),
[Is_Incl_Mkup_Pm] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Incl_Mkup_Pm] DEFAULT ((0)),
[Effective_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Night_Premium_Detail] PRIMARY KEY CLUSTERED 
(
	[Night_Premium_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Night_Premium_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Detail_Night_Premium_Id_Hg_Night_Premium] FOREIGN KEY ([Night_Premium_Id]) REFERENCES [CapsPay].[Hg_Night_Premium] ([Night_Premium_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Night_Premium_Detail]
ON [CapsPay].[Hg_Night_Premium_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Night_Premium_Detail
    (
        Night_Premium_Detail_Id,
        Night_Premium_Id,
        Called_To_Work_Begin,
        Called_To_Work_End,
        Work_Day_Start_Begin,
        Work_Day_Start_End,
        Premium_Percentage,
        Is_Pay_On_1X_Only,
        Is_Pay_At_1X_Only,
        Is_Pay_Worked_Only,
        Is_Pay_On_Gold_Time,
        Max_Hourly_Rate,
        Is_Incl_Travel_Am,
        Is_Incl_Travel_Pm,
        Is_Incl_Mkup_Am,
        Is_Incl_Mkup_Pm,
        Effective_Date,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Night_Premium_Detail_Id,
           dd.Night_Premium_Id,
           dd.Called_To_Work_Begin,
           dd.Called_To_Work_End,
           dd.Work_Day_Start_Begin,
           dd.Work_Day_Start_End,
           dd.Premium_Percentage,
           dd.Is_Pay_On_1X_Only,
           dd.Is_Pay_At_1X_Only,
           dd.Is_Pay_Worked_Only,
           dd.Is_Pay_On_Gold_Time,
           dd.Max_Hourly_Rate,
           dd.Is_Incl_Travel_Am,
           dd.Is_Incl_Travel_Pm,
           dd.Is_Incl_Mkup_Am,
           dd.Is_Incl_Mkup_Pm,
           dd.Effective_Date,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Night_Premium_Detail_Id = dd.Night_Premium_Detail_Id
    WHERE (
              ISNULL(id.Night_Premium_Id, 0) != ISNULL(dd.Night_Premium_Id, 0)
              OR ISNULL(id.Called_To_Work_Begin, 0) != ISNULL(dd.Called_To_Work_Begin, 0)
              OR ISNULL(id.Called_To_Work_End, 0) != ISNULL(dd.Called_To_Work_End, 0)
              OR ISNULL(id.Work_Day_Start_Begin, 0) != ISNULL(dd.Work_Day_Start_Begin, 0)
              OR ISNULL(id.Work_Day_Start_End, 0) != ISNULL(dd.Work_Day_Start_End, 0)
              OR ISNULL(id.Premium_Percentage, 0) != ISNULL(dd.Premium_Percentage, 0)
              OR ISNULL(id.Is_Pay_On_1X_Only, 0) != ISNULL(dd.Is_Pay_On_1X_Only, 0)
              OR ISNULL(id.Is_Pay_At_1X_Only, 0) != ISNULL(dd.Is_Pay_At_1X_Only, 0)
              OR ISNULL(id.Is_Pay_Worked_Only, 0) != ISNULL(dd.Is_Pay_Worked_Only, 0)
              OR ISNULL(id.Is_Pay_On_Gold_Time, 0) != ISNULL(dd.Is_Pay_On_Gold_Time, 0)
              OR ISNULL(id.Max_Hourly_Rate, 0) != ISNULL(dd.Max_Hourly_Rate, 0)
              OR ISNULL(id.Is_Incl_Travel_Am, 0) != ISNULL(dd.Is_Incl_Travel_Am, 0)
              OR ISNULL(id.Is_Incl_Travel_Pm, 0) != ISNULL(dd.Is_Incl_Travel_Pm, 0)
              OR ISNULL(id.Is_Incl_Mkup_Am, 0) != ISNULL(dd.Is_Incl_Mkup_Am, 0)
              OR ISNULL(id.Is_Incl_Mkup_Pm, 0) != ISNULL(dd.Is_Incl_Mkup_Pm, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO