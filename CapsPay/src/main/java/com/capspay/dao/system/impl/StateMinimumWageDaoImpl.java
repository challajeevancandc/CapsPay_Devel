package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.StateMinimumWageDao;
import com.capspay.dto.system.StateMinimumWageDto;
import com.capspay.model.system.StateMinimumWage;

@Repository
public class StateMinimumWageDaoImpl implements StateMinimumWageDao {
	
	private static final Logger logger = LoggerFactory.getLogger(StateMinimumWageDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<StateMinimumWageDto> getStateMinimumWageList() {
		
		logger.info("StateMinimumWageDaoImpl -> getStateMinimumWageList");
		List<StateMinimumWageDto> stateMinimumWageList = new ArrayList<StateMinimumWageDto>();
		try {
		stateMinimumWageList = sessionTemplate.selectList("stateMinimumWagesSqlMap.getStateMinimumWagesList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return stateMinimumWageList;	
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
