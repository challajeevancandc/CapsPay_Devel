CREATE TABLE [CapsPay].[Cl_Project_Benefit_Grp]
(
[Project_Benefit_Grp_Id] [int] NOT NULL IDENTITY(63855, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Benefit_Group_Id] [tinyint] NULL,
[Benefit_Grp_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Picture_Length] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Other_Rate] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Project_Benefit_Grp_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Project_Benefit_Grp_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Benefit_Sub_Project_Id] [tinyint] NULL,
[Benefit_Project_Id] [tinyint] NULL,
[Sag_Xml_Contract_Type_Id] [int] NULL,
[Signatory_Name] [VARCHAR](90) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cl_Project_Benefit_Grp] PRIMARY KEY CLUSTERED
(
	[Project_Benefit_Grp_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Benefit_Grp])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Benefit_Grp_Project_Id_Is_Deleted] ON [CapsPay].[Cl_Project_Benefit_Grp] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Benefit_Group_Id_Cc_Benefit_Group] FOREIGN KEY ([Benefit_Group_Id]) REFERENCES [CapsPay].[Cc_Benefit_Group] ([Benefit_Group_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Benefit_Project_Id_Cl_Benefit_Project_Mapping] FOREIGN KEY ([Benefit_Project_Id]) REFERENCES [CapsPay].[Cl_Benefit_Project_Mapping] ([Benefit_Project_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Benefit_Sub_Project_Id_Cl_Benefit_Sub_Project_Mapping] FOREIGN KEY ([Benefit_Sub_Project_Id]) REFERENCES [CapsPay].[Cl_Benefit_Sub_Project_Mapping] ([Benefit_Sub_Project_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
