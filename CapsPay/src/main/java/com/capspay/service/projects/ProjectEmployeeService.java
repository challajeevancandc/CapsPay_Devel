package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;

public interface ProjectEmployeeService {

    List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer projectEmployeeId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception;

    Integer getTotalProjectEmployee(Integer projectId) throws Exception;

    List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId) throws Exception;

    ProjectEmployeeExpenseDto saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpenseDto projectEmployeeExpenseDto) throws Exception;
    
    List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId) throws Exception;
    
    ProjectEmployeeDto saveOrUpdateProjectEmployee(ProjectEmployeeDto projectEmployeeDto) throws Exception;
}
