package com.capspay.dao.system.impl;

import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;
import com.capspay.dao.system.StateMinimumWageDao;
import com.capspay.model.system.StateMinimumWage;

@Repository
public class StateMinimumWageDaoImpl implements StateMinimumWageDao {
	
	private static final Logger logger = LoggerFactory.getLogger(StateMinimumWageDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<StateMinimumWage> getStateMinimumWageList() {
		
		logger.info("StateMinimumWageDaoImpl -> getStateMinimumWageList");

	    return (List<StateMinimumWage>) entityManager.createNamedQuery(StateMinimumWage.GET_STATE_MINIMUM_WAGES_LIST).getResultList();
	}

	/**
	 * saving or update State Minimum Wages data to database .
	 */
	@Override
	public StateMinimumWage saveOrUpdateStateMinimumWage(StateMinimumWage stateMinimumWage) {
		logger.info("StateMinimumWageDaoImpl -> save StateMinimumWage");
		stateMinimumWage = entityManager.merge(stateMinimumWage);
		return stateMinimumWage;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}


}
