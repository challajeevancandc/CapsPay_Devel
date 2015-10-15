package com.capspay.dao.client.impl;

import java.util.ArrayList;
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

import com.capspay.dao.client.ClientOtherPayCostCodeDao;
import com.capspay.dto.client.ClientOtherPayCostCodeDto;
import com.capspay.model.client.ClientOtherPayCostCode;

/**
 * @author apuppala
 *
 */
@Repository
public class ClientOtherPayCostCodeDaoImpl implements ClientOtherPayCostCodeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientOtherPayCostCodeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * get all Client Other Pay CostCode list of client section(admin)
	 * 
	 * @return ClientOtherPayCostCodeDto
	 */
	@Override
	public List<ClientOtherPayCostCodeDto> getClientOtherPayCostCodeList(Long clientId, Long contractId) {
		logger.info("ClientOtherPayCostCodeDaoImpl -> getClientOtherPayCostCodeList");
		List<ClientOtherPayCostCodeDto> clientOtherPayCostCodeDto = new ArrayList<ClientOtherPayCostCodeDto>();
		
		Map<String, Object> params = new HashMap<String, Object>();
			params.put("clientId", clientId);
			params.put("contractId", contractId);
			clientOtherPayCostCodeDto = sessionTemplate.selectList("clientOtherPayCostCodeSqlMap.getclientOtherPayCostCodeList", params);
		    return clientOtherPayCostCodeDto;
	}

	/**
	 * For adding/Updating/Deleting Client Other Pay CostCode
	 * 
	 */
	@Override
	public ClientOtherPayCostCode saveOrUpdateClientExpenseCostCode(ClientOtherPayCostCode clientOtherPayCostCode) {
		logger.info("ClientOtherPayCostCodeDaoImpl -> saveOrUpdateClientExpenseCostCode");
		clientOtherPayCostCode = entityManager.merge(clientOtherPayCostCode);
		return clientOtherPayCostCode;
	}
	
	public ClientOtherPayCostCodeDto getClientOtherPayCostCodeListById(Long clientOtherPayCostCodeId) {
		logger.info("ClientOtherPayCostCodeDaoImpl -> getClientOtherPayCostCodeListById");
		ClientOtherPayCostCodeDto clientOtherPayCostCodeDto = new ClientOtherPayCostCodeDto();
		clientOtherPayCostCodeDto = sessionTemplate.selectOne("clientOtherPayCostCodeSqlMap.getclientOtherPayCostCodeListById", clientOtherPayCostCodeId);
		return clientOtherPayCostCodeDto;
		
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
