SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
 
CREATE TABLE [CapsPay].[Aa_Bank_Info](
	[Bank_Info_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Bank_No] [varchar](10) NULL,
	[Bank_Name] [varchar](50) NULL,
	[Bank_Route] [varchar](9) NOT NULL,
	[ACH_Route] [varchar](9) NULL,
	[Branch_No] [varchar](10) NULL,
	[Addr_Line_1] [varchar](50) NULL,
	[Addr_Line_2] [varchar](50) NULL,
	[City] [varchar](50) NULL,
	[State] [varchar](15) NULL,
	[Zip] [varchar](10) NULL,
	[Country] [varchar](25) NULL,
	[Phone] [varchar](20) NULL,
	[FAX] [varchar](20) NULL,
	[e-mail] [varchar](100) NULL,
	[Contact_Name] [varchar](50) NULL,
	[Contact_Department] [varchar](30) NULL,
	[Description] [varchar](50) NULL,
	[Status] [varchar](2) NULL,
	[Is_Deleted] [bit] NULL,
	[Created_On] [datetime] NULL,
	[Created_By] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Update_Count] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Bank_Info] PRIMARY KEY CLUSTERED 
(
	[Bank_Info_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Bank_Info] )
--)
--GO




