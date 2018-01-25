CREATE TABLE [CapsPay].[Pr_Deduction_Class]
(
[Deduction_Class_Id] [tinyint] NOT NULL IDENTITY(13, 1) NOT FOR REPLICATION,
[Symmetry_Tax_Id] [int] NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Class_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Deduction_Class_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Deduction_Class] ADD CONSTRAINT [PK_Pr_Deduction_Class] PRIMARY KEY CLUSTERED  ([Deduction_Class_Id]) ON [PRIMARY]
GO
