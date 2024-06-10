CREATE TABLE [CapsPay].[Cl_Project_Payfreq_Override]
(
[Project_Payfreq_Override_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Pay_Freq] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Project_Payfreq_Override_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Project_Payfreq_Override] PRIMARY KEY CLUSTERED 
(
	[Project_Payfreq_Override_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Payfreq_Override] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Project_Payfreq_Override] ADD CONSTRAINT [PK_Cl_Project_Payfreq_Override] PRIMARY KEY CLUSTERED  ([Project_Payfreq_Override_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Cl_Project_Payfreq_Override] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Payfreq_Override_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
