



BEGIN TRANSACTION
DECLARE @batch_id BIGINT, @batch_status VARCHAR(20), @is_sent_to_accounting BIT, @invoice_group_id BIGINT, @invoice_num BIGINT, @is_finalized BIT;
DECLARE @invoice_amount DECIMAL(18, 2), @net_amount DECIMAL (18, 2), @finalized_date DATETIME, @check_count INT;

SET @batch_id =  1324237   ;

select ig.invoice_group_id, 
	inv.invoice_num, 
	ba.batch_id, 
	ba.batch_status, 
	ig.is_finalized, 
	ig.is_sent_to_accounting,
	finalized_date
from capspay.pa_batch ba (NOLOCK)
left join capspay.pr_invoice inv (NOLOCK)
	on ba.invoice_id = inv.invoice_id 
	and ba.is_deleted = 0 
	and inv.is_deleted = 0 
left join capspay.pr_invoice_group ig (NOLOCK)
	on inv.Invoice_Group_Id = ig.invoice_group_id 
	and ig.is_deleted = 0 
	and ba.is_deleted = 0 
	and inv.is_deleted = 0 
	and ig.Is_Sent_To_Accounting = 0
where batch_id = @batch_id;



select @invoice_group_id = ig.invoice_group_id, 
	@invoice_num = inv.invoice_num, 
	@batch_id = ba.batch_id, 
	@batch_status = ba.batch_status, 
	@is_finalized = ig.is_finalized, 
	@is_sent_to_accounting = ig.is_sent_to_accounting,
	@finalized_date = finalized_date
from capspay.pa_batch ba (NOLOCK)
left join capspay.pr_invoice inv (NOLOCK)
	on ba.invoice_id = inv.invoice_id 
	and ba.is_deleted = 0 
	and inv.is_deleted = 0 
left join capspay.pr_invoice_group ig (NOLOCK)
	on inv.Invoice_Group_Id = ig.invoice_group_id 
	and ig.is_deleted = 0 
	and ba.is_deleted = 0 
	and inv.is_deleted = 0 
	and ig.Is_Sent_To_Accounting = 0
where batch_id = @batch_id;


IF ISNULL(@batch_status, '') = 'Invoiced' AND ISNULL(@is_sent_to_accounting, 0) = 0
BEGIN
-- 1. delete where is_deleted = 0
-- 2. 3's are the total amounts, but didn't allocate correctly
-- 3. invoice totals will be correct
-- 4. manually finalize
-- 5. update invoice_group.net_amount and invoice_total
-- 6. delete the invoice errors

select f.Timecard_Billing_Fee_Id
into #f0
from capspay.tc_timecard_header tch
join capspay.tc_timecard_billing_fee f
on tch.timecard_header_id = f.timecard_header_id
and tch.is_deleted = 0
and tch.batch_id = @batch_id
and f.is_deleted in (0)
order by f.is_deleted;

update capspay.tc_timecard_billing_fee set is_deleted = 1, updated_on = getdate(), updated_by = 707 where timecard_billing_fee_id in (select timecard_billing_fee_id from #f0);

-- drop table #f0;

select f.timecard_billing_fee_id
into #f3
from capspay.tc_timecard_header tch
join capspay.tc_timecard_billing_fee f
on tch.timecard_header_id = f.timecard_header_id
and tch.is_deleted = 0
and tch.batch_id = @batch_id
and f.is_deleted in (3)
order by f.is_deleted;

update capspay.tc_timecard_billing_fee set is_deleted = 0, updated_by = 707, updated_on = getdate() where timecard_billing_fee_id in (select timecard_billing_fee_id from #f3);

-- drop table #f3;

update capspay.pr_invoice_group
set is_finalized = 1,
Finalized_Date = GETDATE()
from capspay.pr_invoice_group ig
join capspay.pr_invoice inv
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
join capspay.pa_batch ba
on inv.invoice_id = ba.invoice_id
and ba.is_deleted = 0
where ba.batch_id = @batch_id;

if @invoice_group_id is not null
BEGIN
	SELECT @net_amount = SUM(net_amount)
	FROM capspay.ps_pay_sheet ps
	WHERE invoice_group_id = @invoice_group_id AND is_deleted = 0;

	SELECT @check_count = COUNT(*)
	FROM
	(
	SELECT DISTINCT pay_sheet_id
	FROM capspay.ps_pay_sheet ps
	WHERE invoice_group_id = @invoice_group_id AND is_deleted = 0
	) t1

	select @invoice_amount = SUM(amount) from capspay.Vw_invoice_subtotal where invoice_group_id = @invoice_group_id;

END

IF @net_amount is not null and @invoice_amount is not null and @check_count is not null
BEGIN
	update capspay.pr_invoice_group
	set Net_Amount = @net_amount, 
	Invoice_Amount = @invoice_amount,
	check_count = @check_count
	from capspay.pr_invoice_group ig
	join capspay.pr_invoice inv
	on ig.invoice_group_id = inv.invoice_group_id
	and ig.is_deleted = 0
	and inv.is_deleted = 0
	join capspay.pa_batch ba
	on inv.invoice_id = ba.invoice_id
	and ba.is_deleted = 0
	where ba.batch_id = @batch_id;
END

update capspay.Pr_Invoice_Messages set is_deleted = 1 
from capspay.pr_invoice_messages m
join capspay.pr_invoice_group ig
on m.invoice_group_id = ig.invoice_group_id
and m.is_deleted = 0
and ig.is_deleted = 0
join capspay.pr_invoice inv
on ig.invoice_group_id = inv.invoice_group_id
and inv.is_deleted = 0
join capspay.pa_batch ba
on inv.invoice_id = ba.invoice_id
and ba.is_deleted = 0
and ba.batch_id = @batch_id;
END
COMMIT
GO

DECLARE @RC int;
DECLARE @P_Invoice_Group_Id bigint=  927358       ;

update capspay.pr_invoice_messages set is_deleted = 1 where invoice_group_id = @P_invoice_group_id and severity = 'E' AND is_deleted = 0;

UPDATE capspay.pr_invoice_group set status = 'Processed' where invoice_group_id = @P_invoice_group_id; -- Errored, Open, Processed, Running

EXECUTE @RC = [CapsPay].[usp_gtn_check_payment_net] 
   @P_Invoice_Group_Id

EXECUTE @RC = [CapsPay].[usp_update_invoice_total] 
   @P_Invoice_Group_Id
GO

