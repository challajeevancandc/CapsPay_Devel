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

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_User_Crypto_AES_Details]
ON [CapsPay].[Sys_User_Crypto_AES_Details]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_User_Crypto_AES_Details (Sys_User_Crypto_AES_Details_Id,
                                                                           Key_Value,
                                                                           Key_Salt,
                                                                           Security_User_Id,
                                                                           Is_Deleted,
                                                                           Created_On)
    SELECT      dd.Sys_User_Crypto_AES_Details_Id,
                dd.Key_Value,
                dd.Key_Salt,
                dd.Security_User_Id,
                dd.Is_Deleted,
                dd.Created_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Sys_User_Crypto_AES_Details_Id = dd.Sys_User_Crypto_AES_Details_Id
     WHERE      (   ISNULL(id.Key_Value, '') != ISNULL(dd.Key_Value, '')
               OR   ISNULL(id.Key_Salt, '') != ISNULL(dd.Key_Salt, '')
               OR   ISNULL(id.Security_User_Id, 0) != ISNULL(dd.Security_User_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, ''));
END;

GO
SET ANSI_NULLS ON;
GO