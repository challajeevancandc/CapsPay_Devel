CREATE TABLE [CapsPay].[Sys_User_Crypto_AES_Details](
	[Sys_User_Crypto_AES_Details_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Key_Value][VARCHAR] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Key_Salt] [VARCHAR] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Security_User_Id] [int] CONSTRAINT [DF_Sys_User_Crypto_AES_Details_Security_User_Id] DEFAULT NULL,
	[Is_Deleted] [BIT] NOT NULL CONSTRAINT [DF_Sys_User_Crypto_AES_Details_Is_Deleted] DEFAULT ((0)),
	[Created_On] [DATETIME] NULL
 )ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sys_User_Crypto_AES_Details] ADD CONSTRAINT [PK_Sys_User_Crypto_AES_Details] PRIMARY KEY CLUSTERED ([Sys_User_Crypto_AES_Details_Id]) ON [PRIMARY]
GO
