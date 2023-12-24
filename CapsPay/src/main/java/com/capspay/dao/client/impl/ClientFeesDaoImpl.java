package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.Date;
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

import com.capspay.dao.client.ClientFeesDao;
import com.capspay.dto.client.ClientFeesDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.model.client.ClientFees;

@Repository
public class ClientFeesDaoImpl implements ClientFeesDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * gets all Client Fees list of client section(admin)
	 */

	@Override
	public List<ClientFeesDto> getClientFeesList(final Integer clientId) {
		logger.info("ClientFeesDaoImpl -> getClientFeesList");
		List<ClientFeesDto> clientFeesList = new ArrayList<ClientFeesDto>();
		clientFeesList = sessionTemplate.selectList("clientFeeSqlMap.getclientFeeList", clientId);
		return clientFeesList;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 */
	@Override
	public ClientFees saveOrUpdateClientFees(ClientFees clientFees) {
		logger.info("ClientFeesDaoImpl -> saveOrUpdateClientFees");
		clientFees = entityManager.merge(clientFees);
		return clientFees;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	@Override
	public ClientFeesDto getclientDetails(Integer feeTypeId, Date effectiveDate, Integer clientId) {
		logger.info("ClientFeesDaoImpl -> getclientDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("feeTypeId", feeTypeId);
		params.put("effectiveDate", effectiveDate);
		params.put("clientId", clientId);
		ClientFeesDto obj = sessionTemplate.selectOne("clientFeeSqlMap.getclientFeeListeffectivedate", params);
		return obj;
	} 

	@Override
	public List<RulesEffectiveDateComboDto> getClientEffectiveDateList(Integer feeTypeId, Integer clientId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("feeTypeId", feeTypeId);
		params.put("clientId", clientId);
		return sessionTemplate.selectList("clientFeeSqlMap.getClientEffectiveDateList", params);
	}	
    
	@Override
	public ClientFeesDto getclientExistingEffectiveDate(Integer feeTypeId, String effectiveDate) {
		logger.info("ClientFeesDaoImpl -> getclientExistingEffectiveDate");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("feeTypeId", feeTypeId);
		params.put("effectiveDate", effectiveDate);
		ClientFeesDto obj = sessionTemplate.selectOne("clientFeeSqlMap.getClientExistingEffectiveDate", params);
		return obj;
	}
	
	@Override
	public void updateExistingExpDate(Integer feeTypeId, String effectiveDate, String expiryDate) {
		logger.info("ClientFeesDaoImpl -> updateExistingExpDate");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("feeTypeId", feeTypeId);
		params.put("effectiveDate", effectiveDate);
		params.put("expiryDate", expiryDate);
		sessionTemplate.update("clientFeeSqlMap.updateExistingExpDate", params);
		
	}
}
