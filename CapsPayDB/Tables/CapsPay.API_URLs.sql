CREATE TABLE [CapsPay].[API_URLs]
(
[API_URL_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[URL] [varchar] (1000) CONSTRAINT [DF_API_URLs_URL] DEFAULT NULL,
[Description] [varchar] (1500) CONSTRAINT [DF_API_URLs_Description] DEFAULT NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_API_URLs_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] CONSTRAINT [DF_API_URLs_Created_On] DEFAULT NULL,
[Created_By] [int] NULL CONSTRAINT [DF_API_URLs_Created_By] DEFAULT ((0)),
[Updated_On] [datetime] CONSTRAINT [DF_API_URLs_Updated_On] DEFAULT NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_API_URLs_Updated_By] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_API_URLs] PRIMARY KEY CLUSTERED 
(
	[API_URL_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[API_URLs] )
--)
--GO

ALTER TABLE CapsPay.API_URLs ADD CONSTRAINT FK_API_URL_Id FOREIGN KEY(API_URL_Id) REFERENCES CapsPay.API_URLs(API_URL_Id);
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_API_URLs]
ON [CapsPay].[API_URLs]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.API_URLs
    (
        API_URL_Id,
        URL,
        Description,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By
    )
    SELECT dd.API_URL_Id,
           dd.URL,
           dd.Description,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.API_URL_Id = dd.API_URL_Id
    WHERE (
              ISNULL(id.URL, '') != ISNULL(dd.URL, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              
          );
END;
GO