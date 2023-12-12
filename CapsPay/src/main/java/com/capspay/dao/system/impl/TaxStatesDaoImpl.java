package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.model.common.State;
import com.capspay.model.system.TaxStates;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import com.capspay.dao.system.TaxStatesDao;
import com.capspay.dto.system.TaxStatesDto;
import org.springframework.stereotype.Repository;


@Repository

public class TaxStatesDaoImpl implements TaxStatesDao {

	private static final Logger logger = LoggerFactory.getLogger(TaxStatesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<TaxStatesDto> getAllTaxStatesValues() {
		List<TaxStatesDto> taxStateList = new ArrayList<TaxStatesDto>();
		taxStateList = sessionTemplate.selectList("taxStatesSqlMap.getAllTaxStatesValues");
		return taxStateList;
	}
	@Override
	public State saveOrUpdateTaxState(State taxState) {
		taxState = entityManager.merge(taxState);
		return taxState;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}


}
