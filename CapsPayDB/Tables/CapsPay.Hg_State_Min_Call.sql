CREATE TABLE [CapsPay].[Hg_State_Min_Call]
(
[State_Min_Call_Id] [smallint] NOT NULL IDENTITY(241, 1) NOT FOR REPLICATION,
[Union_Local_Id] [int] NOT NULL,
[State_Code] [varchar] (2)  NOT NULL,
[Location_Id] [smallint] NULL,
[Effective_Date] [date] NOT NULL,
[Min_Call] [decimal] (9, 2) NOT NULL CONSTRAINT DF_Hg_State_Min_Call_Min_Call DEFAULT((0.00)),
[Is_Active] [bit] NOT NULL CONSTRAINT DF_Hg_State_Min_Call_Is_Active DEFAULT((1)),
[Is_Deleted] [bit] NOT NULL CONSTRAINT DF_Hg_State_Min_Call_Is_Deleted DEFAULT((0)),
[Update_Count] [int] NULL,
[Updated_On] [datetime] NOT NULL CONSTRAINT DF_Hg_State_Min_Call_Updated_On DEFAULT((GETDATE())),
[Updated_By] [int] NOT NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_State_Min_Call] PRIMARY KEY CLUSTERED
(
	[State_Min_Call_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_State_Min_Call] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_State_Min_Call]
ON [CapsPay].[Hg_State_Min_Call]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_State_Min_Call
    (
        State_Min_Call_Id,
        Union_Local_Id,
        State_Code,
        Location_Id,
        Effective_Date,
        Min_Call,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.State_Min_Call_Id,
           dd.Union_Local_Id,
           dd.State_Code,
           dd.Location_Id,
           dd.Effective_Date,
           dd.Min_Call,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.State_Min_Call_Id = dd.State_Min_Call_Id
    WHERE (
              ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
              OR ISNULL(id.State_Code, '') != ISNULL(dd.State_Code, '')
              OR ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Min_Call, 0) != ISNULL(dd.Min_Call, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
ALTER TABLE [CapsPay].[Hg_State_Min_Call] WITH NOCHECK ADD CONSTRAINT [FK_Hg_State_Min_Call_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Hg_State_Min_Call] WITH NOCHECK ADD CONSTRAINT [FK_Hg_State_Min_Call_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO

--Indexes
CREATE NONCLUSTERED INDEX IX_Hg_State_Min_Call_Union_Local_Id_Is_Deleted_Is_Active_State_Code_Location_Id_Effective_Date ON CapsPay.Hg_State_Min_Call(Union_Local_Id,Is_Deleted,Is_Active,State_Code,Location_Id,Effective_Date) INCLUDE(Min_Call);
GO

CREATE NONCLUSTERED INDEX IX_Hg_State_Min_Call_Union_Local_Id_Is_Deleted_Is_Active_State_Code_Effective_Date ON CapsPay.Hg_State_Min_Call(Union_Local_Id,Is_Deleted,Is_Active,State_Code,Effective_Date) INCLUDE(Min_Call);
GO


 