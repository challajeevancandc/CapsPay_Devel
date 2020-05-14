SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE CapsPay.Ps_Payment_Status (
	[Payment_Status_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Payment_Status_Type] [varchar](20) NULL,
	[Short_Description] [varchar](30) NULL,
	[Description] [varchar](50) NULL,
	[Sort_Order] INT NULL,
	[Is_Deleted] [bit] NULL,
	[Created_On] [datetime] NULL,
	[Created_By] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Update_Count] [int] NULL
 CONSTRAINT [PK_Ps_Payment_Status] PRIMARY KEY CLUSTERED 
(
	[Payment_Status_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO


