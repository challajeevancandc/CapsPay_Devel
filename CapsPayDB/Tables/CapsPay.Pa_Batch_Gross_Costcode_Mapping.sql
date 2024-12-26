CREATE TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping]
(
[Batch_Gross_Costcode_Mapping_Id] [int] NOT NULL IDENTITY(737, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Htg_Pay_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[G_Mult] [int] NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[Not_Null_Count] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pa_Batch_Gross_Costcode_Mapping] PRIMARY KEY CLUSTERED
(
	[Batch_Gross_Costcode_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pa_Batch_Gross_Costcode_Mapping])
--)
--GO
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Gross_Costcode_Mapping_Batch_Id_Is_Deleted_Contract_Id_Union_Contract_Id_Schedule_Id_Schedule_Occupation_Id_G_Mult] ON [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] ([Batch_Id], [Is_Deleted], [Contract_Id], [Union_Contract_Id], [Schedule_Id], [Schedule_Occupation_Id], [G_Mult]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
