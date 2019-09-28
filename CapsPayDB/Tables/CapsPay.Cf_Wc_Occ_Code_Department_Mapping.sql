CREATE TABLE [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping](
	[Wc_Occ_Code_Department_Mapping_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Occ_Code] [varchar](20) NULL,
	[Description] [varchar] (255) NULL,
	[Wc_Department_Type_Id] [bigint] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
 CONSTRAINT [PK_Cf_Wc_Occ_Code_Department_Mapping] PRIMARY KEY CLUSTERED 
(
	[Wc_Occ_Code_Department_Mapping_Id] ASC
)
) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX IX_Cf_Wc_Occ_Code_Department_Mapping ON [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping] ([Occ_Code], [Wc_Department_Type_Id], [Is_Deleted]);



