CREATE TABLE [CapsPay].[Hg_State_Min_Wage]
(
[State_Min_Wage_Id] [smallint] NOT NULL IDENTITY(241, 1) NOT FOR REPLICATION,
[State_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NULL,
[Effective_Date] [date] NULL,
[Min_Wage] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT DF_Hg_State_Min_Wage_Is_Deleted DEFAULT((0)),
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Daily_Min_Wage_Exempt] [decimal] (9, 2) NOT NULL CONSTRAINT DF_Hg_State_Min_Wage_Daily_Min_Wage_Exempt DEFAULT((0.00)),
[Weekly_Min_Wage_Exempt] [decimal] (9, 2) NOT NULL CONSTRAINT DF_Hg_State_Min_Wage_Weekly_Min_Wage_Exempt DEFAULT((0.00))
CONSTRAINT [PK_Hg_State_Min_Wage] PRIMARY KEY CLUSTERED
(
	[State_Min_Wage_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_State_Min_Wage]
ON [CapsPay].[Hg_State_Min_Wage]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_State_Min_Wage
    (
        State_Min_Wage_Id,
        State_Code,
        Location_Id,
        Effective_Date,
        Min_Wage,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Daily_Min_Wage_Exempt,
        Weekly_Min_Wage_Exempt
    )
    SELECT dd.State_Min_Wage_Id,
           dd.State_Code,
           dd.Location_Id,
           dd.Effective_Date,
           dd.Min_Wage,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Daily_Min_Wage_Exempt,
           dd.Weekly_Min_Wage_Exempt
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.State_Min_Wage_Id = dd.State_Min_Wage_Id
    WHERE (
              ISNULL(id.State_Code, '') != ISNULL(dd.State_Code, '')
              OR ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Min_Wage, 0) != ISNULL(dd.Min_Wage, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Daily_Min_Wage_Exempt, 0) != ISNULL(dd.Daily_Min_Wage_Exempt, 0)
              OR ISNULL(id.Weekly_Min_Wage_Exempt, 0) != ISNULL(dd.Weekly_Min_Wage_Exempt, 0)
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_State_Min_Wage] )
--)
ALTER TABLE [CapsPay].[Hg_State_Min_Wage] WITH NOCHECK ADD CONSTRAINT [FK_Hg_State_Min_Wage_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
