CREATE TABLE [CapsPay].[Hg_Consec_Day_Pay_Band_Detail]
(
[Consec_Day_Pay_Band_Detail_Id] [int] NOT NULL IDENTITY(57, 1) NOT FOR REPLICATION,
[Consec_Day_Pay_Band_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Band_Num] [int] NULL,
[Band_Repeat_Count] [int] NULL CONSTRAINT [DF_Hg_Consec_Day_Pay_Band_Detail_Band_Repeat_Count] DEFAULT ((0)),
[Elapsed_Hrs] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Consec_Day_Pay_Band_Detail_Elapsed_Hrs] DEFAULT ((0.00)),
[From_Time] [decimal] (9, 2) NULL,
[To_Time] [decimal] (9, 2) NULL,
[Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Rate_Src] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Hours] [decimal] (9, 2) NULL,
[Pension_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pension_Hours] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Pay_Band_Detail] ADD CONSTRAINT [PK_Hg_Consec_Day_Pay_Band_Detail] PRIMARY KEY CLUSTERED  ([Consec_Day_Pay_Band_Detail_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Pay_Band_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Pay_Band_Detail_Consec_Day_Pay_Band_Id_Hg_Consec_Day_Pay_Band] FOREIGN KEY ([Consec_Day_Pay_Band_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Pay_Band] ([Consec_Day_Pay_Band_Id])
GO
