CREATE TABLE [CapsPay].[Cl_Client_Ot_Prem_Mult]
(
[Client_Ot_Prem_Mult_Id] [smallint] NOT NULL IDENTITY(27, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Ot_Premium_Based_On] [int] NULL,
[G_Mult] [int] NULL,
[Ot_Prem_Mult] [int] NULL,
[Ot_Prem_Mult_Dec] [decimal] (9, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Ot_Prem_Mult] PRIMARY KEY CLUSTERED 
(
	[Client_Ot_Prem_Mult_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Ot_Prem_Mult] )
--)
--GO
ALTER TABLE [CapsPay].[Cl_Client_Ot_Prem_Mult] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Ot_Prem_Mult_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
