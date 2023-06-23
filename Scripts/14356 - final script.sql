
DROP TABLE CapsPay.Tc_Timecard_Gross_PT_Old
GO

sp_rename @objname='CapsPay.Tc_Timecard_Gross',@newname='Tc_Timecard_Gross_PT';
GO

ALTER TABLE CapsPay.Tc_Timecard_Gross_PT DROP CONSTRAINT PK_Tc_Timecard_Gross;
GO
ALTER TABLE CapsPay.Tc_Timecard_Gross_PT ADD CONSTRAINT PK_Tc_Timecard_Gross PRIMARY KEY(Timecard_Gross_Id ASC, Created_On ASC) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Partition_By_Year_PS]([Created_On]);
GO
DROP INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Updated_On] ON [CapsPay].[Tc_Timecard_Gross_PT];
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Created_On] ON [CapsPay].[Tc_Timecard_Gross_PT] ([Created_On], [Timecard_Gross_Id]) WITH (FILLFACTOR=70, SORT_IN_TEMPDB=ON) ON [Partition_By_Year_PS] ([Created_On]);
GO


/*

sp_rename @objname='CapsPay.Tc_Timecard_Gross_PT',@newname='Tc_Timecard_Gross';
GO

*/

