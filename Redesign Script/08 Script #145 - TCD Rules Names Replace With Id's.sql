USE caps_pay_payroll_Dev_Redesign
GO

ALTER TABLE tc_timecard_day ADD Hg_Ot_Rule_Id INT
GO
ALTER TABLE tc_timecard_day ADD Meal_Penalty_Id int
GO
ALTER TABLE tc_timecard_day ADD Hg_Consec_Day_Rule_Id int
GO
ALTER TABLE tc_timecard_day ADD Hg_Change_Of_Day_Rule_Id int
GO
ALTER TABLE tc_timecard_day ADD Hg_Rest_Violation_Rule_Id int
GO
ALTER TABLE tc_timecard_day ADD Night_Premium_Id int
GO

UPDATE tc_timecard_day
SET Hg_Ot_Rule_Id = ot.idhg_rule
FROM tc_timecard_day tcd JOIN Hg_Rule ot ON tcd.Ot_Rule_Name = ot.Rule_Name
GO
UPDATE tc_timecard_day
SET Meal_Penalty_Id = ot.idMeal_penalty
FROM tc_timecard_day tcd JOIN Hg_Meal_Penalty ot ON tcd.MP_rule_name = ot.Mp_Name
GO
UPDATE tc_timecard_day
SET Hg_Consec_Day_Rule_Id = ot.idhg_consec_day_rule
FROM tc_timecard_day tcd JOIN Hg_Consec_Day_Rule ot ON tcd.CD_rule_name = ot.Rule_Name
GO
UPDATE tc_timecard_day
SET Hg_Rest_Violation_Rule_Id = ot.IdHg_Rest_Violation_Rule
FROM tc_timecard_day tcd JOIN Hg_Rest_Violation_Rule ot ON tcd.RV_rule_name = ot.Rule_Name
GO
UPDATE tc_timecard_day
SET Hg_Change_Of_Day_Rule_Id = ot.IdHg_Change_Of_Day_Rule
FROM tc_timecard_day tcd JOIN Hg_Change_Of_Day_Rule ot ON tcd.COD_rule_name = ot.Rule_Name
GO
UPDATE tc_timecard_day
SET Night_Premium_Id = ot.IdNight_Premium
FROM tc_timecard_day tcd JOIN Hg_Night_Premium ot ON tcd.NP_rule_name = ot.Np_Name
GO

--ALTER TABLE tc_timecard_day  DROP COLUMN Ot_Rule_Name
--GO
--ALTER TABLE tc_timecard_day  DROP COLUMN Mp_Rule_Name
--GO
--ALTER TABLE tc_timecard_day  DROP COLUMN Cd_Rule_Name
--GO
--ALTER TABLE tc_timecard_day  DROP COLUMN Rv_Rule_Name
--GO
--ALTER TABLE tc_timecard_day  DROP COLUMN Cod_Rule_Name
--GO
--ALTER TABLE tc_timecard_day  DROP COLUMN Np_Rule_Name
--GO