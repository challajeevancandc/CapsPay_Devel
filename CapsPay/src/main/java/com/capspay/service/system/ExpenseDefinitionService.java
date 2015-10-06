package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.ExpenseDefinitionDto;

public interface ExpenseDefinitionService {
	
	List<ExpenseDefinitionDto> getExpenseDefinitionList();
	
	ExpenseDefinitionDto saveOrUpdateExpenseDefinition(ExpenseDefinitionDto expenseDefinitionDto);
	
	List<ExpenseDefinitionDto> getExpenseDefinitionComboList();
	
}
