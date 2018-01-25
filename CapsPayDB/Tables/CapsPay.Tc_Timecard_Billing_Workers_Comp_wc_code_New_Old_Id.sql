CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id]
(
[Timecard_Billing_Workers_Comp_Id] [bigint] NOT NULL IDENTITY(1, 1),
[orig_Wc_Code_Id] [smallint] NULL,
[new_Wc_Code_Id] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id_Timecard_Billing_Workers_Comp_Id_Tc_Timecard_Billing_Workers_Comp] FOREIGN KEY ([Timecard_Billing_Workers_Comp_Id]) REFERENCES [CapsPay].[Tc_Timecard_Billing_Workers_Comp] ([Timecard_Billing_Workers_Comp_Id])
GO
