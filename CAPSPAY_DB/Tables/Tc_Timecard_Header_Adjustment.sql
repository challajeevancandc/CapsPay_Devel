CREATE TABLE [CapsPay].[Tc_Timecard_Header_Adjustment]
(
[Timecard_Header_Adjustment_Id] [bigint] NOT NULL,
[Is_Negative_Adjustment] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__34EC02BE] DEFAULT ((0)),
[Is_Adjust_Billing] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__35E026F7] DEFAULT ((0)),
[Is_Adjust_EOR] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__36D44B30] DEFAULT ((0)),
[Is_Void_Check] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Vo__37C86F69] DEFAULT ((0)),
[Is_Net_Returned] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ne__38BC93A2] DEFAULT ((0)),
[Is_Adjust_Orig_Geocode] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__39B0B7DB] DEFAULT ((0)),
[Is_Adjust_Orig_Fed_State_W4] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__3AA4DC14] DEFAULT ((0)),
[Is_Adjust_Pending_EOR_Tax] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ad__3B99004D] DEFAULT ((0)),
[Is_Check_Reissue] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Ch__3C8D2486] DEFAULT ((0)),
[Is_Force_Mtf_Refund] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Fo__3D8148BF] DEFAULT ((0)),
[Adjustment_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Void_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_De__3E756CF8] DEFAULT ((0)),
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
