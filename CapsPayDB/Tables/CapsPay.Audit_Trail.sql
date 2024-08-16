CREATE TABLE [CapsPay].[Audit_Trail]
(
[Audit_ID] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Table_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[PrimaryKey_Field] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[PrimaryKey_Value] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Field_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Old_Value] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[New_Value] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Updated_Date] [datetime] NULL CONSTRAINT [DF__Audit_Tra__Updat__053E864A] DEFAULT (getdate()),
[User_Id] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Audit_Trail] ADD CONSTRAINT [PK__Audit_Trail] PRIMARY KEY CLUSTERED  ([Audit_ID]) ON [PRIMARY]
GO
