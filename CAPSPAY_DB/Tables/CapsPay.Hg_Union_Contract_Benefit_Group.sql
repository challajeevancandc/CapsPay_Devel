CREATE TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group]
(
[Union_Contract_Benefit_Group_Id] [int] NOT NULL IDENTITY(1010, 1) NOT FOR REPLICATION,
[Union_Contract_Id] [int] NULL,
[Benefit_Group_Id] [tinyint] NULL,
[Effective_Date] [date] NULL,
[Union_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rate_Group] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Production_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Benefit_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Hg_Union_Contract_Benefit_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group] ADD CONSTRAINT [PK_Hg_Union_Contract_Benefit_Group] PRIMARY KEY CLUSTERED  ([Union_Contract_Benefit_Group_Id])
GO
