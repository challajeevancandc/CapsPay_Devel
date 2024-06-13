CREATE TABLE [CapsPay].[vi_interface_occ_code_map]
(
[Contract_Id] [bigint] NOT NULL,
[occ_code_in] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__6B73C74F] DEFAULT (''),
[occ_code_out] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__vi_interf__occ_c__6C67EB88] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[vi_interface_occ_code_map] ADD CONSTRAINT [PK__vi_inter__C2C3C3A8FC07B511] PRIMARY KEY CLUSTERED  ([Contract_Id], [occ_code_in]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_vi_interface_occ_code_map]
ON [CapsPay].[vi_interface_occ_code_map]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.vi_interface_occ_code_map (Contract_Id,
                                                                         occ_code_in,
                                                                         occ_code_out)
    SELECT      dd.Contract_Id,
                dd.occ_code_in,
                dd.occ_code_out
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.occ_code_in = dd.occ_code_in
     WHERE      (   ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
               OR   ISNULL(id.occ_code_out, '') != ISNULL(dd.occ_code_out, ''));
END;
GO