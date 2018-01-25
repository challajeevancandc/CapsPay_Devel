CREATE TABLE [CapsPay].[Hg_Change_Of_Day_Rule_Detail]
(
[Hg_Change_Of_Day_Rule_Detail_Id] [int] NOT NULL IDENTITY(28, 1) NOT FOR REPLICATION,
[Hg_Change_Of_Day_Rule_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Is_Change_Into] [bit] NULL,
[In_Time_Of_Day] [decimal] (9, 2) NULL,
[Elapsed_Hrs] [int] NULL,
[Elapsed_Hrs_Condition] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Affects_Current_Day] [bit] NULL,
[Process_Option] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Change_Out] [bit] NULL,
[Out_Time_Of_Day] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Change_Of_Day_Rule_Detail] ADD CONSTRAINT [PK_Hg_Change_Of_Day_Rule_Detail] PRIMARY KEY CLUSTERED  ([Hg_Change_Of_Day_Rule_Detail_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Change_Of_Day_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Change_Of_Day_Rule_Detail_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule] FOREIGN KEY ([Hg_Change_Of_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Change_Of_Day_Rule] ([Hg_Change_Of_Day_Rule_Id])
GO
