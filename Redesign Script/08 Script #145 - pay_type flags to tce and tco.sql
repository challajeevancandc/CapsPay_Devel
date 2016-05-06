Alter table Tc_Expense  Add Sort_Order INt
GO
Alter table Tc_Expense  Add Is_Multiple bit
GO
Alter table Tc_Expense  Add Is_Usage bit
GO
Alter table Tc_Expense  Add Is_Session bit
GO
Alter table Tc_Expense  Add Scale decimal(16,4)
GO
Alter table Tc_Expense  Add Is_Vacation bit
GO
Alter table Tc_Expense  Add Is_Holiday bit
GO
Alter table Tc_Expense  Add Is_Misc bit
GO
Alter table Tc_Expense  Add Is_Expense bit
GO
Alter table Tc_Expense  Add Is_Taxable bit
GO
Alter table Tc_Expense  Add Is_Compable bit
GO
Alter table Tc_Expense  Add Is_Fringeable bit
GO
Alter table Tc_Expense  Add Is_Commissionable bit
GO
Alter table Tc_Expense  Add Is_Feesable bit
GO
Alter table Tc_Expense  Add Rev_Mask Varchar(30)
GO
Alter table Tc_Expense  Add Exp_Mask Varchar(30)
GO
Alter table Tc_Expense  Add Rev_Mask_Corp Varchar(30)
GO
Alter table Tc_Expense  Add Exp_Mask_Corp Varchar(30)
GO
Alter table Tc_Expense  Add Is_Supplemental_Pay bit
GO
Alter table Tc_Expense  Add Pay_Type_Id INT
GO

Alter table Tc_Other_Pay  Add Sort_Order INt
GO
Alter table Tc_Other_Pay  Add Is_Multiple bit
GO
Alter table Tc_Other_Pay  Add Is_Usage bit
GO
Alter table Tc_Other_Pay  Add Is_Session bit
GO
Alter table Tc_Other_Pay  Add Scale decimal(16,4)
GO
Alter table Tc_Other_Pay  Add Is_Vacation bit
GO
Alter table Tc_Other_Pay  Add Is_Holiday bit
GO
Alter table Tc_Other_Pay  Add Is_Misc bit
GO
Alter table Tc_Other_Pay  Add Is_Expense bit
GO
Alter table Tc_Other_Pay  Add Is_Taxable bit
GO
Alter table Tc_Other_Pay  Add Is_Compable bit
GO
Alter table Tc_Other_Pay  Add Is_Fringeable bit
GO
Alter table Tc_Other_Pay  Add Is_Commissionable bit
GO
Alter table Tc_Other_Pay  Add Is_Feesable bit
GO
Alter table Tc_Other_Pay  Add Rev_Mask Varchar(30)
GO
Alter table Tc_Other_Pay  Add Exp_Mask Varchar(30)
GO
Alter table Tc_Other_Pay  Add Rev_Mask_Corp Varchar(30)
GO
Alter table Tc_Other_Pay  Add Exp_Mask_Corp Varchar(30)
GO
Alter table Tc_Other_Pay  Add Is_Supplemental_Pay bit
GO
Alter table Tc_Other_Pay  Add Pay_Type_Id INT
GO

UPDATE dbo.tc_expense
SET sort_order=pcg.sort_order,
is_multiple=pcg.is_multiple,
is_usage=pcg.is_usage,
is_session=pcg.is_session,
scale=pcg.scale,
is_vacation=pcg.is_vacation,
is_holiday=pcg.is_holiday,
is_misc=pcg.is_misc,
is_expense=pcg.is_expense,
is_taxable=pcg.is_taxable,
is_compable=pcg.is_compable,
is_fringeable=pcg.is_fringeable,
is_commissionable=pcg.is_commissionable,
is_feesable=pcg.is_feesable,
rev_mask=pcg.rev_mask,
exp_mask=pcg.exp_mask,
rev_mask_corp=pcg.rev_mask_corp,
exp_mask_corp=pcg.exp_mask_corp,
is_supplemental_pay=pcg.is_supplemental_pay,
Pay_Type_Id=pcg.idpay_type
FROM dbo.tc_expense tce
JOIN dbo.pc_pay_card_gross pcg ON pcg.idTimecard_expense = tce.idTimecard_Expense AND pcg.Deleted=0
WHERE tce.Deleted=0
GO

UPDATE dbo.tc_other_pay
SET sort_order=pcg.sort_order,
is_multiple=pcg.is_multiple,
is_usage=pcg.is_usage,
is_session=pcg.is_session,
scale=pcg.scale,
is_vacation=pcg.is_vacation,
is_holiday=pcg.is_holiday,
is_misc=pcg.is_misc,
is_expense=pcg.is_expense,
is_taxable=pcg.is_taxable,
is_compable=pcg.is_compable,
is_fringeable=pcg.is_fringeable,
is_commissionable=pcg.is_commissionable,
is_feesable=pcg.is_feesable,
rev_mask=pcg.rev_mask,
exp_mask=pcg.exp_mask,
rev_mask_corp=pcg.rev_mask_corp,
exp_mask_corp=pcg.exp_mask_corp,
is_supplemental_pay=pcg.is_supplemental_pay,
Pay_Type_Id=pcg.idpay_type
FROM dbo.tc_other_pay tce
JOIN dbo.pc_pay_card_gross pcg ON pcg.idTimecard_other_pay = tce.idTimecard_other_pay AND pcg.Deleted=0
WHERE tce.Deleted=0
GO