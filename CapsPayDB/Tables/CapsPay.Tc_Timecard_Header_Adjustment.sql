CREATE TABLE [CapsPay].[Tc_Timecard_Header_Adjustment]
(
[Timecard_Header_Adjustment_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Is_Negative_Adjustment] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__52131CA8] DEFAULT ((0)),
[Is_Adjust_Billing] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__530740E1] DEFAULT ((0)),
[Is_Adjust_EOR] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__53FB651A] DEFAULT ((0)),
[Is_Void_Check] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Vo__54EF8953] DEFAULT ((0)),
[Is_Net_Returned] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__55E3AD8C] DEFAULT ((0)),
[Is_Adjust_Orig_Geocode] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__56D7D1C5] DEFAULT ((0)),
[Is_Adjust_Orig_Fed_State_W4] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__57CBF5FE] DEFAULT ((0)),
[Is_Adjust_Pending_EOR_Tax] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__58C01A37] DEFAULT ((0)),
[Is_Check_Reissue] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ch__59B43E70] DEFAULT ((0)),
[Is_Force_Mtf_Refund] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Fo__5AA862A9] DEFAULT ((0)),
[Is_Force_Garnishments_Refund] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Fo__5B9C86E2] DEFAULT ((0)),
[Adjustment_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Void_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NULL CONSTRAINT [DF_Tc_Timecard_Header_Adjustment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL,
[Created_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Is_Pension_Adjustment] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Is_Pe__6467A264] DEFAULT ((0)),
[Is_Do_Not_ReCalculate_Employer_Taxes] [bit] NOT NULL CONSTRAINT [DF__Tc_Timecard_Header_Adjustment__Is_Do_Not_ReCalculate_Employer_Taxes] DEFAULT ((0)),
[Is_Do_Not_ReCalculate_Employee_Taxes] [bit] NOT NULL CONSTRAINT [DF__Tc_Timecard_Header_Adjustment__Is_Do_Not_ReCalculate_Employee_Taxes] DEFAULT ((0)),
[Is_Do_Not_ReCalculate_Workers_Comp] [bit] NOT NULL CONSTRAINT [DF__Tc_Timecard_Header_Adjustment__Is_Do_Not_ReCalculate_Workers_Comp] DEFAULT ((0)),
[Is_Do_Not_ReCalculate_Handling_Fees] [bit] NOT NULL CONSTRAINT [DF__Tc_Timecard_Header_Adjustment__Is_Do_Not_ReCalculate_Handling_Fees] DEFAULT ((0)),
[Adjustment_Reason] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Tc_Timecard_Header_Adjustment__Adjustment_Reason] DEFAULT (NULL)
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header_Adjustment] ADD CONSTRAINT [PK_Tc_Timecard_Header_Adjustment] PRIMARY KEY CLUSTERED  ([Timecard_Header_Adjustment_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Adjustment_Type_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Adjustment_Type], [Is_Deleted]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Check_Reissue_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Check_Reissue], [Is_Deleted]) INCLUDE ([Is_Negative_Adjustment], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Negative_Adjustment] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Negative_Adjustment]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Void_Check] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Void_Check]) INCLUDE ([Adjustment_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Timecard_Header_Id]) INCLUDE ([Is_Adjust_Billing], [Is_Check_Reissue], [Is_Negative_Adjustment], [Is_Void_Check]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Adjustment_Type], [Is_Adjust_Billing], [Is_Adjust_EOR], [Is_Void_Check], [Void_Type], [Is_Adjust_Orig_Fed_State_W4], [Is_Adjust_Orig_Geocode], [Is_Check_Reissue], [Is_Force_Mtf_Refund], [Is_Negative_Adjustment], [Is_Net_Returned],[Is_Adjust_Pending_EOR_Tax],[Is_Force_Garnishments_Refund],[Update_Count],[Created_By],[Created_On],[Updated_By],[Updated_On],[Is_Pension_Adjustment],[Is_Do_Not_ReCalculate_Employer_Taxes],[Is_Do_Not_ReCalculate_Employee_Taxes],[Is_Do_Not_ReCalculate_Workers_Comp],[Is_Do_Not_ReCalculate_Handling_Fees],[Adjustment_Reason]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Is_Deleted_Is_Do_Not_ReCalculate_Workers_Comp] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Timecard_Header_Id], [Is_Deleted], [Is_Do_Not_ReCalculate_Workers_Comp]) INCLUDE ([Adjustment_Type], [Is_Adjust_Billing], [Is_Adjust_EOR], [Is_Void_Check], [Void_Type], [Is_Adjust_Orig_Fed_State_W4], [Is_Adjust_Orig_Geocode], [Is_Check_Reissue], [Is_Force_Mtf_Refund], [Is_Negative_Adjustment], [Is_Net_Returned],[Is_Adjust_Pending_EOR_Tax],[Is_Force_Garnishments_Refund],[Update_Count],[Created_By],[Created_On],[Updated_By],[Updated_On],[Is_Pension_Adjustment],[Is_Do_Not_ReCalculate_Employer_Taxes],[Is_Do_Not_ReCalculate_Employee_Taxes],[Is_Do_Not_ReCalculate_Handling_Fees],[Adjustment_Reason]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Void_Type_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Void_Type], [Is_Deleted]) INCLUDE ([Adjustment_Type], [Is_Negative_Adjustment], [Is_Void_Check], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Deleted]) INCLUDE ([Is_Negative_Adjustment], [Is_Check_Reissue], [Timecard_Header_Adjustment_Id], [Void_Type], [Updated_By], [Updated_On], [Is_Do_Not_ReCalculate_Handling_Fees], [Is_Void_Check], [Created_By], [Created_On], [Is_Adjust_Billing], [Timecard_Header_Id], [Adjustment_Type]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header_Adjustment] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Header_Adjustment]
ON [CapsPay].[Tc_Timecard_Header_Adjustment]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Header_Adjustment (Timecard_Header_Adjustment_Id,
                                                                             Timecard_Header_Id,
                                                                             Is_Negative_Adjustment,
                                                                             Is_Adjust_Billing,
                                                                             Is_Adjust_EOR,
                                                                             Is_Void_Check,
                                                                             Is_Net_Returned,
                                                                             Is_Adjust_Orig_Geocode,
                                                                             Is_Adjust_Orig_Fed_State_W4,
                                                                             Is_Adjust_Pending_EOR_Tax,
                                                                             Is_Check_Reissue,
                                                                             Is_Force_Mtf_Refund,
                                                                             Is_Force_Garnishments_Refund,
                                                                             Adjustment_Type,
                                                                             Void_Type,
                                                                             Is_Deleted,
                                                                             Update_Count,
                                                                             Created_By,
                                                                             Created_On,
                                                                             Updated_By,
                                                                             Updated_On,
                                                                             Is_Pension_Adjustment,
                                                                             Is_Do_Not_ReCalculate_Employer_Taxes,
                                                                             Is_Do_Not_ReCalculate_Employee_Taxes,
                                                                             Is_Do_Not_ReCalculate_Workers_Comp,
                                                                             Is_Do_Not_ReCalculate_Handling_Fees,
                                                                             Adjustment_Reason)
    SELECT      dd.Timecard_Header_Adjustment_Id,
                dd.Timecard_Header_Id,
                dd.Is_Negative_Adjustment,
                dd.Is_Adjust_Billing,
                dd.Is_Adjust_EOR,
                dd.Is_Void_Check,
                dd.Is_Net_Returned,
                dd.Is_Adjust_Orig_Geocode,
                dd.Is_Adjust_Orig_Fed_State_W4,
                dd.Is_Adjust_Pending_EOR_Tax,
                dd.Is_Check_Reissue,
                dd.Is_Force_Mtf_Refund,
                dd.Is_Force_Garnishments_Refund,
                dd.Adjustment_Type,
                dd.Void_Type,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Created_By,
                dd.Created_On,
                dd.Updated_By,
                dd.Updated_On,
                dd.Is_Pension_Adjustment,
                dd.Is_Do_Not_ReCalculate_Employer_Taxes,
                dd.Is_Do_Not_ReCalculate_Employee_Taxes,
                dd.Is_Do_Not_ReCalculate_Workers_Comp,
                dd.Is_Do_Not_ReCalculate_Handling_Fees,
                dd.Adjustment_Reason
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Header_Adjustment_Id = dd.Timecard_Header_Adjustment_Id
     WHERE      (   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Is_Negative_Adjustment, 0) != ISNULL(dd.Is_Negative_Adjustment, 0)
               OR   ISNULL(id.Is_Adjust_Billing, 0) != ISNULL(dd.Is_Adjust_Billing, 0)
               OR   ISNULL(id.Is_Adjust_EOR, 0) != ISNULL(dd.Is_Adjust_EOR, 0)
               OR   ISNULL(id.Is_Void_Check, 0) != ISNULL(dd.Is_Void_Check, 0)
               OR   ISNULL(id.Is_Net_Returned, 0) != ISNULL(dd.Is_Net_Returned, 0)
               OR   ISNULL(id.Is_Adjust_Orig_Geocode, 0) != ISNULL(dd.Is_Adjust_Orig_Geocode, 0)
               OR   ISNULL(id.Is_Adjust_Orig_Fed_State_W4, 0) != ISNULL(dd.Is_Adjust_Orig_Fed_State_W4, 0)
               OR   ISNULL(id.Is_Adjust_Pending_EOR_Tax, 0) != ISNULL(dd.Is_Adjust_Pending_EOR_Tax, 0)
               OR   ISNULL(id.Is_Check_Reissue, 0) != ISNULL(dd.Is_Check_Reissue, 0)
               OR   ISNULL(id.Is_Force_Mtf_Refund, 0) != ISNULL(dd.Is_Force_Mtf_Refund, 0)
               OR   ISNULL(id.Is_Force_Garnishments_Refund, 0) != ISNULL(dd.Is_Force_Garnishments_Refund, 0)
               OR   ISNULL(id.Adjustment_Type, '') != ISNULL(dd.Adjustment_Type, '')
               OR   ISNULL(id.Void_Type, '') != ISNULL(dd.Void_Type, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Is_Pension_Adjustment, 0) != ISNULL(dd.Is_Pension_Adjustment, 0)
               OR   ISNULL(id.Is_Do_Not_ReCalculate_Employer_Taxes, 0) != ISNULL(dd.Is_Do_Not_ReCalculate_Employer_Taxes, 0)
               OR   ISNULL(id.Is_Do_Not_ReCalculate_Employee_Taxes, 0) != ISNULL(dd.Is_Do_Not_ReCalculate_Employee_Taxes, 0)
               OR   ISNULL(id.Is_Do_Not_ReCalculate_Workers_Comp, 0) != ISNULL(dd.Is_Do_Not_ReCalculate_Workers_Comp, 0)
               OR   ISNULL(id.Is_Do_Not_ReCalculate_Handling_Fees, 0) != ISNULL(dd.Is_Do_Not_ReCalculate_Handling_Fees, 0)
               OR   ISNULL(id.Adjustment_Reason, '') != ISNULL(dd.Adjustment_Reason, ''));
END;

GO