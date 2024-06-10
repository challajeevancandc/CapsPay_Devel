CREATE TABLE [CapsPay].[Tc_Timecard_Punch]
(
[Timecard_Punch_Id] [bigint] NOT NULL IDENTITY(122226, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Project_Employee_Id] [int] NULL,
[Card_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Punch_Source] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Punch_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Punch_Date] [date] NULL,
[Punch_Time] [decimal] (9, 2) NULL,
[Punch_Datetime] [datetime] NULL,
[Is_Processed] [bit] NULL,
[Is_Deleted] [smallint] NULL,
[Updated_On] [datetime] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Tc_Timecard_Punch] PRIMARY KEY CLUSTERED
(
	[Timecard_Punch_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Tc_Timecard_Punch])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Punch_Project_Employee_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Punch] ([Project_Employee_Id], [Is_Deleted]) INCLUDE ([Punch_Date]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Punch] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Punch_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Punch] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Punch_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
