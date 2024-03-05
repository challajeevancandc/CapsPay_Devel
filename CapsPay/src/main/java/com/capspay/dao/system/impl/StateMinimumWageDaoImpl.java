package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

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
	public List<StateMinimumWageDto> getStateMinimumWageList(Integer isShowAll) {
		List<StateMinimumWageDto> stateMinimumWageList = new ArrayList<StateMinimumWageDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("isShowAll", isShowAll);
		stateMinimumWageList = sessionTemplate.selectList("stateMinimumWagesSqlMap.getStateMinimumWagesList",params);
		return stateMinimumWageList;
	}
	@Override
	public StateMinimumWage saveOrUpdateStateMinimumWage(StateMinimumWage stateMinimumWage) {
		logger.info("StateMinimumWageDaoImpl -> save StateMinimumWage");
		stateMinimumWage = entityManager.merge(stateMinimumWage);
		return stateMinimumWage;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
