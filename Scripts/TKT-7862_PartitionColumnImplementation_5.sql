

/* Create Uniqe Clustured Index on the Parttion Column*/


CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Created_On] ASC,
	[Report_Audit_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
ON [Partition_By_Year_PS]([Created_On])
GO
