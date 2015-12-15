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

import com.capspay.dao.client.ClientFringeMappingDao;
import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.model.client.ClientFringeMapping;

/**
 * @author apuppala
 *
 */
@Repository
public class ClientFringeMappingDaoImpl implements ClientFringeMappingDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFringeMappingDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * get all Client Fringe Mapping list of client section(admin)
	 * 
	 * @return List of ClientFringeMapping
	 */
	@Override
	public List<ClientFringeMappingDto> getAllClientFringeMappingList(Integer clientId, Integer fringeRuleId) {
		logger.info("ClientFringeMappingDaoImpl -> getAllClientFringeMappingList");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("clientId", clientId);
		parameter.put("fringeRuleId", fringeRuleId);
		return sessionTemplate.selectList("clientFringeMappingSqlMap.getAllClientFringeMappingList", parameter);
	}
	
	/**
	 * For adding/Updating/Deleting Client Fringe Mapping
	 */
	@Override
	public ClientFringeMapping saveOrUpdateClientFringeMapping(ClientFringeMapping clientFringeMapping) {
		logger.info("ClientFringeMappingDaoImpl -> saveOrUpdateClientFringeMapping");
		clientFringeMapping = entityManager.merge(clientFringeMapping);
		return clientFringeMapping;
	}

	@Override
	public List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Integer fringeRuleId) {
		logger.info("ClientFringeMappingDaoImpl -> getFringeLineComboListByFringeRule");
		return sessionTemplate.selectList("clientFringeMappingSqlMap.getFringeLineComboListByFringeRule", fringeRuleId);
	}
	
	@Override
	public Integer checkForDuplicateSet(ClientFringeMappingDto clientFringeMappingDto) {
		logger.info("ClientFringeMappingDaoImpl -> checkForDuplicateSet");
		return sessionTemplate.selectOne("clientFringeMappingSqlMap.checkForDuplicateSet",clientFringeMappingDto);
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
