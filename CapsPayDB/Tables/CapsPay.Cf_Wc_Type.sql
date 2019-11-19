CREATE TABLE [CapsPay].[Cf_Wc_Type](
	[Wc_Type_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Wc_Type] [varchar](20) NULL,
	[Description] [varchar] (40) NULL,
	[Is_Monopolistic] [bit] NULL CONSTRAINT [DF__Cf_Wc_Typ__Is_Mo__234ED775] DEFAULT ((0)),
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
 CONSTRAINT [PK_Cf_Wc_Type] PRIMARY KEY CLUSTERED 
(
	[Wc_Type_Id] ASC
)
) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX cf_wc_type_idx ON [CapsPay].[Cf_Wc_Type] ([Wc_Type], [Is_Deleted]);
