


/*
select tcg.Timecard_Gross_Id, tcg.Is_Compable from capspay.tc_timecard_header tch
join capspay.tc_timecard_gross tcg
on tch.timecard_header_id = tcg.timecard_header_id
and tch.is_deleted = 0
and tcg.is_deleted = 0
and tch.batch_id IN (1187375         )

select tcg.Timecard_expense_Id, tcg.Is_Compable from capspay.tc_timecard_header tch
join capspay.tc_expense tcg
on tch.timecard_header_id = tcg.timecard_header_id
and tch.is_deleted = 0
and tcg.is_deleted = 0
and tch.batch_id  IN (1187375        )

select tcg.Timecard_other_pay_Id, tcg.Is_Compable from capspay.tc_timecard_header tch
join capspay.tc_other_pay tcg
on tch.timecard_header_id = tcg.timecard_header_id
and tch.is_deleted = 0
and tcg.is_deleted = 0
and tch.batch_id  IN (1187375        )

*/

update capspay.tc_timecard_gross set Is_Compable = 0 where Timecard_Gross_Id in 
(
93319792,
93319793,
93319794,
93319795,
93319796,
93319797,
93319798,
93319799
);

update capspay.tc_expense set Is_Compable = 0 where Timecard_expense_Id in 
(
1944305,
1944306,
1944307,
1944308
);


DECLARE @RC int;
DECLARE @P_Invoice_Group_Id bigint=	808452             ;
DECLARE @P_Is_Finalize bit=0;
DECLARE @P_User_Id int;
DECLARE @P_Return_Code int;
DECLARE @P_Error_Message varchar(255);
DECLARE @P_Is_Check_Printing int=0;
DECLARE @P_IsAdjust_Taxes_Billing int=0;


update capspay.pr_invoice_messages set is_deleted = 1 where invoice_group_id = @P_invoice_group_id and severity = 'E' AND is_deleted = 0;

UPDATE capspay.pr_invoice_group set status = 'Processed', Is_Error = 0, is_finalized = 1, finalized_date = GETDATE() where invoice_group_id = @P_invoice_group_id; -- Errored, Open, Processed, Running


EXECUTE @RC = [CapsPay].[usp_update_invoice_total] 
   @P_Invoice_Group_Id
GO