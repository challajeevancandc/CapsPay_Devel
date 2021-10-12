package com.capspay.dao.setup.impl;

import org.springframework.stereotype.Repository;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.capspay.dao.setup.OfficeBankMappingDao;
import com.capspay.model.setup.OfficeBankMapping;

@Repository
public class OfficeBankMappingDaoImpl implements OfficeBankMappingDao{
	
	private static final Logger logger = LoggerFactory.getLogger(OfficeBankMappingDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Override
	public OfficeBankMapping saveOrUpdateOfficeBankMapping(OfficeBankMapping officeBankMapping) {
		logger.info("OfficeBankMappingDaoImpl -> saveOrUpdateOfficeBankMapping");
		officeBankMapping = entityManager.merge(officeBankMapping);
		return officeBankMapping;
	}

	

}
