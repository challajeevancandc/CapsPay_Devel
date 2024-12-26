CREATE TABLE [CapsPay].[Rp_Acaquery]
(
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gender] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Date_Of_Birth] [date] NULL,
[Zip] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ssn] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Parent_Client_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Occ_Description] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Ind] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phbp_Ind] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wk_End_Date] [date] NULL,
[Actual_Work_Hours] [decimal] (9, 2) NULL,
[Rate_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Units] [decimal] (9, 2) NULL,
[Work_Start_Date] [date] NULL,
[Work_End_Date] [date] NULL,
[Location] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rp_Acaquery_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Acaquery] ADD CONSTRAINT [PK_Rp_Acaquery] PRIMARY KEY CLUSTERED  ([Rp_Acaquery_Id]) ON [PRIMARY]
GO
