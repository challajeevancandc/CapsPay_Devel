CREATE TABLE [CapsPay].[Cf_Wc_Department_Type]
(
	[Wc_Department_Type_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Department_Type] [varchar](40) NULL,
	[Description] [varchar] (100) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
 CONSTRAINT [PK_Cf_Wc_Department_Type] PRIMARY KEY CLUSTERED 
(
	[Wc_Department_Type_Id] ASC
)
) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX cf_wc_department_type_idx ON [CapsPay].[Cf_Wc_Department_Type] ([Department_Type], [Is_Deleted]);




