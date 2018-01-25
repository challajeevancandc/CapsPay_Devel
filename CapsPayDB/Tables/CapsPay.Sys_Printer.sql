CREATE TABLE [CapsPay].[Sys_Printer]
(
[Printer_Id] [tinyint] NOT NULL IDENTITY(86, 1) NOT FOR REPLICATION,
[Printer_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Office_Id] [tinyint] NULL,
[Is_Report_Printer] [bit] NULL,
[Is_Check_Printer] [bit] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sys_Printer_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Printer] ADD CONSTRAINT [PK_Sys_Printer] PRIMARY KEY CLUSTERED  ([Printer_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_Printer] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Printer_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
