CREATE TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Header]
(
[Spread_Of_Hours_Rule_Header_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Spread_Of_Hours_Rule_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Elapsed_Hours] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Spread_Of_Hours_Rule_Header_Elapsed_Hours] DEFAULT ((0.000000)),
[Minimum_Rate] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Spread_Of_Hours_Rule_Header_Minimum_Rate] DEFAULT ((0.000000)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Work_State] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Spread_Of_Hours_Rule_Header] PRIMARY KEY CLUSTERED
(
	[Spread_Of_Hours_Rule_Header_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Spread_Of_Hours_Rule_Header])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Spread_Of_Hours_Rule_Header]
ON [CapsPay].[Hg_Spread_Of_Hours_Rule_Header]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Spread_Of_Hours_Rule_Header
    (
        Spread_Of_Hours_Rule_Header_Id,
        Spread_Of_Hours_Rule_Id,
        Effective_Date,
        Elapsed_Hours,
        Minimum_Rate,
        Is_Deleted,
        Update_Count,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Work_State,
        Location_Id
    )
    SELECT dd.Spread_Of_Hours_Rule_Header_Id,
           dd.Spread_Of_Hours_Rule_Id,
           dd.Effective_Date,
           dd.Elapsed_Hours,
           dd.Minimum_Rate,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Work_State,
           dd.Location_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Spread_Of_Hours_Rule_Header_Id = dd.Spread_Of_Hours_Rule_Header_Id
    WHERE (
              ISNULL(id.Spread_Of_Hours_Rule_Id, 0) != ISNULL(dd.Spread_Of_Hours_Rule_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Elapsed_Hours, 0) != ISNULL(dd.Elapsed_Hours, 0)
              OR ISNULL(id.Minimum_Rate, 0) != ISNULL(dd.Minimum_Rate, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
              OR ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
          );
END;
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Header] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Spread_Of_Hours_Rule_Header_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule] FOREIGN KEY ([Spread_Of_Hours_Rule_Id]) REFERENCES [CapsPay].[Hg_Spread_Of_Hours_Rule] ([Spread_Of_Hours_Rule_Id])
GO
