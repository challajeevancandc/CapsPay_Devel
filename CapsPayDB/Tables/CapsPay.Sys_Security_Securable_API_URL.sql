CREATE TABLE [CapsPay].[Sys_Security_Securable_API_URL]
(
[Sys_Security_Securable_API_URL_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[API_URL_Id] [int] CONSTRAINT [DF_Sys_Security_Role_Securable_API_URL_API_URL_Id] DEFAULT NULL,
[Sys_Security_Securable_Id] [int]  CONSTRAINT [DF_Sys_Security_Securable_API_URL_Sys_Security_Securable_Id] DEFAULT NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sys_Security_Securable_API_URL_Is_Deleted] DEFAULT ((0)),

[Created_On] [datetime] CONSTRAINT [DF_Sys_Security_Securable_API_URL_Created_On] DEFAULT NULL,
[Created_By] [int] NULL CONSTRAINT [DF_Sys_Security_Securable_API_URL_Created_By] DEFAULT ((0)),
[Updated_On] [datetime] CONSTRAINT [DF_Sys_Security_Securable_API_URL_Updated_On] DEFAULT NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Sys_Security_Securable_API_URL_Updated_By] DEFAULT ((0))
)
GO
ALTER TABLE [CapsPay].[Sys_Security_Securable_API_URL] ADD CONSTRAINT [PK_Sys_Security_Securable_API_URL] PRIMARY KEY CLUSTERED  ([Sys_Security_Securable_API_URL_Id])
GO
ALTER TABLE CapsPay.Sys_Security_Securable_API_URL ADD CONSTRAINT FK_Sys_Security_Securable_Id FOREIGN KEY(Sys_Security_Securable_Id) REFERENCES CapsPay.Sys_Security_Securable(Security_Securable_Id);
GO
ALTER TABLE CapsPay.Sys_Security_Securable_Api_Url
  ADD CONSTRAINT UQ_Sys_Security_Securable_API_URL UNIQUE (api_url_id, sys_security_securable_id);
GO

