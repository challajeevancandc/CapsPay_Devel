	CREATE TABLE [CapsPay].[Mpiphp_Qualifying_Period]
(
[Qualifying_Period_Id] [smallint] NOT NULL IDENTITY(37, 1) NOT FOR REPLICATION,
[Qualifying_Period_Start_Date] [datetime] NULL,
[Qualifying_Period_End_Date] [datetime] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Mpiphp_Qualifying_Period] PRIMARY KEY CLUSTERED
(
	[Qualifying_Period_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Mpiphp_Qualifying_Period] )
--)
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Mpiphp_Qualifying_Period]
ON [CapsPay].[Mpiphp_Qualifying_Period]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Mpiphp_Qualifying_Period
    (
        Qualifying_Period_Id,
        Qualifying_Period_Start_Date,
        Qualifying_Period_End_Date,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Qualifying_Period_Id,
           dd.Qualifying_Period_Start_Date,
           dd.Qualifying_Period_End_Date,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Qualifying_Period_Id = dd.Qualifying_Period_Id
    WHERE (
              ISNULL(id.Qualifying_Period_Start_Date, '') != ISNULL(dd.Qualifying_Period_Start_Date, '')
              OR ISNULL(id.Qualifying_Period_End_Date, '') != ISNULL(dd.Qualifying_Period_End_Date, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO