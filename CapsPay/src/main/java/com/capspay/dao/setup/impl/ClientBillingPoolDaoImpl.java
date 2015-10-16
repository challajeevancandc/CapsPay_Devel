package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ClientBillingPoolDao;
import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.model.setup.ClientBillingPool;

@Repository
public class ClientBillingPoolDaoImpl implements ClientBillingPoolDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientBillingPoolDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ClientBillingPoolDto> getClientBillingPoolList(Long eorId) {
		List<ClientBillingPoolDto> clientBillingPoolList = new ArrayList<ClientBillingPoolDto>();
		logger.info("ClientBillingPoolDaoImpl -> getClientBillingPoolList");
		ClientBillingPoolDto clientBillingPool=new ClientBillingPoolDto();
		clientBillingPool.setEorId(eorId);
		clientBillingPoolList = sessionTemplate.selectList("clientBillingPoolSqlMap.getClientBillingPoolList",clientBillingPool);
		return clientBillingPoolList;
	}

	/**
	 * saving or update Client Billing Pool data to database .
	 */
	@Override
	public ClientBillingPool saveOrUpdateClientBillingPool(ClientBillingPool clientBillingPool) {
		logger.info("ClientBillingPoolDaoImpl -> saveOrUpdateClientBillingPool");
		clientBillingPool = entityManager.merge(clientBillingPool);
		return clientBillingPool;
	}

	@Override
	public List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Long eorId) {
		logger.info("ClientBillingPoolDaoImpl -> getClientBillingPoolComboList");
		List<ClientBillingPoolComboDto> clientBillingPoolComboList = new ArrayList<ClientBillingPoolComboDto>();
		try {
			clientBillingPoolComboList = sessionTemplate.selectList("clientBillingPoolSqlMap.getClientBillingPoolComboList", eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBillingPoolComboList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
