package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WcMappingDao;
import com.capspay.model.system.WcMapping;

/**
 * DB layer for the ax_work_comp_mapping table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcMappingDaoImpl implements WcMappingDao {
	private static final Logger logger = LoggerFactory.getLogger(WcMappingDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcMapping> getAllWcMappingList(Long workersCompensationId) {
		logger.info("WcMappingDaoImpl -> getAllWcMappingList");
		List<WcMapping> wcMappingList = new ArrayList<WcMapping>();
		try {
			Query resultQuery = entityManager.createNamedQuery(WcMapping.GET_WC_MAPPING_LIST_BY_WC_TYPE);
			resultQuery.setParameter("workersCompensationId", workersCompensationId);
			wcMappingList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcMappingList;
	}
	
	/**
	 * saving or update Wc Mapping data to database .
	 */
	@Override
	public WcMapping saveOrUpdateWcMapping(WcMapping wcMapping) {
		wcMapping = entityManager.merge(wcMapping);
		return wcMapping;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
