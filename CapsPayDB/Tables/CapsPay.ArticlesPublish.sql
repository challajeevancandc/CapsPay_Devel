CREATE TABLE CapsPay.ArticlesPublish
(ArticlesPublish_ID INT NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
 ArticlesPublish_Name VARCHAR(50) CONSTRAINT DF_ArticlesPublish_Name DEFAULT NULL
 ) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[ArticlesPublish] ADD CONSTRAINT [PK_ArticlesPublish] PRIMARY KEY CLUSTERED  ([ArticlesPublish_ID]) ON [PRIMARY]
GO