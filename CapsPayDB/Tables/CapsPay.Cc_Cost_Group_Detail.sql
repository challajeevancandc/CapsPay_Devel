CREATE TABLE [CapsPay].[Cc_Cost_Group_Detail]
(
[Cost_Group_Detail_Id] [int] NOT NULL IDENTITY(907909, 1) NOT FOR REPLICATION,
[Cost_Group_Id] [int] NULL,
[Cost_Code_Id] [int] NULL,
[Description] [varchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Cat_Type_Id] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Cost_Group_Detail_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Cost_Group_Detail_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cc_Cost_Group_Detail] PRIMARY KEY CLUSTERED 
(
	[Cost_Group_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cc_Cost_Group_Detail] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Detail_Cost_Code_Id] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Code_Id]) INCLUDE ([Cat_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cost_Group_Id_Cat_Type_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Group_Id], [Cat_Type_Id], [Is_Deleted]) INCLUDE ([Cost_Code_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Detail_Cost_Group_Id_Cost_Code_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Group_Id], [Cost_Code_Id], [Is_Deleted], [Description], [Cat_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Detail_Cost_Group_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Group_Id], [Is_Deleted]) INCLUDE ([Cat_Type_Id], [Cost_Code_Id], [Cost_Group_Detail_Id], [Description], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail ( Is_Deleted) INCLUDE ( Cat_Type_Id , Cost_Code_Id , Cost_Group_Id , Description) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Detail_Cat_Type_Id_Cc_Cat_Type] FOREIGN KEY ([Cat_Type_Id]) REFERENCES [CapsPay].[Cc_Cat_Type] ([Cat_Type_Id])
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Detail_Cost_Code_Id_Cc_Cost_Code] FOREIGN KEY ([Cost_Code_Id]) REFERENCES [CapsPay].[Cc_Cost_Code] ([Cost_Code_Id])
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Detail_Cost_Group_Id_Cc_Cost_Group] FOREIGN KEY ([Cost_Group_Id]) REFERENCES [CapsPay].[Cc_Cost_Group] ([Cost_Group_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cc_Cost_Group_Detail]
ON [CapsPay].[Cc_Cost_Group_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cc_Cost_Group_Detail
    (
        Cost_Group_Detail_Id,
        Cost_Group_Id,
        Cost_Code_Id,
        Description,
        Cat_Type_Id,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Cost_Group_Detail_Id,
           dd.Cost_Group_Id,
           dd.Cost_Code_Id,
           dd.Description,
           dd.Cat_Type_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Cost_Group_Detail_Id = dd.Cost_Group_Detail_Id
    WHERE (
              ISNULL(id.Cost_Group_Id, 0) != ISNULL(dd.Cost_Group_Id, 0)
              OR ISNULL(id.Cost_Code_Id, 0) != ISNULL(dd.Cost_Code_Id, 0)
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Cat_Type_Id, 0) != ISNULL(dd.Cat_Type_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
             
          );
END;
GO