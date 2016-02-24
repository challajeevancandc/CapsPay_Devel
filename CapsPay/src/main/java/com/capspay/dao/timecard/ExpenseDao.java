package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.timecard.ExpenseDto;

public interface ExpenseDao {
	
	public ExpenseDto saveOrUpdateExpense(ExpenseDto expenseDto);

	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly);

	public BigDecimal getContractExpenseScaleRate(Integer contractId, Integer expenseDefinitionId);
}
