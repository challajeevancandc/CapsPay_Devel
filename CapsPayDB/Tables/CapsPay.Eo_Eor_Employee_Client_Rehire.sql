CREATE TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire]
(
[Eor_Employee_Client_Rehire_Id] [int] NOT NULL IDENTITY(2375, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Client_Id] [int] NULL,
[Rehire_Date] [date] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Client_Rehire_Is_Deleted] DEFAULT ((0)),
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Client_Hire_Date] [date] NULL,
[is_apply_sick_time] [bit] NOT NULL CONSTRAINT [DF__Eo_Eor_Em__is_ap__405F4C18] DEFAULT ((1)),
[Max_Accrual_Per_Year] [int] NOT NULL CONSTRAINT [DF__Eo_Eor_Em__Max_A__4247948A] DEFAULT ((0)),
[Client_Term_Date_1] [date] NULL CONSTRAINT [DF__Eo_Eor_Em__Clien__6B69A5AE] DEFAULT (NULL),
[Client_Term_Date_2] [date] NULL CONSTRAINT [DF__Eo_Eor_Em__Clien__6C5DC9E7] DEFAULT (NULL),
[Source] VARCHAR(20) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_Client_Rehire] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Client_Rehire_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Client_Rehire] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire] ADD CONSTRAINT [PK_Eo_Eor_Employee_Client_Rehire] PRIMARY KEY CLUSTERED  ([Eor_Employee_Client_Rehire_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Client_Rehire_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Client_Rehire] ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Client_Rehire_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Client_Rehire_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
