CREATE TABLE [CapsPay].[Pr_Futa_Credit_Reduction]
(
[Futa_Credit_Reduction_Id] [smallint] NOT NULL IDENTITY(44, 1) NOT FOR REPLICATION,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Year] [int] NULL,
[Rate] [decimal] (16, 6) NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_Effective_Date] DEFAULT ('2001-01-01'),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Futa_Credit_Reduction] ADD CONSTRAINT [PK_Pr_Futa_Credit_Reduction] PRIMARY KEY CLUSTERED  ([Futa_Credit_Reduction_Id]) ON [PRIMARY]
GO
