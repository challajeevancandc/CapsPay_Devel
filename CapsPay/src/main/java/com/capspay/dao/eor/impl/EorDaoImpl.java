package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;
import com.capspay.model.eor.EorStatus;
import com.capspay.model.eor.SystemStatus;

@Repository
public class EorDaoImpl implements EorDao {

	private static final Logger logger = LoggerFactory.getLogger(EorDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<EorDto> getEorList() {
		logger.info("EorDaoImpl -> getEorList");
		List<EorDto> eorList = new ArrayList<EorDto>();
		eorList = sessionTemplate.selectList("eorSqlMap.getEorList");
		return eorList;
	}

	/**
	 * saving or update Eor data to database .
	 */
	
	@Override
	public Eor saveOrUpdateEor(Eor eor) {
		logger.info("EorDaoImpl -> saveOrUpdateEor");
		eor = entityManager.merge(eor);
		return eor;
	}

	/**
	 * This is common code to get the list of values of EOR table for combo
	 * field based upon some filter criteria
	 * 
	 * @author svangara
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<Eor> getEorComboList(String filterParam) {
		logger.info("EorDaoImpl -> getEorComboList");
		return (List<Eor>) entityManager.createNamedQuery(Eor.GET_ALL_EORS_FOR_COMBO).getResultList();
	}
	
	@Override
	@SuppressWarnings("unchecked")
	public List<EorStatus> getEorStatusList(Integer eorId) {
		logger.info("EorDaoImpl -> getEorStatusList");
		List<EorStatus> eorStatusList = new ArrayList<EorStatus>();
		Query query = entityManager.createNamedQuery(EorStatus.GET_EOR_STATUS_LIST);
		query.setParameter("eorId", eorId);
		eorStatusList = query.getResultList();
		return eorStatusList;
	}

	@Override
	public SystemStatus saveSystemStatus(SystemStatus systemStatus) {
		logger.info("EorDaoImpl -> saveSystemStatus");
		systemStatus = entityManager.merge(systemStatus);
		return systemStatus;
	}

	@Override
	public SystemStatus getSystemStatus() {
		logger.info("EorDaoImpl -> getSystemStatus");
		SystemStatus systemStatus = entityManager.find(SystemStatus.class, 1L);
		return systemStatus;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
