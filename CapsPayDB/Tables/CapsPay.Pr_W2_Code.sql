CREATE TABLE [CapsPay].[Pr_W2_Code](
	[W2_Code_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[W2_Code] [varchar](2) NULL,
	[Description] [varchar] (100) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
 CONSTRAINT [PK_W2_Code_Id] PRIMARY KEY CLUSTERED 
(
	[W2_Code_Id] ASC
)
) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX Pr_W2_Code_idx ON [CapsPay].[Pr_W2_Code] ([W2_Code], [Is_Deleted]);
