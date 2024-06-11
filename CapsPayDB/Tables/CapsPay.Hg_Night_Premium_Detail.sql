CREATE TABLE [CapsPay].[Hg_Night_Premium_Detail]
(
[Night_Premium_Detail_Id] [int] NOT NULL IDENTITY(45, 1) NOT FOR REPLICATION,
[Night_Premium_Id] [int] NULL,
[Called_To_Work_Begin] [decimal] (9, 2) NULL,
[Called_To_Work_End] [decimal] (9, 2) NULL,
[Work_Day_Start_Begin] [decimal] (9, 2) NULL,
[Work_Day_Start_End] [decimal] (9, 2) NULL,
[Premium_Percentage] [decimal] (9, 2) NULL,
[Is_Pay_On_1X_Only] [bit] NULL,
[Is_Pay_At_1X_Only] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Is_Pay_At_1X_Only] DEFAULT ((0)),
[Is_Pay_Worked_Only] [bit] NULL,
[Is_Pay_On_Gold_Time] [bit] NULL,
[Max_Hourly_Rate] [decimal] (16, 6) NULL,
[Is_Incl_Travel_Am] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Is_Incl_Travel_Am] DEFAULT ((0)),
[Is_Incl_Travel_Pm] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Is_Incl_Travel_Pm] DEFAULT ((0)),
[Is_Incl_Mkup_Am] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Incl_Mkup_Am] DEFAULT ((0)),
[Is_Incl_Mkup_Pm] [bit] NULL CONSTRAINT [DF_Hg_Night_Premium_Detail_Incl_Mkup_Pm] DEFAULT ((0)),
[Effective_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Night_Premium_Detail] PRIMARY KEY CLUSTERED 
(
	[Night_Premium_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Night_Premium_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Detail_Night_Premium_Id_Hg_Night_Premium] FOREIGN KEY ([Night_Premium_Id]) REFERENCES [CapsPay].[Hg_Night_Premium] ([Night_Premium_Id])
GO
