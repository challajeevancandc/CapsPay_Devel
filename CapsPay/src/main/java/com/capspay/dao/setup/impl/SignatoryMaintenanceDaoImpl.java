package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.SignatoryMaintenanceDao;
import com.capspay.dto.setup.SignatoryMaintenanceDto;
import com.capspay.model.setup.SignatoryMaintenance;

/**
 * 
 * @author svangara
 * 
 */
@Repository
public class SignatoryMaintenanceDaoImpl implements SignatoryMaintenanceDao {
	private static final Logger logger = LoggerFactory.getLogger(SignatoryMaintenanceDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Integer eorId) {
		logger.info("SignatoryMaintenanceDaoImpl -> getSignatoryMaintenanceList");
		return sessionTemplate.selectList("signatoryMaintenanceSqlMap.getSignatoryMaintenanceList", eorId);
	}

	@Override
	public SignatoryMaintenance saveOrUpdateSignatoryMaintenance(SignatoryMaintenance signatoryMaintenance) {
		logger.info("SignatoryMaintenanceDaoImpl -> saveOrUpdateSignatoryMaintenance");
		signatoryMaintenance = entityManager.merge(signatoryMaintenance);
		return signatoryMaintenance;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
