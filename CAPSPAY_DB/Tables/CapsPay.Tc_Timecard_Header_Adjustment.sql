CREATE TABLE [CapsPay].[Tc_Timecard_Header_Adjustment]
(
[Timecard_Header_Adjustment_Id] [bigint] NOT NULL,
[Is_Negative_Adjustment] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__78B71D26] DEFAULT ((0)),
[Is_Adjust_Billing] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__79AB415F] DEFAULT ((0)),
[Is_Adjust_EOR] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__7A9F6598] DEFAULT ((0)),
[Is_Void_Check] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Vo__7B9389D1] DEFAULT ((0)),
[Is_Net_Returned] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__7C87AE0A] DEFAULT ((0)),
[Is_Adjust_Orig_Geocode] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__7D7BD243] DEFAULT ((0)),
[Is_Adjust_Orig_Fed_State_W4] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__7E6FF67C] DEFAULT ((0)),
[Is_Adjust_Pending_EOR_Tax] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__7F641AB5] DEFAULT ((0)),
[Is_Check_Reissue] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ch__00583EEE] DEFAULT ((0)),
[Is_Force_Mtf_Refund] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Fo__014C6327] DEFAULT ((0)),
[Adjustment_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Void_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_De__02408760] DEFAULT ((0)),
[Update_Count] [int] NULL,
[Created_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL
)
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header_Adjustment] ADD CONSTRAINT [PK_Tc_Timecard_Header_Adjustment] PRIMARY KEY CLUSTERED  ([Timecard_Header_Adjustment_Id])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_adjustment_is_deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Deleted]) INCLUDE ([Adjustment_Type], [Is_Negative_Adjustment], [Is_Void_Check], [Timecard_Header_Adjustment_Id], [Void_Type])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Negative_Adjustment] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Negative_Adjustment]) INCLUDE ([Timecard_Header_Adjustment_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Void_Type_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Void_Type], [Is_Deleted]) INCLUDE ([Adjustment_Type], [Is_Negative_Adjustment], [Is_Void_Check], [Timecard_Header_Adjustment_Id])
GO
