CREATE TABLE [CapsPay].[Ps_Eor_Tax]
(
[Ps_Eor_Tax_Id] [bigint] NOT NULL IDENTITY(34956892, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Tax_Type_Id] [int] NULL,
[State_W4_Effective_Date] [datetime] NULL,
[Is_Employee_Tax] [bit] NULL,
[Is_Supplemental_Pay] [bit] NULL CONSTRAINT [DF_Ps_Eor_Tax_Is_Supplemental_Pay] DEFAULT ((0)),
[Is_Pending] [bit] NULL CONSTRAINT [DF_Ps_Eor_Tax_Is_Pending] DEFAULT ((0)),
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Ps_Eor_Tax_Country] DEFAULT ('US'),
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount] [decimal] (18, 2) NULL,
[Amount_Calculated_On] [decimal] (18, 2) NULL,
[Taxable_Amount] [decimal] (18, 2) NULL CONSTRAINT [DF_Ps_Eor_Tax_Taxable_Amount] DEFAULT ((0.00)),
[Tax_Rate] [decimal] (16, 6) NULL,
[Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Year_Month] [int] NULL,
[Orig_Pay_Year_Month] [int] NULL,
[Tax_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Eor_Tax_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ps_Eor_Tax_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NOT NULL CONSTRAINT [DF_Ps_Eor_Tax_Update_On] DEFAULT (((1990)-(1))-(1)),
[Updated_By] [int] NULL,
[Timecard_Header_Void_Id] [bigint] NULL,
[Is_Courtesy_Tax] [bit] NULL CONSTRAINT [DF_Ps_Eor_Tax_Is_Courtesy_Tax] DEFAULT ((0)),
[Is_Tax_Relief] [bit] NULL CONSTRAINT [DF_Ps_Eor_Tax_Is_Tax_Relief] DEFAULT ((0)),
 CONSTRAINT [PK_Ps_Eor_Tax] PRIMARY KEY NONCLUSTERED 
([Ps_Eor_Tax_Id] ASC ,[Updated_On] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Ps_Eor_Tax_Updated_On] ON [CapsPay].[Ps_Eor_Tax] ( [Updated_On] ASC, [Ps_Eor_Tax_Id] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Partition_By_Year_PS]([Updated_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Tax_Type_Id], [Amount], [Amount_Calculated_On], [Taxable_Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted_Pay_Year_Month] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted], [Pay_Year_Month]) INCLUDE ([Amount], [Amount_Calculated_On], [State], [Tax_Type_Id], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_ps_eor_tax_is_employee_tax_is_deleted] ON [CapsPay].[Ps_Eor_Tax] ([Is_Employee_Tax], [Is_Deleted]) INCLUDE ([Amount], [Is_Supplemental_Pay], [State], [Tax_Type_Id], [Timecard_Header_Id], [Timecard_Header_Void_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Employee_Tax_Is_Deleted_Timecard_Header_Void_Id] ON [CapsPay].[Ps_Eor_Tax] ([Is_Employee_Tax], [Is_Deleted], [Timecard_Header_Void_Id]) INCLUDE ([Amount], [Tax_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_State] ON [CapsPay].[Ps_Eor_Tax] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Rate_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax] ([Tax_Rate], [Is_Deleted], [Tax_Type_Id]) INCLUDE ([Ps_Eor_Tax_Id], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax] ([Tax_Type_Id]) INCLUDE ([Amount], [Amount_Calculated_On], [Country], [Created_On], [Geocode], [Is_Deleted], [Is_Employee_Tax], [Is_Pending], [Is_Supplemental_Pay], [Orig_Pay_Year_Month], [Pay_Year_Month], [Ps_Eor_Tax_Id], [State], [State_W4_Effective_Date], [Tax_Rate], [Tax_Type], [Taxable_Amount], [Timecard_Header_Id], [Timecard_Header_Void_Id], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Employee_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Tax_Type_Id], [Is_Employee_Tax], [Is_Deleted]) INCLUDE ([Amount], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Calculated_On], [Country], [Geocode], [Is_Employee_Tax], [Is_Supplemental_Pay], [State], [Tax_Type], [Tax_Type_Id], [Taxable_Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Employee_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Timecard_Header_Id], [Is_Employee_Tax], [Is_Deleted]) INCLUDE ([Amount], [Is_Supplemental_Pay], [State], [Tax_Type_Id], [Timecard_Header_Void_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Tax_Rate_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax] ([Timecard_Header_Id], [Tax_Rate], [Is_Deleted], [Tax_Type_Id]) INCLUDE ([Ps_Eor_Tax_Id], [Tax_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Void_Id ON [CapsPay].[Ps_Eor_Tax] ([Timecard_Header_Void_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Deleted_Pay_Year_Month] ON [CapsPay].[Ps_Eor_Tax] ([Tax_Type_Id], [Is_Deleted],[Pay_Year_Month]) INCLUDE ([Timecard_Header_Id], [State], [Amount], [Amount_Calculated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Country_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted], [Country]) INCLUDE ([Tax_Type_Id], [Timecard_Header_Id], [Pay_Year_Month]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Is_Deleted_Amount] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted], [Amount], [Tax_Type]) INCLUDE ([Amount_Calculated_On], [Timecard_Header_Id], [Tax_Type_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Tax_Type_Id], [Is_Deleted]) INCLUDE ([Taxable_Amount], [Timecard_Header_Id], [Amount_Calculated_On]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted], [Tax_Type_Id]) INCLUDE ([Amount_Calculated_On], [Timecard_Header_Id], [Taxable_Amount]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Eor_Tax_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Void_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Void_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Eor_Tax]
ON [CapsPay].[Ps_Eor_Tax]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Eor_Tax
    (
        Ps_Eor_Tax_Id,
        Timecard_Header_Id,
        Tax_Type_Id,
        State_W4_Effective_Date,
        Is_Employee_Tax,
        Is_Supplemental_Pay,
        Is_Pending,
        Country,
        State,
        Amount,
        Amount_Calculated_On,
        Taxable_Amount,
        Tax_Rate,
        Geocode,
        Pay_Year_Month,
        Orig_Pay_Year_Month,
        Tax_Type,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Timecard_Header_Void_Id,
        Is_Courtesy_Tax,
        Is_Tax_Relief
    )
    SELECT dd.Ps_Eor_Tax_Id,
           dd.Timecard_Header_Id,
           dd.Tax_Type_Id,
           dd.State_W4_Effective_Date,
           dd.Is_Employee_Tax,
           dd.Is_Supplemental_Pay,
           dd.Is_Pending,
           dd.Country,
           dd.State,
           dd.Amount,
           dd.Amount_Calculated_On,
           dd.Taxable_Amount,
           dd.Tax_Rate,
           dd.Geocode,
           dd.Pay_Year_Month,
           dd.Orig_Pay_Year_Month,
           dd.Tax_Type,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Timecard_Header_Void_Id,
           dd.Is_Courtesy_Tax,
           dd.Is_Tax_Relief
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ps_Eor_Tax_Id = dd.Ps_Eor_Tax_Id
    WHERE (
              ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
              OR ISNULL(id.Tax_Type_Id, 0) != ISNULL(dd.Tax_Type_Id, 0)
              OR ISNULL(id.State_W4_Effective_Date, '') != ISNULL(dd.State_W4_Effective_Date, '')
              OR ISNULL(id.Is_Employee_Tax, 0) != ISNULL(dd.Is_Employee_Tax, 0)
              OR ISNULL(id.Is_Supplemental_Pay, 0) != ISNULL(dd.Is_Supplemental_Pay, 0)
              OR ISNULL(id.Is_Pending, 0) != ISNULL(dd.Is_Pending, 0)
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Amount_Calculated_On, 0) != ISNULL(dd.Amount_Calculated_On, 0)
              OR ISNULL(id.Taxable_Amount, 0) != ISNULL(dd.Taxable_Amount, 0)
              OR ISNULL(id.Tax_Rate, 0) != ISNULL(dd.Tax_Rate, 0)
              OR ISNULL(id.Geocode, '') != ISNULL(dd.Geocode, '')
              OR ISNULL(id.Pay_Year_Month, 0) != ISNULL(dd.Pay_Year_Month, 0)
              OR ISNULL(id.Orig_Pay_Year_Month, 0) != ISNULL(dd.Orig_Pay_Year_Month, 0)
              OR ISNULL(id.Tax_Type, '') != ISNULL(dd.Tax_Type, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Timecard_Header_Void_Id, 0) != ISNULL(dd.Timecard_Header_Void_Id, 0)
              OR ISNULL(id.Is_Courtesy_Tax, 0) != ISNULL(dd.Is_Courtesy_Tax, 0)
              OR ISNULL(id.Is_Tax_Relief, 0) != ISNULL(dd.Is_Tax_Relief, 0)
          );
END;
GO