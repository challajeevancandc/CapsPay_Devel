CREATE TABLE [CapsPay].[Vi_Interface_Timecard_Deduction](
	[Interface_Timecard_Id] [bigint] IDENTITY(710214,1) NOT NULL,
	[Interface_Batch_Id] [bigint] NOT NULL,
	[Work_Address_1] [varchar](40) NULL,
	[Work_City] [varchar](30) NULL,
	[Work_State] [varchar](2) NOT NULL,
	[Work_Zip] [varchar](10) NULL,
	[Work_Country] [varchar](3) NULL,
	[Work_Start_Date] [date] NULL,
	[Work_End_Date] [date] NULL,
	[Week_Start_Date] [date] NULL,
	[Ssn] [varchar](10) NOT NULL,
	[Work_Department] [varchar](10) NOT NULL,
	[Work_Division] [varchar](10) NOT NULL,
	[Project_Gl] [varchar](12) NOT NULL,
	[Job_Gl] [varchar](12) NOT NULL,
	[Client_Prod_Job_Num] [bigint] NULL,
	[Union_Code] [varchar](10) NOT NULL,
	[Earnings_Code] [varchar](40) NOT NULL,
	[Performance_Type] [varchar](20) NOT NULL,
	[Contract_Name] [varchar](128) NOT NULL,
	[Contract_Id] [bigint] NOT NULL,
	[Worker_Comp_Type] [varchar](10) NOT NULL,
	[Paid_Rate] [decimal](20, 6) NOT NULL CONSTRAINT [DF__vi_interf__paid___0BF1AC99]  DEFAULT ((0.0000)),
	[Scale_Rate] [decimal](20, 6) NOT NULL CONSTRAINT [DF__vi_interf__scale__0CE5D199]  DEFAULT ((0.0000)),
	[Cost_Code] [varchar](20) NOT NULL,
	[Pay_Period] [varchar](2) NOT NULL,
	[Work_Units] [decimal](9, 2) NOT NULL,
	[Time_In] [decimal](9, 2) NULL,
	[Meal1_Out] [decimal](9, 2) NULL,
	[Meal1_In] [decimal](9, 2) NULL,
	[Meal2_Out] [decimal](9, 2) NULL,
	[Meal2_In] [decimal](9, 2) NULL,
	[Time_Out] [decimal](9, 2) NULL,
	[Num_100_Hrs] [decimal](9, 2) NULL,
	[Num_150_Hrs] [decimal](9, 2) NULL,
	[Num_200_Hrs] [decimal](9, 2) NULL,
	[Num_Oth_Hrs] [decimal](9, 2) NULL,
	[Oth_Multiplier] [decimal](5, 2) NULL,
	[Per_Diem_Amount] [decimal](20, 2) NULL,
	[Misc_Amount] [decimal](20, 2) NULL,
	[Status] [varchar](14) NULL,
	[Msg] [varchar](255) NULL,
	[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__vi_interf__Delet__0DD9F599]  DEFAULT ((0)),
	[Update_Count] [int] NOT NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Update_Count]  DEFAULT ((0)),
	[Created_On] [datetime] NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Created_On]  DEFAULT (getdate()),
	[Updated_On] [datetime] NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Updated_On]  DEFAULT (getdate()),
	[Updated_By] [int] NOT NULL,
	[Is_Deduction] [bit] NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Is_Deduction]  DEFAULT ((0)),
	[Timecard_Header_Id] [bigint] NULL,
PRIMARY KEY CLUSTERED 
(
	[Interface_Timecard_Id] ASC
)
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [CapsPay].[Vi_Interface_Timecard_Deduction]  WITH NOCHECK ADD  CONSTRAINT [Fk_vi_interface_timecard_deduction_Vi_Interface_Batch] FOREIGN KEY([Interface_Batch_Id])
REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO

ALTER TABLE [CapsPay].[Vi_Interface_Timecard_Deduction] CHECK CONSTRAINT [Fk_vi_interface_timecard_deduction_Vi_Interface_Batch]
GO
