CREATE TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping]
(
[Batch_Other_Pay_Costcode_Mapping_Id] [smallint] NOT NULL IDENTITY(76, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Other_Pay_Definition_Id] [smallint] NULL,
[Effective_Date] [date] NULL,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pa_Batch_Other_Pay_Costcode_Mapping] PRIMARY KEY CLUSTERED
(
	[Batch_Other_Pay_Costcode_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pa_Batch_Other_Pay_Costcode_Mapping])
--)
--GO
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Budget_Type_Id_Cl_Budget_Type] FOREIGN KEY ([Budget_Type_Id]) REFERENCES [CapsPay].[Cl_Budget_Type] ([Budget_Type_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Other_Pay_Definition_Id_As_Other_Pay_Definition] FOREIGN KEY ([Other_Pay_Definition_Id]) REFERENCES [CapsPay].[As_Other_Pay_Definition] ([Other_Pay_Definition_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
