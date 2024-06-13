CREATE TABLE [CapsPay].[Hg_Change_Of_Day_Rule_Detail]
(
[Hg_Change_Of_Day_Rule_Detail_Id] [int] NOT NULL IDENTITY(28, 1) NOT FOR REPLICATION,
[Hg_Change_Of_Day_Rule_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Is_Change_Into] [bit] NULL,
[In_Time_Of_Day] [decimal] (9, 2) NULL,
[Elapsed_Hrs] [int] NULL,
[Elapsed_Hrs_Condition] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Affects_Current_Day] [bit] NULL,
[Process_Option] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Change_Out] [bit] NULL,
[Out_Time_Of_Day] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Change_Of_Day_Rule_Detail] PRIMARY KEY CLUSTERED 
(
	[Hg_Change_Of_Day_Rule_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Change_Of_Day_Rule_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Change_Of_Day_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Change_Of_Day_Rule_Detail_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule] FOREIGN KEY ([Hg_Change_Of_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Change_Of_Day_Rule] ([Hg_Change_Of_Day_Rule_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Change_Of_Day_Rule_Detail]
ON [CapsPay].[Hg_Change_Of_Day_Rule_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Change_Of_Day_Rule_Detail
    (
        Hg_Change_Of_Day_Rule_Detail_Id,
        Hg_Change_Of_Day_Rule_Id,
        Effective_Date,
        Is_Change_Into,
        In_Time_Of_Day,
        Elapsed_Hrs,
        Elapsed_Hrs_Condition,
        Is_Affects_Current_Day,
        Process_Option,
        Is_Change_Out,
        Out_Time_Of_Day,
        Is_Deleted
    )
    SELECT dd.Hg_Change_Of_Day_Rule_Detail_Id,
           dd.Hg_Change_Of_Day_Rule_Id,
           dd.Effective_Date,
           dd.Is_Change_Into,
           dd.In_Time_Of_Day,
           dd.Elapsed_Hrs,
           dd.Elapsed_Hrs_Condition,
           dd.Is_Affects_Current_Day,
           dd.Process_Option,
           dd.Is_Change_Out,
           dd.Out_Time_Of_Day,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Hg_Change_Of_Day_Rule_Detail_Id = dd.Hg_Change_Of_Day_Rule_Detail_Id
    WHERE (
              ISNULL(id.Hg_Change_Of_Day_Rule_Id, 0) != ISNULL(dd.Hg_Change_Of_Day_Rule_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Is_Change_Into, 0) != ISNULL(dd.Is_Change_Into, 0)
              OR ISNULL(id.In_Time_Of_Day, 0) != ISNULL(dd.In_Time_Of_Day, 0)
              OR ISNULL(id.Elapsed_Hrs, 0) != ISNULL(dd.Elapsed_Hrs, 0)
              OR ISNULL(id.Elapsed_Hrs_Condition, '') != ISNULL(dd.Elapsed_Hrs_Condition, '')
              OR ISNULL(id.Is_Affects_Current_Day, 0) != ISNULL(dd.Is_Affects_Current_Day, 0)
              OR ISNULL(id.Process_Option, '') != ISNULL(dd.Process_Option, '')
              OR ISNULL(id.Is_Change_Out, 0) != ISNULL(dd.Is_Change_Out, 0)
              OR ISNULL(id.Out_Time_Of_Day, 0) != ISNULL(dd.Out_Time_Of_Day, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;

GO