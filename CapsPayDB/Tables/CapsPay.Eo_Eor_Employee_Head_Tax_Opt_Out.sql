CREATE TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out]
(
[Eor_Employee_Head_Tax_Opt_Out_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Tax_Non_Symmetry_Id] [smallint] NULL,
[Eor_Employee_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Notes] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Eo_Eor_Em__Notes__1BECE178] DEFAULT (NULL),
[Updated_On] [datetime] NULL CONSTRAINT [DF__Eo_Eor_Em__Updat__1CE105B1] DEFAULT (getdate()),
[Created_On] [datetime] NULL CONSTRAINT [DF__Eo_Eor_Em__Creat__1DD529EA] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Eo_Eor_Em__Is_De__1EC94E23] DEFAULT ((0)),
[InActive] [BIT] NOT NULL CONSTRAINT [DF__Eo_Eor_Employee_Head_Tax_Opt_Out_InActive] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_Head_Tax_Opt_Out] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Head_Tax_Opt_Out_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Head_Tax_Opt_Out] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out] ADD CONSTRAINT [PK_Eo_Eor_Employee_Head_Tax_Opt_Out] PRIMARY KEY CLUSTERED  ([Eor_Employee_Head_Tax_Opt_Out_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out] ADD CONSTRAINT [FK_Eo_Eor_Employee_Head_Tax_Opt_Out_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out] ADD CONSTRAINT [FK_Eo_Eor_Employee_Head_Tax_Opt_Out_Tax_Non_Symmetry_Id_Pr_Tax_Non_Symmetry] FOREIGN KEY ([Tax_Non_Symmetry_Id]) REFERENCES [CapsPay].[Pr_Tax_Non_Symmetry] ([Tax_Non_Symmetry_Id])
GO
