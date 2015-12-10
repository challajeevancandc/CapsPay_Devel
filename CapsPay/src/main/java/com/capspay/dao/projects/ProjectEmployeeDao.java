package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.model.projects.ProjectEmployeeExpense;

public interface ProjectEmployeeDao {

    List<ProjectEmployeeDto> getProjectEmployeeList(Long projectId, Long projectEmployeeId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter);

    Long getTotalProjectEmployee(Long projectId);

    List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Long projectEmployeeId);

    ProjectEmployeeExpense saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpense projectEmployeeExpense);
}
