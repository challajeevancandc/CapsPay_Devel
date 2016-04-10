Alter table Tc_Expense  Add sort_order INt
GO
Alter table Tc_Expense  Add is_multiple bit
GO
Alter table Tc_Expense  Add is_usage bit
GO
Alter table Tc_Expense  Add is_session bit
GO
Alter table Tc_Expense  Add scale decimal(16,4)
GO
Alter table Tc_Expense  Add is_vacation bit
GO
Alter table Tc_Expense  Add is_holiday bit
GO
Alter table Tc_Expense  Add is_misc bit
GO
Alter table Tc_Expense  Add is_expense bit
GO
Alter table Tc_Expense  Add is_taxable bit
GO
Alter table Tc_Expense  Add is_compable bit
GO
Alter table Tc_Expense  Add is_fringeable bit
GO
Alter table Tc_Expense  Add is_commissionable bit
GO
Alter table Tc_Expense  Add is_feesable bit
GO
Alter table Tc_Expense  Add rev_mask Varchar(30)
GO
Alter table Tc_Expense  Add exp_mask Varchar(30)
GO
Alter table Tc_Expense  Add rev_mask_corp Varchar(30)
GO
Alter table Tc_Expense  Add exp_mask_corp Varchar(30)
GO
Alter table Tc_Expense  Add is_supplemental_pay bit
GO

Alter table Tc_Other_Pay  Add sort_order INt
GO
Alter table Tc_Other_Pay  Add is_multiple bit
GO
Alter table Tc_Other_Pay  Add is_usage bit
GO
Alter table Tc_Other_Pay  Add is_session bit
GO
Alter table Tc_Other_Pay  Add scale decimal(16,4)
GO
Alter table Tc_Other_Pay  Add is_vacation bit
GO
Alter table Tc_Other_Pay  Add is_holiday bit
GO
Alter table Tc_Other_Pay  Add is_misc bit
GO
Alter table Tc_Other_Pay  Add is_expense bit
GO
Alter table Tc_Other_Pay  Add is_taxable bit
GO
Alter table Tc_Other_Pay  Add is_compable bit
GO
Alter table Tc_Other_Pay  Add is_fringeable bit
GO
Alter table Tc_Other_Pay  Add is_commissionable bit
GO
Alter table Tc_Other_Pay  Add is_feesable bit
GO
Alter table Tc_Other_Pay  Add rev_mask Varchar(30)
GO
Alter table Tc_Other_Pay  Add exp_mask Varchar(30)
GO
Alter table Tc_Other_Pay  Add rev_mask_corp Varchar(30)
GO
Alter table Tc_Other_Pay  Add exp_mask_corp Varchar(30)
GO
Alter table Tc_Other_Pay  Add is_supplemental_pay bit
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
is_supplemental_pay=pcg.is_supplemental_pay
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
is_supplemental_pay=pcg.is_supplemental_pay
FROM dbo.tc_other_pay tce
JOIN dbo.pc_pay_card_gross pcg ON pcg.idTimecard_other_pay = tce.idTimecard_other_pay AND pcg.Deleted=0
WHERE tce.Deleted=0
GO