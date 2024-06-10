CREATE TABLE [CapsPay].[Eo_Eor_Employee_Emergency_Contact]
(
[Eor_Employee_Emergency_Contact_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Emergency_Contact_Name] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Mobile_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Relationship] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Emergency_Contact_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Emergency_Contact_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Last_Payroll_Input_Id] [bigint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Eo_Eor_Employee_Emergency_Contact] PRIMARY KEY CLUSTERED
(
	[Eor_Employee_Emergency_Contact_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Emergency_Contact])
--)
--GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Emergency_Contact] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Emergency_Contact_Eor_Employee_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Emergency_Contact_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Emergency_Contact] ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO

