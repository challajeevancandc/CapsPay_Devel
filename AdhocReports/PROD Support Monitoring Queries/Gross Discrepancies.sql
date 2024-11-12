declare @timecardHeaderId BIGINT=,
  @totalGross decimal(20,6),
  @gross decimal(20,6),
  @expenseAmount decimal(20,6),
  @otherPayAmount decimal(20,6);

select @totalGross=isNull(Total_Gross,0.00)	+ isNull(Total_Expenses,0.00)+	isNull(Total_Otherpay,0.00)

from capspay.tc_timecard_header
where timecard_header_id=@timecardHeaderId


select @gross=sum(tcg.g_gross) 
from capspay.tc_timecard_header tch
join capspay.tc_timecard_day tcd 
on tcd.timecard_header_id=tch.timecard_header_id
and tcd.is_deleted=0
join capspay.tc_timecard_gross tcg
on tcg.timecard_header_id=tcd.timecard_header_id
and tcg.timecard_day_id=tcd.timecard_day_id
and tcg.is_deleted=0
where tch.timecard_header_id=@timecardHeaderId;


select @expenseAmount=sum(tcg.expense_amount) 
from capspay.tc_timecard_header tch
join capspay.tc_expense tcg
on tcg.timecard_header_id=tch.timecard_header_id
and tcg.is_deleted=0
where tch.timecard_header_id=@timecardHeaderId;


select @otherPayAmount=sum(tcg.Other_Pay_Total_Gross) 
from capspay.tc_timecard_header tch
join capspay.tc_other_pay tcg
on tcg.timecard_header_id=tch.timecard_header_id
and tcg.is_deleted=0
where tch.timecard_header_id=@timecardHeaderId;

select 1
where ISNULL(@totalGross,0.00)!=(ISNULL(@gross,0.00)+ISNULL(@expenseAmount,0.00)+ISNULL(@otherPayAmount,0.00));