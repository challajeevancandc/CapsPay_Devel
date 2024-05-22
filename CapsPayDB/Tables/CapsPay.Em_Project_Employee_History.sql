SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO

CREATE TABLE [CapsPay].[Em_Project_Employee_History](
	[Project_Employee_History_Id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Project_Employee_Id] [INT] NOT NULL,
	[Project_Id] [INT] NULL,
	[Employee_Id] [INT] NULL,
	[Contract_Id] [INT] NULL,
	[Union_Contract_Id] [INT] NULL,
	[Schedule_Id] [INT] NULL,
	[Hire_Location_Id] [SMALLINT] NULL,
	[Wcomp_Type_Code] [VARCHAR](15) NULL,
	[Is_On_Producer_Week] [BIT] NULL,
	[Is_Overtime_Exempt] [BIT] NULL,
	[Is_Restrict_To_8_Per_Day] [BIT] NULL,
	[Is_Allow_Pay_Below_Scale] [BIT] NULL,
	[Accrual_Paid_Unworked_Hol] [DECIMAL](9, 2) NULL CONSTRAINT [DF_Em_Project_Employee__History_Accrual_Paid_Unworked_Hol] DEFAULT ((0.00)),
	[Card_Number] [VARCHAR](25) NULL,
	[Is_Active] [BIT] NULL CONSTRAINT [DF__Em_Projec__Is_Ac__21E90E3] DEFAULT ((1)),
	[Is_Pay_Expense_Sep_Check] [BIT] NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	[Department_Id] [TINYINT] NULL,
	[Source] [VARCHAR] (50) CONSTRAINT [DF_Em_Project_Employee__History_Source] DEFAULT (NULL),
    [Notes] [varchar](500) NULL,
    [Is_Pay_To_Agent] [bit] NULL,
    [Agent_Id] [int] NULL,
    [Agent_Num] [varchar] (10)  NULL,
	[Is_Draft] [bit] NULL CONSTRAINT [DF_Em_Project_Employee_History_Is_Draft] DEFAULT(0)
) ON [PRIMARY]

GO
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Em_Project_Employee_History] ADD CONSTRAINT [PK_Em_Project_Employee_History] PRIMARY KEY CLUSTERED  ([Project_Employee_History_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_History_Is_Deleted] ON [CapsPay].[Em_Project_Employee_History] ([Is_Deleted]) INCLUDE ([Project_Employee_Id]) ON [PRIMARY]
GO