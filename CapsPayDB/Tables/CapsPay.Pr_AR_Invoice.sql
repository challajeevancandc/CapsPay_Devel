CREATE TABLE [CapsPay].[Pr_AR_Invoice]
(
[AR_Invoice_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Am_Customer_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Am_Customer_Num] DEFAULT (''),
[CC_ProdCo] [bigint] NULL,
[CC_Project] [bigint] NULL,
[Client_Id] [int] NULL,
[Client_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Client_Name] DEFAULT (''),
[Client_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Client_Type] DEFAULT (''),
[Credit_Terms] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Credit_Terms] DEFAULT (''),
[Eor_Id] [tinyint] NULL,
[Invoice_Id] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Invoice_Num] [bigint] NULL,
[Item_Description] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Item_Description] DEFAULT (''),
[Item_Amount] [decimal] (18, 2) NOT NULL CONSTRAINT [PR_AR_Invoice_Item_Amount] DEFAULT ((0)),
[Pay_Date] [datetime] NULL,
[Project_Id] [int] NULL,
[Proj_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Proj_Name] DEFAULT (''),
[Created_On] [datetime] NOT NULL CONSTRAINT [PR_AR_Invoice_Created_On] DEFAULT (getdate()),
[Updated_On] [datetime] NOT NULL CONSTRAINT [PR_AR_Invoice_Updated_On] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [PR_AR_Invoice_Is_Deleted] DEFAULT ((0))
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_AR_Invoice] ADD CONSTRAINT [PK_PR_AR_Invoice] PRIMARY KEY CLUSTERED  ([AR_Invoice_Id]) ON [PRIMARY]
GO
