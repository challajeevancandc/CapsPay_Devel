CREATE TABLE [CapsPay].[Tc_Timecard_Header_Adjustment]
(
[Timecard_Header_Adjustment_Id] [int] NOT NULL IDENTITY(1, 1),
[Timecard_Header_Id] [bigint] NULL,
[Is_Negative_Adjustment] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__1924B80F] DEFAULT ((0)),
[Is_Adjust_Billing] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__1A18DC48] DEFAULT ((0)),
[Is_Adjust_EOR] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__1B0D0081] DEFAULT ((0)),
[Is_Void_Check] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Vo__1C0124BA] DEFAULT ((0)),
[Is_Net_Returned] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__1CF548F3] DEFAULT ((0)),
[Is_Adjust_Orig_Geocode] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__1DE96D2C] DEFAULT ((0)),
[Is_Adjust_Orig_Fed_State_W4] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__1EDD9165] DEFAULT ((0)),
[Is_Adjust_Pending_EOR_Tax] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__1FD1B59E] DEFAULT ((0)),
[Is_Check_Reissue] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ch__20C5D9D7] DEFAULT ((0)),
[Is_Force_Mtf_Refund] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Fo__21B9FE10] DEFAULT ((0)),
[Is_Force_Garnishments_Refund] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Fo__22AE2249] DEFAULT ((0)),
[Adjustment_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Void_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_De__23A24682] DEFAULT ((0)),
[Update_Count] [int] NULL,
[Created_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL
)
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header_Adjustment] ADD CONSTRAINT [PK_Tc_Timecard_Header_Adjustment] PRIMARY KEY CLUSTERED  ([Timecard_Header_Adjustment_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Check_Reissue_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Check_Reissue], [Is_Deleted]) INCLUDE ([Is_Negative_Adjustment], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_adjustment_is_deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Deleted]) INCLUDE ([Adjustment_Type], [Is_Negative_Adjustment], [Is_Void_Check], [Timecard_Header_Id], [Void_Type])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Negative_Adjustment] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Negative_Adjustment]) INCLUDE ([Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Void_Check] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Void_Check]) INCLUDE ([Adjustment_Type])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Timecard_Header_Id]) INCLUDE ([Is_Adjust_Billing], [Is_Check_Reissue], [Is_Negative_Adjustment], [Is_Void_Check])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Adjustment_Type], [Is_Adjust_EOR], [Is_Adjust_Orig_Fed_State_W4], [Is_Adjust_Orig_Geocode], [Is_Negative_Adjustment], [Is_Net_Returned], [Is_Void_Check], [Void_Type])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Void_Type_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Void_Type], [Is_Deleted]) INCLUDE ([Adjustment_Type], [Is_Negative_Adjustment], [Is_Void_Check], [Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header_Adjustment] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
