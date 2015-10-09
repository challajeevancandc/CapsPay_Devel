package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientGrossCostCodeDao;
import com.capspay.dto.client.ClientGrossCostCodeDto;
import com.capspay.model.client.ClientGrossCostCode;

@Repository
public class ClientGrossCostCodeDaoImpl implements ClientGrossCostCodeDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientGrossCostCodeDaoImpl.class);
	
	@PersistenceContext
	EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * get all Client Gross CostCode list of client section(admin)
	 * 
	 * @return ClientGrossCostCodeDto
	 */
	@Override
	public List<ClientGrossCostCodeDto> getClientGrossCostCodeList(Long clientId) {
		logger.info("ClientGrossCostCodeDaoImpl -> getClientGrossCostCodeList");
		List<ClientGrossCostCodeDto> clientGrossCostCodeDtoList = new ArrayList<ClientGrossCostCodeDto>();
		try {
			clientGrossCostCodeDtoList = sessionTemplate.selectList("clientGrossCostCodeSqlMap.getClientGrossCostCodeList", clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientGrossCostCodeDtoList;
	}

	/**
	 * For adding/Updating/Deleting Client Gross CostCode
	 * 
	 */
	@Override
	public ClientGrossCostCode saveOrUpdateClientGrossCostCode(ClientGrossCostCode clientGrossCostCode) {
		logger.info("ClientGrossCostCodeDaoImpl -> saveOrUpdateClientGrossCostCode");
		try {
			clientGrossCostCode = entityManager.merge(clientGrossCostCode);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientGrossCostCode;
	}
	
	@Override
	public ClientGrossCostCodeDto getClientGrossCostCodeListById(Long clientGrossCostCodeId) {
		logger.info("ClientGrossCostCodeDaoImpl -> getClientGrossCostCodeListById");
		ClientGrossCostCodeDto clientGrossCostCodeDto = new ClientGrossCostCodeDto();
		clientGrossCostCodeDto = sessionTemplate.selectOne("clientGrossCostCodeSqlMap.getClientGrossCostCodeListById", clientGrossCostCodeId);
		return clientGrossCostCodeDto;
	}
		
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	
}
