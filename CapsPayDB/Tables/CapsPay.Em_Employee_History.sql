SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [CapsPay].[Em_Employee_History](
	[Employee_History_Id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Employee_Id] [INT] NOT NULL,
	[Client_Id] [INT] NULL,
	[Last_Name] [VARCHAR](50) NULL,
	[First_Name] [VARCHAR](50) NULL,
	[Ssn] [VARCHAR](20) NULL,
	[Wcomp_Type_Code] [VARCHAR](15) NULL,
	[Am_Employee_Num] [VARCHAR](15) NULL,
	[Email] [VARCHAR](100) NULL,
	[Suta_State] [VARCHAR](2) NULL,
	[Is_Corp_Ind] [BIT] NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	[Eor_Employee_Id] [INT] NULL,
	[Source] [VARCHAR](50) NULL,
	[Is_Draft] [BIT] NULL CONSTRAINT [DF_Em_Employee_History_Is_Draft] DEFAULT(0)
) ON [PRIMARY]

GO
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Em_Employee_History] ADD CONSTRAINT [PK_Em_Employee_History] PRIMARY KEY CLUSTERED  ([Employee_History_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_History_Ssn_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Em_Employee_History] ([Ssn], [Is_Deleted],[Last_Name], [First_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_History_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Em_Employee_History] ([Is_Deleted],[Last_Name], [First_Name]) INCLUDE ([Ssn]) ON [PRIMARY]
GO
SET ANSI_PADDING OFF
GO


