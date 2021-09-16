CREATE TABLE [CapsPay].[Ax_Office]
(
[Office_Id] [tinyint] NOT NULL IDENTITY(11, 1) NOT FOR REPLICATION,
[Process_Center_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_City] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Office_Abrev] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fax] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Virtual_Office] [bit] NULL,
[Mail_Server] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Memo] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Id] [tinyint] null
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Office] ADD CONSTRAINT [PK_Ax_Office] PRIMARY KEY CLUSTERED  ([Office_Id]) ON [PRIMARY]
GO
