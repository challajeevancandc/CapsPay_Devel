CREATE TABLE [CapsPay].[Tc_Htg_Timecard_Log]
(
[Htg_Timecard_Log_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Timecard_Header_Id] [bigint] NULL,
[Process_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Process_Start_Time] [datetime] NULL,
[Created_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Htg_Timecard_Log] ADD CONSTRAINT [PK__Tc_Htg_Timecard_Log] PRIMARY KEY CLUSTERED  ([Htg_Timecard_Log_Id]) ON [PRIMARY]
GO
