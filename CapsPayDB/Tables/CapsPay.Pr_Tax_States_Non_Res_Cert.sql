CREATE TABLE [CapsPay].[Pr_Tax_States_Non_Res_Cert]
(
[Tax_State_Non_Res_Cert_Id] [smallint] NOT NULL IDENTITY(120, 1) NOT FOR REPLICATION,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Res_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Non_Res_Cert_Is_Deleted] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_States_Non_Res_Cert] ADD CONSTRAINT [PK_Pr_Tax_States_Non_Res_Cert] PRIMARY KEY CLUSTERED  ([Tax_State_Non_Res_Cert_Id]) ON [PRIMARY]
GO
