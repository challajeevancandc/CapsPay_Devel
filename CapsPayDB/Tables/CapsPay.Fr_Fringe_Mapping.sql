CREATE TABLE [CapsPay].[Fr_Fringe_Mapping]
(
[Fr_Fringe_Mapping_Id] [int] NOT NULL IDENTITY(347, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Fr_Fringe_Rule_Id] [int] NULL,
[Fr_Fringe_Type_Id] [smallint] NULL,
[Day_Keys] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Map_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Fr_Fringe_Mapping] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Mapping] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Mapping_Client_Id_Is_Deleted] ON [CapsPay].[Fr_Fringe_Mapping] ([Client_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Mapping_Client_Id_Fr_Fringe_Rule_Id_Fr_Fringe_Type_Id_Tk1_Val_Is_Deleted_Tk1_From_Tk1_To] ON [CapsPay].[Fr_Fringe_Mapping] ([Client_Id], [Fr_Fringe_Rule_Id], [Fr_Fringe_Type_Id], [Tk1_Val], [Is_Deleted],[Tk1_From], [Tk1_To]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Mapping_Is_Deleted] ON [CapsPay].[Fr_Fringe_Mapping] ([Is_Deleted]) INCLUDE ([Client_Id], [Fr_Fringe_Rule_Id], [Fr_Fringe_Type_Id], [Tk1_From], [Tk1_To], [Tk1_Val]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Mapping_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Mapping_Fr_Fringe_Rule_Id_Fr_Fringe_Rule] FOREIGN KEY ([Fr_Fringe_Rule_Id]) REFERENCES [CapsPay].[Fr_Fringe_Rule] ([Fr_Fringe_Rule_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Mapping_Fr_Fringe_Type_Id_Fr_Fringe_Type] FOREIGN KEY ([Fr_Fringe_Type_Id]) REFERENCES [CapsPay].[Fr_Fringe_Type] ([Fr_Fringe_Type_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Fr_Fringe_Mapping]
ON [CapsPay].[Fr_Fringe_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Fr_Fringe_Mapping
    (
        Fr_Fringe_Mapping_Id,
        Client_Id,
        Fr_Fringe_Rule_Id,
        Fr_Fringe_Type_Id,
        Day_Keys,
        Tk1_From,
        Tk2_From,
        Tk3_From,
        Tk4_From,
        Tk5_From,
        Tk6_From,
        Tk7_From,
        Tk8_From,
        Tk9_From,
        Tk10_From,
        Tk1_To,
        Tk2_To,
        Tk3_To,
        Tk4_To,
        Tk5_To,
        Tk6_To,
        Tk7_To,
        Tk8_To,
        Tk9_To,
        Tk10_To,
        Map_Type,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Fr_Fringe_Mapping_Id,
           dd.Client_Id,
           dd.Fr_Fringe_Rule_Id,
           dd.Fr_Fringe_Type_Id,
           dd.Day_Keys,
           dd.Tk1_From,
           dd.Tk2_From,
           dd.Tk3_From,
           dd.Tk4_From,
           dd.Tk5_From,
           dd.Tk6_From,
           dd.Tk7_From,
           dd.Tk8_From,
           dd.Tk9_From,
           dd.Tk10_From,
           dd.Tk1_To,
           dd.Tk2_To,
           dd.Tk3_To,
           dd.Tk4_To,
           dd.Tk5_To,
           dd.Tk6_To,
           dd.Tk7_To,
           dd.Tk8_To,
           dd.Tk9_To,
           dd.Tk10_To,
           dd.Map_Type,
           dd.Tk1_Val,
           dd.Tk2_Val,
           dd.Tk3_Val,
           dd.Tk4_Val,
           dd.Tk5_Val,
           dd.Tk6_Val,
           dd.Tk7_Val,
           dd.Tk8_Val,
           dd.Tk9_Val,
           dd.Tk10_Val,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Fr_Fringe_Mapping_Id = dd.Fr_Fringe_Mapping_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Fr_Fringe_Rule_Id, 0) != ISNULL(dd.Fr_Fringe_Rule_Id, 0)
              OR ISNULL(id.Fr_Fringe_Type_Id, 0) != ISNULL(dd.Fr_Fringe_Type_Id, 0)
              OR ISNULL(id.Day_Keys, '') != ISNULL(dd.Day_Keys, '')
              OR ISNULL(id.Tk1_From, '') != ISNULL(dd.Tk1_From, '')
              OR ISNULL(id.Tk2_From, '') != ISNULL(dd.Tk2_From, '')
              OR ISNULL(id.Tk3_From, '') != ISNULL(dd.Tk3_From, '')
              OR ISNULL(id.Tk4_From, '') != ISNULL(dd.Tk4_From, '')
              OR ISNULL(id.Tk5_From, '') != ISNULL(dd.Tk5_From, '')
              OR ISNULL(id.Tk6_From, '') != ISNULL(dd.Tk6_From, '')
              OR ISNULL(id.Tk7_From, '') != ISNULL(dd.Tk7_From, '')
              OR ISNULL(id.Tk8_From, '') != ISNULL(dd.Tk8_From, '')
              OR ISNULL(id.Tk9_From, '') != ISNULL(dd.Tk9_From, '')
              OR ISNULL(id.Tk10_From, '') != ISNULL(dd.Tk10_From, '')
              OR ISNULL(id.Tk1_To, '') != ISNULL(dd.Tk1_To, '')
              OR ISNULL(id.Tk2_To, '') != ISNULL(dd.Tk2_To, '')
              OR ISNULL(id.Tk3_To, '') != ISNULL(dd.Tk3_To, '')
              OR ISNULL(id.Tk4_To, '') != ISNULL(dd.Tk4_To, '')
              OR ISNULL(id.Tk5_To, '') != ISNULL(dd.Tk5_To, '')
              OR ISNULL(id.Tk6_To, '') != ISNULL(dd.Tk6_To, '')
              OR ISNULL(id.Tk7_To, '') != ISNULL(dd.Tk7_To, '')
              OR ISNULL(id.Tk8_To, '') != ISNULL(dd.Tk8_To, '')
              OR ISNULL(id.Tk9_To, '') != ISNULL(dd.Tk9_To, '')
              OR ISNULL(id.Tk10_To, '') != ISNULL(dd.Tk10_To, '')
              OR ISNULL(id.Map_Type, '') != ISNULL(dd.Map_Type, '')
              OR ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
              OR ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
              OR ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
              OR ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
              OR ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
              OR ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
              OR ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
              OR ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
              OR ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
              OR ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO