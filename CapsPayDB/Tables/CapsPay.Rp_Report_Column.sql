CREATE TABLE [CapsPay].[Rp_Report_Column]
(
[Report_Column_Id] [smallint] NOT NULL IDENTITY(130, 1) NOT FOR REPLICATION,
[Report_Id] [int] NULL,
[Report_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Column_Id] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Column_Name] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Payment] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Payment] DEFAULT ((0)),
[Is_Fee] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Fee] DEFAULT ((0)),
[Is_Deduct] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Deduct] DEFAULT ((0)),
[Is_Perf] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Perf] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Column_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Column_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Column] PRIMARY KEY CLUSTERED
(
	[Report_Column_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Column])
--)
--GO
ALTER TABLE [CapsPay].[Rp_Report_Column] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Column_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report_Column]
ON [CapsPay].[Rp_Report_Column]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report_Column
    (
        Report_Column_Id,
        Report_Id,
        Report_Code,
        Column_Id,
        Column_Name,
        Is_Payment,
        Is_Fee,
        Is_Deduct,
        Is_Perf,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Report_Column_Id,
           dd.Report_Id,
           dd.Report_Code,
           dd.Column_Id,
           dd.Column_Name,
           dd.Is_Payment,
           dd.Is_Fee,
           dd.Is_Deduct,
           dd.Is_Perf,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Column_Id = dd.Report_Column_Id
    WHERE (
              ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
              OR ISNULL(id.Report_Code, '') != ISNULL(dd.Report_Code, '')
              OR ISNULL(id.Column_Id, '') != ISNULL(dd.Column_Id, '')
              OR ISNULL(id.Column_Name, '') != ISNULL(dd.Column_Name, '')
              OR ISNULL(id.Is_Payment, 0) != ISNULL(dd.Is_Payment, 0)
              OR ISNULL(id.Is_Fee, 0) != ISNULL(dd.Is_Fee, 0)
              OR ISNULL(id.Is_Deduct, 0) != ISNULL(dd.Is_Deduct, 0)
              OR ISNULL(id.Is_Perf, 0) != ISNULL(dd.Is_Perf, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO