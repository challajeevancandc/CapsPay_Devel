package com.capspay.dao.system.impl;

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
	private static final Logger logger = LoggerFactory
			.getLogger(WcMappingDaoImpl.class);
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcMapping> getAllWcMappingList(Long workersCompensationDefinitionId) {
		logger.info("WcMappingDaoImpl -> getAllWcMappingList");
		Query query = entityManager.createNamedQuery(WcMapping.GET_WC_MAPPING_LIST, WcMapping.class);
		query.setParameter("workersCompensationDefinitionId", workersCompensationDefinitionId);
		return (List<WcMapping>) query.getResultList();
		
		/*return (List<WcMapping>) this.sessionFactory.getCurrentSession()
				.createCriteria(WcMapping.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("idaxWorkCompDef", idaxWorkCompDef))
				.addOrder(Order.asc("state"))
				.addOrder(Order.asc("amWcompCode")).list();*/
	}

}
