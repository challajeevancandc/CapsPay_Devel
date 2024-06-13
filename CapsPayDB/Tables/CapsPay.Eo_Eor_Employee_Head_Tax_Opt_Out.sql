CREATE TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out]
(
[Eor_Employee_Head_Tax_Opt_Out_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Tax_Non_Symmetry_Id] [smallint] NULL,
[Eor_Employee_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Notes] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Eo_Eor_Em__Notes__1BECE178] DEFAULT (NULL),
[Updated_On] [datetime] NULL CONSTRAINT [DF__Eo_Eor_Em__Updat__1CE105B1] DEFAULT (getdate()),
[Created_On] [datetime] NULL CONSTRAINT [DF__Eo_Eor_Em__Creat__1DD529EA] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Eo_Eor_Em__Is_De__1EC94E23] DEFAULT ((0)),
[InActive] [BIT] NOT NULL CONSTRAINT [DF__Eo_Eor_Employee_Head_Tax_Opt_Out_InActive] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_Head_Tax_Opt_Out] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Head_Tax_Opt_Out_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Head_Tax_Opt_Out] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out] ADD CONSTRAINT [PK_Eo_Eor_Employee_Head_Tax_Opt_Out] PRIMARY KEY CLUSTERED  ([Eor_Employee_Head_Tax_Opt_Out_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out] ADD CONSTRAINT [FK_Eo_Eor_Employee_Head_Tax_Opt_Out_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out] ADD CONSTRAINT [FK_Eo_Eor_Employee_Head_Tax_Opt_Out_Tax_Non_Symmetry_Id_Pr_Tax_Non_Symmetry] FOREIGN KEY ([Tax_Non_Symmetry_Id]) REFERENCES [CapsPay].[Pr_Tax_Non_Symmetry] ([Tax_Non_Symmetry_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Head_Tax_Opt_Out]
ON [CapsPay].[Eo_Eor_Employee_Head_Tax_Opt_Out]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Head_Tax_Opt_Out
    (
        Eor_Employee_Head_Tax_Opt_Out_Id,
        Tax_Non_Symmetry_Id,
        Eor_Employee_Id,
        Effective_Date,
        Notes,
        Updated_On,
        Created_On,
        Updated_By,
        Update_Count,
        Is_Deleted,
        InActive
    )
    SELECT dd.Eor_Employee_Head_Tax_Opt_Out_Id,
           dd.Tax_Non_Symmetry_Id,
           dd.Eor_Employee_Id,
           dd.Effective_Date,
           dd.Notes,
           dd.Updated_On,
           dd.Created_On,
           dd.Updated_By,
           dd.Update_Count,
           dd.Is_Deleted,
           dd.InActive
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Head_Tax_Opt_Out_Id = dd.Eor_Employee_Head_Tax_Opt_Out_Id
    WHERE (
              ISNULL(id.Tax_Non_Symmetry_Id, 0) != ISNULL(dd.Tax_Non_Symmetry_Id, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Notes, '') != ISNULL(dd.Notes, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.InActive, 0) != ISNULL(dd.InActive, 0)
          );
END;

GO