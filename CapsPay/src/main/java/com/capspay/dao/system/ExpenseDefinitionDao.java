package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.model.system.ExpenseDefinition;

public interface ExpenseDefinitionDao {
	
	List<ExpenseDefinition> getExpenseDefinitionList();
	
	ExpenseDefinition saveOrUpdateExpenseDefinition(ExpenseDefinition expenseDefinition);
	
	List<ExpenseDefinitionDto> getExpenseDefinitionComboList();
	
}
