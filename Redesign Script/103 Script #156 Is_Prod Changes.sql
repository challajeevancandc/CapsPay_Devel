Update CapsPay.As_Expense_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.As_Other_Pay_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Fr_Fringe_Rule_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Change_Of_Day_Rule_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Consec_Day_Rule_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Meal_Penalty_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Min_Call_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Night_Premium_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Ot_Rule_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Prod_Fee_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Rest_Violation_Rule_Assignment Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Hg_Scale_Rate Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Pa_Batch_Expense_Costcode_Mapping Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO
Update CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Set Is_Prod=IIF(Is_Prod='On',1,IIF(Is_Prod='Off',0,IIF((Is_Prod='' OR Is_Prod=' '),2,NULL)))
GO




Alter table CapsPay.As_Expense_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.As_Other_Pay_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Change_Of_Day_Rule_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Consec_Day_Rule_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Meal_Penalty_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Min_Call_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Night_Premium_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Ot_Rule_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Prod_Fee_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Rest_Violation_Rule_Assignment Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Hg_Scale_Rate Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Is_Prod TINYINT
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Is_Prod TINYINT
GO