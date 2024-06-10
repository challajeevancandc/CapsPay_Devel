CREATE TABLE [CapsPay].[Cf_Fee_Wcomp]
(
[Fee_Wcomp_Id] [int] NOT NULL IDENTITY(545, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Fee_Type_Id] [int] NULL,
[Client_Id] [int] NULL,
[Work_Comp_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Wcomp_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Wcomp_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [INT] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Fee_Wcomp] PRIMARY KEY CLUSTERED 
(
	[Fee_Wcomp_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Fee_Wcomp] )
--)
--GO
ALTER TABLE [CapsPay].[Cf_Fee_Wcomp] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Wcomp_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Wcomp] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Wcomp_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Wcomp] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Wcomp_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
