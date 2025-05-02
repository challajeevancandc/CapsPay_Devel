package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.ExpenseOccupationComboDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;

public interface ProjectEmployeeService {

    List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter,Integer isShowAllEmployees) throws Exception;

    List<ProjectEmployeeDto> getProjectEmployeeSearchByLookUp(Integer projectId, Integer clientEmployeeId) throws Exception;
    
    List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId) throws Exception;

    ProjectEmployeeExpenseDto saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpenseDto projectEmployeeExpenseDto) throws Exception;
    
    List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId) throws Exception;
    
    ProjectEmployeeDto saveOrUpdateProjectEmployee(ProjectEmployeeDto projectEmployeeDto, Integer isExternalProjEmp) throws Exception;

    List<ExpenseOccupationComboDto> getExpenseOccupationComboList(Integer projectEmployeeId) throws Exception;

    ProjectEmployeeDto createOrUpdateTimeCardFromProjEmployee(ProjectEmployeeDto projectEmployeeDto);

    void validateProjectEmployeeDetails(ProjectEmployeeDto projectEmployeeDto) throws Exception;
}
