CREATE TABLE [CapsPay].[Hg_Rule_Long_Day_Detail]
(
[Rule_Long_Day_Detail_Id] [int] NOT NULL IDENTITY(58, 1) NOT FOR REPLICATION,
[Rule_Long_Day_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Band_Num] [int] NULL,
[Intervals] [int] NULL,
[Length_Mins] [int] NULL,
[Day_5_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_5_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_6_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_6_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_7_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_7_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hol_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hol_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Rule_Long_Day_Detail] ADD CONSTRAINT [PK_Hg_Rule_Long_Day_Detail] PRIMARY KEY CLUSTERED  ([Rule_Long_Day_Detail_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Rule_Long_Day_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rule_Long_Day_Detail_Rule_Long_Day_Id_Hg_Rule_Long_Day] FOREIGN KEY ([Rule_Long_Day_Id]) REFERENCES [CapsPay].[Hg_Rule_Long_Day] ([Rule_Long_Day_Id])
GO
