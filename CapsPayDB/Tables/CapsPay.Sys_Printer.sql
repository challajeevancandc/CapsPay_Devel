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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Printer] PRIMARY KEY CLUSTERED
(
	[Printer_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Printer])
--)
--GO
ALTER TABLE [CapsPay].[Sys_Printer] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Printer_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
