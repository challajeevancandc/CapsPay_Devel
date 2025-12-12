package com.capspay.service.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.model.timecard.Expense;

public interface ExpenseService {
	
	public ExpenseDto saveOrUpdateExpense(ExpenseDto expenseDto) throws Exception;

	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly) throws Exception;

	public BigDecimal getContractExpenseScaleRate(Integer contractId,Integer expenseDefinitionId) throws Exception;
	
	public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto) throws Exception;
	
	public BigDecimal getTotalGross(Long timecardHeaderId) throws Exception;

	String checkExpenseDefinitionInUse(Integer expenseDefinitionId);

	public String saveModifiedTkValues(String params);

	Integer isValidContract(Integer contractId, Integer projectId);

	List<String> getPaidDatesForEmployee(Integer clientId, Integer eorEmployeeId) throws Exception;

	List<String> getKitRentalDatesForEmployee(Integer clientId,Integer eorEmployeeId) throws Exception;

    void saveOrUpdateExpenseToDao(Expense expense);
}
