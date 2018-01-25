CREATE TABLE [CapsPay].[Cc_Benefit_Group]
(
[Benefit_Group_Id] [tinyint] NOT NULL IDENTITY(6, 1) NOT FOR REPLICATION,
[Benefit_Group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (90) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Benefit_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Benefit_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Benefit_Group] ADD CONSTRAINT [PK_Cc_Benefit_Group] PRIMARY KEY CLUSTERED  ([Benefit_Group_Id]) ON [PRIMARY]
GO
