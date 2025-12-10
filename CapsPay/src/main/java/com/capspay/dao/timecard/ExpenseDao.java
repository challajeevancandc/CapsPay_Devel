package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.timecard.ExpenseAsignmentDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.model.timecard.Expense;

public interface ExpenseDao {

	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly);

	public BigDecimal getContractExpenseScaleRate(Integer contractId, Integer expenseDefinitionId);
	
	public void insertTimecardGross(Long batchId, Long timecardHeaderId, Integer updateUser);
	
	public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto);
	
	public Expense saveOrUpdateExpense(Expense expense);
	
	public ExpenseAsignmentDto getExpenseAssignmentInfo(ExpenseAsignmentDto expenseAsignmentDto);
	
	public BigDecimal getTotalGross(Long timecardHeaderId);

	ExpenseDto checkForDuplicateTimecardExpense(ExpenseDto expenseDto);

	void htgUpdateExpenseLinePayTypeByTiemcard(Long timecardHeaderId);

	Integer getLocationId(Integer projectLocationId);
	
	void deleteAllExpenseForTimecard (Long timecardHeaderId, Integer updateUser, String expCode);
	
	List<ProjectEmployeeExpenseDto> getExpenseListByProjEmp (Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId);

	String gettimecardWorkendDateDetails(Long timecardHeaderId);

	public List<Integer> getExpenseDefIds(Long timecardHeaderId);

	Boolean getMileageDetails(Long timecardHeaderId);

	List<Map<String, Object>> getReimbursementsList(String searchParam);

	Integer isValidContract(Integer contractId, Integer projectId);

	List<String> getPaidDatesForEmployee(Integer clientId, Integer eorEmployeeId);

	List<String> getKitRentalDatesForEmployee(Integer clientId, Integer eorEmployeeId);

    Integer checkingDeletedDatesForKitRental (Integer clientId, Integer eorEmployeeId, String deletedDates);
}
