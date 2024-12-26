CREATE TABLE [CapsPay].[Su_Paytype_Mapping]
(
[Gross_Mapping_Id] [int] NOT NULL IDENTITY(858, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Htg_Pay_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Type_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [int] NULL CONSTRAINT [DF_Su_Paytype_Mapping_Sort_Order] DEFAULT ((0)),
[Meal_Penalty] [smallint] NULL,
[G_Mult] [decimal] (12, 6) NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Compable] [bit] NULL,
[Is_Billable] [bit] NULL,
[Is_Holidayable] [bit] NULL,
[Is_Vacationable] [bit] NULL,
[Is_Taxable] [bit] NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Incl_Gold_Hrs_In_Weekly_Gty] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Not_Null_Count] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Paytype_Mapping] PRIMARY KEY CLUSTERED
(
	[Gross_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Paytype_Mapping])
--)
--GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
