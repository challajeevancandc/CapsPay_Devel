CREATE TABLE [CapsPay].[Sag_Xml_Contract_Type]
(
[Sag_Xml_Contract_Type_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Sag_Xml_Contract_Type_Name] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Updated_On] [datetime] NULL CONSTRAINT [DF__Sag_Xml_C__Updat__3BBA928C] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NOT NULL CONSTRAINT [DF__Sag_Xml_C__Updat__3CAEB6C5] DEFAULT ((0)),
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__Sag_Xml_C__Is_De__3DA2DAFE] DEFAULT ((0)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sag_Xml_Contract_Type] PRIMARY KEY CLUSTERED
(
	[Sag_Xml_Contract_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sag_Xml_Contract_Type])
)

) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sag_Xml_Contract_Type] ADD CONSTRAINT [PK_Sag_Xml_Contract_Type] PRIMARY KEY CLUSTERED  ([Sag_Xml_Contract_Type_Id]) ON [PRIMARY]
GO