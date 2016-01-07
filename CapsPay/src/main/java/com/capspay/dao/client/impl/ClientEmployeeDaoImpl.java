/**
 * 
 */
package com.capspay.dao.client.impl;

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

import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.utils.ApplicationConstants;

/**
 * @author apuppala
 *
 */
@Repository
public class ClientEmployeeDaoImpl implements ClientEmployeeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeDaoImpl.class);
	
	@PersistenceContext
	EntityManager entityManager;
	
	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<ClientEmployeeDto> getClientEmployeeList(Integer clientId, String lastName, Integer page,  Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParam) {
		
		logger.info("ClientEmployeeDaoImpl -> getClientEmployeeList");
		Map<String, Object> params = new HashMap<String, Object>();
		
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = " t1.last_name";
		}
		if ((sortOrder == null) || (sortOrder.length() < 1)) {
			sortOrder = " ASC";
		}
		// Sorting by first name/SSN
		String orderCols = ApplicationConstants.EMPTY_STRING;
		if ("firstName".equalsIgnoreCase(sortColumn)) {
			orderCols = "t1.first_name "+sortOrder+", t1.last_name, t1.ssn, t1.employee_id";
		} else {
			if ("ssn".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.ssn "+sortOrder+", t1.last_name, t1.first_name, t1.employee_id";
			}
			else {
				orderCols = "t1.last_name "+sortOrder+", t1.first_name, t1.ssn, t1.employee_id";
			}
		}
		if (lastName == null) {
		    lastName = "%";
		} else {
		    lastName = lastName + "%";
		}
		params.put("clientId", clientId);
		params.put("lastName", lastName);
		params.put("startIndex", startIndex);
		params.put("orderCols", orderCols);
		return sessionTemplate.selectList("clientEmployeeSqlMap.getClientEmployeeList", params);
	}
	
	@Override
	public Integer getTotalClientEmployees(Integer clientId, String lastName) {
		logger.info("ClientEmployeeDaoImpl -> getTotalClientEmployees");
		if (lastName == null) {
		    lastName = "%";
		} else {
		    lastName = lastName + "%";
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("lastName", lastName);
		return sessionTemplate.selectOne("clientEmployeeSqlMap.getTotalClientEmployees", params);
	}

	@Override
	public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee) {
		logger.info("ClientEmployeeDaoImpl -> saveOrUpdateClientEmployee");
		return entityManager.merge(clientEmployee);
	}

	@Override
	public List<ClientEmployeeDto> getClientEmployeeSearchList(Integer clientId, Integer projectId, String lastName, String firstName, String ssn) {
		logger.info("ClientEmployeeDaoImpl -> getClientEmployeeSearchList");
		if (lastName == null) {
			lastName = "%";
		} else {
			lastName = lastName.trim() + "%";
		}
		if (firstName == null) {
			firstName = "%";
		} else {
			firstName = firstName.trim() + "%";
		}
		
		String queryStr = "clientEmployeeSqlMap.getClientEmployeeSearchList";
		if (ssn.trim().length() == 9) {
			queryStr = "clientEmployeeSqlMap.getClientEmployeeSearchListBySSN";
			ssn = ssn.trim();
		} else {
			ssn = "%";
		}
		
		System.out.println(queryStr);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("lastName", lastName);
		params.put("firstName", firstName);
		params.put("ssn", ssn);
		return sessionTemplate.selectList(queryStr, params);
	}
	
	@Override
	public ClientEmployeeDto getOneEmEmployee(Integer clientEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> getOneEmEmployee");
		return sessionTemplate.selectOne("clientEmployeeSqlMap.getOneEmEmployee", clientEmployeeId);
	}
	
	@Override
	public Long getEmployeeKey(Integer clientId, String amEmployeeNumber, String lastName, String firstName) {
		logger.info("ClientEmployeeDaoImpl -> getEmployeeKey");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("amEmployeeNumber", amEmployeeNumber);
		params.put("lastName", lastName);
		params.put("firstName", firstName);
		return sessionTemplate.selectOne("clientEmployeeSqlMap.getEmployeeKey", params);
	}
	
	@Override
	public String checkEmployeeNumber(Integer clientId, String amEmployeeNumber) {
		logger.info("ClientEmployeeDaoImpl -> checkEmployeeNumber");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("amEmployeeNumber", amEmployeeNumber);
		return sessionTemplate.selectOne("clientEmployeeSqlMap.checkEmployeeNumber", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
