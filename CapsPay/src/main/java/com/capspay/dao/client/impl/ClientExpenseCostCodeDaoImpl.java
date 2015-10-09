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

import com.capspay.dao.client.ClientExpenseCostCodeDao;
import com.capspay.dto.client.ClientExpenseCostCodeBudgetDto;
import com.capspay.dto.client.ClientExpenseCostCodeDto;
import com.capspay.model.client.ClientExpenseCostCode;

/**
 * @author apuppala
 *
 */
@Repository
public class ClientExpenseCostCodeDaoImpl implements ClientExpenseCostCodeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientExpenseCostCodeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(Long clientId, Long contractId) {
		logger.info("ClientExpenseCostCodeDaoImpl -> getClientExpenseCostCodeList");
		List<ClientExpenseCostCodeDto> clientExpenseCostCodeDtoList = new ArrayList<ClientExpenseCostCodeDto>();
		
		Map<String, Object> parms = new HashMap<String, Object>();
		parms.put("clientId", clientId);
		parms.put("contractId", contractId);
		try {
			clientExpenseCostCodeDtoList = sessionTemplate.selectList("clientExpenseCostCodeSqlMap.getClientExpenseCostCodeList", parms);
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		return clientExpenseCostCodeDtoList;
	}

	@Override
	public ClientExpenseCostCode saveOrUpdateClientExpenseCostCode(ClientExpenseCostCode clientExpenseCostCode) {
		logger.info("ClientExpenseCostCodeDaoImpl -> saveOrUpdateClientExpenseCostCode");
		clientExpenseCostCode = entityManager.merge(clientExpenseCostCode);
		return clientExpenseCostCode;
	}

	@Override
	public List<ClientExpenseCostCodeBudgetDto> getClientExpenseCostCodeBudgeList() {
		logger.info("ClientExpenseCostCodeDaoImpl -> getClientExpenseCostCodeBudgeList");
		List<ClientExpenseCostCodeBudgetDto> clientExpenseCostCodeBudgetDtoList = new ArrayList<ClientExpenseCostCodeBudgetDto>();
		clientExpenseCostCodeBudgetDtoList = sessionTemplate.selectList("clientExpenseCostCodeSqlMap.costCodeBudgetList");
		return clientExpenseCostCodeBudgetDtoList;
	}
	
	@Override
	public ClientExpenseCostCodeDto getClientExpenseCostCodeListById(Long clientExpenseCostCodeId) {
		logger.info("ClientExpenseCostCodeDaoImpl -> getClientExpenseCostCodeListById");
		ClientExpenseCostCodeDto clientExpenseCostCodeDto = new ClientExpenseCostCodeDto(); 
		clientExpenseCostCodeDto = sessionTemplate.selectOne("clientExpenseCostCodeSqlMap.getClientExpenseCostCodeListById", clientExpenseCostCodeId);
		return clientExpenseCostCodeDto;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
