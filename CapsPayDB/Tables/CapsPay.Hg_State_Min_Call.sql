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


 