CREATE TABLE [CapsPay].[Zip_Codes]
(
[Zip_Code_Id] [smallint] NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
[Zip_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NOT NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Zip_Codes_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Zip_Codes_Created_On] DEFAULT ((GETDATE())),
[Created_By] [int] NOT NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Zip_Codes] PRIMARY KEY CLUSTERED
(
	[Zip_Code_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Zip_Codes] )
)
GO

ALTER TABLE [CapsPay].[Zip_Codes] WITH NOCHECK ADD CONSTRAINT [FK_Zip_Codes_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
GO