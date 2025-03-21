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
import com.capspay.dto.combo.ExpenseOccupationComboDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.projects.TimecardExpenseDataDto;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeExpense;
import com.capspay.model.projects.ProjectEmployeeOccupation;

@Repository
public class ProjectEmployeeDaoImpl implements ProjectEmployeeDao {
	
	public static final Logger logger = LoggerFactory.getLogger(ProjectEmployeeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId,
			Integer page, Integer startIndex, Integer pageSize,
			String sortColumn, String sortDirection, String filter, Integer isShowAllEmployees) {
		logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeList");

		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "lastName";
		}
		if ((sortDirection == null) || (sortDirection.length() < 1)) {
			sortDirection = "ASC";
		}

		String orderCols = "";
		if ("firstName".equalsIgnoreCase(sortColumn)) {
			orderCols = " firstName " + sortDirection
					+ ", lastName, ssn, projectEmployeeId";
		} else {
			if ("ssn".equalsIgnoreCase(sortColumn)) {
				orderCols = "ssn " + sortDirection + ", lastName, firstName, projectEmployeeId";
			} else {
				orderCols = "lastName " + sortDirection + ", firstName, ssn, projectEmployeeId";
			}
		}

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		params.put("orderCols", orderCols);
		params.put("filter", filter);
		params.put("isShowAllEmployees", isShowAllEmployees);
		return sessionTemplate.selectList("projectEmployeeSqlMap.getProjectEmployeeList", params);
	}

	@Override
	public List<ProjectEmployeeDto> getProjectEmployeeSearchByLookUp(Integer projectId, Integer clientEmployeeId) {
		logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeSearchByLookUp");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("clientEmployeeId", clientEmployeeId);
		return sessionTemplate.selectList("projectEmployeeSqlMap.getProjectEmployeeSearchByLookUp", params);
	}
	
	@Override
	public List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId) {
		logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeExpenseList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("contractUnionScheduleOccupationId", contractUnionScheduleOccupationId);
		return sessionTemplate.selectList("projectEmployeeSqlMap.getProjectEmployeeExpenseList", params);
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

	@Override
	public ProjectEmployee saveOrUpdateProjectEmployee(ProjectEmployee projectEmployee) {
		logger.info("ProjectEmployeeDaoImpl -> saveOrUpdateProjectEmployee");
		projectEmployee = entityManager.merge(projectEmployee);
		return projectEmployee;
	}
	
	@Override
	public ProjectEmployeeOccupation saveOrUpdateProjectEmployeeOccupation(ProjectEmployeeOccupation projectEmployeeOccupation) {
		logger.info("ProjectEmployeeDaoImpl -> saveOrUpdateProjectEmployeeOccupation");
		projectEmployeeOccupation = entityManager.merge(projectEmployeeOccupation);
		return projectEmployeeOccupation;
	}
	
	@Override
	public String checkProjectEmployeeExists(Integer projectId, Integer employeeId, Integer contractId, Integer contractUnionId, Integer contractUnionScheduleId, String workersCompensationType) {
		logger.info("ProjectEmployeeDaoImpl -> checkProjectEmployeeExists");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("employeeId", employeeId);
		params.put("contractId", contractId);
		params.put("contractUnionId", contractUnionId);
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		params.put("workersCompensationType", workersCompensationType);
		return sessionTemplate.selectOne("projectEmployeeSqlMap.checkProjectEmployeeExists", params);
	}
	
	@Override
	public String checkEmployeeInUse(Integer projectEmployeeId) {
		logger.info("ProjectEmployeeDaoImpl -> checkEmployeeInUse");
		return sessionTemplate.selectOne("projectEmployeeSqlMap.checkEmployeeInUse", projectEmployeeId);
	}
	
	@Override
	public void deleteEmProjectEmployeeByPrimaryKey(Integer projectEmployeeId, Integer updateUser) {
		logger.info("ProjectEmployeeDaoImpl -> deleteEmProjectEmployeeByPrimaryKey");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("updateUser", updateUser);
		sessionTemplate.delete("projectEmployeeSqlMap.deleteEmProjectEmployeeByPrimaryKey", params);
	}
	
	@Override
	public void updateEmProjectEmployeeByPrimaryKey(Integer projectEmployeeId, Integer updateUser) {
		logger.info("ProjectEmployeeDaoImpl -> updateEmProjectEmployeeByPrimaryKey");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("updateUser", updateUser);
		sessionTemplate.delete("projectEmployeeSqlMap.updateEmProjectEmployeeByPrimaryKey", params);
	}
	
	@Override
	public Integer CheckIsExistingOccupation(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId, Integer occupationId) {
		logger.info("ProjectEmployeeDaoImpl -> CheckIsExistingOccupation");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("contractUnionScheduleOccupationId", contractUnionScheduleOccupationId);
		params.put("occupationId", occupationId);
		return sessionTemplate.selectOne("projectEmployeeSqlMap.CheckIsExistingOccupation", params);
	}
	
	@Override
	public String checkOccupationInUse(Integer projectEmployeeId, Integer occupationId) {
		logger.info("ProjectEmployeeDaoImpl -> checkOccupationInUse");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("occupationId", occupationId);
		return sessionTemplate.selectOne("projectEmployeeSqlMap.checkOccupationInUse", params);
	}
	
	public Integer checkExpenseExists(Integer projectEmployeeId, Integer expenseDefinitionId, Integer projectEmployeeExpenseId) {
		logger.info("ProjectEmployeeDaoImpl -> checkExpenseExists");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("expenseDefinitionId", expenseDefinitionId);
		params.put("projectEmployeeExpenseId", projectEmployeeExpenseId);
		return sessionTemplate.selectOne("projectEmployeeSqlMap.checkForDuplicateExpense", params);
	}
	
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public ProjectEmployeeDto getProjectEmployeeByProjectIdAndEorEmployeeId(Integer projectId, Integer eorEmployeeID) {
		logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeByProjectIdAndeorEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("eorEmployeeID", eorEmployeeID);
		return sessionTemplate.selectOne("projectEmployeeSqlMap.getProjectEmployeeByProjectIdAndEorEmployeeId", params);
	}

	@Override
	public ProjectEmployeeDto getProjectEmployeeById(Integer projectEmployeeId) {
		logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeById");
		return sessionTemplate.selectOne("projectEmployeeSqlMap.getProjectEmployeeById", projectEmployeeId);
	}

	@Override
	public List<TimecardExpenseDataDto> getTimecardsWithProjectEmployeeId(Long batchId, Integer projectEmployeeId) {
		logger.info("ProjectEmployeeDaoImpl -> getTimecardsWithProjectEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("projectEmployeeId", projectEmployeeId);
		return sessionTemplate.selectList("projectEmployeeSqlMap.getTimecardsWithProjectEmployeeId", params);
	}
	
	@Override
	public Integer getProjectEmployeeIdByContractId(Integer projectId, Integer employeeId, Integer contractId, Integer contractUnionId, Integer contractUnionScheduleId) {
		logger.info("ProjectEmployeeDaoImpl -> getProjectEmployeeIdByContractId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("employeeId", employeeId);
		params.put("contractId", contractId);
		params.put("contractUnionId", contractUnionId);
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		return sessionTemplate.selectOne("projectEmployeeSqlMap.getProjectEmployeeIdByContractId", params);
	}
	
	@Override
	public void matchNewEmployee(final Long batchId, final Integer oldProjectEmployeeId, final Integer oldClientEmployeeId, final Integer newProjectEmployeeId, final Long timecardHeaderId, final Integer updateUser) {
		logger.info("ProjectEmployeeDaoImpl -> matchNewEmployee");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("oldProjectEmployeeId", oldProjectEmployeeId);
		params.put("newProjectEmployeeId", newProjectEmployeeId);
		params.put("oldClientEmployeeId", oldClientEmployeeId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("projectEmployeeSqlMap.matchNewEmployee", params);
	}

	@Override
	public List<ExpenseOccupationComboDto> getExpenseOccupationComboList(Integer projectEmployeeId) {
		logger.info("ProjectEmployeeDaoImpl -> getExpenseOccupationComboList");
		return sessionTemplate.selectList("projectEmployeeSqlMap.getExpenseOccupationComboList", projectEmployeeId);
	}
	
	@Override
	public void deleteExistTimecardExpenses(Long timecardHeaderId, Integer updateUser) {
		logger.info("ProjectEmployeeDaoImpl -> deleteExistTimecardExpenses");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		sessionTemplate.delete("projectEmployeeSqlMap.deleteExistTimecardExpenses", params);
	}
}
