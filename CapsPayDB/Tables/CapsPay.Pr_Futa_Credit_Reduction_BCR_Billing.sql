CREATE TABLE [CapsPay].[Pr_Futa_Credit_Reduction_BCR_Billing]
(
[Futa_Credit_Reduction_BCR_Billing_Id] [smallint] NOT NULL IDENTITY(114, 1) NOT FOR REPLICATION,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Year] [int] NULL,
[Rate] [decimal] (16, 6) NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_BCR_Billing_Effective_Date] DEFAULT ('2001-01-01'),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_BCR_Billing_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_BCR_Billing_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_BCR_Billing_Created_On] DEFAULT (GETDATE()),
[Created_By] [int] NOT NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Futa_Credit_Reduction_BCR_Billing] PRIMARY KEY CLUSTERED
(
	[Futa_Credit_Reduction_BCR_Billing_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Futa_Credit_Reduction_BCR_Billing] )
)
GO
