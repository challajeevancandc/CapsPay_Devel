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
import com.capspay.dto.combo.EorClientEmployeeDto;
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

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;
	
	@Override
	public List<ClientEmployeeDto> getClientEmployeeList(Integer clientId, String lastName, Integer page,  Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParam) {
		logger.info("ClientEmployeeDaoImpl -> getClientEmployeeList");

		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "lastName";
		}
		if ((sortOrder == null) || (sortOrder.length() < 1)) {
			sortOrder = "ASC";
		}
		if(filterParam.contains("firstName")) {
			filterParam=filterParam.replace("firstName", "t1.first_name");
		}
		if(filterParam.contains("lastName")) {
			filterParam=filterParam.replace("lastName", "t1.last_name");
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("lastName", lastName == null || lastName.equals(ApplicationConstants.EMPTY_STRING) ? null : lastName);
		params.put("startIndex", startIndex);
		params.put("orderCols", sortColumn+ApplicationConstants.EMPTY_SPACE+sortOrder);
		params.put("filterParam", filterParam);
		return sessionTemplate.selectList("clientEmployeeSqlMap.getClientEmployeeList", params);
	}
	
	@Override
	public Integer getTotalClientEmployees(Integer clientId, String lastName, String filter) {
		logger.info("ClientEmployeeDaoImpl -> getTotalClientEmployees");
		if (lastName == null) {
		    lastName = "%";
		} else {
		    lastName = lastName + "%";
		}
		if(filter.contains("firstName")) {
			filter=filter.replace("firstName", "t1.first_name");
		}
		if(filter.contains("lastName")) {
			filter=filter.replace("lastName", "t1.last_name");
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("lastName", lastName);
		params.put("filterParam", filter);
		return sessionTemplate.selectOne("clientEmployeeSqlMap.getTotalClientEmployees", params);
	}

	@Override
	public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee) {
		logger.info("ClientEmployeeDaoImpl -> saveOrUpdateClientEmployee");
		return entityManager.merge(clientEmployee);
	}

	@Override
	public List<EorClientEmployeeDto> getClientEmployeeSearchList(Integer clientId, Integer projectId, String lastName, String firstName, String sscn, Integer eorId) {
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
		if (sscn.trim().length() == 9) {
			queryStr = "clientEmployeeSqlMap.getClientEmployeeSearchListBySSN";
			sscn = sscn.trim();
		} else {
			sscn = "%";
		}
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("lastName", lastName);
		params.put("firstName", firstName);
		params.put("ssn", sscn);
		params.put("eorId", eorId);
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
	public ClientEmployeeDto checkForExistingEmployee(Integer clientId, String amEmployeeNumber, Integer eorEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> checkEmployeeNumber");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("amEmployeeNumber", amEmployeeNumber);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectOne("clientEmployeeSqlMap.checkForExistingEmployee", params);
	}
	

	@Override
	public ClientEmployeeDto getClientEmployeeByClientIdAndEorEmployeeId(Integer clientId, Integer eorEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> getClientEmployeeByClientIdAndEorEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectOne("clientEmployeeSqlMap.getClientEmployeeByClientIdAndEorEmployeeId", params);
	}

    @Override
    public List<ClientEmployeeDto> getClientEmployeesWithFPSProjectsByEorEmployeeId(Integer eorEmployeeId) {
        logger.info("ClientEmployeeDaoImpl -> getClientEmployeeWithFPSProjectsByEorEmployeeId");
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("eorEmployeeId", eorEmployeeId);
        return sessionTemplate.selectList("clientEmployeeSqlMap.getClientEmployeesWithFPSProjectsByEorEmployeeId", params);
    }

	@Override
	public boolean checkClientEmployeeInUse(Integer clientEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> getClientEmployeeByClientIdAndEorEmployeeId");
		Integer numberOfProjectEmployees = sessionTemplate.selectOne("clientEmployeeSqlMap.checkClientEmployeeInUse", clientEmployeeId);
		return numberOfProjectEmployees != null && numberOfProjectEmployees > 0;
	}

	@Override
	public void deleteClientEmployeeById(Integer clientEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> deleteClientEmployeeById");
		sessionTemplate.update("clientEmployeeSqlMap.deleteClientEmployeeById", clientEmployeeId);
		return;
	}
	
	@Override
	public List<Integer> getEorEmployeeBySsn(final Integer eorId, final String firstName, final String lastName, final String sscn) {
		logger.info("ClientEmployeeDaoImpl -> getClientEmployeeByClientIdAndEorEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("firstName", firstName);
		params.put("lastName", lastName);
		params.put("ssn", sscn);
		return sessionTemplate.selectList("clientEmployeeSqlMap.getEorEmployeeBySsn", params);
	}
	
	@Override
	public ClientEmployeeDto getClientEmployeeByNameAndSsn(Integer clientId, final String sscn, final String firstName, final String lastName, final Integer projectId, final Integer contractId, final Integer contractUnionId, final Integer contractUnionScheduleId, final Integer eorEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> checkEmployeeNumber");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("firstName", firstName);
		params.put("lastName", lastName);
		params.put("ssn", sscn);
		params.put("projectId", projectId);
		params.put("contractId", contractId);
		params.put("contractUnionId", contractUnionId);
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		params.put("eorEmployeeId", eorEmployeeId);
		
		return sessionTemplate.selectOne("clientEmployeeSqlMap.getClientEmployeeByNameAndSsn", params);
	}
	
	@Override
	public void updateClientEmployeeById(Integer clientEmployeeId, Integer eorEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> checkEmployeeNumber");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientEmployeeId", clientEmployeeId);
		sessionTemplate.update("clientEmployeeSqlMap.updateClientEmployeeById", params);
	}
	
	@Override
	public Long checkClientEmployeeToDelete(Integer clientEmployeeId) {
		logger.info("ClientEmployeeDaoImpl -> checkClientEmployeeToDelete");
		return sessionTemplate.selectOne("clientEmployeeSqlMap.checkClientEmployeeToDelete", clientEmployeeId);
	}
	
	@Override
	public void deleteProjectEmployeeByClientEmployee(Integer clientEmployeeId, Integer updateUser) {
		logger.info("ClientEmployeeDaoImpl -> deleteProjectEmployeeByClientEmployee");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientEmployeeId", clientEmployeeId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("clientEmployeeSqlMap.deleteProjectEmployeeByClientEmployee", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Map<String, Object> getClientEmployeeByEorEmployeeId(Integer clientId, Integer eorEmployeeId, String last4ssn) {

		ClientEmployeeDto clientEmployee=new ClientEmployeeDto();
		Map<String, Object> result = new HashMap<String, Object>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);		
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("last4ssn", last4ssn);
	
		result=externalRSessionTemplate.selectOne("clientEmployeeSqlMap.getClientEmployeeByEorEmployeeId", params);
		
		return result;
	
	}

	@Override
	public EorClientEmployeeDto getEorEmployeeTypeDetails(Integer eorEmployeeId, Integer clientId) throws Exception {
		EorClientEmployeeDto empTypeDetails = new EorClientEmployeeDto();
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("clientId", clientId);
			params.put("eorEmployeeId", eorEmployeeId);
			empTypeDetails = this.sessionTemplate.selectOne("clientEmployeeSqlMap.getEorEmployeeTypeDetails", params);
			return empTypeDetails;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
}
