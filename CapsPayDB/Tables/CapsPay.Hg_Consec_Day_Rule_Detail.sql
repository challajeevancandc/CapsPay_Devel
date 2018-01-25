CREATE TABLE [CapsPay].[Hg_Consec_Day_Rule_Detail]
(
[Hg_Consec_Day_Rule_Detail_Id] [int] NOT NULL IDENTITY(1069, 1) NOT FOR REPLICATION,
[Hg_Consec_Day_Rule_Id] [int] NULL,
[Consec_Day_Pay_Band_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Day_Type] [int] NULL,
[Is_Counts_To_Consec] [bit] NULL,
[Is_Counts_To_Workweek] [bit] NULL,
[Is_Counts_To_2_Consec_Idle] [bit] NULL,
[Is_Include_In_Wkly_Ot_Total] [bit] NULL,
[Is_Include_Day_In_Wkly_Guar] [bit] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Detail_Is_Include_Day_In_Wkly_Guar] DEFAULT ((0)),
[Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Rate_Src] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Hours] [decimal] (9, 2) NULL,
[Ot_Premium] [decimal] (8, 6) NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Detail_Ot_Premium] DEFAULT ((0.000000)),
[Pension_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pension_Hours] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Detail] ADD CONSTRAINT [PK_Hg_Consec_Day_Rule_Detail] PRIMARY KEY CLUSTERED  ([Hg_Consec_Day_Rule_Detail_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Detail_Consec_Day_Pay_Band_Id_Hg_Consec_Day_Pay_Band] FOREIGN KEY ([Consec_Day_Pay_Band_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Pay_Band] ([Consec_Day_Pay_Band_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Detail_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule] FOREIGN KEY ([Hg_Consec_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Rule] ([Hg_Consec_Day_Rule_Id])
GO
