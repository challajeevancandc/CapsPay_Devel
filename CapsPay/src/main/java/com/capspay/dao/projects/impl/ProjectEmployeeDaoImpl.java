package com.capspay.dao.projects.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.model.projects.ProjectEmployeeExpense;

@Repository
public class ProjectEmployeeDaoImpl implements ProjectEmployeeDao {
    public static final Logger logger = LoggerFactory.getLogger(ProjectEmployeeDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
    public List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer projectEmployeeId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) {
	logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeList");

	if ((sortColumn == null) || (sortColumn.length() < 1)) {
	    sortColumn = "lastName";
	}
	if ((sortDirection == null) || (sortDirection.length() < 1)) {
	    sortDirection = "ASC";
	}

	String orderCols = "";
	if ("firstName".equalsIgnoreCase(sortColumn)) {
	    orderCols = "t2.first_name " + sortDirection + ", t2.last_name, t2.ssn, t1.project_employee_id";
	} else {
	    if ("ssn".equalsIgnoreCase(sortColumn)) {
		orderCols = "t2.ssn " + sortDirection + ", t2.last_name, t2.first_name, t1.project_employee_id";
	    } else {
		orderCols = "t2.last_name " + sortDirection + ", t2.first_name, t2.ssn, t1.project_employee_id";
	    }
	}

	Map<String, Object> params = new HashMap<String, Object>();
	params.put("projectId", projectId);
	params.put("projectEmployeeId", projectEmployeeId);
	params.put("startIndex", startIndex);
	params.put("orderCols", orderCols);
	return sessionTemplate.selectList("projectEmployeeSqlMap.getProjectEmployeeList", params);
    }

    @Override
    public Integer getTotalProjectEmployee(Integer projectId) {
	logger.info("ProjectEmployeeDaoImpl -> getTotalProjectEmployee");
	return sessionTemplate.selectOne("projectEmployeeSqlMap.getTotalProjectEmployee", projectId);
    }

    @Override
    public List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId) {
	logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeExpenseList");
	Map<String, Object> params = new HashMap<String, Object>();
	params.put("projectEmployeeId", projectEmployeeId);
	return sessionTemplate.selectList("projectEmployeeSqlMap.getProjectEmployeeExpenseList", projectEmployeeId);
    }

    @Override
    public ProjectEmployeeExpense saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpense projectEmployeeExpense) {
	logger.info("ProjectEmployeeDaoImpl -> saveOrUpdateProjectEmployeeExpense");
	projectEmployeeExpense = entityManager.merge(projectEmployeeExpense);
	return projectEmployeeExpense;
    }

    @Override
    public List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId) {
	logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeOccupationList");
	return sessionTemplate.selectList("projectEmployeeSqlMap.getProjectEmployeeOccupationList", projectEmployeeId);
    }
    
    public void setEntityManager(EntityManager entityManager) {
	this.entityManager = entityManager;
    }

    public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
	this.sessionTemplate = sessionTemplate;
    }

}
