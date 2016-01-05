package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.model.projects.ProjectEmployeeExpense;

public interface ProjectEmployeeDao {

    List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer projectEmployeeId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter);

    Integer getTotalProjectEmployee(Integer projectId);

    List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId);

    ProjectEmployeeExpense saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpense projectEmployeeExpense);
    
    List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId);
}
