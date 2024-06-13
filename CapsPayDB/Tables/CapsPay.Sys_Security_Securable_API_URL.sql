CREATE TABLE [CapsPay].[Sys_Security_Securable_API_URL]
(
[Sys_Security_Securable_API_URL_Id] [INT] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[API_URL_Id] [INT] CONSTRAINT [DF_Sys_Security_Role_Securable_API_URL_API_URL_Id] DEFAULT NULL,
[Sys_Security_Securable_Id] [int]  CONSTRAINT [DF_Sys_Security_Securable_API_URL_Sys_Security_Securable_Id] DEFAULT NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sys_Security_Securable_API_URL_Is_Deleted] DEFAULT ((0)),

[Created_On] [datetime] CONSTRAINT [DF_Sys_Security_Securable_API_URL_Created_On] DEFAULT NULL,
[Created_By] [int] NULL CONSTRAINT [DF_Sys_Security_Securable_API_URL_Created_By] DEFAULT ((0)),
[Updated_On] [datetime] CONSTRAINT [DF_Sys_Security_Securable_API_URL_Updated_On] DEFAULT NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Sys_Security_Securable_API_URL_Updated_By] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Security_Securable_API_URL] PRIMARY KEY CLUSTERED
(
	[Sys_Security_Securable_API_URL_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_Securable_API_URL])
--)
--GO
ALTER TABLE CapsPay.Sys_Security_Securable_API_URL ADD CONSTRAINT FK_Sys_Security_Securable_Id FOREIGN KEY(Sys_Security_Securable_Id) REFERENCES CapsPay.Sys_Security_Securable(Security_Securable_Id);
GO
ALTER TABLE CapsPay.Sys_Security_Securable_Api_Url
  ADD CONSTRAINT UQ_Sys_Security_Securable_API_URL UNIQUE (api_url_id, sys_security_securable_id);
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Security_Securable_API_URL]
ON [CapsPay].[Sys_Security_Securable_API_URL]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Security_Securable_API_URL (Sys_Security_Securable_API_URL_Id,
                                                                              API_URL_Id,
                                                                              Sys_Security_Securable_Id,
                                                                              Is_Deleted,
                                                                              Created_On,
                                                                              Created_By,
                                                                              Updated_On,
                                                                              Updated_By)
    SELECT      dd.Sys_Security_Securable_API_URL_Id,
                dd.API_URL_Id,
                dd.Sys_Security_Securable_Id,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Sys_Security_Securable_API_URL_Id = dd.Sys_Security_Securable_API_URL_Id
     WHERE      (   ISNULL(id.API_URL_Id, 0) != ISNULL(dd.API_URL_Id, 0)
               OR   ISNULL(id.Sys_Security_Securable_Id, 0) != ISNULL(dd.Sys_Security_Securable_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO