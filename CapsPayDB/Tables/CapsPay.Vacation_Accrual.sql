CREATE TABLE [CapsPay].[Vacation_Accrual]
(
[Vacation_Accrual_Id] [INT] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [INT] NOT NULL,
[Wait_Period] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Wait_Period] DEFAULT ((0)),
[Band1_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band1_Duration] DEFAULT ((0)),
[Band1_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band1_Accrual_Hours] DEFAULT ((0)),
[Band1_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band1_Max_Accrual_Hours] DEFAULT ((0)),
[Band1_Accrual_Rate] DECIMAL(18,6),
[Band2_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band2_Duration] DEFAULT ((0)),
[Band2_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band2_Accrual_Hours] DEFAULT ((0)),
[Band2_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band2_Max_Accrual_Hours] DEFAULT ((0)),
[Band2_Accrual_Rate] DECIMAL(18,6),
[Band3_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band3_Duration] DEFAULT ((0)),
[Band3_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band3_Accrual_Hours] DEFAULT ((0)),
[Band3_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band3_Max_Accrual_Hours] DEFAULT ((0)),
[Band3_Accrual_Rate] DECIMAL(18,6) ,
[Band4_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band4_Duration] DEFAULT ((0)),
[Band4_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band4_Accrual_Hours] DEFAULT ((0)),
[Band4_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band4_Max_Accrual_Hours] DEFAULT ((0)),
[Band4_Accrual_Rate] DECIMAL(18,6) ,
[Band5_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band5_Duration] DEFAULT ((0)),
[Band5_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band5_Accrual_Hours] DEFAULT ((0)),
[Band5_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band5_Max_Accrual_Hours] DEFAULT ((0)),
[Band5_Accrual_Rate] DECIMAL(18,6) ,
[Is_Active] BIT  NOT NULL CONSTRAINT [DF_Vacation_Accrual_Is_Active] DEFAULT ((0)),
[Is_Deleted] [BIT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Is_Deleted] DEFAULT ((0)),
[Updated_By] [INT] NULL CONSTRAINT [DF_Vacation_Accrual_Updated_By] DEFAULT ((0)),
[Update_Count] [INT] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
Is_Override BIT  NOT NULL CONSTRAINT [DF_Vacation_Accrual_Is_Override] DEFAULT ((0)),
Band1_Override_Accrual_Rate DECIMAL(18,6),
Band2_Override_Accrual_Rate DECIMAL(18,6),
Band3_Override_Accrual_Rate DECIMAL(18,6),
Band4_Override_Accrual_Rate DECIMAL(18,6),
Band5_Override_Accrual_Rate DECIMAL(18,6)

 CONSTRAINT [PK_Vacation_Accrual] PRIMARY KEY CLUSTERED 
(
	[Vacation_Accrual_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Vacation_Accrual] )
)
GO

ALTER TABLE [CapsPay].[Vacation_Accrual] WITH NOCHECK ADD CONSTRAINT FK_Vacation_Accrual_Updated_By FOREIGN KEY (Updated_By) REFERENCES CapsPay.Sys_Security_User(Security_User_Id)
GO

