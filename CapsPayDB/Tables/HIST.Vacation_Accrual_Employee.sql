SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [HIST].[Vacation_Accrual_Employee](
	[Vacation_Accrual_Employee_Id] [int] NULL,
	[Eor_Employee_Id] [int]  NULL,
	[Client_Id] [int]  NULL,
	[Last_Paysheet_Id] [bigint]  NULL,
	[Hire_Date] [date]  NULL,
	[Worked_Hours] [decimal](18, 6) NULL,
	[Vacation_Accrued] [decimal](18, 6)  NULL,
	[Vacation_Taken] [decimal](18, 6)  NULL,
	[Paysheet_Hours] [decimal](18, 6)  NULL,
	[Paysheet_Accrued] [decimal](18, 6)  NULL,
	[Paysheet_Taken] [decimal](18, 6)  NULL,
	[Is_Eligible] [bit]  NULL,
	[Is_Deleted] [bit]  NULL,
	[Updated_By] [int]  NULL,
	[Updated_On] [datetime]  NULL,
	Is_Exclude_From_Calculation BIT NULL,
	Is_Front_Loaded BIT NULL,
	Front_Load_Hours DECIMAL(9,4) NULL, 
	Excess_Hours DECIMAL(18, 6) NULL,
	Is_Per_Pay_Period BIT NULL,
	Flat_Units DECIMAL(18,6) NULL,
	Work_Period INT NULL,
	[Record_Inserted_Date] [datetime] NOT NULL  CONSTRAINT [DF_Vacation_Accrual_Employee_Record_Inserted_Date]  DEFAULT (getdate()),
) ON [PRIMARY]
GO