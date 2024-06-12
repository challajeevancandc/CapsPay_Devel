CREATE TABLE [CapsPay].[Ax_Work_Comp_Mapping]
(
[Ax_Work_Comp_Mapping_Id] [int] NOT NULL IDENTITY(5257, 1) NOT FOR REPLICATION,
[Ax_Work_Comp_Def_Id] [smallint] NULL,
[State] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Wcomp_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Ax_Work_Comp_Mapping] PRIMARY KEY CLUSTERED
(
	[Ax_Work_Comp_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Work_Comp_Mapping])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Ax_Work_Comp_Mapping_Ax_Work_Comp_Def_Id_Is_Deleted] ON [CapsPay].[Ax_Work_Comp_Mapping] ([Ax_Work_Comp_Def_Id], [Is_Deleted]) INCLUDE ([Am_Wcomp_Code], [State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ax_Work_Comp_Mapping_State_Is_Deleted] ON [CapsPay].[Ax_Work_Comp_Mapping] ([State], [Is_Deleted]) INCLUDE ([Ax_Work_Comp_Def_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Work_Comp_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Ax_Work_Comp_Mapping_Ax_Work_Comp_Def_Id_Ax_Work_Comp_Def] FOREIGN KEY ([Ax_Work_Comp_Def_Id]) REFERENCES [CapsPay].[Ax_Work_Comp_Def] ([Ax_Work_Comp_Def_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Ax_Work_Comp_Mapping
ON CapsPay.Ax_Work_Comp_Mapping
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Work_Comp_Mapping
    (
        Ax_Work_Comp_Mapping_Id,
        Ax_Work_Comp_Def_Id,
        State,
        Am_Wcomp_Code,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Ax_Work_Comp_Mapping_Id,
           dd.Ax_Work_Comp_Def_Id,
           dd.State,
           dd.Am_Wcomp_Code,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ax_Work_Comp_Mapping_Id = dd.Ax_Work_Comp_Mapping_Id
    WHERE (
              ISNULL(id.Ax_Work_Comp_Def_Id, 0) != ISNULL(dd.Ax_Work_Comp_Def_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Am_Wcomp_Code, '') != ISNULL(dd.Am_Wcomp_Code, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
             
          );
END;
GO