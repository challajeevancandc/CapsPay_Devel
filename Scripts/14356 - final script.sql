
DROP TABLE CapsPay.Tc_Timecard_Gross_Old
GO

sp_rename @objname='CapsPay.Tc_Timecard_Gross',@newname='Tc_Timecard_Gross_PT';
GO

ALTER TABLE CapsPay.Tc_Timecard_Gross_PT DROP CONSTRAINT PK_Tc_Timecard_Gross;
GO
ALTER TABLE CapsPay.Tc_Timecard_Gross_PT ADD CONSTRAINT PK_Tc_Timecard_Gross PRIMARY KEY(Timecard_Gross_Id ASC, Created_On ASC) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
DROP INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Updated_On] ON [CapsPay].[Tc_Timecard_Gross_PT];
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Created_On] ON [CapsPay].[Tc_Timecard_Gross_PT] ([Created_On], [Timecard_Gross_Id]) WITH (FILLFACTOR=70, SORT_IN_TEMPDB=ON) ON [Partition_By_Year_PS] ([Created_On]);
GO


/*

sp_rename @objname='CapsPay.Tc_Timecard_Gross_PT',@newname='Tc_Timecard_Gross';
GO

*/


ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT [[DF_Tc_Timecard_Gross_Updated_On]]]
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT DF_Tc_Timecard_Gross_Updated_On DEFAULT (((1990)-(1))-(1)) FOR Updated_On

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT [[DF__tc_timecard_gross_Is_Cfwt_Exempt]]]
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT DF_Tc_Timecard_Gross_Is_Cfwt_Exempt DEFAULT NULL FOR Is_Cfwt_Exempt

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Hourl__00C5809E;
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Hourly_Scale_Rate DEFAULT ((0)) FOR Hourly_Scale_Rate

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Benef__01B9A4D7
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Benef_Benefit_Hourly_Scale_Rate DEFAULT ((0))  FOR Benefit_Hourly_Scale_Rate

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Is_Hi__02ADC910
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Is_Hide_Rate DEFAULT ((0))  FOR Is_Hide_Rate

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Is_Ov__03A1ED49
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Is_Override_Sick_Time_Hours DEFAULT ((0)) FOR Is_Override_Sick_Time_Hours

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Sick___04961182
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Sick_Time_Hours DEFAULT ((0)) FOR Sick_Time_Hours

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Actua__058A35BB
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Actual_Work_Hours DEFAULT ((0)) FOR Actual_Work_Hours

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Sort___067E59F4
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Sort_Order DEFAULT ((0)) FOR Sort_Order

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Is_Mu__07727E2D
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Is_Multiple DEFAULT ((0)) FOR Is_Multiple

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Is_Us__0866A266
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Is_Usage DEFAULT ((0)) FOR Is_Usage

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Is_Sp__095AC69F
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Is_Split DEFAULT ((0)) FOR Is_Split

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__Is_Pa__0A4EEAD8
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_Is_Pay_Type_Sick_Time_Accrual DEFAULT ((0)) FOR Is_Pay_Type_Sick_Time_Accrual

ALTER TABLE CapsPay.Tc_Timecard_Gross DROP CONSTRAINT DF__Tc_Timeca__is_wo__0B430F11
ALTER TABLE CapsPay.Tc_Timecard_Gross ADD CONSTRAINT  DF_Tc_Timecard_Gross_is_worked_hours DEFAULT ((0)) FOR is_worked_hours
