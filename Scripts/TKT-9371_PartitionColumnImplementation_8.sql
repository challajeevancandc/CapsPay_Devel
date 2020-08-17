
/* Create Uniqe Clustured Index on the Parttion Column*/

DROP INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Fringe_Updated_On] ON [CapsPay].[Tc_Fringe_Pt] WITH ( ONLINE = OFF )
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Fringe_Updated_On] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Updated_On] ASC,
	[Tc_Fringe_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
ON [Partition_By_Year_PS]([Updated_On])
GO


DROP INDEX [ClusteredIndex_on_Partition_By_Year_PS_Ps_Eor_Tax_Updated_On] ON [CapsPay].[Ps_Eor_Tax_Pt] WITH ( ONLINE = OFF )
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Ps_Eor_Tax_Updated_On] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Updated_On] ASC,
	[Ps_Eor_Tax_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
ON [Partition_By_Year_PS]([Updated_On])
GO


DROP INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Billing_Fee_Updated_On] ON [CapsPay].[Tc_Timecard_Billing_Fee_Pt] WITH ( ONLINE = OFF )
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Billing_Fee_Updated_On] ON [CapsPay].[Tc_Timecard_Billing_Fee_Pt]
(
	[Updated_On] ASC,
	[Timecard_Billing_Fee_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
ON [Partition_By_Year_PS]([Updated_On])
GO


DROP INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Billing_Tax_Updated_On] ON [CapsPay].[Tc_Timecard_Billing_Tax_Pt] WITH ( ONLINE = OFF )
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Billing_Tax_Updated_On] ON [CapsPay].[Tc_Timecard_Billing_Tax_Pt]
(
	[Updated_On] ASC,
	[Timecard_Billing_Tax_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
ON [Partition_By_Year_PS]([Updated_On])
GO

DROP INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Updated_On] ON [CapsPay].[Tc_Timecard_Gross_Pt] WITH ( ONLINE = OFF )
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Updated_On] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Updated_On] ASC,
	[Timecard_Gross_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
ON [Partition_By_Year_PS]([Updated_On])
GO

