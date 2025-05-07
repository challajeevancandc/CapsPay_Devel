SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [HIST].[Em_Employee](
	[Employee_Id] [int] NULL,
	[Client_Id] [int] NULL,
	[Last_Name] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[First_Name] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ssn] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Wcomp_Type_Code] [varchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Am_Employee_Num] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Email] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Suta_State] [varchar](2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_Corp_Ind] [bit] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Eor_Employee_Id] [int] NULL,
	[Source] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_Draft] [bit] NULL,
	[Client_Employee_Alternate_Id] [int] NULL,
	[Record_Inserted_Date] [datetime] NOT NULL CONSTRAINT [DF_Em_Employee_Record_Inserted_Date]  DEFAULT (getdate())
) ON [PRIMARY]
GO
