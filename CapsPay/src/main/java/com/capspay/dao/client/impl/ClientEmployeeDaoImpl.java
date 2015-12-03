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
	public List<ClientEmployeeDto> getClientEmployeeList(Long clientId, Integer page,  Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParam) {
		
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
			orderCols = "t1.first_name "+sortOrder+", t1.last_name, t1.ssn, t1.idemployee";
		} else {
			if ("ssn".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.ssn "+sortOrder+", t1.last_name, t1.first_name, t1.idemployee";
			}
			else {
				orderCols = "t1.last_name "+sortOrder+", t1.first_name, t1.ssn, t1.idemployee";
			}
		}
		params.put("clientId", clientId);
		params.put("startIndex", startIndex);
		params.put("orderCols", orderCols);
		return sessionTemplate.selectList("clientEmployeeSqlMap.getClientEmployeeList", params);
	}
	
	@Override
	public Long getTotalClientEmployees(Long clientId) {
		logger.info("ClientEmployeeDaoImpl -> getTotalClientEmployees");
		return sessionTemplate.selectOne("clientEmployeeSqlMap.getTotalClientEmployees", clientId);
	}

	@Override
	public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee) {
		logger.info("ClientEmployeeDaoImpl -> saveOrUpdateClientEmployee");
		return entityManager.merge(clientEmployee);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
