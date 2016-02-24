package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.dto.timecard.TimecardExpenseComboDto;

public interface ExpenseDefinitionService {

	List<ExpenseDefinitionDto> getExpenseDefinitionList() throws Exception;

	ExpenseDefinitionDto saveOrUpdateExpenseDefinition(ExpenseDefinitionDto expenseDefinitionDto) throws Exception;

	List<ExpenseDefinitionDto> getExpenseDefinitionComboList() throws Exception;

	List<TimecardExpenseComboDto> getExpenseDefinitionComboListForTimecard(Integer isOtherExpenseOnly) throws Exception;

}
