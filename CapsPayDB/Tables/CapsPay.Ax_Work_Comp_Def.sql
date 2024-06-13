CREATE TABLE [CapsPay].[Ax_Work_Comp_Def]
(
[Ax_Work_Comp_Def_Id] [smallint] NOT NULL IDENTITY(154, 1) NOT FOR REPLICATION,
[Work_Comp_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Ax_Work_Comp_Def] PRIMARY KEY CLUSTERED 
(
	[Ax_Work_Comp_Def_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Work_Comp_Def] )
--)
--GO
ALTER TABLE [CapsPay].[Ax_Work_Comp_Def] WITH NOCHECK ADD CONSTRAINT [FK_Ax_Work_Comp_Def_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ax_Work_Comp_Def]
ON [CapsPay].[Ax_Work_Comp_Def]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Work_Comp_Def
    (
        Ax_Work_Comp_Def_Id,
        Work_Comp_Type,
        Description,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Contract_Type_Id
    )
    SELECT dd.Ax_Work_Comp_Def_Id,
           dd.Work_Comp_Type,
           dd.Description,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Contract_Type_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ax_Work_Comp_Def_Id = dd.Ax_Work_Comp_Def_Id
    WHERE (
              ISNULL(id.Work_Comp_Type, '') != ISNULL(dd.Work_Comp_Type, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0)
              
          );
END;
GO