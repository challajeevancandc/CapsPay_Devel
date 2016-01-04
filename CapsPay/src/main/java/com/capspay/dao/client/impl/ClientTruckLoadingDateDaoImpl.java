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

import com.capspay.dao.client.ClientTruckLoadingDateDao;
import com.capspay.dto.client.ClientTruckLoadingDateDto;
import com.capspay.model.client.ClientTruckLoadingDate;
/**
 * DB layer for cl_client_venue_load_date(ClientTruckLoadingDate) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientTruckLoadingDateDaoImpl implements ClientTruckLoadingDateDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientTruckLoadingDateDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Client Truck Loading Date list
	 */
	@Override
	public List<ClientTruckLoadingDateDto> getClientTruckLoadingDateList(Integer clientId, Integer yearKey) {
		logger.info("ClientTruckLoadingDateDaoImpl -> getClientTruckLoadingDateList");
		Map<String, Object> parms = new HashMap<String, Object>();
		parms.put("clientId", clientId);
		parms.put("yearKey", yearKey);
		return sessionTemplate.selectList("clientTruckLoadingDateSqlMap.getClientTruckLoadingDateList", parms);
	}
	
	/**
	 * saving or update Client Truck Loading Date data to database .
	 */
	@Override
	public ClientTruckLoadingDate saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDate clientTruckLoadingDate) {
		logger.info("ClientTruckLoadingDateDaoImpl -> saveOrUpdateClientTruckLoadingDate");
		clientTruckLoadingDate = entityManager.merge(clientTruckLoadingDate);
		return clientTruckLoadingDate;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
