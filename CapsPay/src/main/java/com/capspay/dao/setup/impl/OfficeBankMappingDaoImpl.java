package com.capspay.dao.setup.impl;

import java.util.HashMap;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.OfficeBankMappingDao;
import com.capspay.model.setup.OfficeBankMapping;

@Repository
public class OfficeBankMappingDaoImpl implements OfficeBankMappingDao{
	
	private static final Logger logger = LoggerFactory.getLogger(OfficeBankMappingDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public OfficeBankMapping saveOrUpdateOfficeBankMapping(OfficeBankMapping officeBankMapping) {
		logger.info("OfficeBankMappingDaoImpl -> saveOrUpdateOfficeBankMapping");
		officeBankMapping = entityManager.merge(officeBankMapping);
		return officeBankMapping;
	}

	@Override
	public OfficeBankMapping getOfficeBankMapping(Integer eorId, Integer officeId, Integer bankId) throws Exception {
		logger.info("OfficeBankMappingDaoImpl -> getOfficeBankMappingDto");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("officeId", officeId);
		parameters.put("bankId", bankId);
		return sessionTemplate.selectOne("officeSqlMap.getOfficeBankMapping", parameters);
	}

}
