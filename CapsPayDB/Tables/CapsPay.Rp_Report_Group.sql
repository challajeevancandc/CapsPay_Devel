CREATE TABLE [CapsPay].[Rp_Report_Group]
(
[Report_Group_Id] [smallint] NOT NULL IDENTITY(80, 1) NOT FOR REPLICATION,
[Report_Group_Code] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Edit_Copies] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Is_Edit_Copies] DEFAULT ((0)),
[Invoice_Copies] [smallint] NULL CONSTRAINT [DF_Rp_Report_Group_Invoice_Copies] DEFAULT ((0)),
[Is_Break_On_Cpjn] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Is_Break_On_Cpjn] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Group] PRIMARY KEY CLUSTERED
(
	[Report_Group_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Group] )
--)
--GO
--ALTER TABLE [CapsPay].[Rp_Report_Group] ADD CONSTRAINT [PK_Rp_Report_Group] PRIMARY KEY CLUSTERED  ([Report_Group_Id]) ON [PRIMARY]
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report_Group]
ON [CapsPay].[Rp_Report_Group]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report_Group
    (
        Report_Group_Id,
        Report_Group_Code,
        Description,
        Is_Edit_Copies,
        Invoice_Copies,
        Is_Break_On_Cpjn,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Report_Group_Id,
           dd.Report_Group_Code,
           dd.Description,
           dd.Is_Edit_Copies,
           dd.Invoice_Copies,
           dd.Is_Break_On_Cpjn,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Group_Id = dd.Report_Group_Id
    WHERE (
              ISNULL(id.Report_Group_Code, '') != ISNULL(dd.Report_Group_Code, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Edit_Copies, 0) != ISNULL(dd.Is_Edit_Copies, 0)
              OR ISNULL(id.Invoice_Copies, 0) != ISNULL(dd.Invoice_Copies, 0)
              OR ISNULL(id.Is_Break_On_Cpjn, 0) != ISNULL(dd.Is_Break_On_Cpjn, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO