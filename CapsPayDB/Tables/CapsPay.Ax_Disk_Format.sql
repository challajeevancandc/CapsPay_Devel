CREATE TABLE [CapsPay].[Ax_Disk_Format]
(
[Disk_Format_Id] [smallint] NOT NULL IDENTITY(45, 1) NOT FOR REPLICATION,
[Disk_Format] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Am_Customer_Num] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Disk_Format] ADD CONSTRAINT [PK_Ax_Disk_Format] PRIMARY KEY CLUSTERED  ([Disk_Format_Id]) ON [PRIMARY]
GO
