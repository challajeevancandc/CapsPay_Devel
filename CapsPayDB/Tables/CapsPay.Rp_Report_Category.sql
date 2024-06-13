CREATE TABLE [CapsPay].[Rp_Report_Category]
(
[Report_Category_Id] [int] NOT NULL IDENTITY(803, 1) NOT FOR REPLICATION,
[Category_Id] [smallint] NULL,
[Report_Id] [int] NULL,
[Display_Order] [smallint] NULL CONSTRAINT [DF_Rp_Report_Category_Display_Order] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Category_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Category_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Category] PRIMARY KEY CLUSTERED
(
	[Report_Category_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Category])
--)
--GO
ALTER TABLE [CapsPay].[Rp_Report_Category] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Category_Category_Id_Rp_Category] FOREIGN KEY ([Category_Id]) REFERENCES [CapsPay].[Rp_Category] ([Category_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Category] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Category_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report_Category]
ON [CapsPay].[Rp_Report_Category]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report_Category
    (
        Report_Category_Id,
        Category_Id,
        Report_Id,
        Display_Order,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Report_Category_Id,
           dd.Category_Id,
           dd.Report_Id,
           dd.Display_Order,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Category_Id = dd.Report_Category_Id
    WHERE (
              ISNULL(id.Category_Id, 0) != ISNULL(dd.Category_Id, 0)
              OR ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
              OR ISNULL(id.Display_Order, 0) != ISNULL(dd.Display_Order, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO