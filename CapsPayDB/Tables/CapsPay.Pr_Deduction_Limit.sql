CREATE TABLE [CapsPay].[Pr_Deduction_Limit]
(
[Deduction_Limit_Id] [tinyint] NOT NULL IDENTITY(15, 1) NOT FOR REPLICATION,
[Symmetry_Tax_Id] [int] NULL,
[Year] [int] NULL,
[Ytd_Limit] [decimal] (16, 2) NULL,
[Min_Age_For_Top_Up] [int] NULL,
[Top_Up_Limit] [decimal] (16, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Deduction_Limit] ADD CONSTRAINT [PK_Pr_Deduction_Limit] PRIMARY KEY CLUSTERED  ([Deduction_Limit_Id]) ON [PRIMARY]
GO
