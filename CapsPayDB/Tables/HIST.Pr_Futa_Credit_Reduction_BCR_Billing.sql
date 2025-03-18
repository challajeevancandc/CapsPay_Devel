SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [HIST].[Pr_Futa_Credit_Reduction_BCR_Billing](	
	[Futa_Credit_Reduction_BCR_Billing_Id] [smallint] NOT NULL,
	[State] [varchar] (2) NULL,
	[Year] [int] NULL,
	[Rate] [decimal] (16, 6) NULL,
	[Effective_Date] [date] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL ,
	[Created_On] [datetime] NOT NULL,
	[Created_By] [int] NOT NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Valid_From] [datetime2](7) NOT NULL,
	[Valid_To] [datetime2](7) NOT NULL
) ON [PRIMARY]
GO