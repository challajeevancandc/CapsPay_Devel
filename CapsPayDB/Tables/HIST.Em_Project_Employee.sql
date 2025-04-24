SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [HIST].[Em_Project_Employee](
	[Project_Employee_Id] [int] NULL,
	[Project_Id] [int] NULL,
	[Employee_Id] [int] NULL,
	[Contract_Id] [int] NULL,
	[Union_Contract_Id] [int] NULL,
	[Schedule_Id] [int] NULL,
	[Hire_Location_Id] [smallint] NULL,
	[Wcomp_Type_Code] [varchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_On_Producer_Week] [bit] NULL,
	[Is_Overtime_Exempt] [bit] NULL,
	[Is_Restrict_To_8_Per_Day] [bit] NULL,
	[Is_Allow_Pay_Below_Scale] [bit] NULL,
	[Accrual_Paid_Unworked_Hol] [decimal](9, 2) NULL,
	[Card_Number] [varchar](25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_Active] [bit] NULL,
	[Is_Pay_Expense_Sep_Check] [bit] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Department_Id] [tinyint] NULL,
	[Source] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Notes] [varchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_Pay_To_Agent] [bit] NULL,
	[Agent_Id] [int] NULL,
	[Agent_Num] [varchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_Draft] [bit] NULL,
	[Record_Inserted_Date] [datetime] NOT NULL CONSTRAINT [DF_Em_Project_Employee_Record_Inserted_Date]  DEFAULT (getdate()),
	[Temp_Id] [int]
) ON [PRIMARY]
GO
