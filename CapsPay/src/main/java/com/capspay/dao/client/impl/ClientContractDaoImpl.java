package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientContractDao;
import com.capspay.dto.client.ClientContractDto;
import com.capspay.model.client.ClientContract;

@Repository
public class ClientContractDaoImpl implements ClientContractDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientContractDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Client Contract list 
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<ClientContract> getClientContractsList(Long clientId) {
		logger.info("ClientContractDaoImpl -> gtClientContractsList");
		List<ClientContract> clientContractList = new ArrayList<ClientContract>();
		Query query = entityManager.createNamedQuery(ClientContract.GET_CLIENT_CONTRACT_LIST);
		query.setParameter("clientId", clientId);
		clientContractList = query.getResultList();
		return clientContractList;
	}
	
	/**
	 * Save or update Client Contract
	 */

	@Override
	public ClientContract saveOrUpdateClientContracts(ClientContract clientContract) {
		logger.info("ClientContractDaoImpl -> saveOrUpdateClientContracts");
		clientContract = entityManager.merge(clientContract);
		return clientContract;
	}

	@Override
	public Long checkTargetClientContracts(ClientContractDto clientContractDto) {
		logger.info("ClientContractDaoImpl -> checkTargetClientContracts");
		return sessionTemplate.selectOne("checkTargetClientContracts", clientContractDto);
	}

	@Override
	public void deleteTargetClientContracts(Long copyToClientId) {
		logger.info("ClientContractDaoImpl -> deleteTargetClientContracts");
		sessionTemplate.update("deleteTargetClientContracts", copyToClientId);
	}
	
	@Override
	public void copyClientContracts(ClientContractDto clientContractDto) {
		logger.info("ClientContractDaoImpl -> copyClientContracts");
		sessionTemplate.insert("copyClientContracts", clientContractDto);
	}

}
