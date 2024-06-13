CREATE TABLE [CapsPay].[Rp_Category]
(
[Category_Id] [smallint] NOT NULL IDENTITY(29, 1) NOT FOR REPLICATION,
[Report_Category] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Display_Order] [smallint] NULL CONSTRAINT [DF_Rp_Category_Display_Order] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Category_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Category_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Category] ADD CONSTRAINT [PK_Rp_Category] PRIMARY KEY CLUSTERED  ([Category_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Category]
ON [CapsPay].[Rp_Category]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Category
    (
        Category_Id,
        Report_Category,
        Display_Order,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Category_Id,
           dd.Report_Category,
           dd.Display_Order,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Category_Id = dd.Category_Id
    WHERE (
              ISNULL(id.Report_Category, '') != ISNULL(dd.Report_Category, '')
              OR ISNULL(id.Display_Order, 0) != ISNULL(dd.Display_Order, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO