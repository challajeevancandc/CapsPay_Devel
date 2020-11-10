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

import com.capspay.dao.client.ClientBillingSuiDao;
import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.dto.combo.YearDto;
import com.capspay.model.client.ClientBillingSui;

@Repository
public class ClientBillingSuiDaoImpl implements ClientBillingSuiDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingSuiDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ClientBillingSuiDto> getClientBillingSuiList(final Integer eorId, final Integer clientId, final Integer year) {
		logger.info("ClientBillingSuiDaoImpl -> getClientBillingSuiList");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorId", eorId);
		parameter.put("clientId", clientId);
		parameter.put("year", year);
		return sessionTemplate.selectList("clientBillingSuiSqlMap.getClientBillingSuiList", parameter);
	}
	
	/**
	 * to get the all Year combo list from ClientBillingSui
	 * 
	 * @author svangara
	 */
	@Override
	public List<YearDto> getClientBillingSuiYearComboList(final Integer eorId, final String filterParam) {
		logger.info("ClientBillingSuiDaoImpl -> getClientBillingSuiYearComboList");
		return sessionTemplate.selectList("clientBillingSuiSqlMap.getClientBillingSuiYearComboList", eorId);
	}
	
	@Override
	public ClientBillingSui saveOrUpdateClientBillingSui(ClientBillingSui clientBillingSui) {
		logger.info("ClientBillingSuiDaoImpl -> saveOrUpdateClientBillingSui");
		clientBillingSui = entityManager.merge(clientBillingSui);
		return clientBillingSui;
	}
	
	@Override
	public Integer getExistingBillingSuiId(Integer clientId, Integer year, String state, String effectiveDate) {
		logger.info("ClientBillingSuiDaoImpl -> getExistingBillingSuiId");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("clientId", clientId);
		parameter.put("year", year);
		parameter.put("state", state);
		parameter.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectOne("clientBillingSuiSqlMap.getExistingBillingSuiId", parameter);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
