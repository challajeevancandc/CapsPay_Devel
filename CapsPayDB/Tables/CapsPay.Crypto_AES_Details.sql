CREATE TABLE [CapsPay].[Crypto_AES_Details](
	[Crypto_AES_Details_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Key_Value] [VARCHAR](2000) NULL,
	[Key_Length] [INT] NULL,
	[Is_Deleted] [BIT] NULL,
	[Key_Salt] [VARCHAR](1000) NULL,
	[Created_On] [DATETIME] NULL
 )ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Crypto_AES_Details] ADD CONSTRAINT [PK_Crypto_AES_Details] PRIMARY KEY CLUSTERED ([Crypto_AES_Details_Id]) ON [PRIMARY]
GO
