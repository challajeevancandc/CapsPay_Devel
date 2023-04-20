package com.capspay.dao.client.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientProtcolsDao;
import com.capspay.dto.client.ClientProtocolsDto;
import com.capspay.model.client.ClientProtocols;

/**
 *Class ClientProtocolsDaoImpl for implementing (ClientProtocols) table
 * 
 * @author vyella
 * @since 13-March-2019
 */
@Repository
public class ClientProtocolsDaoImpl implements ClientProtcolsDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientProtocolsDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<ClientProtocolsDto> getClientProtocolsList(Long clientId) {
		logger.debug("Entry into  getClientProtocolsList");
		return sessionTemplate.selectList("clientProtocolsSqlMap.getClientProtocolsList", clientId);
	}

	@Override
	public ClientProtocols saveClientProtocols(ClientProtocols clientProtocols) {
		logger.debug("Entry into  saveClientProtocols");
		clientProtocols = entityManager.merge(clientProtocols);
		return clientProtocols;
	}
	
	@Override
	public Integer getExistingClientProtocol(Integer clientId) {
		logger.debug("Entry into  getExistingClientProtocol");		 
	    return  sessionTemplate.selectOne("clientProtocolsSqlMap.getExistingClientProtocol", clientId);
	}

}
