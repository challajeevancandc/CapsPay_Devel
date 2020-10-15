package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.dto.timecard.TimecardExpenseComboDto;
import com.capspay.model.system.ExpenseDefinition;
import com.capspay.model.system.ExpenseScaleRate;

public interface ExpenseDefinitionDao {

	List<ExpenseDefinition> getExpenseDefinitionList();

	ExpenseDefinition saveOrUpdateExpenseDefinition(ExpenseDefinition expenseDefinition);

	ExpenseScaleRate saveOrUpdateExpenseScaleRate(ExpenseScaleRate expenseScaleRate);

	List<ExpenseDefinitionDto> getExpenseDefinitionComboList();

	List<TimecardExpenseComboDto> getExpenseDefinitionComboListForTimecard(Integer isOtherExpenseOnly);

	boolean checkExpenceDefinitionInUse(Integer expenceDefinitionId);

}
