CREATE TABLE [CapsPay].[Pr_Tax_Limits]
(
[Tax_Limit_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Tax_Type_Id] [bigint] NULL,
[Tax_Limit_Amount] [decimal] (18, 2) NULL,
[Tax_Limit_Frequency] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NULL,
[City_Tax_Type_Id] [bigint] NULL,
[City_Tax_Rates] [decimal] (16, 6) NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
