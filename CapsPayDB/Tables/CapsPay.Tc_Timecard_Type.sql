CREATE TABLE [CapsPay].[Tc_Timecard_Type]
(
[Timecard_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Created_By] [int] NULL,
[Updated_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Type] ADD CONSTRAINT [PK__Tc_Timec__D808A7D820B252BD] PRIMARY KEY CLUSTERED  ([Timecard_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Type_Is_Deleted] ON [CapsPay].[Tc_Timecard_Type] ([Is_Deleted]) INCLUDE ([Timecard_Type]) ON [PRIMARY]
GO
