package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.combo.ExpenseOccupationComboDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.projects.TimecardExpenseDataDto;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeExpense;
import com.capspay.model.projects.ProjectEmployeeOccupation;

public interface ProjectEmployeeDao {

    List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter, Integer isShowAllEmployees);

    List<ProjectEmployeeDto> getProjectEmployeeSearchByLookUp(Integer projectId, Integer clientEmployeeId);
    
    List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId);

    ProjectEmployeeExpense saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpense projectEmployeeExpense);
    
    List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId);
    
    ProjectEmployee saveOrUpdateProjectEmployee(ProjectEmployee projectEmployee);
    
    ProjectEmployeeOccupation saveOrUpdateProjectEmployeeOccupation(ProjectEmployeeOccupation projectEmployeeOccupation);
    
    String checkProjectEmployeeExists(Integer projectId, Integer employeeId, Integer contractId, Integer contractUnionId, Integer contractUnionScheduleId, String workersCompensationType);
    
    String checkEmployeeInUse(Integer projectEmployeeId);
    
    void deleteEmProjectEmployeeByPrimaryKey(Integer projectEmployeeId, Integer updateUser);
    
    void updateEmProjectEmployeeByPrimaryKey(Integer projectEmployeeId, Integer updateUser);
    
    Integer CheckIsExistingOccupation(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId, Integer occupationId);
    
    String checkOccupationInUse(Integer projectEmployeeId, Integer occupationId);
    
    Integer checkExpenseExists(Integer projectEmployeeId, Integer expenseDefinitionId, Integer projectEmployeeExpenseId);

    ProjectEmployeeDto getProjectEmployeeByProjectIdAndEorEmployeeId(Integer projectId, Integer eorEmployeeID);

	ProjectEmployeeDto getProjectEmployeeById(Integer projectEmployeeId);
	
//	List<Long> getTimecardsWithProjectEmployeeId(Long batchId, Integer projectEmployeeId);
	
	List<TimecardExpenseDataDto> getTimecardsWithProjectEmployeeId(Long batchId, Integer projectEmployeeId);

	Integer getProjectEmployeeIdByContractId(Integer projectId, Integer employeeId, Integer contractId,
			Integer contractUnionId, Integer contractUnionScheduleId);

	void matchNewEmployee(Long batchId, Integer oldProjectEmployeeId, Integer oldClientEmployeeId, Integer newProjectEmployeeId, Long timecardHeaderId, Integer updateUser);
	
	List<ExpenseOccupationComboDto> getExpenseOccupationComboList(Integer projectEmployeeId);
	
	void deleteExistTimecardExpenses(Long timecardHeaderId, Integer updateUser);
}
