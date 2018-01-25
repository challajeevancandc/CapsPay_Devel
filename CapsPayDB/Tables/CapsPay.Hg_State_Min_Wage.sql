CREATE TABLE [CapsPay].[Hg_State_Min_Wage]
(
[State_Min_Wage_Id] [smallint] NOT NULL IDENTITY(241, 1) NOT FOR REPLICATION,
[State_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NULL,
[Effective_Date] [date] NULL,
[Min_Wage] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_State_Min_Wage] ADD CONSTRAINT [PK_Hg_State_Min_Wage] PRIMARY KEY CLUSTERED  ([State_Min_Wage_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_State_Min_Wage] WITH NOCHECK ADD CONSTRAINT [FK_Hg_State_Min_Wage_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
