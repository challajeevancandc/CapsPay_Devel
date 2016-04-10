ALTER TABLE dbo.Tc_Timecard_Header ADD Is_Calc_Error BIT
GO
UPDATE dbo.Tc_Timecard_Header
SET Is_Calc_Error=IIF(calc_error='Y',1,0)
GO
--sp_rename 'dbo.tc_timecard_header.calc_error','Drop_calc_error'
--GO