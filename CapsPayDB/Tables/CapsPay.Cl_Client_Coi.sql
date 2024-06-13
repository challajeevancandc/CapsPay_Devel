CREATE TABLE [CapsPay].[Cl_Client_Coi]
(
[Client_Coi_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Policy_Holder_Broker] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[GL_Expiration_Date] [date] NULL,
[Auto_Expiration_Date] [date] NULL,
[Umbrella_Expiration_Date] [date] NULL,
[Updated_On] [datetime] NULL CONSTRAINT [DF__Cl_Client__Updat__7E277467] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NOT NULL CONSTRAINT [DF__Cl_Client__Updat__7F1B98A0] DEFAULT ((0)),
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__Cl_Client__Is_De__000FBCD9] DEFAULT ((0)),
[GL_Expiration_Start_Date] [date] NULL,
[Auto_Expiration_Start_Date] [date] NULL,
[Umbrella_Expiration_Start_Date] [date] NULL,
[Is_GL_Expiration] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Coi_Is_GL_Expiration] DEFAULT ((0)),
[Is_Auto_Expiration] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Coi_Is_Auto_Expiration] DEFAULT ((0)),
[Is_Umbrella_Expiration] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Coi_Is_Umbrella_Expiration] DEFAULT ((0)),
[WComp_Expiration_Start_Date] [date] NULL,
[WComp_Expiration_End_Date] [date] NULL,
[Is_WComp_Expiration] [BIT] NOT NULL CONSTRAINT [DF_Cl_Client_Coi_Is_WComp_Expiration] DEFAULT ((0))
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Coi] PRIMARY KEY CLUSTERED 
(
	[Client_Coi_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Coi] )
--)
--GO
CREATE NONCLUSTERED INDEX ix_Cl_Client_Coi_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Coi ( Client_Id ASC  , Is_Deleted ASC )   ON [PRIMARY] 
GO
ALTER TABLE [CapsPay].[Cl_Client_Coi] ADD CONSTRAINT [FK_Cl_Client_Coi_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Coi_Is_Deleted_Is_GL_Expiration] ON [CapsPay].[Cl_Client_Coi] ([Is_Deleted], [Is_GL_Expiration]) INCLUDE ([Client_Id], [GL_Expiration_Date], [GL_Expiration_Start_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Coi_Is_Deleted_Is_Auto_Expiration] ON [CapsPay].[Cl_Client_Coi] ([Is_Deleted], [Is_Auto_Expiration]) INCLUDE ([Client_Id], [Auto_Expiration_Date], [Auto_Expiration_Start_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Coi_Is_Deleted_Is_Umbrella_Expiration] ON [CapsPay].[Cl_Client_Coi] ([Is_Deleted], [Is_Umbrella_Expiration]) INCLUDE ([Client_Id], [Umbrella_Expiration_Date], [Umbrella_Expiration_Start_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Coi_Is_Deleted_Is_WComp_Expiration] ON [CapsPay].[Cl_Client_Coi] ([Is_Deleted], [Is_WComp_Expiration]) INCLUDE ([Client_Id], [WComp_Expiration_Start_Date], [WComp_Expiration_End_Date]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Coi]
ON [CapsPay].[Cl_Client_Coi]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Coi
    (
        Client_Coi_Id,
        Client_Id,
        Policy_Holder_Broker,
        GL_Expiration_Date,
        Auto_Expiration_Date,
        Umbrella_Expiration_Date,
        Updated_On,
        Updated_By,
        Update_Count,
        Is_Deleted,
        GL_Expiration_Start_Date,
        Auto_Expiration_Start_Date,
        Umbrella_Expiration_Start_Date,
        Is_GL_Expiration,
        Is_Auto_Expiration,
        Is_Umbrella_Expiration,
        WComp_Expiration_Start_Date,
        WComp_Expiration_End_Date,
        Is_WComp_Expiration
    )
    SELECT dd.Client_Coi_Id,
           dd.Client_Id,
           dd.Policy_Holder_Broker,
           dd.GL_Expiration_Date,
           dd.Auto_Expiration_Date,
           dd.Umbrella_Expiration_Date,
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count,
           dd.Is_Deleted,
           dd.GL_Expiration_Start_Date,
           dd.Auto_Expiration_Start_Date,
           dd.Umbrella_Expiration_Start_Date,
           dd.Is_GL_Expiration,
           dd.Is_Auto_Expiration,
           dd.Is_Umbrella_Expiration,
           dd.WComp_Expiration_Start_Date,
           dd.WComp_Expiration_End_Date,
           dd.Is_WComp_Expiration
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Coi_Id = dd.Client_Coi_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Policy_Holder_Broker, '') != ISNULL(dd.Policy_Holder_Broker, '')
              OR ISNULL(id.GL_Expiration_Date, '') != ISNULL(dd.GL_Expiration_Date, '')
              OR ISNULL(id.Auto_Expiration_Date, '') != ISNULL(dd.Auto_Expiration_Date, '')
              OR ISNULL(id.Umbrella_Expiration_Date, '') != ISNULL(dd.Umbrella_Expiration_Date, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.GL_Expiration_Start_Date, '') != ISNULL(dd.GL_Expiration_Start_Date, '')
              OR ISNULL(id.Auto_Expiration_Start_Date, '') != ISNULL(dd.Auto_Expiration_Start_Date, '')
              OR ISNULL(id.Umbrella_Expiration_Start_Date, '') != ISNULL(dd.Umbrella_Expiration_Start_Date, '')
              OR ISNULL(id.Is_GL_Expiration, 0) != ISNULL(dd.Is_GL_Expiration, 0)
              OR ISNULL(id.Is_Auto_Expiration, 0) != ISNULL(dd.Is_Auto_Expiration, 0)
              OR ISNULL(id.Is_Umbrella_Expiration, 0) != ISNULL(dd.Is_Umbrella_Expiration, 0)
              OR ISNULL(id.WComp_Expiration_Start_Date, '') != ISNULL(dd.WComp_Expiration_Start_Date, '')
              OR ISNULL(id.WComp_Expiration_End_Date, '') != ISNULL(dd.WComp_Expiration_End_Date, '')
              OR ISNULL(id.Is_WComp_Expiration, 0) != ISNULL(dd.Is_WComp_Expiration, 0)
          );
END;


