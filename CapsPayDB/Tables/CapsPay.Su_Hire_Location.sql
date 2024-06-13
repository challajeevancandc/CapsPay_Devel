CREATE TABLE [CapsPay].[Su_Hire_Location]
(
[Hire_Location_Id] [smallint] NOT NULL IDENTITY(95, 1) NOT FOR REPLICATION,
[Hire_Location_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hire_Location_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Hire_Location] PRIMARY KEY CLUSTERED
(
	[Hire_Location_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Hire_Location])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Hire_Location]
ON [CapsPay].[Su_Hire_Location]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Hire_Location (Hire_Location_Id,
                                                                Hire_Location_Code,
                                                                Hire_Location_Name,
                                                                Is_Deleted,
                                                                Update_Count,
                                                                Updated_On,
                                                                Updated_By)
    SELECT      dd.Hire_Location_Id,
                dd.Hire_Location_Code,
                dd.Hire_Location_Name,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Hire_Location_Id = dd.Hire_Location_Id
     WHERE      (   ISNULL(id.Hire_Location_Code, '') != ISNULL(dd.Hire_Location_Code, '')
               OR   ISNULL(id.Hire_Location_Name, '') != ISNULL(dd.Hire_Location_Name, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO