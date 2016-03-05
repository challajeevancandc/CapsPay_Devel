package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.timecard.ExpenseAsignmentDto;
import com.capspay.dto.timecard.ExpenseDto;

public interface ExpenseDao {

	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly);

	public BigDecimal getContractExpenseScaleRate(Integer contractId, Integer expenseDefinitionId);

	//public Expense saveOrUpdateExpense(Expense expense);
	
	public void insertTimecardGross(Long batchId, Long timecardHeaderId, Integer updateUser);
	
	public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto);
	
	//public ExpenseDto getExpenseTotals(ExpenseDto expenseDto);
	
	//public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto);
	
	//public void updateExpensesOnTimeCardHeaderByTimecardHeaderId(Long timecardHeaderId, Integer updateCount, BigDecimal totalExpenses);
	
	public ExpenseDto saveOrUpdateExpense(ExpenseDto expenseDto);
	
	public ExpenseAsignmentDto getExpenseAssignmentInfo(ExpenseAsignmentDto expenseAsignmentDto);
}
