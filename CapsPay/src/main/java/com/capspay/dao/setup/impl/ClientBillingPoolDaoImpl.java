package com.capspay.dao.setup.impl;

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

import com.capspay.dao.setup.ClientBillingPoolDao;
import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.combo.ClientComboDto;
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
    public List<ClientBillingPoolDto> getClientBillingPoolList(Integer eorId) {
	List<ClientBillingPoolDto> clientBillingPoolList = new ArrayList<ClientBillingPoolDto>();
	logger.info("ClientBillingPoolDaoImpl -> getClientBillingPoolList");
	clientBillingPoolList = sessionTemplate.selectList("clientBillingPoolSqlMap.getClientBillingPoolList", eorId);
	return clientBillingPoolList;
    }

    @Override
    public ClientBillingPool saveOrUpdateClientBillingPool(ClientBillingPool clientBillingPool) {
	logger.info("ClientBillingPoolDaoImpl -> saveOrUpdateClientBillingPool");
	clientBillingPool = entityManager.merge(clientBillingPool);
	return clientBillingPool;
    }

    @Override
    public List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Integer eorId) {
	logger.info("ClientBillingPoolDaoImpl -> getClientBillingPoolComboList");
	List<ClientBillingPoolComboDto> clientBillingPoolComboList = new ArrayList<ClientBillingPoolComboDto>();
	clientBillingPoolComboList = sessionTemplate.selectList("clientBillingPoolSqlMap.getClientBillingPoolComboList", eorId);
	return clientBillingPoolComboList;
    }

    @Override
    public List<ClientComboDto> getSubscribedClientList(final Integer clientBillingPoolId, final Integer eorId) throws Exception {
	Map<String, Integer> params = new HashMap<String, Integer>();
	params.put("eorId", eorId);
	params.put("clientBillingPoolId", clientBillingPoolId);
	return sessionTemplate.selectList("clientBillingPoolSqlMap.getSubscribedClientList", params);
    }

    @Override
    public List<ClientComboDto> getUnSubscribedClientList(final Integer clientBillingPoolId, final Integer eorId) throws Exception {
	Map<String, Integer> params = new HashMap<String, Integer>();
	params.put("eorId", eorId);
	params.put("clientBillingPoolId", clientBillingPoolId);
	return sessionTemplate.selectList("clientBillingPoolSqlMap.getUnSubscribedClientList", params);
    }

    @Override
    public void updatePoolBillingClient(ClientBillingPoolDto clientBillingPoolDto) {
	logger.info("ClientBillingPoolDaoImpl -> updatePoolBillingClient");
	try {
	    String selectedClientIds = "";
	    int clientBillingPoolId = 0;
	    int updateUser = 0;
	    for (int i = 0; i < clientBillingPoolDto.getBillingPoolClientDtoList().size(); i++) {
		if (selectedClientIds.length() > 0)
		    selectedClientIds += ", ";
		selectedClientIds += clientBillingPoolDto.getBillingPoolClientDtoList().get(i).getClientId();
		clientBillingPoolId = clientBillingPoolDto.getClientBillingPoolId();
		updateUser = clientBillingPoolDto.getUpdateUser();
		System.out.println(selectedClientIds);
	    }
	    String clientIds = "(" + selectedClientIds + ")";
	    System.out.println(clientIds);
	    Map<String, Object> params = new HashMap<String, Object>();
	    params.put("clientIds", clientIds);
	    params.put("clientBillingPoolId", clientBillingPoolId);
	    params.put("updateUser", updateUser);
	    if (clientIds != null && !clientIds.isEmpty()) {
		sessionTemplate.update("clientBillingPoolSqlMap.removeClientBillingPoolFromClientList", params);
		logger.info("ClientBillingPoolDaoImpl -> removeClientBillingPoolFromClientList");
		sessionTemplate.update("clientBillingPoolSqlMap.updateClientBillingPoolFromClientList", params);
		logger.info("ClientBillingPoolDaoImpl -> updateClientBillingPoolFromClientList");
	    }

	} catch (Exception ex) {
	    ex.printStackTrace();
	}
    }

    @Override
    public void removeAllFromPoolBillingClient(Integer clientBillingPoolId, Integer updateUser) {
	logger.info("ClientBillingPoolDaoImpl -> removeAllFromPoolBillingClient");
	Map<String, Object> params = new HashMap<String, Object>();
	params.put("clientBillingPoolId", clientBillingPoolId);
	params.put("updateUser", updateUser);
	sessionTemplate.update("clientBillingPoolSqlMap.removeAllFromPoolBillingClient", params);
    }

    public void setEntityManager(EntityManager entityManager) {
	this.entityManager = entityManager;
    }

    public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
	this.sessionTemplate = sessionTemplate;
    }

}
