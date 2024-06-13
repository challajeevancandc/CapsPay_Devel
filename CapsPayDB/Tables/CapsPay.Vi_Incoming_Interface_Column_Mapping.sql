CREATE TABLE [CapsPay].[Vi_Incoming_Interface_Column_Mapping]
(
[Incoming_Interface_Column_Mapping_Id] [BIGINT] NOT NULL IDENTITY(359, 1) NOT FOR REPLICATION,
[Incoming_Interface_Id] [CHAR] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[column_name_in] [CHAR] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[column_name_out] [CHAR] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[is_earnings_column] [SMALLINT] NULL CONSTRAINT [DF__Vi_Incomi__is_ea__5E19CC31] DEFAULT ((0)),
[pay_type] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Vi_Incomi__pay_t__5F0DF06A] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ADD CONSTRAINT [PK__Vi_Incom__97A214037084843C] PRIMARY KEY CLUSTERED  ([Incoming_Interface_Column_Mapping_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Vi_Incoming_Interface_Column_Mapping]
ON [CapsPay].[Vi_Incoming_Interface_Column_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Column_Mapping_Id,
                                                                                    Incoming_Interface_Id,
                                                                                    column_name_in,
                                                                                    column_name_out,
                                                                                    is_earnings_column,
                                                                                    pay_type)
    SELECT      dd.Incoming_Interface_Column_Mapping_Id,
                dd.Incoming_Interface_Id,
                dd.column_name_in,
                dd.column_name_out,
                dd.is_earnings_column,
                dd.pay_type
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Incoming_Interface_Column_Mapping_Id = dd.Incoming_Interface_Column_Mapping_Id
     WHERE      (   ISNULL(id.Incoming_Interface_Id, '') != ISNULL(dd.Incoming_Interface_Id, '')
               OR   ISNULL(id.column_name_in, '') != ISNULL(dd.column_name_in, '')
               OR   ISNULL(id.column_name_out, '') != ISNULL(dd.column_name_out, '')
               OR   ISNULL(id.is_earnings_column, 0) != ISNULL(dd.is_earnings_column, 0)
               OR   ISNULL(id.pay_type, '') != ISNULL(dd.pay_type, ''));
END;
GO
