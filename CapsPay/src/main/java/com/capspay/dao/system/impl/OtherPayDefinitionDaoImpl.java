package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.OtherPayDefinitionDao;
import com.capspay.model.system.OtherPayDefinition;

@Repository
public class OtherPayDefinitionDaoImpl implements OtherPayDefinitionDao {

	private static final Logger logger = LoggerFactory.getLogger(OtherPayDefinitionDaoImpl.class);
	
	
	@PersistenceContext
	private EntityManager entityManager;

	
	@SuppressWarnings("unchecked")
	@Override
	public List<OtherPayDefinition> getOtherPayDefinitionList() {
		List<OtherPayDefinition> otherPayDefinitionList = new ArrayList<OtherPayDefinition>();
		logger.info("OtherPayDefinitionDaoImpl -> getOtherPayDefinitionList");
		try {
			otherPayDefinitionList = entityManager.createNamedQuery(OtherPayDefinition.GET_OTHER_PAY_DEFINITION_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otherPayDefinitionList;
	}

	/**
	 * saving or update OtherPayDefinition data to database .
	 */
	@Override
	public OtherPayDefinition saveOrUpdateOtherPayDefinition(OtherPayDefinition hireLocation) {

		logger.info("OtherPayDefinitionDaoImpl -> saveOrUpdateOtherPayDefinition");
		try {
			hireLocation = entityManager.merge(hireLocation);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return hireLocation;
	}

}
